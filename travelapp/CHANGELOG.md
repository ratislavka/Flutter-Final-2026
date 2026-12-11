# Changelog

## [1.1.0] — Final Project Extensions

- Added `PROPOSAL.md`, `docs/decisions.md` (12 decisions with rejected alternatives), and updated `TEAM.md` and `README.md`.
- Added `TripWithCountry` join model, `TripDetailScreen` composing catalogue country facts inside each trip, and "Plan trip" action from `CountryDetailScreen`.
- Enforced HTTP `401` session expiration redirecting back to `LoginScreen`, `F10` error messages with `log()` on `BadResponseException`, and inline collection refresh error banners.
- Added 600 px `LayoutBuilder` responsiveness on `CollectionListScreen` and `TripDetailScreen`, large-font-scaled grid extents, and photo removal confirmation dialogs.
- Enabled `unawaited_futures` and `avoid_print` lints, removed unguarded `!` assertions, and expanded test coverage to 45 offline tests (including auth gate, settings, and trip detail widget tests).
- App icon & splash.

## [1.0.3] — First GitHub Release

- Added the REST Countries v5 catalogue, API-side search, pagination, and offline cache fallback.
- Connected the trip collection to MockAPI CRUD.
- Added the shared app shell, settings, profile-photo flow, and About screen.
- Added API, repository, model, notifier, and widget tests.
