import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/screens/collection_list_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

void main() {
  Widget wrapWithNotifier(CollectionNotifier notifier) {
    return ChangeNotifierProvider<CollectionNotifier>.value(
      value: notifier,
      child: const MaterialApp(home: CollectionListScreen()),
    );
  }

  testWidgets('shows error state and retries to load trips', (tester) async {
    final repo = FakeTripRepository()
      ..nextError = const ServerException(503, 'Service unavailable');
    final notifier = CollectionNotifier(repo);

    await tester.pumpWidget(wrapWithNotifier(notifier));
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);
    expect(find.text('Portugal'), findsOneWidget);
  });

  testWidgets('shows empty view when collection has no trips', (tester) async {
    final repo = FakeTripRepository(initialItems: const <Trip>[]);
    final notifier = CollectionNotifier(repo);

    await tester.pumpWidget(wrapWithNotifier(notifier));
    await tester.pumpAndSettle();

    expect(find.text('Plan a trip'), findsOneWidget);
  });

  testWidgets('delete menu asks confirmation via dialog before deleting', (
    tester,
  ) async {
    final repo = FakeTripRepository();
    final notifier = CollectionNotifier(repo);

    await tester.pumpWidget(wrapWithNotifier(notifier));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);

    await tester.tap(find.byType(PopupMenuButton<String>).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Delete trip?'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsNothing);
    expect(notifier.items, hasLength(2));
  });
}
