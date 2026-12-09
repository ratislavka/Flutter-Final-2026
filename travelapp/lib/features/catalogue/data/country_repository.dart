import 'package:travelapp/features/catalogue/models/catalogue_result.dart';

abstract interface class CountryRepository {
  Future<CatalogueResult> getCountries({String? query});
}
