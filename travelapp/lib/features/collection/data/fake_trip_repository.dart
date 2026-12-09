import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';

class FakeTripRepository implements TripRepository {
  final List<Trip> _trips;
  final Duration _delay;
  int _nextId = 4;
  ApiException? nextError;

  FakeTripRepository({List<Trip>? initialItems, this._delay = Duration.zero})
    : _trips = List<Trip>.from(initialItems ?? _seedTrips);

  static final List<Trip> _seedTrips = [
    Trip(
      id: 'trip-1',
      country: 'Japan',
      startDate: DateTime.utc(2027, 4, 10),
      endDate: DateTime.utc(2027, 4, 20),
      budget: 2800,
      notes: 'Kyoto and Tokyo',
      rating: 5,
      status: TripStatus.booked,
    ),
    Trip(
      id: 'trip-2',
      country: 'Portugal',
      startDate: DateTime.utc(2027, 6, 5),
      endDate: DateTime.utc(2027, 6, 12),
      budget: 1450,
      notes: 'Lisbon and Sintra',
      rating: 4,
      status: TripStatus.planned,
    ),
    Trip(
      id: 'trip-3',
      country: 'Iceland',
      startDate: DateTime.utc(2026, 9, 1),
      endDate: DateTime.utc(2026, 9, 8),
      budget: 3100,
      notes: 'Ring Road',
      rating: 5,
      status: TripStatus.completed,
    ),
  ];

  Future<void> _waitOrFail() async {
    if (_delay > Duration.zero) {
      await Future<void>.delayed(_delay);
    }
    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      throw err;
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    await _waitOrFail();
    return List<Trip>.from(_trips);
  }

  @override
  Future<Trip> getById(String id) async {
    await _waitOrFail();
    for (final trip in _trips) {
      if (trip.id == id) return trip;
    }
    throw const NotFoundException('Trip not found');
  }

  @override
  Future<Trip> create(Trip trip) async {
    await _waitOrFail();
    final saved = trip.copyWith(id: 'trip-${_nextId++}');
    _trips.add(saved);
    return saved;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _waitOrFail();
    final i = _trips.indexWhere((t) => t.id == trip.id);
    if (i == -1) throw const NotFoundException('Trip not found');
    _trips[i] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _waitOrFail();
    final i = _trips.indexWhere((t) => t.id == id);
    if (i == -1) throw const NotFoundException('Trip not found');
    _trips.removeAt(i);
  }
}
