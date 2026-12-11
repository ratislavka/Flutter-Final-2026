import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/features/catalogue/models/country.dart';
import 'package:travelapp/features/catalogue/models/country_flags.dart';
import 'package:travelapp/features/catalogue/models/country_maps.dart';
import 'package:travelapp/features/catalogue/models/country_name.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';
import 'package:travelapp/features/collection/models/trip_with_country.dart';

void main() {
  final japan = Country(
    code: 'JPN',
    name: const CountryName(common: 'Japan', official: 'Japan'),
    flags: const CountryFlags(png: 'https://flags.example/jp.png'),
    maps: const CountryMaps(googleMaps: 'https://maps.google.com/?q=Japan'),
    region: 'Asia',
    population: 125000000,
    capital: const ['Tokyo'],
  );

  final japanTrip = Trip(
    id: 'trip-1',
    country: ' japan ',
    startDate: DateTime.utc(2027, 4, 10),
    endDate: DateTime.utc(2027, 4, 19),
    budget: 3000,
    rating: 5,
    status: TripStatus.booked,
  );

  final missingCountryTrip = Trip(
    id: 'trip-2',
    country: 'Atlantis',
    startDate: DateTime.utc(2027, 5, 1),
    endDate: DateTime.utc(2027, 5, 5),
    budget: 1000,
    rating: 4,
    status: TripStatus.planned,
  );

  test('joins trip with matching country case-insensitively and computes costPerDay', () {
    final joined = TripWithCountry.join(
      [japanTrip, missingCountryTrip],
      [japan],
    );

    expect(joined, hasLength(2));
    expect(joined[0].country?.code, 'JPN');
    expect(joined[0].regionLabel, 'Asia');
    expect(joined[0].capitalLabel, 'Tokyo');
    expect(joined[0].flagUrl, 'https://flags.example/jp.png');
    expect(joined[0].costPerDay, 300.0);

    expect(joined[1].country, isNull);
    expect(joined[1].regionLabel, 'Unknown region');
    expect(joined[1].capitalLabel, 'Not available');
    expect(joined[1].toShareSummary(), contains('Atlantis'));
  });
}
