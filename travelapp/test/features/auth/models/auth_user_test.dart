import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/features/auth/models/auth_user.dart';

void main() {
  test('fromJson parses valid object and round-trips through toJson', () {
    final json = <String, dynamic>{
      'id': 'user-1',
      'email': 'traveler@example.com',
      'displayName': 'Traveler',
    };

    final user = AuthUser.fromJson(json);

    expect(user.id, 'user-1');
    expect(user.email, 'traveler@example.com');
    expect(user.displayName, 'Traveler');
    expect(AuthUser.fromJson(user.toJson()), user);
  });

  test('fromJson throws FormatException when a field has wrong type', () {
    final badJson = <String, dynamic>{
      'id': 'user-1',
      'email': 123,
      'displayName': 'Traveler',
    };

    expect(
      () => AuthUser.fromJson(badJson),
      throwsA(
        isA<FormatException>().having(
          (e) => e.message,
          'message',
          contains('email'),
        ),
      ),
    );
  });
}
