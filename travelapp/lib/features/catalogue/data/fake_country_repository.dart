import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/catalogue/data/country_repository.dart';
import 'package:travelapp/features/catalogue/models/catalogue_result.dart';
import 'package:travelapp/features/catalogue/models/country.dart';
import 'package:travelapp/features/catalogue/models/country_flags.dart';
import 'package:travelapp/features/catalogue/models/country_maps.dart';
import 'package:travelapp/features/catalogue/models/country_name.dart';

class FakeCountryRepository implements CountryRepository {
  FakeCountryRepository({this.nextError});

  ApiException? nextError;

  static const _countries = [
    Country(
      code: 'JP',
      name: CountryName(common: 'Japan', official: 'Japan'),
      flags: CountryFlags(alt: 'Flag of Japan'),
      maps: CountryMaps(googleMaps: 'https://maps.google.com/?q=Japan'),
      region: 'Asia',
      subregion: 'Eastern Asia',
      population: 125000000,
      capital: ['Tokyo'],
      area: 377975,
      languages: {'jpn': 'Japanese'},
    ),
    Country(
      code: 'PT',
      name: CountryName(common: 'Portugal', official: 'Portuguese Republic'),
      flags: CountryFlags(alt: 'Flag of Portugal'),
      maps: CountryMaps(googleMaps: 'https://maps.google.com/?q=Portugal'),
      region: 'Europe',
      subregion: 'Southern Europe',
      population: 10300000,
      capital: ['Lisbon'],
      area: 92090,
      languages: {'por': 'Portuguese'},
    ),
    Country(
      code: 'IS',
      name: CountryName(common: 'Iceland', official: 'Iceland'),
      flags: CountryFlags(alt: 'Flag of Iceland'),
      maps: CountryMaps(googleMaps: 'https://maps.google.com/?q=Iceland'),
      region: 'Europe',
      subregion: 'Northern Europe',
      population: 393000,
      capital: ['Reykjavik'],
      area: 103000,
      languages: {'isl': 'Icelandic'},
    ),
  ];

  @override
  Future<CatalogueResult> getCountries({String? query}) async {
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
    final search = query?.trim().toLowerCase() ?? '';
    final countries = search.isEmpty
        ? _countries
        : _countries
              .where(
                (country) => country.name.common.toLowerCase().contains(search),
              )
              .toList();
    return CatalogueResult(countries: List.unmodifiable(countries));
  }
}
