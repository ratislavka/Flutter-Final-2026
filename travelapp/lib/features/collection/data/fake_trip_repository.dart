import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';

/// Deterministic in-memory [TripRepository] for offline dev, demos, and defence.
class FakeTripRepository implements TripRepository {
  final List<Trip> _items;
  final Duration _delay;
  int _nextId;

  /// Optional exception thrown on the next repository call to test failure paths.
  ApiException? nextError;

  /// Creates a [FakeTripRepository] seeded with deterministic travel trips.
  FakeTripRepository({List<Trip>? initialItems, this._delay = Duration.zero})
    : _items = List<Trip>.from(initialItems ?? _defaultSeed()),
      _nextId = (initialItems?.length ?? 3) + 1;

  static List<Trip> _defaultSeed() => <Trip>[
    Trip(
      id: 'trip-1',
      country: 'Japan',
      startDate: DateTime.utc(2027, 4, 10),
      endDate: DateTime.utc(2027, 4, 20),
      budget: 2800.0,
      notes: 'Cherry blossoms in Kyoto and Tokyo rail pass.',
      rating: 5,
      status: TripStatus.booked,
    ),
    Trip(
      id: 'trip-2',
      country: 'Portugal',
      startDate: DateTime.utc(2027, 6, 5),
      endDate: DateTime.utc(2027, 6, 12),
      budget: 1450.0,
      notes: 'Lisbon tramways and Sintra coast.',
      rating: 4,
      status: TripStatus.planned,
    ),
    Trip(
      id: 'trip-3',
      country: 'Iceland',
      startDate: DateTime.utc(2026, 9, 1),
      endDate: DateTime.utc(2026, 9, 8),
      budget: 3100.0,
      notes: 'Ring Road waterfalls and hot springs.',
      rating: 5,
      status: TripStatus.completed,
    ),
  ];

  Future<void> _simulateLatencyAndFailure() async {
    if (_delay > Duration.zero) {
      await Future<void>.delayed(_delay);
    }
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    await _simulateLatencyAndFailure();
    return List<Trip>.unmodifiable(_items);
  }

  @override
  Future<Trip> getById(String id) async {
    await _simulateLatencyAndFailure();
    for (final trip in _items) {
      if (trip.id == id) {
        return trip;
      }
    }
    throw const NotFoundException('Trip not found.');
  }

  @override
  Future<Trip> create(Trip trip) async {
    await _simulateLatencyAndFailure();
    final created = trip.copyWith(id: 'trip-${_nextId++}');
    _items.add(created);
    return created;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _simulateLatencyAndFailure();
    final index = _items.indexWhere((item) => item.id == trip.id);
    if (index == -1) {
      throw const NotFoundException('Trip not found.');
    }
    _items[index] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _simulateLatencyAndFailure();
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) {
      throw const NotFoundException('Trip not found.');
    }
    _items.removeAt(index);
  }
}
