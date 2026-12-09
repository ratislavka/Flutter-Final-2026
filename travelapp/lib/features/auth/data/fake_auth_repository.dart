import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/features/auth/data/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  final SecureStore? _store;
  final Duration _delay;
  bool _signedIn;
  ApiException? nextError;

  FakeAuthRepository({
    this._store,
    this._signedIn = false,
    this._delay = Duration.zero,
  });

  @override
  Future<void> signIn(String email, String password) async {
    if (_delay > Duration.zero) {
      await Future<void>.delayed(_delay);
    }
    if (nextError != null) {
      final err = nextError!;
      nextError = null;
      throw err;
    }
    if (email.trim().isEmpty || password.isEmpty) {
      throw const ClientException(400, 'Email and password are required.');
    }
    if (_store != null) {
      await _store.saveLocalSession(email);
    }
    _signedIn = true;
  }

  @override
  Future<void> signOut() async {
    if (_store != null) {
      await _store.deleteToken();
    }
    _signedIn = false;
  }

  @override
  Future<bool> hasSession() async {
    if (_store != null) {
      return _store.hasToken();
    }
    return _signedIn;
  }
}
