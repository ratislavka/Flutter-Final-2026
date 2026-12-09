import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/widgets/empty_view.dart';
import 'package:travelapp/core/widgets/error_view.dart';
import 'package:travelapp/core/widgets/loading_view.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/screens/trip_detail_screen.dart';
import 'package:travelapp/features/collection/screens/trip_form_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:travelapp/features/collection/widgets/collection_count_badge.dart';
import 'package:travelapp/features/collection/widgets/trip_card.dart';

/// Displays the user's saved trips across loading, error, empty, and data states.
class CollectionListScreen extends StatefulWidget {
  /// Creates a [CollectionListScreen].
  const CollectionListScreen({super.key});

  @override
  State<CollectionListScreen> createState() => _CollectionListScreenState();
}

class _CollectionListScreenState extends State<CollectionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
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
        actions: const <Widget>[
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: CollectionCountBadge(child: Icon(Icons.luggage_outlined)),
          ),
        ],
      ),
      body: _buildBody(notifier),
      floatingActionButton: FloatingActionButton(
        onPressed: () => unawaited(_openCreateForm()),
        tooltip: 'Add trip',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildBody(CollectionNotifier notifier) {
    final error = notifier.error;
    if (notifier.loading && notifier.items.isEmpty) {
      return const LoadingView(message: 'Loading your trips...');
    }
    if (error != null && notifier.items.isEmpty) {
      return ErrorView(
        message: _errorMessage(error),
        onRetry: () =>
            unawaited(context.read<CollectionNotifier>().loadTrips()),
      );
    }
    if (notifier.items.isEmpty) {
      return EmptyView(
        message: 'No trips planned yet. Start by adding your next destination.',
        actionLabel: 'Plan a trip',
        onAction: () => unawaited(_openCreateForm()),
      );
    }
    return _buildTripList(notifier);
  }

  Widget _buildTripList(CollectionNotifier notifier) {
    final trips = notifier.items;
    return RefreshIndicator(
      onRefresh: () =>
          context.read<CollectionNotifier>().loadTrips(force: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: trips.length,
        itemBuilder: (context, index) => _buildTripItem(trips[index], notifier),
      ),
    );
  }

  Widget _buildTripItem(Trip trip, CollectionNotifier notifier) {
    final deleting = notifier.isDeleting(trip.id);
    return Dismissible(
      key: ValueKey<String>(trip.id),
      direction: deleting ? DismissDirection.none : DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        color: Theme.of(context).colorScheme.errorContainer,
        child: Icon(
          Icons.delete_outline,
          color: Theme.of(context).colorScheme.onErrorContainer,
        ),
      ),
      confirmDismiss: (_) => _deleteWithConfirmation(trip),
      child: TripCard(
        trip: trip,
        deleting: deleting,
        onTap: () => unawaited(_openDetail(trip)),
        onEdit: () => unawaited(_openEditForm(trip)),
        onDelete: () => unawaited(_deleteWithConfirmation(trip)),
      ),
    );
  }

  Future<void> _openCreateForm() async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(builder: (_) => const TripFormScreen()),
    );
    if (!mounted || saved == null) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Saved trip to ${saved.country}')));
  }

  Future<void> _openEditForm(Trip trip) async {
    final saved = await Navigator.of(context).push<Trip>(
      MaterialPageRoute<Trip>(
        builder: (_) => TripFormScreen(initialTrip: trip),
      ),
    );
    if (!mounted || saved == null) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Updated trip to ${saved.country}')));
  }

  Future<void> _openDetail(Trip trip) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => TripDetailScreen(trip: trip)),
    );
  }

  Future<bool> _deleteWithConfirmation(Trip trip) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete trip?'),
        content: Text('Remove your trip to ${trip.country}?'),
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
    if (confirmed != true || !mounted) {
      return false;
    }
    final error = await context.read<CollectionNotifier>().deleteTrip(trip.id);
    if (!mounted) {
      return false;
    }
    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorMessage(error))));
      return false;
    }
    return true;
  }

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() =>
      'You appear to be offline. Check your connection and try again.',
    UnauthorizedException() => 'Your session expired. Please sign in again.',
    NotFoundException() => 'That trip could not be found on the server.',
    ClientException(:final statusCode, :final message) =>
      'Request error ($statusCode): $message',
    ServerException(:final statusCode) =>
      'Server error ($statusCode). Please try again shortly.',
    BadResponseException(:final message) =>
      'Unexpected server response: $message',
  };
}
