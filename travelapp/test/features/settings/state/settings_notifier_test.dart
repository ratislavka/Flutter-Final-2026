import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

void main() {
  test('persists theme and collection filter preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final notifier = SettingsNotifier(preferences);

    await notifier.setDarkMode(true);
    await notifier.setDefaultFilter('booked');
    final restored = SettingsNotifier(preferences);

    expect(notifier.darkMode, isTrue);
    expect(restored.darkMode, isTrue);
    expect(restored.defaultFilter, 'booked');
  });

  test('rejects unsupported default filters', () async {
    SharedPreferences.setMockInitialValues({});
    final notifier = SettingsNotifier(await SharedPreferences.getInstance());

    await expectLater(
      notifier.setDefaultFilter('unknown'),
      throwsArgumentError,
    );
  });

  test('rejects an empty profile photo before storing its path', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final notifier = SettingsNotifier(preferences);
    final source = await File(
      '${Directory.systemTemp.path}${Platform.pathSeparator}empty_profile_photo.jpg',
    ).create();

    await expectLater(
      notifier.saveProfilePhoto(source.path),
      throwsA(isA<FileSystemException>()),
    );
    expect(notifier.profilePhotoPath, isNull);
    expect(preferences.getString('settings.profile_photo_path'), isNull);
    await source.delete();
  });
}
