import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';

void main() {
  final validJson = <String, dynamic>{
    'id': 'trip-1',
    'country': 'Japan',
    'startDate': '2027-04-10T00:00:00.000Z',
    'endDate': '2027-04-20T00:00:00.000Z',
    'budget': 2500, // int read as num and converted to double
    'notes': 'Spring itinerary',
    'rating': 5,
    'status': 'booked',
  };

  test('fromJson parses valid object and round-trips through toJson', () {
    final trip = Trip.fromJson(validJson);

    expect(trip.id, 'trip-1');
    expect(trip.country, 'Japan');
    expect(trip.budget, 2500.0);
    expect(trip.notes, 'Spring itinerary');
    expect(trip.rating, 5);
    expect(trip.status, TripStatus.booked);
    expect(trip.durationDays, 11);

    final roundTripped = Trip.fromJson(trip.toJson());
    expect(roundTripped, trip);
  });

  test('fromJson allows nullable notes', () {
    final jsonWithNullNotes = Map<String, dynamic>.from(validJson)
      ..['notes'] = null;

    final trip = Trip.fromJson(jsonWithNullNotes);

    expect(trip.notes, isNull);
  });

  test('fromJson throws FormatException when fields have wrong types', () {
    final badBudget = Map<String, dynamic>.from(validJson)
      ..['budget'] = 'expensive';
    expect(
      () => Trip.fromJson(badBudget),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('budget'),
        ),
      ),
    );

    final badCountry = Map<String, dynamic>.from(validJson)..['country'] = 42;
    expect(() => Trip.fromJson(badCountry), throwsFormatException);

    final badDate = Map<String, dynamic>.from(validJson)
      ..['startDate'] = 'not-a-date';
    expect(() => Trip.fromJson(badDate), throwsFormatException);

    final badNotes = Map<String, dynamic>.from(validJson)..['notes'] = 123;
    expect(() => Trip.fromJson(badNotes), throwsFormatException);
  });

  test('daysLeft returns 0 when trip already started', () {
    final trip = Trip.fromJson(validJson);
    expect(trip.daysLeft(DateTime.utc(2027, 4, 10)), 0);
    expect(trip.daysLeft(DateTime.utc(2027, 4, 5)), 5);
  });
}
