import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_status.dart';
import 'package:travelapp/features/collection/screens/trip_form_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

void main() {
  testWidgets('validates fields and handles clean vs dirty PopScope', (
    tester,
  ) async {
    final notifier = CollectionNotifier(FakeTripRepository());

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionNotifier>.value(
        value: notifier,
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push<Trip>(
                      MaterialPageRoute<Trip>(
                        builder: (_) => const TripFormScreen(),
                      ),
                    );
                  },
                  child: const Text('Open Form'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Form'));
    await tester.pumpAndSettle();

    // Clean form pops without confirmation dialog.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Open Form'), findsOneWidget);

    await tester.tap(find.text('Open Form'));
    await tester.pumpAndSettle();

    // Trigger validation errors.
    await tester.tap(find.text('Save Trip'));
    await tester.pump();
    expect(find.text('Country is required.'), findsOneWidget);

    // Dirty form asks before discarding.
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Country'),
      'Italy',
    );
    await tester.pump();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep editing'));
    await tester.pumpAndSettle();
    expect(find.text('New Trip'), findsOneWidget);
  });

  testWidgets(
    'saving an edited trip returns saved Trip without discard prompt',
    (tester) async {
      final existing = Trip(
        id: 'trip-1',
        country: 'Japan',
        startDate: DateTime.utc(2027, 4, 10),
        endDate: DateTime.utc(2027, 4, 20),
        budget: 2800,
        notes: 'Kyoto',
        rating: 5,
        status: TripStatus.planned,
      );
      final notifier = CollectionNotifier(
        FakeTripRepository(initialItems: <Trip>[existing]),
      );
      await notifier.loadTrips();

      Trip? returnedTrip;

      await tester.pumpWidget(
        ChangeNotifierProvider<CollectionNotifier>.value(
          value: notifier,
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: ElevatedButton(
                  onPressed: () async {
                    returnedTrip = await Navigator.of(context).push<Trip>(
                      MaterialPageRoute<Trip>(
                        builder: (_) => TripFormScreen(initialTrip: existing),
                      ),
                    );
                  },
                  child: const Text('Edit'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Budget (USD)'),
        '3200',
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Save Changes'));
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsNothing);
      expect(returnedTrip?.budget, 3200.0);
    },
  );
}
