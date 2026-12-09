import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelapp/core/storage/settings_storage.dart';

void main() {
  test('reads default values before any setting is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SettingsStorage.load();

    expect(storage.isDarkMode, isFalse);
    expect(storage.defaultFilter, 'all');
    expect(storage.profilePhotoPath, isNull);
  });

  test('persists dark mode, default filter, and photo path', () async {
    SharedPreferences.setMockInitialValues({});
    final storage = await SettingsStorage.load();

    await storage.setDarkMode(true);
    await storage.setDefaultFilter('Europe');
    await storage.setProfilePhotoPath('/docs/avatar.jpg');

    final reloaded = await SettingsStorage.load();
    expect(reloaded.isDarkMode, isTrue);
    expect(reloaded.defaultFilter, 'Europe');
    expect(reloaded.profilePhotoPath, '/docs/avatar.jpg');

    await reloaded.setProfilePhotoPath(null);
    expect(reloaded.profilePhotoPath, isNull);
  });
}
