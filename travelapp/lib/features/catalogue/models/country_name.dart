class CountryName {
  const CountryName({
    required this.common,
    required this.official,
    this.nativeNames = const {},
  });

  final String common;
  final String official;
  final Map<String, Map<String, String>> nativeNames;

  factory CountryName.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) {
      throw const FormatException('name: expected an object');
    }
    final common = json['common'];
    final official = json['official'];
    if (common is! String) {
      throw const FormatException('name.common: expected a string');
    }
    if (official is! String) {
      throw const FormatException('name.official: expected a string');
    }

    final nativeRaw = json['nativeName'];
    final nativeNames = <String, Map<String, String>>{};
    if (nativeRaw != null) {
      if (nativeRaw is! Map<String, dynamic>) {
        throw const FormatException('name.nativeName: expected an object');
      }
      for (final entry in nativeRaw.entries) {
        final names = entry.value;
        if (names is! Map<String, dynamic>) {
          throw FormatException(
            'name.nativeName.${entry.key}: expected an object',
          );
        }
        final nativeCommon = names['common'];
        final nativeOfficial = names['official'];
        if (nativeCommon is! String || nativeOfficial is! String) {
          throw FormatException(
            'name.nativeName.${entry.key}: common and official must be strings',
          );
        }
        nativeNames[entry.key] = {
          'common': nativeCommon,
          'official': nativeOfficial,
        };
      }
    }

    return CountryName(
      common: common,
      official: official,
      nativeNames: Map.unmodifiable(nativeNames),
    );
  }

  Map<String, dynamic> toJson() => {
    'common': common,
    'official': official,
    if (nativeNames.isNotEmpty)
      'nativeName': nativeNames.map(
        (key, value) => MapEntry(key, Map<String, String>.of(value)),
      ),
  };

  CountryName copyWith({
    String? common,
    String? official,
    Map<String, Map<String, String>>? nativeNames,
  }) => CountryName(
    common: common ?? this.common,
    official: official ?? this.official,
    nativeNames: nativeNames ?? this.nativeNames,
  );
}
