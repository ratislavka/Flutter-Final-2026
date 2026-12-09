import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/json_file_cache.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/features/catalogue/data/http_country_repository.dart';

class _NoTokenStore extends SecureStore {
  @override
  Future<String?> readToken() async => null;
}

Map<String, dynamic> _v5CountryJson() => {
  'names': {
    'common': 'Japan',
    'official': 'Japan',
    'native': {
      'jpn': {'common': '日本', 'official': '日本'},
    },
  },
  'codes': {'alpha_3': 'JPN'},
  'flag': {
    'url_png': 'https://flags.example/jp.png',
    'url_svg': 'https://flags.example/jp.svg',
    'description': 'Flag of Japan',
  },
  'links': {
    'google_maps': 'https://maps.google.com/?q=Japan',
    'open_street_map': 'https://www.openstreetmap.org/search?query=Japan',
  },
  'region': 'Asia',
  'subregion': 'Eastern Asia',
  'population': 125000000,
  'capitals': [
    {'name': 'Tokyo'},
  ],
  'area': {'kilometers': 377975, 'miles': 145937},
  'languages': [
    {'bcp47': 'ja', 'name': 'Japanese'},
  ],
};

Map<String, dynamic> _v5Response() => {
  'data': {
    'objects': [_v5CountryJson()],
  },
  'meta': {'total': 1, 'count': 1, 'limit': 100, 'offset': 0, 'more': false},
};

void main() {
  late Directory temporaryDirectory;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'country-cache-',
    );
  });

  tearDown(() async {
    if (await temporaryDirectory.exists()) {
      await temporaryDirectory.delete(recursive: true);
    }
  });

  test('uses the API search endpoint and parses the catalogue', () async {
    Uri? requestedUri;
    final apiClient = ApiClient(
      MockClient((request) async {
        requestedUri = request.url;
        return http.Response.bytes(utf8.encode(jsonEncode(_v5Response())), 200);
      }),
      secureStore: _NoTokenStore(),
      host: 'api.restcountries.com',
      basePath: 'countries/v5',
    );
    final repository = HttpCountryRepository(
      apiClient,
      JsonFileCache(getDir: () async => temporaryDirectory),
    );

    final result = await repository.getCountries(query: 'Japan');

    expect(requestedUri?.path, '/countries/v5/names.common');
    expect(requestedUri?.queryParameters['q'], 'Japan');
    expect(requestedUri?.queryParameters['limit'], '100');
    expect(requestedUri?.queryParameters['offset'], '0');
    expect(result.countries.single.name.common, 'Japan');
    expect(result.countries.single.flags.png, 'https://flags.example/jp.png');
    expect(result.countries.single.capital, ['Tokyo']);
    expect(result.countries.single.languages, {'ja': 'Japanese'});
    expect(result.isStale, isFalse);
  });

  test('fetches all pages within the free-plan limit', () async {
    final offsets = <String?>[];
    final repository = HttpCountryRepository(
      ApiClient(
        MockClient((request) async {
          final offset = int.parse(request.url.queryParameters['offset']!);
          offsets.add(request.url.queryParameters['offset']);
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'data': {
                  'objects': [_v5CountryJson()],
                },
                'meta': {
                  'total': 3,
                  'count': 1,
                  'limit': 100,
                  'offset': offset,
                  'more': offset < 2,
                },
              }),
            ),
            200,
          );
        }),
        secureStore: _NoTokenStore(),
        host: 'api.restcountries.com',
        basePath: 'countries/v5',
      ),
      JsonFileCache(getDir: () async => temporaryDirectory),
    );

    final result = await repository.getCountries();

    expect(offsets, ['0', '1', '2']);
    expect(result.countries, hasLength(3));
  });

  test('derives pagination when the API omits page metadata', () async {
    final offsets = <String?>[];
    final repository = HttpCountryRepository(
      ApiClient(
        MockClient((request) async {
          offsets.add(request.url.queryParameters['offset']);
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'data': {
                  'objects': [_v5CountryJson()],
                },
                'meta': {'total': 2},
              }),
            ),
            200,
          );
        }),
        secureStore: _NoTokenStore(),
        host: 'api.restcountries.com',
        basePath: 'countries/v5',
      ),
      JsonFileCache(getDir: () async => temporaryDirectory),
    );

    final result = await repository.getCountries();

    expect(offsets, ['0', '1']);
    expect(result.countries, hasLength(2));
  });

  test(
    'serves the last successful catalogue from cache while offline',
    () async {
      var requests = 0;
      final apiClient = ApiClient(
        MockClient((request) async {
          requests++;
          if (requests == 1) {
            return http.Response.bytes(
              utf8.encode(jsonEncode(_v5Response())),
              200,
            );
          }
          throw const SocketException('offline');
        }),
        secureStore: _NoTokenStore(),
        host: 'api.restcountries.com',
        basePath: 'countries/v5',
      );
      final repository = HttpCountryRepository(
        apiClient,
        JsonFileCache(getDir: () async => temporaryDirectory),
      );

      await repository.getCountries();
      final offline = await repository.getCountries();

      expect(offline.isStale, isTrue);
      expect(offline.savedAt, isNotNull);
      expect(offline.countries.single.name.common, 'Japan');
    },
  );

  test(
    'reports the resource and field when catalogue JSON has the wrong type',
    () async {
      final invalid = _v5CountryJson()..['population'] = 'many';
      final repository = HttpCountryRepository(
        ApiClient(
          MockClient(
            (request) async => http.Response.bytes(
              utf8.encode(
                jsonEncode({
                  'data': {
                    'objects': [invalid],
                  },
                  'meta': {
                    'count': 1,
                    'limit': 100,
                    'offset': 0,
                    'more': false,
                  },
                }),
              ),
              200,
            ),
          ),
          secureStore: _NoTokenStore(),
          host: 'api.restcountries.com',
          basePath: 'countries/v5',
        ),
        JsonFileCache(getDir: () async => temporaryDirectory),
      );

      await expectLater(
        repository.getCountries(),
        throwsA(
          isA<BadResponseException>().having(
            (error) => error.message,
            'message',
            allOf(contains('countries'), contains('population')),
          ),
        ),
      );
    },
  );
}
