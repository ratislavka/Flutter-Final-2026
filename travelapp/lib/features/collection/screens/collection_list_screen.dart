import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/widgets/empty_view.dart';
import 'package:travelapp/core/widgets/error_view.dart';
import 'package:travelapp/core/widgets/loading_view.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/screens/trip_form_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:travelapp/features/collection/widgets/collection_count_badge.dart';

class CollectionListScreen extends StatefulWidget {
  const CollectionListScreen({super.key});

  @override
  State<CollectionListScreen> createState() => _CollectionListScreenState();
}

class _CollectionListScreenState extends State<CollectionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final notifier = context.read<CollectionNotifier>();
      if (notifier.items.isEmpty &&
          !notifier.loading &&
          notifier.error == null) {
        unawaited(notifier.loadTrips());
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CollectionNotifier>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Trips'),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CollectionCountBadge(child: Icon(Icons.luggage_outlined)),
          ),
        ],
      ),
      body: _buildBody(notifier),
      floatingActionButton: FloatingActionButton(
        onPressed: () => unawaited(_openForm()),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(CollectionNotifier notifier) {
    final err = notifier.error;
    if (notifier.loading && notifier.items.isEmpty) {
      return const LoadingView(message: 'Loading trips...');
    }
    if (err != null && notifier.items.isEmpty) {
      return ErrorView(
        message: _errorMessage(err),
        onRetry: () =>
            unawaited(context.read<CollectionNotifier>().loadTrips()),
      );
    }
    if (notifier.items.isEmpty) {
      return EmptyView(
        message: 'No trips planned yet.',
        actionLabel: 'Add trip',
        onAction: () => unawaited(_openForm()),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<CollectionNotifier>().loadTrips(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: notifier.items.length,
        itemBuilder: (context, index) =>
            _buildRow(notifier.items[index], notifier),
      ),
    );
  }

  Widget _buildRow(Trip trip, CollectionNotifier notifier) {
    final deleting = notifier.deletingId == trip.id;
    return Dismissible(
      key: ValueKey(trip.id),
      direction: deleting ? DismissDirection.none : DismissDirection.endToStart,
      confirmDismiss: (_) => _confirmDelete(trip),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: ListTile(
          onTap: deleting ? null : () => unawaited(_openForm(trip: trip)),
          title: Text(trip.country),
          subtitle: Text(
            '${trip.durationDays}d · \$${trip.budget.toStringAsFixed(0)} · ${trip.status.label}',
          ),
          trailing: deleting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => unawaited(_confirmDelete(trip)),
                ),
        ),
      ),
    );
  }

  Future<void> _openForm({Trip? trip}) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(initialTrip: trip),
      ),
    );
    if (!mounted || saved == null) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Saved trip to ${saved.country}')));
  }

  Future<bool> _confirmDelete(Trip trip) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Delete your trip to ${trip.country}?'),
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
    if (ok != true || !mounted) return false;
    final err = await context.read<CollectionNotifier>().deleteTrip(trip.id);
    if (!mounted) return false;
    if (err != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorMessage(err))));
      return false;
    }
    return true;
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() => 'No internet connection.',
    UnauthorizedException() => 'Session expired. Sign in again.',
    NotFoundException() => 'Trip not found.',
    ClientException(:final statusCode, :final message) =>
      'Error $statusCode: $message',
    ServerException(:final statusCode) => 'Server error ($statusCode).',
    BadResponseException(:final message) => 'Bad response: $message',
  };
}
