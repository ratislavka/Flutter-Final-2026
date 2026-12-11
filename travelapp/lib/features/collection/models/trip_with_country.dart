import 'package:travelapp/features/catalogue/models/country.dart';
import 'package:travelapp/features/collection/models/trip.dart';

class TripWithCountry {
  const TripWithCountry({required this.trip, this.country});

  final Trip trip;
  final Country? country;

  double get costPerDay => trip.budget / trip.durationDays;

  String get regionLabel => country?.region ?? 'Unknown region';

  String get capitalLabel {
    final matched = country;
    if (matched == null || matched.capital.isEmpty) {
      return 'Not available';
    }
    return matched.capital.join(', ');
  }

  String? get flagUrl => country?.flags.png;

  String? get mapUrl {
    final maps = country?.maps;
    if (maps == null) return null;
    if (maps.googleMaps case final url? when url.isNotEmpty) return url;
    if (maps.openStreetMaps case final url? when url.isNotEmpty) return url;
    return null;
  }

  String toShareSummary() {
    final region = country == null ? '' : ' (${country?.region})';
    return '${trip.country}$region · ${trip.durationDays} days · '
        '\$${trip.budget.toStringAsFixed(0)} · ${trip.status.label}';
  }

  static TripWithCountry match(Trip trip, List<Country> countries) {
    final target = trip.country.trim().toLowerCase();
    for (final item in countries) {
      if (item.name.common.trim().toLowerCase() == target ||
          item.code.trim().toLowerCase() == target) {
        return TripWithCountry(trip: trip, country: item);
      }
    }
    return TripWithCountry(trip: trip);
  }

  static List<TripWithCountry> join(
    List<Trip> trips,
    List<Country> countries,
  ) => List<TripWithCountry>.unmodifiable(
    trips.map((trip) => match(trip, countries)),
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TripWithCountry &&
          trip == other.trip &&
          country?.code == other.country?.code;

  @override
  int get hashCode => Object.hash(trip, country?.code);
}
