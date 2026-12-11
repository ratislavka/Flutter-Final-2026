import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/features/catalogue/models/country.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/screens/trip_form_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:url_launcher/url_launcher.dart';

class CountryDetailScreen extends StatelessWidget {
  const CountryDetailScreen({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final tripsCount = _plannedCount(context);
    return Scaffold(
      appBar: AppBar(title: Text(country.name.common)),
      body: _buildBody(context, tripsCount),
    );
  }

  int _plannedCount(BuildContext context) {
    final collection = context.watch<CollectionNotifier?>();
    if (collection == null) return 0;
    final target = country.name.common.trim().toLowerCase();
    return collection.items
        .where((trip) => trip.country.trim().toLowerCase() == target)
        .length;
  }

  Widget _buildBody(BuildContext context, int tripsCount) {
    final flagUrl = country.flags.png;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        if (flagUrl != null) _flagImage(flagUrl),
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
        _fact(context, 'Area', _formatArea(country.area)),
        _fact(
          context,
          'Languages',
          country.languages.values.join(', ').ifEmpty('Not available'),
        ),
        if (tripsCount > 0)
          _fact(context, 'Saved trips', '$tripsCount planned'),
        if (country.flags.alt case final alt? when alt.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(alt, style: Theme.of(context).textTheme.bodySmall),
        ],
        const SizedBox(height: 24),
        ..._buildActions(context),
      ],
    );
  }

  Widget _flagImage(String flagUrl) => ClipRRect(
    borderRadius: BorderRadius.circular(16),
    child: Image.network(
      flagUrl,
      height: 200,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          const SizedBox(height: 80, child: Icon(Icons.flag, size: 48)),
    ),
  );

  List<Widget> _buildActions(BuildContext context) {
    final hasCollection = context.read<CollectionNotifier?>() != null;
    return [
      if (hasCollection) ...[
        FilledButton.icon(
          onPressed: () => unawaited(_planTrip(context)),
          icon: const Icon(Icons.add_location_alt_outlined),
          label: Text('Plan trip to ${country.name.common}'),
        ),
        const SizedBox(height: 12),
      ],
      if (country.maps.googleMaps case final link? when link.isNotEmpty)
        OutlinedButton.icon(
          onPressed: () => unawaited(_openLink(context, link)),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Open in Google Maps'),
        ),
      if (country.maps.openStreetMaps case final link? when link.isNotEmpty)
        OutlinedButton.icon(
          onPressed: () => unawaited(_openLink(context, link)),
          icon: const Icon(Icons.map_outlined),
          label: const Text('Open in OpenStreetMap'),
        ),
    ];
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

  String _formatArea(double? area) => switch (area) {
    final value? => '${value.toStringAsFixed(0)} km²',
    null => 'Not available',
  };

  String _formatPopulation(int population) => population
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => ',');

  Future<void> _planTrip(BuildContext context) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(initialCountry: country.name.common),
      ),
    );
    if (!context.mounted || saved == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Saved trip to ${saved.country}')));
  }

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
