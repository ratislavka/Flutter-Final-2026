import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/features/auth/data/fake_auth_repository.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/screens/collection_list_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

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

  testWidgets('applies the persisted default trip filter and adapts at 600px', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsNotifier(await SharedPreferences.getInstance());
    await settings.setDefaultFilter('booked');
    final notifier = CollectionNotifier(FakeTripRepository());
    await notifier.loadTrips();

    tester.view.physicalSize = const Size(800, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CollectionNotifier>.value(value: notifier),
          ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
        ],
        child: const MaterialApp(home: CollectionListScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(GridView), findsOneWidget);
    expect(find.text('Japan'), findsOneWidget);
    expect(find.text('Portugal'), findsNothing);
    expect(find.text('Iceland'), findsNothing);
  });

  testWidgets('shows offline banner when refresh fails and redirects on 401', (
    tester,
  ) async {
    final repo = FakeTripRepository();
    final notifier = CollectionNotifier(repo);
    final auth = AuthNotifier(
      FakeAuthRepository(signedIn: true),
      authenticated: true,
    );
    await notifier.loadTrips();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CollectionNotifier>.value(value: notifier),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        ],
        child: MaterialApp(
          routes: {
            AppRoutes.login: (_) => const Scaffold(body: Text('Login Gate')),
          },
          home: const CollectionListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    repo.nextError = const NoConnectionException('Offline');
    await notifier.loadTrips();
    await tester.pumpAndSettle();

    expect(find.text('No internet connection.'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repo.nextError = const UnauthorizedException('Expired');
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Login Gate'), findsOneWidget);
    expect(auth.authenticated, isFalse);
  });
}
