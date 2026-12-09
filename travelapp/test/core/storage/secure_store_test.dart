import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/storage/secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('writes, reads, checks, and deletes auth token', () async {
    const store = SecureStore();

    expect(await store.hasToken(), isFalse);
    expect(await store.readToken(), isNull);

    await store.writeToken('abc-123');
    expect(await store.hasToken(), isTrue);
    expect(await store.readToken(), 'abc-123');

    await store.deleteToken();
    expect(await store.hasToken(), isFalse);
    expect(await store.readToken(), isNull);
  });

  test('createLocalSessionToken stores a non-empty token', () async {
    const store = SecureStore();

    await store.createLocalSessionToken('traveler@example.com');
    expect(await store.hasToken(), isTrue);
    expect(await store.readToken(), isNotEmpty);
  });
}
