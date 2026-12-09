import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

class JsonFileCache {
  final Future<Directory> Function() _getDir;

  const JsonFileCache({this._getDir = getApplicationDocumentsDirectory});

  Future<DateTime> write(String fileName, Object? data) async {
    final dir = await _getDir();
    final file = File('${dir.path}/$fileName');
    final savedAt = DateTime.now().toUtc();
    final body = jsonEncode({
      'savedAt': savedAt.toIso8601String(),
      'data': data,
    });
    await file.writeAsString(body);
    return savedAt;
  }

  Future<({Object? data, DateTime savedAt})?> read(String fileName) async {
    final dir = await _getDir();
    final file = File('${dir.path}/$fileName');
    if (!await file.exists()) {
      return null;
    }

    try {
      final decoded = jsonDecode(await file.readAsString());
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
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> clear(String fileName) async {
    final dir = await _getDir();
    final file = File('${dir.path}/$fileName');
    if (await file.exists()) {
      await file.delete();
    }
  }
}
