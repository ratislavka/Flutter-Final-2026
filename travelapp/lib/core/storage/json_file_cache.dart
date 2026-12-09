import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Reads and writes JSON payloads with timestamps in app documents storage.
class JsonFileCache {
  final Future<Directory> Function() _directoryProvider;

  /// Creates a [JsonFileCache] storing files in `getApplicationDocumentsDirectory`.
  const JsonFileCache({
    this._directoryProvider = getApplicationDocumentsDirectory,
  });

  /// Writes [data] alongside the current UTC timestamp to [fileName].
  Future<DateTime> write(String fileName, Object? data) async {
    final directory = await _directoryProvider();
    final file = File('${directory.path}/$fileName');
    final savedAt = DateTime.now().toUtc();
    final payload = jsonEncode(<String, Object?>{
      'savedAt': savedAt.toIso8601String(),
      'data': data,
    });
    await file.writeAsString(payload, flush: true);
    return savedAt;
  }

  /// Reads cached data and its save timestamp from [fileName], or null if missing.
  Future<({Object? data, DateTime savedAt})?> read(String fileName) async {
    final directory = await _directoryProvider();
    final file = File('${directory.path}/$fileName');
    if (!await file.exists()) {
      return null;
    }

    try {
      final raw = await file.readAsString();
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final savedAtRaw = decoded['savedAt'];
      if (savedAtRaw is! String) {
        return null;
      }
      final savedAt = DateTime.tryParse(savedAtRaw);
      if (savedAt == null) {
        return null;
      }
      return (data: decoded['data'], savedAt: savedAt);
    } on FormatException catch (error) {
      developer.log(
        'Corrupted JSON cache in $fileName: ${error.message}',
        name: 'storage',
      );
      return null;
    } on FileSystemException catch (error) {
      developer.log(
        'Failed reading cache $fileName: ${error.message}',
        name: 'storage',
      );
      return null;
    }
  }

  /// Deletes the cached file [fileName] if it exists.
  Future<void> clear(String fileName) async {
    final directory = await _directoryProvider();
    final file = File('${directory.path}/$fileName');
    if (await file.exists()) {
      await file.delete();
    }
  }
}
