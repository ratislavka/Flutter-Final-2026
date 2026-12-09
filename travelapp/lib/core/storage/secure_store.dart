import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Persists the authentication token exclusively in secure platform storage.
class SecureStore {
  static const String _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  /// Creates a [SecureStore] backed by [FlutterSecureStorage].
  const SecureStore([this._storage = const FlutterSecureStorage()]);

  /// Reads the stored bearer token for use by `ApiClient`.
  Future<String?> readToken() => _storage.read(key: _tokenKey);

  /// Stores a bearer token received from an authentication response.
  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  /// Generates and stores a local session token without exposing it to callers.
  Future<void> createLocalSessionToken(String identifier) {
    final sanitized = identifier.trim().toLowerCase();
    final token =
        'local_${sanitized}_${DateTime.now().toUtc().millisecondsSinceEpoch}';
    return writeToken(token);
  }

  /// Returns true when a non-empty auth token is present in secure storage.
  Future<bool> hasToken() async {
    final token = await readToken();
    return token != null && token.isNotEmpty;
  }

  /// Deletes the stored auth token during sign-out.
  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}
