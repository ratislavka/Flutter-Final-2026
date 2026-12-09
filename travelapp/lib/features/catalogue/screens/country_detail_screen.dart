import 'package:material_ui/material_ui.dart';
import 'package:travelapp/features/catalogue/models/country.dart';
import 'package:url_launcher/url_launcher.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final flagUrl = country.flags.png;
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (flagUrl != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                flagUrl,
                height: 200,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const SizedBox(
                  height: 80,
                  child: Icon(Icons.flag, size: 48),
                ),
              ),
            ),
          const SizedBox(height: 20),
          Text(
            country.name.official,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          _fact(context, 'Region', country.region),
          _fact(context, 'Subregion', country.subregion ?? 'Not available'),
          _fact(
            context,
            'Capital',
            country.capital.join(', ').ifEmpty('Not available'),
          ),
          _fact(context, 'Population', _formatPopulation(country.population)),
          _fact(
            context,
            'Area',
            country.area == null
                ? 'Not available'
                : '${country.area!.toStringAsFixed(0)} km²',
          ),
          _fact(
            context,
            'Languages',
            country.languages.values.join(', ').ifEmpty('Not available'),
          ),
          if (country.flags.alt case final alt? when alt.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(alt, style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 24),
          if (country.maps.googleMaps case final link? when link.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _openLink(context, link),
              icon: const Icon(Icons.open_in_new),
              label: const Text('Open in Google Maps'),
            ),
          if (country.maps.openStreetMaps case final link? when link.isNotEmpty)
            OutlinedButton.icon(
              onPressed: () => _openLink(context, link),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Open in OpenStreetMap'),
            ),
        ],
      ),
    );
  }

  Widget _fact(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );

  String _formatPopulation(int population) => population
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');

  Future<void> _openLink(BuildContext context, String value) async {
    final uri = Uri.tryParse(value);
    if (uri == null || uri.scheme != 'https') {
      _showLaunchError(context);
      return;
    }
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) _showLaunchError(context);
  }

  void _showLaunchError(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open this map link.')),
    );
  }
}

extension on String {
  String ifEmpty(String fallback) => isEmpty ? fallback : this;
}
