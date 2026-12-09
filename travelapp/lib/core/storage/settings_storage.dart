import 'package:shared_preferences/shared_preferences.dart';

/// Persists non-sensitive user preferences and profile photo path.
class SettingsStorage {
  static const String _darkModeKey = 'settings_dark_mode';
  static const String _defaultFilterKey = 'settings_default_filter';
  static const String _profilePhotoPathKey = 'settings_profile_photo_path';

  final SharedPreferences _prefs;

  /// Creates a [SettingsStorage] backed by an initialized [SharedPreferences].
  const SettingsStorage(this._prefs);

  /// Loads [SharedPreferences] before `runApp` so initial theme has no flash.
  static Future<SettingsStorage> load() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsStorage(prefs);
  }

  /// Whether dark theme mode is enabled.
  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? false;

  /// Persisted default catalogue filter value.
  String get defaultFilter => _prefs.getString(_defaultFilterKey) ?? 'all';

  /// Permanent file path of the user's saved profile photo, if set.
  String? get profilePhotoPath => _prefs.getString(_profilePhotoPathKey);

  /// Saves the dark mode preference.
  Future<bool> setDarkMode(bool enabled) =>
      _prefs.setBool(_darkModeKey, enabled);

  /// Saves the default filter preference.
  Future<bool> setDefaultFilter(String filter) =>
      _prefs.setString(_defaultFilterKey, filter);

  /// Saves or clears the permanent profile photo file path.
  Future<bool> setProfilePhotoPath(String? path) {
    if (path == null || path.isEmpty) {
      return _prefs.remove(_profilePhotoPathKey);
    }
    return _prefs.setString(_profilePhotoPathKey, path);
  }
}
