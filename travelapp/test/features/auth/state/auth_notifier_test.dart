import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/auth/data/fake_auth_repository.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';

void main() {
  test('signIn authenticates and signOut clears session', () async {
    final notifier = AuthNotifier(FakeAuthRepository());

    final ok = await notifier.signIn('alex@travel.dev', 'secret123');

    expect(ok, isTrue);
    expect(notifier.authenticated, isTrue);

    await notifier.signOut();
    expect(notifier.authenticated, isFalse);
  });

  test('signIn records NoConnectionException when offline', () async {
    final repo = FakeAuthRepository()
      ..nextError = const NoConnectionException('Offline');
    final notifier = AuthNotifier(repo);

    final ok = await notifier.signIn('alex@travel.dev', 'secret123');

    expect(ok, isFalse);
    expect(notifier.authenticated, isFalse);
    expect(notifier.error, isA<NoConnectionException>());
  });
}
