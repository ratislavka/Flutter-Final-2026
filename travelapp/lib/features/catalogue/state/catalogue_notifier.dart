import 'package:flutter/foundation.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/catalogue/data/country_repository.dart';
import 'package:travelapp/features/catalogue/models/country.dart';

class CatalogueNotifier extends ChangeNotifier {
  CatalogueNotifier(this._repository);

  final CountryRepository _repository;
  List<Country> countries = const [];
  ApiException? error;
  bool loading = false;
  bool isStale = false;
  DateTime? savedAt;
  String query = '';
  int _requestId = 0;
  bool _disposed = false;

  Future<void> loadCountries({String? search}) async {
    final requestId = ++_requestId;
    query = search?.trim() ?? '';
    loading = true;
    error = null;
    if (!_disposed) notifyListeners();
    try {
      final result = await _repository.getCountries(
        query: query.isEmpty ? null : query,
      );
      if (_disposed || requestId != _requestId) return;
      countries = result.countries;
      isStale = result.isStale;
      savedAt = result.savedAt;
    } on ApiException catch (exception) {
      if (_disposed || requestId != _requestId) return;
      error = exception;
      isStale = false;
      savedAt = null;
    } finally {
      if (!_disposed && requestId == _requestId) {
        loading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _requestId++;
    super.dispose();
  }
}
