import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/settings/data/profile_photo_service.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _photoService = ProfilePhotoService();
  bool _signingOut = false;
  bool _pickingPhoto = false;

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _profilePhoto(settings),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: (value) => unawaited(_setDarkMode(value)),
          ),
          _defaultFilterTile(settings),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About this app'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () =>
                unawaited(Navigator.of(context).pushNamed(AppRoutes.about)),
          ),
          const Divider(),
          _signOutTile(),
        ],
      ),
    );
  }

  Widget _defaultFilterTile(SettingsNotifier settings) => ListTile(
    title: const Text('Default trip filter'),
    subtitle: const Text('Used when opening your collection'),
    trailing: DropdownButton<String>(
      value: settings.defaultFilter,
      items: const [
        DropdownMenuItem(value: 'all', child: Text('All')),
        DropdownMenuItem(value: 'planned', child: Text('Planned')),
        DropdownMenuItem(value: 'booked', child: Text('Booked')),
        DropdownMenuItem(value: 'completed', child: Text('Completed')),
      ],
      onChanged: (value) {
        if (value != null) unawaited(_setFilter(value));
      },
    ),
  );

  Widget _signOutTile() => ListTile(
    leading: const Icon(Icons.logout),
    title: const Text('Sign out'),
    enabled: !_signingOut,
    trailing: _signingOut
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : null,
    onTap: _signingOut ? null : () => unawaited(_signOut()),
  );

  Widget _profilePhoto(SettingsNotifier settings) {
    final path = settings.profilePhotoPath;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 34,
              child: path == null
                  ? const Icon(Icons.person, size: 36)
                  : ClipOval(
                      child: Image.file(
                        File(path),
                        width: 68,
                        height: 68,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.person, size: 36),
                      ),
                    ),
            ),
            const SizedBox(width: 16),
            const Expanded(child: Text('Profile photo')),
            IconButton(
              tooltip: 'Choose a photo',
              onPressed: _pickingPhoto ? null : () => unawaited(_choosePhoto()),
              icon: _pickingPhoto
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.photo_camera_outlined),
            ),
            if (path != null)
              IconButton(
                tooltip: 'Remove photo',
                onPressed: _pickingPhoto
                    ? null
                    : () => unawaited(_clearPhoto()),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _choosePhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Choose from photos'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Take a photo'),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (!mounted || source == null) return;

    setState(() => _pickingPhoto = true);
    try {
      final result = await _photoService.pickImage(source);
      if (!mounted) return;
      switch (result.status) {
        case PhotoPickStatus.cancelled:
          return;
        case PhotoPickStatus.denied:
          _showMessage('Permission denied. Allow access to choose a photo.');
          return;
        case PhotoPickStatus.permanentlyDenied:
          await _showPermissionSettingsDialog();
          return;
        case PhotoPickStatus.picked:
          final path = result.path;
          if (path == null) {
            _showMessage('The photo picker returned no image.');
            return;
          }
          await _runSettingAction(
            () => context.read<SettingsNotifier>().saveProfilePhoto(path),
          );
      }
    } finally {
      if (mounted) setState(() => _pickingPhoto = false);
    }
  }

  Future<void> _showPermissionSettingsDialog() async {
    final openSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Photo permission required'),
        content: const Text(
          'Allow photo access in system settings to choose or take a profile photo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (!mounted || openSettings != true) return;
    final opened = await _photoService.openSettings();
    if (!opened && mounted) _showMessage('Could not open system settings.');
  }

  Future<void> _setDarkMode(bool value) => _runSettingAction(
    () => context.read<SettingsNotifier>().setDarkMode(value),
  );

  Future<void> _setFilter(String value) => _runSettingAction(
    () => context.read<SettingsNotifier>().setDefaultFilter(value),
  );

  Future<void> _clearPhoto() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Remove profile photo?'),
        content: const Text('Your saved profile photo will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runSettingAction(
      () => context.read<SettingsNotifier>().clearProfilePhoto(),
    );
  }

  Future<void> _runSettingAction(Future<void> Function() action) async {
    try {
      await action();
    } on FileSystemException catch (error) {
      if (mounted) _showMessage(error.message);
    } on StateError catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    final auth = context.read<AuthNotifier>();
    await auth.signOut();
    if (!mounted) return;
    setState(() => _signingOut = false);
    final error = auth.error;
    if (error != null) {
      _showMessage(_errorMessage(error));
      return;
    }
    await Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  String _errorMessage(ApiException error) {
    if (error is BadResponseException) {
      developer.log(error.message, name: 'api');
    }
    return switch (error) {
      NoConnectionException() => 'You are offline.',
      UnauthorizedException(:final message) => message,
      NotFoundException() => 'This resource is gone — go back and retry.',
      ClientException(:final statusCode, :final message) =>
        'Error $statusCode: $message',
      ServerException(:final statusCode) => 'Server error ($statusCode).',
      BadResponseException() => 'Unexpected server response. Please try again.',
    };
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
