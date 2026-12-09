import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:http/http.dart' as http;
import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/features/auth/data/http_auth_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('signIn writes token to SecureStore and signOut deletes it', () async {
    const secureStore = SecureStore();
    final apiClient = ApiClient(
      MockClient((_) async => http.Response('{}', 200)),
      host: 'mock.example.com',
      secureStore: secureStore,
    );
    final repo = HttpAuthRepository(apiClient, secureStore);

    expect(await repo.hasActiveSession(), isFalse);

    final user = await repo.signIn(
      email: 'alex@travel.dev',
      password: 'password123',
    );
    expect(user.email, 'alex@travel.dev');
    expect(await repo.hasActiveSession(), isTrue);

    await repo.signOut();
    expect(await repo.hasActiveSession(), isFalse);
  });

  test('throws UnauthorizedException for short password', () async {
    const secureStore = SecureStore();
    final apiClient = ApiClient(
      MockClient((_) async => http.Response('{}', 200)),
      host: 'mock.example.com',
      secureStore: secureStore,
    );
    final repo = HttpAuthRepository(apiClient, secureStore);

    await expectLater(
      repo.signIn(email: 'alex@travel.dev', password: '123'),
      throwsA(isA<UnauthorizedException>()),
    );
  });
}
