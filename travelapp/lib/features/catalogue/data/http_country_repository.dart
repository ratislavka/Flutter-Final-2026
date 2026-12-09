import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/json_file_cache.dart';
import 'package:travelapp/features/catalogue/data/country_repository.dart';
import 'package:travelapp/features/catalogue/models/catalogue_result.dart';
import 'package:travelapp/features/catalogue/models/country.dart';

class HttpCountryRepository implements CountryRepository {
  const HttpCountryRepository(this._client, this._cache);

  static const _cacheFile = 'countries.json';
  static const _limit = 100;

  final ApiClient _client;
  final JsonFileCache _cache;

  @override
  Future<CatalogueResult> getCountries({String? query}) async {
    final search = query?.trim() ?? '';
    try {
      final countries = await _fetchCountries(search);
      if (search.isEmpty) {
        final savedAt = await _cache.write(
          _cacheFile,
          countries.map((country) => country.toJson()).toList(),
        );
        return CatalogueResult(countries: countries, savedAt: savedAt);
      }
      return CatalogueResult(countries: countries);
    } on NotFoundException {
      if (search.isNotEmpty) return const CatalogueResult(countries: []);
      rethrow;
    } on NoConnectionException {
      final cached = await _readCache();
      if (cached == null) rethrow;
      final countries = search.isEmpty
          ? cached.data
          : cached.data
                .where(
                  (country) => country.name.common.toLowerCase().contains(
                    search.toLowerCase(),
                  ),
                )
                .toList();
      return CatalogueResult(
        countries: countries,
        isStale: true,
        savedAt: cached.savedAt,
      );
    }
  }

  Future<List<Country>> _fetchCountries(String search) async {
    final countries = <Country>[];
    var offset = 0;
    while (true) {
      final raw = await _client.get(
        search.isEmpty ? '' : '/names.common',
        queryParameters: {
          if (search.isNotEmpty) 'q': search,
          'limit': '$_limit',
          'offset': '$offset',
        },
      );
      final page = _parseV5Page(raw, requestedOffset: offset);
      countries.addAll(page.countries);
      if (!page.hasMore) return List.unmodifiable(countries);
      if (page.countries.isEmpty || page.nextOffset <= offset) {
        throw const BadResponseException(
          'countries pagination did not advance to the next page',
        );
      }
      offset = page.nextOffset;
    }
  }

  List<Country> _parseCountries(Object? raw) {
    if (raw is List) {
      return _parseLegacyCountries(raw);
    }
    throw const BadResponseException('countries cache: expected a list');
  }

  List<Country> _parseLegacyCountries(List raw) {
    final countries = <Country>[];
    for (var index = 0; index < raw.length; index++) {
      final value = raw[index];
      if (value is! Map<String, dynamic>) {
        throw BadResponseException('countries[$index]: expected an object');
      }
      try {
        countries.add(Country.fromJson(value));
      } on FormatException catch (error) {
        throw BadResponseException('countries[$index].${error.message}');
      } on TypeError catch (error) {
        throw BadResponseException('countries[$index]: $error');
      }
    }
    return List.unmodifiable(countries);
  }

  ({List<Country> countries, bool hasMore, int nextOffset}) _parseV5Page(
    Object? raw, {
    required int requestedOffset,
  }) {
    if (raw is! Map<String, dynamic>) {
      throw const BadResponseException('countries: expected a v5 response');
    }
    final data = raw['data'];
    if (data is! Map<String, dynamic> || data['objects'] is! List) {
      throw const BadResponseException(
        'countries.data.objects: expected a list',
      );
    }
    final metaRaw =
        raw['meta'] ?? data['meta'] ?? raw['pagination'] ?? data['pagination'];
    if (metaRaw != null && metaRaw is! Map<String, dynamic>) {
      throw const BadResponseException('countries.meta: expected an object');
    }
    final objects = data['objects'] as List;
    final meta = metaRaw as Map<String, dynamic>? ?? const {};
    final offsetValue = meta['offset'];
    if (offsetValue != null && offsetValue is! int) {
      throw const BadResponseException(
        'countries.meta.offset: expected an integer',
      );
    }
    final pageOffset = offsetValue as int? ?? requestedOffset;
    if (pageOffset != requestedOffset) {
      throw const BadResponseException(
        'countries.meta.offset did not match the requested page',
      );
    }

    final reportedMore = meta['more'];
    if (reportedMore != null && reportedMore is! bool) {
      throw const BadResponseException(
        'countries.meta.more: expected a boolean',
      );
    }
    final totalValue = meta['total'];
    if (totalValue != null && totalValue is! int) {
      throw const BadResponseException(
        'countries.meta.total: expected an integer',
      );
    }
    final nextOffset = pageOffset + objects.length;
    final hasMore =
        reportedMore as bool? ??
        (totalValue is int
            ? nextOffset < totalValue
            : objects.length >= _limit);

    return (
      countries: _parseV5Countries(objects),
      hasMore: hasMore,
      nextOffset: nextOffset,
    );
  }

