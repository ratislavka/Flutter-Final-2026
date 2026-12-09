import 'package:travelapp/features/auth/models/auth_user.dart';

/// Contract for signing in, checking persisted session state, and signing out.
abstract interface class AuthRepository {
  /// Signs in with [email] and [password], persisting the session token.
  Future<AuthUser> signIn({required String email, required String password});

  /// Signs out and removes any stored session token.
  Future<void> signOut();

  /// Returns true when a valid stored session token exists.
  Future<bool> hasActiveSession();
}
