import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/screens/trip_form_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';

/// Displays all details and actions for a single saved [Trip].
class TripDetailScreen extends StatelessWidget {
  /// Initial trip passed when navigating to this detail view.
  final Trip trip;

  /// Creates a [TripDetailScreen].
  const TripDetailScreen({super.key, required this.trip});

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CollectionNotifier>();
    final currentTrip = _findCurrentTrip(notifier.items);
    final deleting = notifier.isDeleting(currentTrip.id);

    return Scaffold(
      appBar: AppBar(
        title: Text(currentTrip.country),
        actions: <Widget>[
          IconButton(
            onPressed: deleting
                ? null
                : () => unawaited(_editTrip(context, currentTrip)),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit trip',
          ),
        ],
      ),
      body: _buildContent(context, currentTrip, deleting),
    );
  }

  Trip _findCurrentTrip(List<Trip> items) {
    for (final item in items) {
      if (item.id == trip.id) {
        return item;
      }
    }
    return trip;
  }

  Widget _buildContent(BuildContext context, Trip current, bool deleting) {
    final notes = current.notes;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        _infoTile('Country', current.country),
        _infoTile('Status', current.status.label),
        _infoTile(
          'Dates',
          '${_fmt(current.startDate)} to ${_fmt(current.endDate)}',
        ),
        _infoTile('Duration', '${current.durationDays} days'),
        _infoTile('Days until departure', '${current.daysLeft()} days'),
        _infoTile('Budget', '\$${current.budget.toStringAsFixed(2)}'),
        _infoTile('Rating', '${current.rating} / 5'),
        if (notes != null && notes.isNotEmpty) _infoTile('Notes', notes),
        const SizedBox(height: 24),
        FilledButton.tonalIcon(
          onPressed: deleting
              ? null
              : () => unawaited(_deleteTrip(context, current)),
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
    );
  }

  Widget _infoTile(String label, String value) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
    );
  }

  String _fmt(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _editTrip(BuildContext context, Trip current) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(initialTrip: current),
      ),
    );
    if (!context.mounted || saved == null) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Updated trip to ${saved.country}')));
  }

  Future<void> _deleteTrip(BuildContext context, Trip current) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Remove your trip to ${current.country}?'),
        actions: <Widget>[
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
    if (confirmed != true || !context.mounted) {
      return;
    }
    final error = await context.read<CollectionNotifier>().deleteTrip(
      current.id,
    );
    if (!context.mounted) {
      return;
    }
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorMessage(error))));
      return;
    }
    Navigator.of(context).pop();
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() => 'No connection. Could not delete trip.',
    UnauthorizedException() => 'Session expired. Please sign in again.',
    NotFoundException() => 'Trip was already removed on the server.',
    ClientException(:final statusCode, :final message) =>
      'Request error ($statusCode): $message',
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Try again later.',
    BadResponseException(:final message) => 'Invalid response: $message',
  };
}