  List<Country> _parseV5Countries(List raw) {
    final countries = <Country>[];
    for (var index = 0; index < raw.length; index++) {
      final value = raw[index];
      if (value is! Map<String, dynamic>) {
        throw BadResponseException(
          'countries.data.objects[$index]: expected an object',
        );
      }
      try {
        countries.add(Country.fromJson(_normalizeV5Country(value)));
      } on FormatException catch (error) {
        throw BadResponseException(
          'countries.data.objects[$index].${error.message}',
        );
      } on TypeError catch (error) {
        throw BadResponseException('countries.data.objects[$index]: $error');
      }
    }
    return List.unmodifiable(countries);
  }

  Map<String, dynamic> _normalizeV5Country(Map<String, dynamic> json) {
    final names = _object(json['names'], 'names');
    final codes = _object(json['codes'], 'codes');
    final flag = _object(json['flag'], 'flag');
    final nativeNames = names['native'];
    final capitals = json['capitals'];
    final area = json['area'];
    final languages = json['languages'];

    return {
      'cca3': codes['alpha_3'],
      'name': {
        'common': names['common'],
        'official': names['official'],
        'nativeName': nativeNames ?? const {},
      },
      'flags': {
        'png': flag['url_png'],
        'svg': flag['url_svg'],
        'alt': flag['description'],
      },
      'maps': _normalizeMaps(json['links']),
      'region': json['region'],
      'subregion': json['subregion'],
      'population': json['population'],
      'capital': _normalizeCapitals(capitals),
      'area': _normalizeArea(area),
      'languages': _normalizeLanguages(languages),
    };
  }

  Map<String, dynamic> _object(Object? value, String field) {
    if (value is! Map<String, dynamic>) {
      throw FormatException('$field: expected an object');
    }
    return value;
  }

  Map<String, String?> _normalizeMaps(Object? raw) {
    if (raw == null) return const {};
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('links: expected an object or null');
    }
    return {
      'googleMaps': _optionalString(
        raw['google_maps'] ?? raw['googleMaps'],
        'links.google_maps',
      ),
      'openStreetMaps': _optionalString(
        raw['open_street_map'] ?? raw['openStreetMaps'],
        'links.open_street_map',
      ),
    };
  }

  List<String> _normalizeCapitals(Object? raw) {
    if (raw == null) return const [];
    if (raw is! List) {
      throw const FormatException('capitals: expected a list or null');
    }
    return [
      for (var index = 0; index < raw.length; index++)
        _object(raw[index], 'capitals[$index]')['name'] as String,
    ];
  }

  double? _normalizeArea(Object? raw) {
    if (raw == null) return null;
    if (raw is num) return raw.toDouble();
    if (raw is Map<String, dynamic>) {
      final kilometers = raw['kilometers'];
      if (kilometers == null) return null;
      if (kilometers is num) return kilometers.toDouble();
    }
    throw const FormatException('area.kilometers: expected a number or null');
  }

  Map<String, String> _normalizeLanguages(Object? raw) {
    if (raw == null) return const {};
    if (raw is! List) {
      throw const FormatException('languages: expected a list or null');
    }
    final result = <String, String>{};
    for (var index = 0; index < raw.length; index++) {
      final language = _object(raw[index], 'languages[$index]');
      final key = language['bcp47'] ?? language['iso_639_1'];
      final name = language['name'];
      if (key is! String || name is! String) {
        throw FormatException(
          'languages[$index]: expected bcp47 and name strings',
        );
      }
      result[key] = name;
    }
    return result;
  }

  String? _optionalString(Object? value, String field) {
    if (value == null || value is String) return value as String?;
    throw FormatException('$field: expected a string or null');
  }

  Future<({List<Country> data, DateTime savedAt})?> _readCache() async {
    final entry = await _cache.read(_cacheFile);
    if (entry == null) return null;
    if (entry.data is! List) {
      throw const BadResponseException('countries cache: expected a list');
    }
    final countries = _parseCountries(entry.data);
    return (data: countries, savedAt: entry.savedAt);
  }
}
