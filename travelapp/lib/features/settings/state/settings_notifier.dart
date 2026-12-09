import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsNotifier extends ChangeNotifier {
  SettingsNotifier(this._preferences)
    : darkMode = _preferences.getBool(_darkModeKey) ?? false,
      defaultFilter = _preferences.getString(_filterKey) ?? 'all',
      profilePhotoPath = _preferences.getString(_photoKey);

  static const _darkModeKey = 'settings.dark_mode';
  static const _filterKey = 'settings.default_filter';
  static const _photoKey = 'settings.profile_photo_path';
  static const filters = ['all', 'planned', 'booked', 'completed'];

  final SharedPreferences _preferences;
  bool darkMode;
  String defaultFilter;
  String? profilePhotoPath;

  Future<void> setDarkMode(bool value) async {
    if (!await _preferences.setBool(_darkModeKey, value)) {
      throw StateError('Could not save the dark mode setting.');
    }
    darkMode = value;
    notifyListeners();
  }

  Future<void> setDefaultFilter(String value) async {
    if (!filters.contains(value)) {
      throw ArgumentError.value(value, 'value', 'Unknown collection filter');
    }
    if (!await _preferences.setString(_filterKey, value)) {
      throw StateError('Could not save the collection filter.');
    }
    defaultFilter = value;
    notifyListeners();
  }

  Future<void> saveProfilePhoto(String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw FileSystemException(
        'The selected photo no longer exists.',
        sourcePath,
      );
    }
    final sourceLength = await source.length();
    if (sourceLength == 0) {
      throw FileSystemException('The selected photo is empty.', sourcePath);
    }
    final directory = await getApplicationDocumentsDirectory();
    final destination = File(
      '${directory.path}${Platform.pathSeparator}profile_photo_${DateTime.now().microsecondsSinceEpoch}${_extension(sourcePath)}',
    );
    var saved = false;
    try {
      await source.copy(destination.path);
      if (await destination.length() != sourceLength) {
        throw FileSystemException(
          'The profile photo was not copied completely.',
          destination.path,
        );
      }
      if (!await _preferences.setString(_photoKey, destination.path)) {
        throw StateError('Could not save the profile photo path.');
      }
      saved = true;
    } finally {
      if (!saved && await destination.exists()) {
        await destination.delete();
      }
    }
    final previousPath = profilePhotoPath;
    profilePhotoPath = destination.path;
    notifyListeners();
    if (previousPath != null && previousPath != destination.path) {
      final previous = File(previousPath);
      if (await previous.exists()) await previous.delete();
    }
  }

  Future<void> clearProfilePhoto() async {
    if (!await _preferences.remove(_photoKey)) {
      throw StateError('Could not remove the profile photo setting.');
    }
    final previousPath = profilePhotoPath;
    profilePhotoPath = null;
    notifyListeners();
    if (previousPath != null) {
      final previous = File(previousPath);
      if (await previous.exists()) await previous.delete();
    }
  }

  String _extension(String path) {
    final segments = Uri.file(path).pathSegments;
    final name = segments.isEmpty ? '' : segments.last;
    final dot = name.lastIndexOf('.');
    return dot < 0 ? '.jpg' : name.substring(dot);
  }
}
