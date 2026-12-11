import 'dart:async';
import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/catalogue/models/country.dart';
import 'package:travelapp/features/catalogue/state/catalogue_notifier.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/models/trip_with_country.dart';
import 'package:travelapp/features/collection/screens/trip_form_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:url_launcher/url_launcher.dart';

class TripDetailScreen extends StatelessWidget {
  const TripDetailScreen({super.key, required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    final collection = context.watch<CollectionNotifier>();
    final countries =
        context.watch<CatalogueNotifier?>()?.countries ?? const <Country>[];
    final currentTrip = _findCurrentTrip(collection.items);
    final joined = TripWithCountry.match(currentTrip, countries);
    final deleting = collection.deletingId == currentTrip.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTrip.country),
        actions: [
          IconButton(
            tooltip: 'Edit trip',
            onPressed: deleting
                ? null
                : () => unawaited(_edit(context, currentTrip)),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => constraints.maxWidth >= 600
            ? _wideLayout(context, joined, deleting)
            : _narrowLayout(context, joined, deleting),
      ),
    );
  }

  Trip _findCurrentTrip(List<Trip> items) {
    for (final item in items) {
      if (item.id == trip.id) return item;
    }
    return trip;
  }

  Widget _narrowLayout(
    BuildContext context,
    TripWithCountry joined,
    bool deleting,
  ) => ListView(
    padding: const EdgeInsets.all(16),
    children: [
      _tripCard(context, joined, deleting),
      const SizedBox(height: 16),
      _countryCard(context, joined),
    ],
  );

  Widget _wideLayout(
    BuildContext context,
    TripWithCountry joined,
    bool deleting,
  ) => SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _tripCard(context, joined, deleting)),
        const SizedBox(width: 16),
        Expanded(child: _countryCard(context, joined)),
      ],
    ),
  );

  Widget _tripCard(
    BuildContext context,
    TripWithCountry joined,
    bool deleting,
  ) {
    final current = joined.trip;
    final notes = current.notes;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Trip Plan', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _row(context, 'Status', current.status.label),
            _row(
              context,
              'Dates',
              '${_fmt(current.startDate)} – ${_fmt(current.endDate)}',
            ),
            _row(context, 'Duration', '${current.durationDays} days'),
            _row(
              context,
              'Budget',
              '\$${current.budget.toStringAsFixed(0)} (\$${joined.costPerDay.toStringAsFixed(0)}/day)',
            ),
            _row(context, 'Rating', '${current.rating} / 5'),
            if (notes != null && notes.isNotEmpty)
              _row(context, 'Notes', notes),
            const SizedBox(height: 16),
            FilledButton.tonalIcon(
              onPressed: deleting
                  ? null
                  : () => unawaited(_delete(context, current)),
              icon: deleting
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.delete_outline),
              label: Text(deleting ? 'Deleting...' : 'Delete trip'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _countryCard(BuildContext context, TripWithCountry joined) {
    final country = joined.country;
    final flagUrl = joined.flagUrl;
    final mapUrl = joined.mapUrl;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Destination Guide',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            if (country == null)
              const Text(
                'Country details unavailable until the catalogue loads.',
              )
            else ...[
              if (flagUrl != null && flagUrl.isNotEmpty) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    flagUrl,
                    height: 120,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) =>
                        const SizedBox(height: 60, child: Icon(Icons.flag)),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              _row(context, 'Official name', country.name.official),
              _row(context, 'Region', joined.regionLabel),
              _row(context, 'Capital', joined.capitalLabel),
              _row(context, 'Population', '${country.populationMillions}M'),
              if (mapUrl != null) ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => unawaited(_openMap(context, mapUrl)),
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open in Maps'),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(BuildContext context, String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 108,
          child: Text(label, style: Theme.of(context).textTheme.labelLarge),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _edit(BuildContext context, Trip current) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(initialTrip: current),
      ),
    );
    if (!context.mounted || saved == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Updated trip to ${saved.country}')));
  }

  Future<void> _delete(BuildContext context, Trip current) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Delete your trip to ${current.country}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final err = await context.read<CollectionNotifier>().deleteTrip(current.id);
    if (!context.mounted) return;
    if (err != null) {
      if (err is UnauthorizedException) {
        await _handleUnauthorized(context);
        return;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorMessage(err))));
      return;
    }
    Navigator.of(context).pop();
  }

  Future<void> _handleUnauthorized(BuildContext context) async {
    final auth = context.read<AuthNotifier?>();
    if (auth != null) {
      await auth.expireSession();
    }
    if (!context.mounted) return;
    await Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  Future<void> _openMap(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null || uri.scheme != 'https') return;
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open map link.')));
    }
  }

  String _errorMessage(ApiException error) {
    if (error is BadResponseException) {
      developer.log(error.message, name: 'api');
    }
    return switch (error) {
      NoConnectionException() => 'No internet connection.',
      UnauthorizedException() => 'Session expired. Sign in again.',
      NotFoundException() => 'This trip is gone. Go back and refresh.',
      ClientException(:final statusCode, :final message) =>
        'Error $statusCode: $message',
      ServerException(:final statusCode) => 'Server error ($statusCode).',
      BadResponseException() => 'Unexpected server response. Please try again.',
    };
  }
}
