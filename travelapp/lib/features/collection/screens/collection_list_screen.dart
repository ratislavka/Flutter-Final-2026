import 'dart:async';
import 'dart:developer' as developer;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/core/widgets/empty_view.dart';
import 'package:travelapp/core/widgets/error_view.dart';
import 'package:travelapp/core/widgets/loading_view.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/collection/models/trip.dart';
import 'package:travelapp/features/collection/screens/trip_detail_screen.dart';
import 'package:travelapp/features/collection/screens/trip_form_screen.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:travelapp/features/collection/widgets/collection_count_badge.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

class CollectionListScreen extends StatefulWidget {
  const CollectionListScreen({super.key});

  @override
  State<CollectionListScreen> createState() => _CollectionListScreenState();
}

class _CollectionListScreenState extends State<CollectionListScreen> {
  bool _redirectingToLogin = false;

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
    final defaultFilter =
        context.watch<SettingsNotifier?>()?.defaultFilter ?? 'all';
    _redirectIfUnauthorized(notifier.error);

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
      body: _buildBody(notifier, defaultFilter),
      floatingActionButton: FloatingActionButton(
        onPressed: () => unawaited(_openForm()),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _redirectIfUnauthorized(ApiException? error) {
    if (error is! UnauthorizedException || _redirectingToLogin) return;
    _redirectingToLogin = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (mounted) await _handleUnauthorized();
    });
  }

  Future<void> _handleUnauthorized() async {
    final auth = context.read<AuthNotifier?>();
    if (auth != null) {
      await auth.expireSession();
    }
    if (!mounted) return;
    await Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.login, (_) => false);
  }

  Widget _buildBody(CollectionNotifier notifier, String defaultFilter) {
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
    final visibleItems = defaultFilter == 'all'
        ? notifier.items
        : notifier.items
              .where((trip) => trip.status.value == defaultFilter)
              .toList();
    if (visibleItems.isEmpty) {
      return _emptyState(notifier.items.isNotEmpty);
    }
    return Column(
      children: [
        if (err != null) _offlineErrorBanner(err),
        Expanded(child: _responsiveContent(visibleItems, notifier)),
      ],
    );
  }

  Widget _emptyState(bool hasTrips) => EmptyView(
    message: hasTrips
        ? 'No trips match the default filter.'
        : 'No trips planned yet.',
    actionLabel: hasTrips ? 'Show all trips' : 'Add trip',
    onAction: hasTrips
        ? () => unawaited(
            context.read<SettingsNotifier>().setDefaultFilter('all'),
          )
        : () => unawaited(_openForm()),
  );

  Widget _offlineErrorBanner(ApiException error) => Material(
    color: Theme.of(context).colorScheme.errorContainer,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              _errorMessage(error),
              style: TextStyle(
                color: Theme.of(context).colorScheme.onErrorContainer,
              ),
            ),
          ),
          TextButton(
            onPressed: () =>
                unawaited(context.read<CollectionNotifier>().loadTrips()),
            child: const Text('Retry'),
          ),
        ],
      ),
    ),
  );

  Widget _responsiveContent(List<Trip> items, CollectionNotifier notifier) =>
      LayoutBuilder(
        builder: (context, constraints) => RefreshIndicator(
          onRefresh: () => context.read<CollectionNotifier>().loadTrips(),
          child: constraints.maxWidth >= 600
              ? _grid(items, notifier)
              : _list(items, notifier),
        ),
      );

  Widget _list(List<Trip> items, CollectionNotifier notifier) =>
      ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: items.length,
        itemBuilder: (context, index) => _buildRow(items[index], notifier),
      );

  Widget _grid(List<Trip> items, CollectionNotifier notifier) {
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final tileHeight = textScale > 1.2 ? 112.0 * textScale : 112.0;
    return GridView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 460,
        mainAxisExtent: tileHeight,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildRow(items[index], notifier),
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
          onTap: deleting ? null : () => unawaited(_openDetail(trip)),
          title: Text(
            trip.country,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${trip.durationDays}d · \$${trip.budget.toStringAsFixed(0)} · ${trip.status.label}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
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

  Future<void> _openDetail(Trip trip) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(builder: (_) => TripDetailScreen(trip: trip)),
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
      if (err is UnauthorizedException) {
        await _handleUnauthorized();
        return false;
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(_errorMessage(err))));
      return false;
    }
    return true;
  }

  String _errorMessage(ApiException error) {
    if (error is BadResponseException) {
      developer.log(error.message, name: 'api');
    }
    return switch (error) {
      NoConnectionException() => 'No internet connection.',
      UnauthorizedException() => 'Session expired. Sign in again.',
      NotFoundException() => 'This trip is gone — go back and refresh.',
      ClientException(:final statusCode, :final message) =>
        'Error $statusCode: $message',
      ServerException(:final statusCode) => 'Server error ($statusCode).',
      BadResponseException() => 'Unexpected server response. Please try again.',
    };
  }
}
