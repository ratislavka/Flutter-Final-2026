# Travel Planner

A Flutter travel planner with a live REST Countries v5 catalogue and a hosted MockAPI trip collection. It supports offline catalogue caching, local sign-in with secure token storage, persistent settings, and profile photos.

## Screenshots

| Catalogue | My Trips |
|---|---|
| ![Catalogue screen](docs/screenshots/catalogue.png) | ![My Trips screen](docs/screenshots/my-trips.png) |

## Run

From the `travelapp/` directory:

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

Fake mode is deterministic and requires no network. To run against the live services, copy `env/live.example.json` to an ignored `env/live.local.json`, set your `REST_COUNTRIES_API_KEY`, and run:

```bash
flutter run --dart-define-from-file=env/live.local.json
```

For production builds, pass `--dart-define-from-file=env/prod.json`. Never commit `env/live.local.json`; sign-in is local to this lab rather than a live authentication backend.

## Architecture

1. `lib/main.dart` loads `SharedPreferences` and `SecureStore` before `runApp` and wires either fake or HTTP repositories based on `Env.useFakes`.
2. `lib/core/api/` owns HTTPS requests, Bearer headers, 10-second timeouts, JSON decoding, and the sealed `ApiException` hierarchy.
3. Each feature (`auth`, `catalogue`, `collection`, `settings`) holds its own immutable models, abstract repository with `Http`/`Fake` implementations, `ChangeNotifier`, and screens.
4. `HttpCountryRepository` parses nested REST Countries v5 data and caches the last good response in application documents for offline fallback.
5. Theme and filter defaults persist in `shared_preferences`, the session token persists in `flutter_secure_storage`, and profile photos persist in application documents.

## Checks & Test Count

**35 tests passing** offline in ~2 seconds:

```text
$ flutter analyze
Analyzing travelapp...
No issues found! (ran in 1.6s)

$ dart format --output=none --set-exit-if-changed .
Formatted 59 files (0 changed) in 0.12 seconds.

$ flutter test
00:02 +35: All tests passed!

$ bash tool/check_layers.sh
(no output — exit code 0)
```

## Team

| Name | Main ownership | Links |
|---|---|---|
| Maxim | API client, catalogue, app shell, settings, release coordination | — |
| Ratislav | Authentication, trip collection, secure/file storage | [CV](https://canva.link/8r35063rpoa3j2v) |

See [TEAM.md](TEAM.md) for the full owner/reviewer table and workflow contract, and [CHANGELOG.md](CHANGELOG.md) for release notes.

## Decisions

1. The catalogue uses REST Countries v5 because it provides nested country data and server-side search. — Maxim
2. The trip collection uses the hosted MockAPI `trips` resource so it is reachable from the emulator and phone. — Maxim
3. HTTP requests go through `ApiClient` so timeouts, decoding, and status mapping stay consistent. — Maxim
4. `USE_FAKES=true` selects deterministic repositories for offline demos and tests. — Maxim
5. The catalogue caches its last successful response so offline browsing can show stale data honestly. — Maxim
6. Trip records use immutable models with parsed dates and a derived duration. — Ratislav
7. The session token is stored in `flutter_secure_storage`, not preferences. — Ratislav
8. Dark mode and the collection filter use `shared_preferences` so they survive restarts. — Maxim
9. Profile photos are copied into application documents rather than kept in temporary storage. — Maxim
10. MockAPI is a CRUD demo backend, not an authentication provider; sign-in remains local for this lab. — Ratislav

## Pre-Release Checklist

- [x] Reverse-domain `applicationId` (`com.lab.travelapp`) and `minSdk`/`versionCode`/`versionName` from `flutter.*` (`android/app/build.gradle.kts`), version bumped to `1.0.3+4` (`pubspec.yaml`).
- [x] Release signing configured via `key.properties` (`android/app/build.gradle.kts`) with `key.properties` and `*.jks` excluded in `.gitignore`.
- [x] `lib/core/env.dart` is the only file using `fromEnvironment` (verified by `tool/check_layers.sh`), with `env/prod.json` present.
- [x] `AboutScreen` renders version, build mode, `Env.name`, `Env.host`, and open-source licences (`lib/features/settings/screens/about_screen.dart`).
- [x] App name (`Travel Planner`), `INTERNET`, `CAMERA`, and media permissions declared in `AndroidManifest.xml` with iOS usage strings in `ios/Runner/Info.plist`.
- [x] `flutter analyze` passes with 0 issues (`No issues found!`).
- [x] `dart format --output=none --set-exit-if-changed .` passes with 0 changes across 59 files.
- [x] `bash tool/check_layers.sh` passes with empty output.
- [x] `flutter test` runs 35 tests offline in ~2 seconds.
- [x] `docs/packages.md` contains one-sentence verdicts for all packages and `pubspec.lock` is committed.
- [x] `TEAM.md`, `CHANGELOG.md`, Postman captures (`docs/postman/`), and two app screenshots (`docs/screenshots/`) are committed.
- [x] Release arm64 APK archived at `releases/1.0.3+4/app-arm64-v8a-release.apk` and tagged `v1.0.3+4`.
- [ ] `docs/trace.md` annotated crash trace, `keytool -printcert` output in `docs/`, `unawaited_futures` in `analysis_options.yaml`, adaptive icon / Android 12 splash resources, and archived split-debug-info symbols.
- [ ] Two GitHub Releases (`v1.0.0` and `v1.0.1`+) with arm64 APKs verified on GitHub Releases and installed over mobile data on a real device.
