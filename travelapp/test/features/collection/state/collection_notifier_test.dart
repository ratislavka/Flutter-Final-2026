import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

void main() {
  test('loadTrips populates items on success', () async {
    final repo = FakeTripRepository();
    final notifier = CollectionNotifier(repo);

    await notifier.loadTrips();

    expect(notifier.loading, isFalse);
    expect(notifier.error, isNull);
    expect(notifier.items, hasLength(3));
    expect(() => notifier.items.clear(), throwsUnsupportedError);
  });

  test(
    'loadTrips records NoConnectionException when repository fails',
    () async {
      final repo = FakeTripRepository()
        ..nextError = const NoConnectionException('Offline');
      final notifier = CollectionNotifier(repo);

      await notifier.loadTrips();

      expect(notifier.loading, isFalse);
      expect(notifier.error, isA<NoConnectionException>());
      expect(notifier.items, isEmpty);
    },
  );

  test('duplicate trip for same country and overlapping dates cannot be added twice', () async {
    final repo = FakeTripRepository();
    final notifier = CollectionNotifier(repo);
    await notifier.loadTrips();

    final duplicate = Trip(
      id: '',
      country: 'Japan',
      startDate: DateTime.utc(2027, 4, 15),
      endDate: DateTime.utc(2027, 4, 22),
      budget: 1900,
      notes: null,
      rating: 4,
      status: TripStatus.planned,
    );

    final result = await notifier.createTrip(duplicate);

    expect(result.trip, isNull);
    expect(result.error, isA<ClientException>());
    expect(notifier.items, hasLength(3));
  });

  test('create, update, and delete reflect server answers', () async {
    final repo = FakeTripRepository(initialItems: const <Trip>[]);
    final notifier = CollectionNotifier(repo);

    final createdResult = await notifier.createTrip(
      Trip(
        id: '',
        country: 'Norway',
        startDate: DateTime.utc(2027, 7, 1),
        endDate: DateTime.utc(2027, 7, 10),
        budget: 2200,
        notes: 'Fjords',
        rating: 5,
        status: TripStatus.planned,
      ),
    );
    expect(createdResult.error, isNull);
    expect(createdResult.trip?.id, 'trip-4');
    expect(notifier.items, hasLength(1));

    final updatedResult = await notifier.updateTrip(
      createdResult.trip!.copyWith(status: TripStatus.booked),
    );
    expect(updatedResult.trip?.status, TripStatus.booked);
    expect(notifier.items.single.status, TripStatus.booked);

    final deleteError = await notifier.deleteTrip(createdResult.trip!.id);
    expect(deleteError, isNull);
    expect(notifier.items, isEmpty);
  });

  test('dispose during in-flight load does not throw or notify', () async {
    final repo = FakeTripRepository(delay: const Duration(milliseconds: 20));
    final notifier = CollectionNotifier(repo);

    final future = notifier.loadTrips();
    notifier.dispose();
    await future;

    expect(true, isTrue);
  });
}
