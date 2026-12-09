import 'country.dart';

class CatalogueResult {
  const CatalogueResult({
    required this.countries,
    this.isStale = false,
    this.savedAt,
  });

  final List<Country> countries;
  final bool isStale;
  final DateTime? savedAt;
}
