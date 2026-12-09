import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/features/auth/data/auth_repository.dart';

class HttpAuthRepository implements AuthRepository {
  final SecureStore _store;

  const HttpAuthRepository(this._store);

  @override
  Future<void> signIn(String email, String password) async {
    if (email.trim().isEmpty || password.length < 6) {
      throw const UnauthorizedException('Invalid email or password.');
    }
    await _store.saveLocalSession(email);
  }

  @override
  Future<void> signOut() => _store.deleteToken();

  @override
  Future<bool> hasSession() => _store.hasToken();
}
