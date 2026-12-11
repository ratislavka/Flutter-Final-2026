import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/app.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/features/auth/data/fake_auth_repository.dart';
import 'package:travelapp/features/auth/screens/login_screen.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/catalogue/data/fake_country_repository.dart';
import 'package:travelapp/features/catalogue/state/catalogue_notifier.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('validates fields and disables button while signing in', (
    tester,
  ) async {
    final repo = FakeAuthRepository(delay: const Duration(milliseconds: 100));
    final notifier = AuthNotifier(repo);
    var signedIn = false;

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthNotifier>.value(
        value: notifier,
        child: MaterialApp(
          home: LoginScreen(onSignedIn: () => signedIn = true),
        ),
      ),
    );

    expect(find.text('Travel Planner'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();
    expect(find.text('Enter a valid email.'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'alex@travel.dev',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpAndSettle();
    expect(signedIn, isTrue);
  });

  testWidgets(
    'auth gate routes login to app shell and opens signed-in when authenticated',
    (tester) async {
      final prefs = await SharedPreferences.getInstance();
      final settings = SettingsNotifier(prefs);
      final auth = AuthNotifier(FakeAuthRepository());

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
            ChangeNotifierProvider<AuthNotifier>.value(value: auth),
            ChangeNotifierProvider(
              create: (_) => CatalogueNotifier(FakeCountryRepository()),
            ),
            ChangeNotifierProvider(
              create: (_) => CollectionNotifier(FakeTripRepository()),
            ),
          ],
          child: const TravelApp(initialRoute: AppRoutes.login),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'),
        'alex@travel.dev',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'secret123',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Explore countries'), findsOneWidget);
      expect(auth.authenticated, isTrue);
    },
  );

  testWidgets('auth gate opens app shell directly when session exists', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsNotifier(prefs);
    final auth = AuthNotifier(
      FakeAuthRepository(signedIn: true),
      authenticated: true,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => CatalogueNotifier(FakeCountryRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => CollectionNotifier(FakeTripRepository()),
          ),
        ],
        child: const TravelApp(initialRoute: AppRoutes.catalogue),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Explore countries'), findsOneWidget);
    expect(find.byType(LoginScreen), findsNothing);
  });

  testWidgets('401 UnauthorizedException sends signed-in user back to login', (
    tester,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsNotifier(prefs);
    final auth = AuthNotifier(
      FakeAuthRepository(signedIn: true),
      authenticated: true,
    );
    final countriesRepo = FakeCountryRepository()
      ..nextError = const UnauthorizedException('Expired');

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
          ChangeNotifierProvider(
            create: (_) => CatalogueNotifier(countriesRepo),
          ),
          ChangeNotifierProvider(
            create: (_) => CollectionNotifier(FakeTripRepository()),
          ),
        ],
        child: const TravelApp(initialRoute: AppRoutes.catalogue),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(auth.authenticated, isFalse);
  });
}
