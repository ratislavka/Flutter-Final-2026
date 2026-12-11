import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/catalogue/data/fake_country_repository.dart';
import 'package:travelapp/features/catalogue/screens/catalogue_list_screen.dart';
import 'package:travelapp/features/catalogue/state/catalogue_notifier.dart';

void main() {
  testWidgets('shows an error and Retry loads the catalogue', (tester) async {
    final repository = FakeCountryRepository()
      ..nextError = const ServerException(503);
    final notifier = CatalogueNotifier(repository);

    await tester.pumpWidget(
      ChangeNotifierProvider<CatalogueNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: CatalogueListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Japan'), findsOneWidget);
  });

  testWidgets(
    'shows gone message on 404 and generic error on BadResponseException',
    (tester) async {
      final repository = FakeCountryRepository()
        ..nextError = const NotFoundException('missing');
      final notifier = CatalogueNotifier(repository);

      await tester.pumpWidget(
        ChangeNotifierProvider<CatalogueNotifier>.value(
          value: notifier,
          child: const MaterialApp(home: CatalogueListScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('gone'), findsOneWidget);

      repository.nextError = const BadResponseException('countries.population');
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Something went wrong'), findsOneWidget);
      expect(find.textContaining('population'), findsNothing);
    },
  );
}
