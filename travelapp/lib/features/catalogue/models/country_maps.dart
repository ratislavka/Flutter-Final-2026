class CountryMaps {
  const CountryMaps({this.googleMaps, this.openStreetMaps});

  final String? googleMaps;
  final String? openStreetMaps;

  factory CountryMaps.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('maps: expected an object');
    }
    final googleMaps = json['googleMaps'];
    final openStreetMaps = json['openStreetMaps'];
    if (googleMaps != null && googleMaps is! String) {
      throw const FormatException('maps.googleMaps: expected a string or null');
    }
    if (openStreetMaps != null && openStreetMaps is! String) {
      throw const FormatException(
        'maps.openStreetMaps: expected a string or null',
      );
    }
    return CountryMaps(googleMaps: googleMaps, openStreetMaps: openStreetMaps);
  }

  Map<String, dynamic> toJson() => {
    'googleMaps': googleMaps,
    'openStreetMaps': openStreetMaps,
  };

  CountryMaps copyWith({String? googleMaps, String? openStreetMaps}) =>
      CountryMaps(
        googleMaps: googleMaps ?? this.googleMaps,
        openStreetMaps: openStreetMaps ?? this.openStreetMaps,
      );
}
