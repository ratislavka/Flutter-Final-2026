/// Immutable signed-in user profile without exposing any auth token.
class AuthUser {
  /// Unique user identifier.
  final String id;

  /// User email address.
  final String email;

  /// Human-readable display name.
  final String displayName;

  /// Creates an immutable [AuthUser].
  const AuthUser({
    required this.id,
    required this.email,
    required this.displayName,
  });

  /// Parses an [AuthUser] from JSON without null-assertion operators.
  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: _readString(json, 'id'),
      email: _readString(json, 'email'),
      displayName: _readString(json, 'displayName'),
    );
  }

  /// Serializes this [AuthUser] to a JSON map that round-trips via [AuthUser.fromJson].
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'email': email,
    'displayName': displayName,
  };

  /// Returns a copy with the specified fields replaced.
  AuthUser copyWith({String? id, String? email, String? displayName}) {
    return AuthUser(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AuthUser &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          email == other.email &&
          displayName == other.displayName;

  @override
  int get hashCode => Object.hash(id, email, displayName);

  static String _readString(Map<String, dynamic> json, String field) {
    final value = json[field];
    if (value is! String) {
      throw FormatException('field "$field": expected String');
    }
    return value;
  }
}
