import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';

void main() {
  final sample = <String, dynamic>{
    'id': 'trip-1',
    'country': 'Japan',
    'startDate': '2027-04-10T00:00:00.000Z',
    'endDate': '2027-04-20T00:00:00.000Z',
    'budget': 2500,
    'notes': 'Spring trip',
    'rating': 5,
    'status': 'booked',
  };

  test('fromJson parses valid object and round-trips via toJson', () {
    final trip = Trip.fromJson(sample);

    expect(trip.id, 'trip-1');
    expect(trip.budget, 2500.0);
    expect(trip.status, TripStatus.booked);
    expect(trip.durationDays, 11);
    expect(Trip.fromJson(trip.toJson()), trip);
  });

  test('fromJson throws FormatException on wrong field types', () {
    final badBudget = Map<String, dynamic>.from(sample)..['budget'] = 'invalid';
    expect(() => Trip.fromJson(badBudget), throwsFormatException);

    final badDate = Map<String, dynamic>.from(sample)..['startDate'] = 123;
    expect(() => Trip.fromJson(badDate), throwsFormatException);
  });
}
