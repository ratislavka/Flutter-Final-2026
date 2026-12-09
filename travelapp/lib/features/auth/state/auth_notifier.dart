import 'package:flutter/foundation.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/auth/data/auth_repository.dart';
import 'package:travelapp/features/auth/models/auth_user.dart';

/// Manages sign-in, session restoration, and sign-out state without UI coupling.
class AuthNotifier extends ChangeNotifier {
  final AuthRepository _repository;

  bool _loading = false;
  bool _authenticated = false;
  AuthUser? _user;
  ApiException? _error;
  bool _disposed = false;

  /// Creates an [AuthNotifier] backed by [AuthRepository].
  AuthNotifier(this._repository, {bool initialAuthenticated = false})
    : _authenticated = initialAuthenticated;

  /// Whether a sign-in or sign-out request is currently in flight.
  bool get loading => _loading;

  /// Whether the user currently has an active session.
  bool get isAuthenticated => _authenticated;

  /// Currently signed-in user profile, if available.
  AuthUser? get user => _user;

  /// Last authentication failure, if any.
  ApiException? get error => _error;

  /// Restores whether a stored auth token exists on app startup.
  Future<void> checkSession() async {
    _authenticated = await _repository.hasActiveSession();
    _notifySafely();
  }

  /// Signs in with [email] and [password], returning true on success.
  Future<bool> signIn({required String email, required String password}) async {
    if (_loading) {
      return false;
    }
    _loading = true;
    _error = null;
    _notifySafely();

    try {
      final signedInUser = await _repository.signIn(
        email: email,
        password: password,
      );
      if (_disposed) {
        return false;
      }
      _user = signedInUser;
      _authenticated = true;
      _error = null;
      return true;
    } on ApiException catch (err) {
      if (!_disposed) {
        _error = err;
        _authenticated = false;
      }
      return false;
    } finally {
      if (!_disposed) {
        _loading = false;
        _notifySafely();
      }
    }
  }

  /// Signs out and deletes the stored session token.
  Future<void> signOut() async {
    if (_loading) {
      return;
    }
    _loading = true;
    _error = null;
    _notifySafely();

    try {
      await _repository.signOut();
      if (!_disposed) {
        _user = null;
        _authenticated = false;
      }
    } on ApiException catch (err) {
      if (!_disposed) {
        _error = err;
      }
    } finally {
      if (!_disposed) {
        _loading = false;
        _notifySafely();
      }
    }
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
