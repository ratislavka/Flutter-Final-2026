import 'package:flutter/foundation.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';

class CollectionNotifier extends ChangeNotifier {
  final TripRepository _repo;

  List<Trip> items = [];
  bool loading = false;
  bool saving = false;
  ApiException? error;
  String? deletingId;
  bool _disposed = false;

  CollectionNotifier(this._repo);

  bool hasDuplicateTrip(Trip trip) {
    final target = trip.country.trim().toLowerCase();
    return items.any((existing) {
      if (existing.id == trip.id) return false;
      if (existing.country.trim().toLowerCase() != target) return false;
      return !trip.endDate.isBefore(existing.startDate) &&
          !trip.startDate.isAfter(existing.endDate);
    });
  }

  Future<void> loadTrips() async {
    if (loading) return;
    loading = true;
    error = null;
    if (!_disposed) notifyListeners();

    try {
      final result = await _repo.getAll();
      if (_disposed) return;
      items = result;
    } on ApiException catch (e) {
      if (!_disposed) error = e;
    } finally {
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<({Trip? trip, ApiException? error})> createTrip(Trip trip) async {
    if (saving) return (trip: null, error: null);
    if (trip.endDate.isBefore(trip.startDate)) {
      return (
        trip: null,
        error: const ClientException(400, 'End date must be after start date.'),
      );
    }
    if (hasDuplicateTrip(trip)) {
      return (
        trip: null,
        error: const ClientException(
          409,
          'A trip to this country already overlaps these dates.',
        ),
      );
    }

    saving = true;
    if (!_disposed) notifyListeners();

    try {
      final created = await _repo.create(trip);
      if (!_disposed) {
        items = [...items, created];
      }
      return (trip: created, error: null);
    } on ApiException catch (e) {
      return (trip: null, error: e);
    } finally {
      if (!_disposed) {
        saving = false;
        notifyListeners();
      }
    }
  }

  Future<({Trip? trip, ApiException? error})> updateTrip(Trip trip) async {
    if (saving) return (trip: null, error: null);
    if (trip.endDate.isBefore(trip.startDate)) {
      return (
        trip: null,
        error: const ClientException(400, 'End date must be after start date.'),
      );
    }
    if (hasDuplicateTrip(trip)) {
      return (
        trip: null,
        error: const ClientException(
          409,
          'A trip to this country already overlaps these dates.',
        ),
      );
    }

    saving = true;
    if (!_disposed) notifyListeners();

    try {
      final updated = await _repo.update(trip);
      if (!_disposed) {
        items = items.map((t) => t.id == updated.id ? updated : t).toList();
      }
      return (trip: updated, error: null);
    } on ApiException catch (e) {
      return (trip: null, error: e);
    } finally {
      if (!_disposed) {
        saving = false;
        notifyListeners();
      }
    }
  }

  Future<ApiException?> deleteTrip(String id) async {
    if (deletingId == id) return null;
    deletingId = id;
    if (!_disposed) notifyListeners();

    try {
      await _repo.delete(id);
      if (!_disposed) {
        items = items.where((t) => t.id != id).toList();
      }
      return null;
    } on ApiException catch (e) {
      return e;
    } finally {
      deletingId = null;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
