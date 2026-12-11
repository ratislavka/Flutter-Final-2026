# Final Project Proposal — Travel Planner

## The User and the Sentence
"A leisure traveler explores live country facts with offline fallback, plans personal trips with dates and budgets, and reviews each trip alongside its destination details."

## Features
- **`auth`** (Owner: **Ratislav**, Reviewer: **Maxim**) — Session-gated local login storing an opaque token in `flutter_secure_storage`, restoring signed-in state on launch, and redirecting back to login on sign-out or HTTP `401`.
- **`catalogue`** (Owner: **Maxim**, Reviewer: **Ratislav**) — Public REST Countries v5 destination browser with debounced API-side search, paginated fetching, responsive list/grid layout, offline JSON file cache with age banner, and external map links.
- **`collection`** (Owner: **Ratislav**, Reviewer: **Maxim**) — MockAPI `/trips` CRUD planner with create/edit form validation, duplicate-date conflict protection, joined `TripWithCountry` destination detail view, and a live count badge using `select`.
- **`settings`** (Owner: **Maxim**, Reviewer: **Ratislav**) — Persistent dark mode and default trip filter in `shared_preferences`, permission-gated profile photo saved in application documents, and About screen with build metadata and licences.

## Screens
1. **Login (`LoginScreen`)** — Onboarding summary and email/password form; shows validation errors, disabled in-flight button, and typed server/session messages.
2. **Explore Countries (`CatalogueListScreen`)** — Debounced API search, 600 px adaptive list/grid, pull-to-refresh, offline stale banner with cache age, and loading/error/empty/data states.
3. **Country Detail (`CountryDetailScreen`)** — Renders nested name, flag, and maps models, shows saved trip count, launches HTTPS map links, and opens the trip form prefilled for that country.
4. **My Trips (`CollectionListScreen`)** — Persisted default status filter, 600 px adaptive list/grid, pull-to-refresh, confirmation dialog on delete, inline offline error banner, and loading/error/empty/data states.
5. **Trip Detail (`TripDetailScreen`)** — Composes a `Trip` with its joined `Country` via `TripWithCountry`, switches layout at 600 px, and supports editing, deleting (with confirmation), and map links.
6. **Trip Form (`TripFormScreen`)** — Single create/edit screen with field validators, `showDatePicker` read-only fields, `DropdownButtonFormField<TripStatus>`, keyboard handling, and dirty-form `PopScope`.
7. **Settings (`SettingsScreen`)** — Dark mode switch, default trip filter dropdown, camera/gallery permission flow with permanent-denial settings dialog, photo removal confirmation, and sign-out.
8. **About (`AboutScreen`)** — Displays version and build number from `package_info_plus`, build mode, `Env.name`, `Env.host`, and open-source licences.

## Data
- **Public Catalogue API:** REST Countries v5 (`https://api.restcountries.com/countries/v5`) returning paginated JSON (`data.objects`, `meta`) with nested `names`, `flag`, and `links` objects (`Country`, `CountryName`, `CountryFlags`, `CountryMaps`, `CatalogueResult`).
- **CRUD Backend:** MockAPI.io (`https://6b198c12024dcaf4a4c26239.mockapi.io/api/v1/trips`) storing `Trip(id, country, startDate, endDate, budget, notes?, rating, status)`.
- **Joined Model:** `TripWithCountry(trip, country?)` matching each `Trip` to its `Country` by country name/code and computing `costPerDay`.

## Storage and Device
- **Secure Storage (`flutter_secure_storage`):** Auth session token (`auth_token`), read only by `ApiClient` and deleted on sign-out or `401`.
- **Preferences (`shared_preferences`):** `settings.dark_mode`, `settings.default_filter`, and `settings.profile_photo_path`, read before `runApp` to prevent theme flash.
- **File Cache (`path_provider` documents):** `countries.json` storing `{savedAt, data}` for offline fallback with cache age.
- **Device Feature:** Profile photo capture/selection via `image_picker` behind `permission_handler`, copied permanently into application documents.

## Split
- **Maxim (`catalogue`, `core/api`, `settings`, shared shell/widgets):** Owns `ApiClient`, `ApiException`, `Env`, `AppShell`, `LoadingView`/`ErrorView`/`EmptyView`, `Country` models/repository/notifier/screens, `SettingsNotifier`, `SettingsScreen`, `AboutScreen`, and their tests; reviews `auth`, `collection`, and `core/storage`.
- **Ratislav (`collection`, `auth`, `core/storage`, release docs):** Owns `SecureStore`, `JsonFileCache`, `Trip`, `TripWithCountry`, `TripRepository`, `CollectionNotifier`, `CollectionListScreen`, `TripDetailScreen`, `TripFormScreen`, `AuthRepository`, `AuthNotifier`, `LoginScreen`, `CHANGELOG.md`, `PROPOSAL.md`, and their tests; reviews `catalogue`, `core/api`, and `settings`.

## Risks
1. **REST Countries v5 key or network unavailability during demo/defence:** Mitigated by caching the last good catalogue response in `getApplicationDocumentsDirectory()` with an age banner and supporting `--dart-define=USE_FAKES=true` with deterministic fake repositories.
2. **MockAPI does not provide real user authentication:** Mitigated by isolating session management behind `AuthRepository` + `SecureStore` (local session token) and handling HTTP `401` redirects consistently in `AuthNotifier` and screen error handlers.
