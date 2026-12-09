import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/screens/collection_list_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

void main() {
  testWidgets('shows error state and Retry loads trips', (tester) async {
    final repo = FakeTripRepository()
      ..nextError = const ServerException(503, 'Down');
    final notifier = CollectionNotifier(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider<CollectionNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: CollectionListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('503'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Japan'), findsOneWidget);
  });
}
