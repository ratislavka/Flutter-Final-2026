import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/storage/json_file_cache.dart';

void main() {
  late Directory tempDir;
  late JsonFileCache cache;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('cache_test_');
    cache = JsonFileCache(getDir: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('writes and reads json with timestamp', () async {
    final savedAt = await cache.write('countries.json', [
      {'name': 'Japan'},
    ]);

    final cached = await cache.read('countries.json');
    expect(cached, isNotNull);
    expect(cached!.data, [
      {'name': 'Japan'},
    ]);
    expect(cached.savedAt, savedAt);
  });

  test('returns null when missing or invalid json', () async {
    expect(await cache.read('missing.json'), isNull);

    await File('${tempDir.path}/bad.json').writeAsString('{bad');
    expect(await cache.read('bad.json'), isNull);
  });
}
