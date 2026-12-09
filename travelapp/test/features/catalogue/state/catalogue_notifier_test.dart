import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/catalogue/data/fake_country_repository.dart';
import 'package:travelapp/features/catalogue/state/catalogue_notifier.dart';

void main() {
  test('loads catalogue data from its repository', () async {
    final notifier = CatalogueNotifier(FakeCountryRepository());

    await notifier.loadCountries();

    expect(notifier.loading, isFalse);
    expect(notifier.error, isNull);
    expect(notifier.countries, isNotEmpty);
    expect(notifier.countries.first.name.common, 'Japan');
  });

  test('exposes an API error state for retry', () async {
    final repository = FakeCountryRepository()
      ..nextError = const NoConnectionException();
    final notifier = CatalogueNotifier(repository);

    await notifier.loadCountries();

    expect(notifier.error, isA<NoConnectionException>());
    expect(notifier.countries, isEmpty);
  });
}
