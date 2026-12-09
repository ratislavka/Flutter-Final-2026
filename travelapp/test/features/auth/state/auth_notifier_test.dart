import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/auth/data/fake_auth_repository.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';

void main() {
  test('signIn authenticates user and signOut clears session', () async {
    final repo = FakeAuthRepository();
    final notifier = AuthNotifier(repo);

    final ok = await notifier.signIn(
      email: 'alex@travel.dev',
      password: 'password123',
    );

    expect(ok, isTrue);
    expect(notifier.isAuthenticated, isTrue);
    expect(notifier.user?.email, 'alex@travel.dev');
    expect(notifier.error, isNull);

    await notifier.signOut();

    expect(notifier.isAuthenticated, isFalse);
    expect(notifier.user, isNull);
  });

  test('signIn exposes NoConnectionException when repository fails', () async {
    final repo = FakeAuthRepository()
      ..nextError = const NoConnectionException('Offline');
    final notifier = AuthNotifier(repo);

    final ok = await notifier.signIn(
      email: 'alex@travel.dev',
      password: 'password123',
    );

    expect(ok, isFalse);
    expect(notifier.isAuthenticated, isFalse);
    expect(notifier.error, isA<NoConnectionException>());
  });
}
