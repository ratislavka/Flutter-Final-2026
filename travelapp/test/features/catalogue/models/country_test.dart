import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/features/catalogue/models/country.dart';

Map<String, dynamic> _countryJson() => {
  'cca3': 'JPN',
  'name': {
    'common': 'Japan',
    'official': 'Japan',
    'nativeName': {
      'jpn': {'common': '日本', 'official': '日本国'},
    },
  },
  'flags': {
    'png': 'https://example.test/jp.png',
    'svg': 'https://example.test/jp.svg',
    'alt': 'Flag of Japan',
  },
  'maps': {
    'googleMaps': 'https://maps.google.com/?q=Japan',
    'openStreetMaps': 'https://openstreetmap.org/relation/382313',
  },
  'region': 'Asia',
  'subregion': 'Eastern Asia',
  'population': 125000000,
  'capital': ['Tokyo'],
  'area': 377975.5,
  'languages': {'jpn': 'Japanese'},
};

void main() {
  test('parses nested data and round-trips JSON', () {
    final country = Country.fromJson(_countryJson());

    expect(country.code, 'JPN');
    expect(country.name.common, 'Japan');
    expect(country.name.nativeNames['jpn']?['common'], '日本');
    expect(country.flags.alt, 'Flag of Japan');
    expect(country.maps.googleMaps, startsWith('https:'));
    expect(country.population, 125000000);
    expect(country.area, 377975.5);
    expect(Country.fromJson(country.toJson()).population, country.population);
  });

  test('rejects a wrong JSON type with a field-specific format error', () {
    final invalid = _countryJson()..['population'] = 'many';

    expect(
      () => Country.fromJson(invalid),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'message',
          contains('population'),
        ),
      ),
    );
  });
}
