import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:travelapp/core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _packageInfo;

  @override
  void initState() {
    super.initState();
    _packageInfo = PackageInfo.fromPlatform();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: FutureBuilder<PackageInfo>(
      future: _packageInfo,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (snapshot.hasError) {
          return Center(
            child: Text('Could not load app information: ${snapshot.error}'),
          );
        }
        if (info == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Travel Planner',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _detail(
              context,
              'Version',
              '${info.version} (${info.buildNumber})',
            ),
            _detail(context, 'Build mode', _buildMode),
            _detail(context, 'Environment', Env.name),
            _detail(context, 'API host', Env.host),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () => showLicensePage(
                context: context,
                applicationName: info.appName,
                applicationVersion: info.version,
              ),
              icon: const Icon(Icons.article_outlined),
              label: const Text('Open-source licences'),
            ),
          ],
        );
      },
    ),
  );

  String get _buildMode {
    if (kReleaseMode) return 'release';
    if (kProfileMode) return 'profile';
    return 'debug';
  }

  Widget _detail(BuildContext context, String label, String value) =>
      ListTile(title: Text(label), subtitle: Text(value));
}
