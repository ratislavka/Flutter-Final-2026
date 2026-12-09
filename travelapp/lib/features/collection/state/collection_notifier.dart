import 'package:flutter/foundation.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';

/// Manages the user's saved travel trips without any UI or BuildContext coupling.
class CollectionNotifier extends ChangeNotifier {
  final TripRepository _repository;

  List<Trip> _items = const <Trip>[];
  bool _loading = false;
  bool _saving = false;
  final Set<String> _deletingIds = <String>{};
  ApiException? _error;
  bool _disposed = false;
  int _loadGeneration = 0;

  /// Creates a [CollectionNotifier] backed by [TripRepository].
  CollectionNotifier(this._repository);

  /// Immutable snapshot of the trips returned by the server.
  List<Trip> get items => List<Trip>.unmodifiable(_items);

  /// Whether the initial or refresh list request is currently in flight.
  bool get loading => _loading;

  /// Whether a create or update request is currently in flight.
  bool get saving => _saving;

  /// Last list-level failure from loading trips, if any.
  ApiException? get error => _error;

  /// Whether the trip with [id] currently has a delete request in flight.
  bool isDeleting(String id) => _deletingIds.contains(id);

  /// Returns true if another trip already covers [candidate]'s country and dates.
  bool hasDuplicateTrip(Trip candidate) {
    final targetCountry = candidate.country.trim().toLowerCase();
    return _items.any((existing) {
      if (existing.id == candidate.id) {
        return false;
      }
      if (existing.country.trim().toLowerCase() != targetCountry) {
        return false;
      }
      return !candidate.endDate.isBefore(existing.startDate) &&
          !candidate.startDate.isAfter(existing.endDate);
    });
  }

  /// Loads all trips from the repository, ignoring stale or post-dispose results.
  Future<void> loadTrips({bool force = false}) async {
    if (_loading && !force) {
      return;
    }
    final generation = ++_loadGeneration;
    _loading = true;
    _error = null;
    _notifySafely();

    try {
      final fetched = await _repository.getAll();
      if (_disposed || generation != _loadGeneration) {
        return;
      }
      _items = List<Trip>.unmodifiable(fetched);
      _error = null;
    } on ApiException catch (err) {
      if (_disposed || generation != _loadGeneration) {
        return;
      }
      _error = err;
    } finally {
      if (!_disposed && generation == _loadGeneration) {
        _loading = false;
        _notifySafely();
      }
    }
  }

  /// Creates a new [trip] on the server and appends the server's saved copy.
  Future<({Trip? trip, ApiException? error})> createTrip(Trip trip) async {
    if (_saving) {
      return (trip: null, error: null);
    }
    final validationError = _validateBusinessRules(trip);
    if (validationError != null) {
      return (trip: null, error: validationError);
    }

    _saving = true;
    _notifySafely();

    try {
      final saved = await _repository.create(trip);
      if (!_disposed) {
        _items = List<Trip>.unmodifiable(<Trip>[..._items, saved]);
        _error = null;
      }
      return (trip: saved, error: null);
    } on ApiException catch (err) {
      return (trip: null, error: err);
    } finally {
      if (!_disposed) {
        _saving = false;
        _notifySafely();
      }
    }
  }

  /// Updates an existing [trip] on the server and replaces it with the server's answer.
  Future<({Trip? trip, ApiException? error})> updateTrip(Trip trip) async {
    if (_saving) {
      return (trip: null, error: null);
    }
    final validationError = _validateBusinessRules(trip);
    if (validationError != null) {
      return (trip: null, error: validationError);
    }

    _saving = true;
    _notifySafely();

    try {
      final updated = await _repository.update(trip);
      if (!_disposed) {
        _items = List<Trip>.unmodifiable(
          _items.map((item) => item.id == updated.id ? updated : item),
        );
        _error = null;
      }
      return (trip: updated, error: null);
    } on ApiException catch (err) {
      return (trip: null, error: err);
    } finally {
      if (!_disposed) {
        _saving = false;
        _notifySafely();
      }
    }
  }

  /// Deletes the trip [id] on the server and updates the list from the result.
  Future<ApiException?> deleteTrip(String id) async {
    if (_deletingIds.contains(id)) {
      return null;
    }
    _deletingIds.add(id);
    _notifySafely();

    try {
      await _repository.delete(id);
      if (!_disposed) {
        _items = List<Trip>.unmodifiable(_items.where((item) => item.id != id));
      }
      return null;
    } on ApiException catch (err) {
      return err;
    } finally {
      _deletingIds.remove(id);
      _notifySafely();
    }
  }

  ApiException? _validateBusinessRules(Trip trip) {
    if (trip.endDate.isBefore(trip.startDate)) {
      return const ClientException(
        400,
        'End date must be on or after start date.',
      );
    }
    if (hasDuplicateTrip(trip)) {
      return ClientException(
        409,
        'A trip to ${trip.country.trim()} for overlapping dates already exists.',
      );
    }
    return null;
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
