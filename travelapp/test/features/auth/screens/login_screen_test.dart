import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/auth/data/fake_auth_repository.dart';
import 'package:travelapp/features/auth/screens/login_screen.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';

void main() {
  testWidgets(
    'validates fields and disables button while request is in flight',
    (tester) async {
      final repo = FakeAuthRepository(delay: const Duration(milliseconds: 100));
      final notifier = AuthNotifier(repo);
      var signedInCalled = false;

      await tester.pumpWidget(
        ChangeNotifierProvider<AuthNotifier>.value(
          value: notifier,
          child: MaterialApp(
            home: LoginScreen(onSignedIn: () => signedInCalled = true),
          ),
        ),
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pump();
      expect(find.text('Enter a valid email address.'), findsOneWidget);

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

      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
      expect(signedInCalled, isTrue);
    },
  );

  testWidgets('shows server error message when sign-in fails', (tester) async {
    final repo = FakeAuthRepository()
      ..nextError = const UnauthorizedException('Invalid credentials');
    final notifier = AuthNotifier(repo);

    await tester.pumpWidget(
      ChangeNotifierProvider<AuthNotifier>.value(
        value: notifier,
        child: const MaterialApp(home: LoginScreen()),
      ),
    );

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

    expect(find.text('Invalid credentials'), findsOneWidget);
  });
}
