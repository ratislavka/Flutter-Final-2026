import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/features/auth/data/auth_repository.dart';
import 'package:travelapp/features/auth/models/auth_user.dart';

/// Deterministic [AuthRepository] for offline dev, tests, and `USE_FAKES=true`.
class FakeAuthRepository implements AuthRepository {
  final SecureStore? _secureStore;
  final Duration _delay;
  bool _signedIn;

  /// Optional exception thrown on the next auth call to test failure handling.
  ApiException? nextError;

  /// Creates a [FakeAuthRepository], optionally persisting tokens in [secureStore].
  FakeAuthRepository({
    this._secureStore,
    bool initialSignedIn = false,
    this._delay = Duration.zero,
  }) : _signedIn = initialSignedIn;

  Future<void> _simulateLatencyAndFailure() async {
    if (_delay > Duration.zero) {
      await Future<void>.delayed(_delay);
    }
    final error = nextError;
    if (error != null) {
      nextError = null;
      throw error;
    }
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    await _simulateLatencyAndFailure();
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.isEmpty) {
      throw const ClientException(400, 'Email and password are required.');
    }
    final store = _secureStore;
    if (store != null) {
      await store.createLocalSessionToken(trimmedEmail);
    }
    _signedIn = true;
    final namePart = trimmedEmail.split('@').first;
    return AuthUser(
      id: 'local-user-1',
      email: trimmedEmail,
      displayName: namePart.isEmpty ? 'Traveler' : namePart,
    );
  }

  @override
  Future<void> signOut() async {
    await _simulateLatencyAndFailure();
    final store = _secureStore;
    if (store != null) {
      await store.deleteToken();
    }
    _signedIn = false;
  }

  @override
  Future<bool> hasActiveSession() async {
    final store = _secureStore;
    if (store != null) {
      return store.hasToken();
    }
    return _signedIn;
  }
}
