import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:travelapp/core/storage/json_file_cache.dart';

void main() {
  late Directory tempDir;
  late JsonFileCache cache;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('json_file_cache_test_');
    cache = JsonFileCache(directoryProvider: () async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('write and read round-trip data with timestamp', () async {
    final before = DateTime.now().toUtc();
    final savedAt = await cache.write('countries.json', [
      {'name': 'Japan'},
    ]);
    final after = DateTime.now().toUtc();

    final result = await cache.read('countries.json');

    expect(result, isNotNull);
    expect(result!.data, [
      {'name': 'Japan'},
    ]);
    expect(result.savedAt, savedAt);
    expect(
      result.savedAt.isAfter(before) || result.savedAt.isAtSameMomentAs(before),
      isTrue,
    );
    expect(
      result.savedAt.isBefore(after) || result.savedAt.isAtSameMomentAs(after),
      isTrue,
    );
  });

  test('read returns null when file is missing or corrupted', () async {
    expect(await cache.read('missing.json'), isNull);

    final badFile = File('${tempDir.path}/corrupt.json');
    await badFile.writeAsString('{not valid json');

    expect(await cache.read('corrupt.json'), isNull);
  });

  test('clear removes cached file', () async {
    await cache.write('countries.json', [
      {'name': 'France'},
    ]);
    await cache.clear('countries.json');

    expect(await cache.read('countries.json'), isNull);
  });
}
