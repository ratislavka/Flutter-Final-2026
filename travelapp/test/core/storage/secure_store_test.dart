import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/storage/secure_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('saves, reads, and deletes token', () async {
    const store = SecureStore();

    expect(await store.hasToken(), isFalse);

    await store.saveLocalSession('alex@travel.dev');
    expect(await store.hasToken(), isTrue);
    expect(await store.readToken(), isNotEmpty);

    await store.deleteToken();
    expect(await store.hasToken(), isFalse);
  });
}
