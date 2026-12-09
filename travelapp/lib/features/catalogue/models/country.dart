import 'country_flags.dart';
import 'country_maps.dart';
import 'country_name.dart';

class Country {
  const Country({
    required this.code,
    required this.name,
    required this.flags,
    required this.maps,
    required this.region,
    required this.population,
    this.capital = const [],
    this.subregion,
    this.area,
    this.languages = const {},
  });

  final String code;
  final CountryName name;
  final CountryFlags flags;
  final CountryMaps maps;
  final String region;
  final int population;
  final List<String> capital;
  final String? subregion;
  final double? area;
  final Map<String, String> languages;

  int get populationMillions => (population / 1000000).round();

  factory Country.fromJson(Map<String, dynamic> json) {
    final code = json['cca3'];
    final region = json['region'];
    final population = json['population'];
    final capitalRaw = json['capital'];
    final subregion = json['subregion'];
    final areaRaw = json['area'];
    final languagesRaw = json['languages'];

    if (code is! String) throw const FormatException('cca3: expected a string');
    if (region is! String) {
      throw const FormatException('region: expected a string');
    }
    if (population is! num) {
      throw const FormatException('population: expected a number');
    }
    if (capitalRaw != null && capitalRaw is! List) {
      throw const FormatException('capital: expected a list or null');
    }
    if (subregion != null && subregion is! String) {
      throw const FormatException('subregion: expected a string or null');
    }
    final area = switch (areaRaw) {
      null => null,
      num value => value.toDouble(),
      _ => throw const FormatException('area: expected a number or null'),
    };

    final capital = <String>[];
    if (capitalRaw case final List<dynamic> values) {
      for (var index = 0; index < values.length; index++) {
        final value = values[index];
        if (value is! String) {
          throw FormatException('capital[$index]: expected a string');
        }
        capital.add(value);
      }
    }

    final languages = <String, String>{};
    if (languagesRaw != null) {
      if (languagesRaw is! Map<String, dynamic>) {
        throw const FormatException('languages: expected an object');
      }
      for (final entry in languagesRaw.entries) {
        final value = entry.value;
        if (value is! String) {
          throw FormatException('languages.${entry.key}: expected a string');
        }
        languages[entry.key] = value;
      }
    }

    return Country(
      code: code,
      name: CountryName.fromJson(json['name']),
      flags: CountryFlags.fromJson(json['flags']),
      maps: CountryMaps.fromJson(json['maps']),
      region: region,
      population: population.toInt(),
      capital: List.unmodifiable(capital),
      subregion: subregion,
      area: area,
      languages: Map.unmodifiable(languages),
    );
  }

  Map<String, dynamic> toJson() => {
    'cca3': code,
    'name': name.toJson(),
    'flags': flags.toJson(),
    'maps': maps.toJson(),
    'region': region,
    'population': population,
    'capital': capital,
    'subregion': subregion,
    'area': area,
    'languages': languages,
  };

  Country copyWith({
    String? code,
    CountryName? name,
    CountryFlags? flags,
    CountryMaps? maps,
    String? region,
    int? population,
    List<String>? capital,
    String? subregion,
    double? area,
    Map<String, String>? languages,
  }) => Country(
    code: code ?? this.code,
    name: name ?? this.name,
    flags: flags ?? this.flags,
    maps: maps ?? this.maps,
    region: region ?? this.region,
    population: population ?? this.population,
    capital: capital ?? this.capital,
    subregion: subregion ?? this.subregion,
    area: area ?? this.area,
    languages: languages ?? this.languages,
  );
}
