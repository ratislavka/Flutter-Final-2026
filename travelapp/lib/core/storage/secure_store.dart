import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStore {
  static const _tokenKey = 'auth_token';

  final FlutterSecureStorage _storage;

  const SecureStore([this._storage = const FlutterSecureStorage()]);

  Future<String?> readToken() => _storage.read(key: _tokenKey);

  Future<void> writeToken(String token) =>
      _storage.write(key: _tokenKey, value: token);

  Future<void> saveLocalSession(String email) {
    final token =
        'local_${email.trim()}_${DateTime.now().millisecondsSinceEpoch}';
    return writeToken(token);
  }

  Future<bool> hasToken() async {
    final token = await readToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> deleteToken() => _storage.delete(key: _tokenKey);
}
