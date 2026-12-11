import 'package:material_ui/material_ui.dart';

class StaleBanner extends StatelessWidget {
  const StaleBanner({super.key, this.savedAt});

  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final saved = savedAt;
    return Material(
      color: Theme.of(context).colorScheme.tertiaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            Icon(
              Icons.cloud_off_outlined,
              color: Theme.of(context).colorScheme.onTertiaryContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                saved == null
                    ? 'Offline — showing the last saved catalogue.'
                    : 'Offline — showing the catalogue saved ${_age(saved)}.',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onTertiaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _age(DateTime timestamp) {
    final duration = DateTime.now().toUtc().difference(timestamp.toUtc());
    if (duration.inMinutes < 1) return 'just now';
    if (duration.inHours < 1) return '${duration.inMinutes} min ago';
    if (duration.inDays < 1) return '${duration.inHours} h ago';
    return '${duration.inDays} d ago';
  }
}
