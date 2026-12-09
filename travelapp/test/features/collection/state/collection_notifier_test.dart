import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

void main() {
  test('loadTrips loads items from repository', () async {
    final notifier = CollectionNotifier(FakeTripRepository());

    await notifier.loadTrips();

    expect(notifier.loading, isFalse);
    expect(notifier.error, isNull);
    expect(notifier.items, hasLength(3));
  });

  test('loadTrips sets error on NoConnectionException', () async {
    final repo = FakeTripRepository()
      ..nextError = const NoConnectionException('Offline');
    final notifier = CollectionNotifier(repo);

    await notifier.loadTrips();

    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.items, isEmpty);
  });

  test(
    'prevents adding duplicate trip for same country and overlapping dates',
    () async {
      final notifier = CollectionNotifier(FakeTripRepository());
      await notifier.loadTrips();

      final duplicate = Trip(
        id: '',
        country: 'Japan',
        startDate: DateTime.utc(2027, 4, 15),
        endDate: DateTime.utc(2027, 4, 22),
        budget: 1900,
        rating: 4,
        status: TripStatus.planned,
      );

      final res = await notifier.createTrip(duplicate);

      expect(res.trip, isNull);
      expect(res.error, isA<ClientException>());
      expect(notifier.items, hasLength(3));
    },
  );
}
