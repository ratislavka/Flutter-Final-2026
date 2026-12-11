import 'package:flutter/foundation.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/auth/data/auth_repository.dart';

class AuthNotifier extends ChangeNotifier {
  final AuthRepository _repo;

  bool loading = false;
  bool authenticated = false;
  ApiException? error;
  bool _disposed = false;

  AuthNotifier(this._repo, {this.authenticated = false});

  Future<void> checkSession() async {
    authenticated = await _repo.hasSession();
    if (!_disposed) notifyListeners();
  }

  Future<bool> signIn(String email, String password) async {
    if (loading) return false;
    loading = true;
    error = null;
    if (!_disposed) notifyListeners();

    try {
      await _repo.signIn(email, password);
      if (_disposed) return false;
      authenticated = true;
      return true;
    } on ApiException catch (e) {
      if (!_disposed) {
        error = e;
        authenticated = false;
      }
      return false;
    } finally {
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> signOut() async {
    if (loading) return;
    loading = true;
    error = null;
    if (!_disposed) notifyListeners();

    try {
      await _repo.signOut();
      if (!_disposed) authenticated = false;
    } on ApiException catch (e) {
      if (!_disposed) error = e;
    } finally {
      if (!_disposed) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> expireSession() async {
    try {
      await _repo.signOut();
    } on ApiException {
      // Clear local session state even if remote sign-out cannot be reached.
    }
    if (_disposed) return;
    authenticated = false;
    error = const UnauthorizedException(
      'Your session has expired. Please sign in again.',
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
