import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/features/catalogue/data/fake_country_repository.dart';
import 'package:travelapp/features/catalogue/state/catalogue_notifier.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/screens/trip_detail_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

void main() {
  testWidgets('composes trip with country details and adapts at 600px', (
    tester,
  ) async {
    final collection = CollectionNotifier(FakeTripRepository());
    final catalogue = CatalogueNotifier(FakeCountryRepository());
    await collection.loadTrips();
    await catalogue.loadCountries();

    final trip = collection.items.first;

    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CollectionNotifier>.value(value: collection),
          ChangeNotifierProvider<CatalogueNotifier>.value(value: catalogue),
        ],
        child: MaterialApp(home: TripDetailScreen(trip: trip)),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Trip Plan'), findsOneWidget);
    expect(find.text('Destination Guide'), findsOneWidget);
    expect(find.text('Tokyo'), findsOneWidget);
    expect(find.text('Asia'), findsOneWidget);
    expect(find.byType(Row), findsWidgets);
  });
}
