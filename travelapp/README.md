# Travel Planner

A leisure traveler explores live country facts with offline fallback, plans personal trips with dates and budgets, and reviews each trip alongside its destination details.

## Screenshots & Demo

| Catalogue | My Trips |
|---|---|
| ![Catalogue screen](docs/screenshots/catalogue.png) | ![My Trips screen](docs/screenshots/my-trips.png) |

Additional captures still to be added from a release build / device run (F17–F18):
- `docs/screenshots/trip-detail.png` — Composed trip + country detail screen
- `docs/screenshot_about_release.png` — Release build About screen (`1.1.0 (5)`, `release`, `prod`, host)
- `docs/demo-flow.mp4` (or link) — Two-minute screen recording of the main flow

## Run & Build

From the `travelapp/` directory:

```bash
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

Fake mode is deterministic and needs no network. To run against the live services, copy `env/live.example.json` to an ignored `env/live.local.json`, enter your `REST_COUNTRIES_API_KEY`, and run:

```bash
flutter run --dart-define-from-file=env/live.local.json
```

To build the obfuscated split release APK with archived debug symbols:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=symbols/1.1.0+5 --dart-define-from-file=env/prod.json
```

## Architecture

1. `lib/main.dart` loads `SharedPreferences` and `SecureStore` before `runApp` and wires fake or HTTP repositories based on `Env.useFakes`.
2. `lib/core/api/` owns HTTPS requests, Bearer headers, 10-second timeouts, JSON decoding, and the sealed `ApiException` hierarchy.
3. Each feature (`auth`, `catalogue`, `collection`, `settings`) owns its immutable models, repository contract (`Http`/`Fake`), `ChangeNotifier`, and screens.
4. `HttpCountryRepository` parses nested REST Countries v5 data and caches the last good list in application documents; `TripWithCountry` joins trips with countries.
5. Theme and default filter persist in `shared_preferences`, session tokens persist in `flutter_secure_storage`, and profile photos persist in application documents.

## Checks & Test Count

**45 tests passing** offline in ~8 seconds:

```text
$ flutter analyze
Analyzing travelapp...
No issues found! (ran in 1.6s)

$ dart format --output=none --set-exit-if-changed .
Formatted 65 files (0 changed) in 0.12 seconds.

$ flutter test
00:08 +45: All tests passed!

$ bash tool/check_layers.sh
(no output — exit code 0)
```

## Team

| Name | Main ownership | Links |
|---|---|---|
| Maxim | API client, catalogue, app shell, settings, release coordination | — |
| Ratislav | Authentication, trip collection, `TripWithCountry` join, storage, docs | [CV](https://canva.link/8r35063rpoa3j2v) |

See [Proposal](PROPOSAL.md), [TEAM.md](TEAM.md), [Decisions](docs/decisions.md), and [CHANGELOG.md](CHANGELOG.md).

## Pre-Release Checklist

- [x] Reverse-domain `applicationId` (`com.lab.travelapp`) and `minSdk`/`versionCode`/`versionName` from `flutter.*` (`android/app/build.gradle.kts`), bumped to `1.1.0+5` (`pubspec.yaml`).
- [x] Release signing configured via `key.properties` (`android/app/build.gradle.kts`) with `key.properties` and `*.jks` excluded in `.gitignore`.
- [x] `lib/core/env.dart` is the only file using `fromEnvironment` (verified by `tool/check_layers.sh`), with `env/prod.json` present.
- [x] `AboutScreen` renders version, build mode, `Env.name`, `Env.host`, and open-source licences (`lib/features/settings/screens/about_screen.dart`).
- [x] App name (`Travel Planner`), `INTERNET`, `CAMERA`, and media permissions declared in `AndroidManifest.xml` with iOS usage strings in `Info.plist`.
- [x] `flutter analyze` passes with 0 issues (`flutter_lints`, `unawaited_futures`, `avoid_print`).
- [x] `dart format --output=none --set-exit-if-changed .` passes with 0 changes across 65 files.
- [x] `bash tool/check_layers.sh` passes with empty output.
- [x] `flutter test` passes all 45 tests offline in ~8 seconds (unit, notifier, repository, and widget tests per feature + auth gate).
- [x] `docs/packages.md` contains one-sentence verdicts for all packages and `pubspec.lock` is committed.
- [x] `PROPOSAL.md`, `TEAM.md`, `docs/decisions.md` (12 decisions with rejected alternatives), `CHANGELOG.md`, and Postman captures (`docs/postman/`) are committed.
- [x] Prior release APK archived at `releases/1.0.3+4/app-arm64-v8a-release.apk` (tagged `v1.0.3+4`).
- [ ] Build `1.1.0+5` arm64 release APK with `--obfuscate --split-debug-info`, archive symbols, publish `v1.1.0` GitHub Release alongside `v1.0.0`, and install over mobile data on a real phone.
- [ ] Capture `docs/screenshots/trip-detail.png`, `docs/screenshot_about_release.png`, the 2-minute demo recording in `docs/`, `docs/trace.md`, and adaptive icon / Android 12 splash resources.
