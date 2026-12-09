# Travel Planner

A Flutter travel planner with a live REST Countries v5 catalogue and a hosted
MockAPI trip collection. It includes offline catalogue caching, local sign-in
for the lab demo, persistent settings, and profile photos.

## Run

From the `travelapp/` directory:

```powershell
flutter pub get
flutter run --dart-define=USE_FAKES=true
```

The fake mode is deterministic and needs no network. To run against the live
services, create the ignored `env/live.local.json` from
`env/live.example.json`, enter the REST Countries key locally, then run:

```powershell
flutter run --dart-define-from-file=env/live.local.json
```

Do not commit `env/live.local.json`. A key compiled into a mobile application
can be extracted; use a restricted lab key and a backend proxy for production.
The sign-in flow is local to this lab and is not backed by a live authentication
service.

## Screenshots

Add the two in-app screenshots here:

| File | Capture |
|---|---|
| `docs/screenshots/catalogue.png` | Loaded country catalogue with live data |
| `docs/screenshots/my-trips.png` | Trip collection populated from MockAPI |

## Architecture

1. `lib/main.dart` loads settings and composes repositories, notifiers, and routes.
2. `lib/core/api/` owns HTTPS requests, Bearer headers, timeouts, decoding, and API errors.
3. Each feature has its own models, repository contract, HTTP/fake implementations, notifier, and screens.
4. The catalogue repository adapts REST Countries v5 data and caches the last successful list for offline use.
5. Settings use `shared_preferences`; the token uses secure storage; profile photos are copied to application documents.

## Checks

Last recorded local checks:

- `flutter analyze` — no issues.
- `dart format --set-exit-if-changed .` — no changes required.
- `flutter test` — 35 tests passed. Confirm the full run remains under the lab's 10-second limit.
- `bash tool/check_layers.sh` — passed.

## Team

| Name | Main ownership |
|---|---|
| Maxim | API client, catalogue, app shell, settings |
| Ratislav | Authentication, collection, storage |

See `TEAM.md` for the complete owner/reviewer map and contribution record.

## Decisions

- The catalogue uses REST Countries v5 because it provides nested country data and server-side search. — Maxim
- The trip collection uses the hosted MockAPI `trips` resource so it is reachable from the emulator and phone. — Maxim
- HTTP requests go through `ApiClient` so timeouts, decoding, and status mapping stay consistent. — Maxim
- `USE_FAKES=true` selects deterministic repositories for offline demos and tests. — Maxim
- The catalogue caches its last successful response so offline browsing can show stale data honestly. — Maxim
- Trip records use immutable models with parsed dates and a derived duration. — Ratislav
- The session token is stored in `flutter_secure_storage`, not preferences. — Ratislav
- Dark mode and the collection filter use `shared_preferences` so they survive restarts. — Maxim
- Profile photos are copied into application documents rather than kept in temporary storage. — Maxim
- MockAPI is a CRUD demo backend, not an authentication provider; sign-in remains local for this lab. — Ratislav
re submission.