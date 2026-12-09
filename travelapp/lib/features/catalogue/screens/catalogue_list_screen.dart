import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:travelapp/core/api/api_exception.dart';
import 'package:travelapp/core/widgets/empty_view.dart';
import 'package:travelapp/core/widgets/error_view.dart';
import 'package:travelapp/core/widgets/loading_view.dart';
import 'package:travelapp/features/catalogue/models/country.dart';
import 'package:travelapp/features/catalogue/screens/country_detail_screen.dart';
import 'package:travelapp/features/catalogue/state/catalogue_notifier.dart';
import 'package:travelapp/features/catalogue/widgets/country_card.dart';
import 'package:travelapp/features/catalogue/widgets/stale_banner.dart';

class CatalogueListScreen extends StatefulWidget {
  const CatalogueListScreen({super.key});

  @override
  State<CatalogueListScreen> createState() => _CatalogueListScreenState();
}

class _CatalogueListScreenState extends State<CatalogueListScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(context.read<CatalogueNotifier>().loadCountries());
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<CatalogueNotifier>();
    return Scaffold(
      appBar: AppBar(title: const Text('Explore countries')),
      body: Column(
        children: [
          _searchField(),
          if (notifier.isStale) StaleBanner(savedAt: notifier.savedAt),
          if (notifier.loading && notifier.countries.isNotEmpty)
            const LinearProgressIndicator(),
          Expanded(child: _content(notifier)),
        ],
      ),
    );
  }

  Widget _searchField() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onSubmitted: (value) => unawaited(_search(value)),
      onChanged: _scheduleSearch,
      decoration: InputDecoration(
        hintText: 'Search countries',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          tooltip: 'Clear search',
          onPressed: () {
            _searchController.clear();
            unawaited(_search(''));
          },
          icon: const Icon(Icons.close),
        ),
        border: const OutlineInputBorder(),
      ),
    ),
  );

  void _scheduleSearch(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => unawaited(_search(value)),
    );
  }

  Future<void> _search(String value) {
    _debounce?.cancel();
    return context.read<CatalogueNotifier>().loadCountries(search: value);
  }

  Widget _content(CatalogueNotifier notifier) {
    if (notifier.loading && notifier.countries.isEmpty) {
      return const LoadingView(message: 'Loading countries...');
    }
    final error = notifier.error;
    if (error != null && notifier.countries.isEmpty) {
      return ErrorView(
        message: _errorMessage(error),
        onRetry: () => unawaited(
          context.read<CatalogueNotifier>().loadCountries(
            search: notifier.query,
          ),
        ),
      );
    }
    if (notifier.countries.isEmpty) {
      return EmptyView(
        message: 'No countries match your search.',
        actionLabel: 'Clear search',
        onAction: () {
          _searchController.clear();
          unawaited(context.read<CatalogueNotifier>().loadCountries());
        },
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) => RefreshIndicator(
        onRefresh: () => context.read<CatalogueNotifier>().loadCountries(
          search: notifier.query,
        ),
        child: constraints.maxWidth >= 600
            ? _grid(notifier.countries)
            : _list(notifier.countries),
      ),
    );
  }

  Widget _list(List<Country> countries) => ListView.separated(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
    itemCount: countries.length,
    separatorBuilder: (context, index) => const SizedBox(height: 8),
    itemBuilder: (context, index) => _card(countries[index]),
  );

  Widget _grid(List<Country> countries) => GridView.builder(
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(16),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 440,
      mainAxisExtent: 94,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
    ),
    itemCount: countries.length,
    itemBuilder: (context, index) => _card(countries[index]),
  );

  Widget _card(Country country) => CountryCard(
    country: country,
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CountryDetailScreen(country: country),
      ),
    ),
  );

  String _errorMessage(ApiException error) => switch (error) {
    NoConnectionException() =>
      'You are offline and no saved catalogue is available.',
    UnauthorizedException() => 'Your session has expired.',
    NotFoundException() => 'The country catalogue was not found.',
    ClientException(:final statusCode, :final message) =>
      'Request failed ($statusCode): $message',
    ServerException(:final statusCode) => 'Server error ($statusCode).',
    BadResponseException(:final message) => 'Invalid server response: $message',
  };
}
