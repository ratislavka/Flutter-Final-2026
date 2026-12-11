import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/features/auth/data/fake_auth_repository.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/settings/screens/settings_screen.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

void main() {
  testWidgets('updates theme, changes filter, and signs out', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsNotifier(await SharedPreferences.getInstance());
    final auth = AuthNotifier(
      FakeAuthRepository(signedIn: true),
      authenticated: true,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        ],
        child: MaterialApp(
          routes: {
            AppRoutes.login: (_) => const Scaffold(body: Text('Login Gate')),
          },
          home: const SettingsScreen(),
        ),
      ),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(settings.darkMode, isTrue);

    await tester.tap(find.text('All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Booked').last);
    await tester.pumpAndSettle();
    expect(settings.defaultFilter, 'booked');

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(auth.authenticated, isFalse);
    expect(find.text('Login Gate'), findsOneWidget);
  });

  testWidgets('asks confirmation before deleting saved profile photo', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'settings.profile_photo_path': '/nonexistent/missing.jpg',
    });
    final settings = SettingsNotifier(await SharedPreferences.getInstance());
    final auth = AuthNotifier(
      FakeAuthRepository(signedIn: true),
      authenticated: true,
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
          ChangeNotifierProvider<AuthNotifier>.value(value: auth),
        ],
        child: const MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.tap(find.byTooltip('Remove photo'));
    await tester.pumpAndSettle();
    expect(find.text('Remove profile photo?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Remove'));
    await tester.pump();
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(settings.profilePhotoPath, isNull);
  });
}
