class CountryFlags {
  const CountryFlags({this.png, this.svg, this.alt});

  final String? png;
  final String? svg;
  final String? alt;

  factory CountryFlags.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('flags: expected an object');
    }
    final png = json['png'];
    final svg = json['svg'];
    final alt = json['alt'];
    if (png != null && png is! String) {
      throw const FormatException('flags.png: expected a string or null');
    }
    if (svg != null && svg is! String) {
      throw const FormatException('flags.svg: expected a string or null');
    }
    if (alt != null && alt is! String) {
      throw const FormatException('flags.alt: expected a string or null');
    }
    return CountryFlags(png: png, svg: svg, alt: alt);
  }

  Map<String, dynamic> toJson() => {'png': png, 'svg': svg, 'alt': alt};

  CountryFlags copyWith({String? png, String? svg, String? alt}) =>
      CountryFlags(
        png: png ?? this.png,
        svg: svg ?? this.svg,
        alt: alt ?? this.alt,
      );
}
