import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travelapp/core/api/api_client.dart';
import 'package:travelapp/core/app.dart';
import 'package:travelapp/core/app_routes.dart';
import 'package:travelapp/core/env.dart';
import 'package:travelapp/core/storage/json_file_cache.dart';
import 'package:travelapp/core/storage/secure_store.dart';
import 'package:travelapp/core/widgets/configuration_error_app.dart';
import 'package:travelapp/features/auth/data/auth_repository.dart';
import 'package:travelapp/features/auth/data/http_auth_repository.dart';
import 'package:travelapp/features/auth/state/auth_notifier.dart';
import 'package:travelapp/features/catalogue/data/country_repository.dart';
import 'package:travelapp/features/catalogue/data/fake_country_repository.dart';
import 'package:travelapp/features/catalogue/data/http_country_repository.dart';
import 'package:travelapp/features/catalogue/state/catalogue_notifier.dart';
import 'package:travelapp/features/collection/data/fake_trip_repository.dart';
import 'package:travelapp/features/collection/data/http_trip_repository.dart';
import 'package:travelapp/features/collection/data/trip_repository.dart';
import 'package:travelapp/features/collection/state/collection_notifier.dart';
import 'package:travelapp/features/settings/state/settings_notifier.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (!Env.useFakes && Env.restCountriesApiKey.isEmpty) {
    runApp(
      const ConfigurationErrorApp(
        message:
            'Set REST_COUNTRIES_API_KEY with --dart-define-from-file, or '
            'use USE_FAKES=true for an offline demo.',
      ),
    );
    return;
  }
  if (!Env.useFakes && Env.collectionHost.isEmpty) {
    runApp(
      const ConfigurationErrorApp(
        message:
            'Set COLLECTION_API_HOST to your CRUD API host, or '
            'use USE_FAKES=true for an offline demo.',
      ),
    );
    return;
  }

  final preferences = await SharedPreferences.getInstance();
  final settings = SettingsNotifier(preferences);
  final secureStore = SecureStore();
  final signedIn = await secureStore.hasToken();
  final CountryRepository countryRepository = Env.useFakes
      ? FakeCountryRepository()
      : HttpCountryRepository(
          ApiClient.forHost(
            secureStore: secureStore,
            host: Env.catalogueHost,
            basePath: Env.catalogueBasePath,
            includeBearerToken: false,
            authorizationToken: Env.restCountriesApiKey,
          ),
          JsonFileCache(),
        );
  final TripRepository tripRepository = Env.useFakes
      ? FakeTripRepository()
      : HttpTripRepository(
          ApiClient.forHost(
            secureStore: secureStore,
            host: Env.collectionHost,
            basePath: Env.collectionBasePath,
            includeBearerToken: false,
          ),
        );
  final AuthRepository authRepository = HttpAuthRepository(secureStore);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsNotifier>.value(value: settings),
        ChangeNotifierProvider(
          create: (_) => AuthNotifier(authRepository, authenticated: signedIn),
        ),
        ChangeNotifierProvider(
          create: (_) => CatalogueNotifier(countryRepository),
        ),
        ChangeNotifierProvider(
          create: (_) => CollectionNotifier(tripRepository),
        ),
      ],
      child: TravelApp(
        initialRoute: signedIn ? AppRoutes.catalogue : AppRoutes.login,
      ),
    ),
  );
}
