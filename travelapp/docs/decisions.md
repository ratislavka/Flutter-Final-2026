# Architecture & Design Decisions

1. Use REST Countries v5 (`api.restcountries.com/countries/v5`) for the catalogue because it provides nested objects and server-side `/names.common` search; rejected JSONPlaceholder because it lacks real domain nesting and API search. — Maxim
2. Host the `trips` CRUD resource on MockAPI.io so both emulators and physical phones reach it over HTTPS with zero local server setup; rejected `json-server` because it requires LAN IP and debug cleartext config. — Maxim
3. Route all HTTP calls through `ApiClient` to centralize timeouts, HTTPS URI construction, Bearer headers, and status mapping; rejected calling `http.get` inside repositories because it duplicates error handling. — Maxim
4. Gate live vs fake repositories in `main.dart` using `Env.useFakes` (`USE_FAKES=true`) so offline demos and exam defences run deterministically; rejected build-time mocks inside `Fake*` constructors because production code would leak test branches. — Maxim
5. Cache the last successful unfiltered country list in `getApplicationDocumentsDirectory()` with a `savedAt` timestamp so offline launches show stale data honestly; rejected `getTemporaryDirectory()` because the OS can evict temp files. — Maxim
6. Keep `Trip` and `Country` models immutable with `fromJson`/`toJson` and `num` casts instead of mutable DTOs so `ChangeNotifier` state cannot be mutated in place; rejected `json_serializable` codegen to keep serialization explicit and dependency-free. — Ratislav
7. Join `Trip` and `Country` inside a dedicated `TripWithCountry` model rather than inside `TripDetailScreen.build()` so matching and `costPerDay` logic are unit-tested; rejected storing duplicate country metadata inside MockAPI trips. — Ratislav
8. Store the session token exclusively in `flutter_secure_storage` via `SecureStore` and never read it in UI widgets; rejected `shared_preferences` because preferences are unencrypted on device storage. — Ratislav
9. Persist dark mode, default trip filter, and the copied photo path in `shared_preferences` and load them before `runApp`; rejected async post-launch loading because it flashes the wrong theme on startup. — Maxim
10. Keep sign-in behind `AuthRepository` writing a local session token into `SecureStore` and redirecting on HTTP `401`; rejected embedding hardcoded MockAPI user credentials or skipping the auth gate. — Ratislav
11. Copy picked profile photos into application documents instead of storing the temporary picker path so photos survive app restarts and OS cache cleanup; rejected saving raw `XFile.path` directly. — Maxim
12. Switch `BadResponseException` UI messages to a generic notice while logging the failing field via `dart:developer` `log()` rather than surfacing raw JSON field errors to end users. — Ratislav
