import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/features/catalogue/models/country_name.dart';

void main() {
  test('reads common, official, and native names', () {
    final name = CountryName.fromJson({
      'common': 'Japan',
      'official': 'Japan',
      'nativeName': {
        'jpn': {'common': '日本', 'official': '日本国'},
      },
    });

    expect(name.common, 'Japan');
    expect(name.nativeNames['jpn']?['official'], '日本国');
    expect(CountryName.fromJson(name.toJson()).common, 'Japan');
  });

  test('rejects a malformed nested native name', () {
    expect(
      () => CountryName.fromJson({
        'common': 'Japan',
        'official': 'Japan',
        'nativeName': {'jpn': '日本'},
      }),
      throwsA(isA<FormatException>()),
    );
  });
}
