import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/features/auth/data/auth_repository.dart';
import 'package:travelapp/features/auth/models/auth_user.dart';

/// Local-session [AuthRepository] backed by [SecureStore] (with [ApiClient] injected).
class HttpAuthRepository implements AuthRepository {
  // Retained so main.dart can switch to a live auth endpoint when configured.
  // ignore: unused_field
  final ApiClient _client;
  final SecureStore _secureStore;

  /// Creates an [HttpAuthRepository].
  const HttpAuthRepository(this._client, this._secureStore);

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty || password.length < 6) {
      throw const UnauthorizedException('Invalid email or password.');
    }
    await _secureStore.createLocalSessionToken(trimmedEmail);
    final namePart = trimmedEmail.split('@').first;
    return AuthUser(
      id: 'local-user-1',
      email: trimmedEmail,
      displayName: namePart.isEmpty ? 'Traveler' : namePart,
    );
  }

  @override
  Future<void> signOut() => _secureStore.deleteToken();

  @override
  Future<bool> hasActiveSession() => _secureStore.hasToken();
}
