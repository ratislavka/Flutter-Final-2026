# Lab 2 Team Contract

## Backend choice

- **Catalogue:** REST Countries v5, `https://api.restcountries.com/countries/v5`.
- **Collection:** MockAPI.io, resource base
  `https://6b198c12024dcaf4a4c26239.mockapi.io/api/v1`; the app uses `/trips`.
- The REST Countries API key is supplied through the ignored local
  `env/live.local.json`; never paste it into this file or commit it.

## Owners and reviewers

| Area | Owner | Reviewer |
|---|---|---|
| `lib/core/api/` | Maxim | Ratislav |
| `lib/core/storage/` | Ratislav | Maxim |
| `lib/core/` app composition, routes, environment, theme, shared widgets | Maxim | Ratislav |
| `lib/features/catalogue/` | Maxim | Ratislav |
| `lib/features/collection/` | Ratislav | Maxim |
| `lib/features/auth/` | Ratislav | Maxim |
| `lib/features/settings/` | Maxim (coordinated with Ratislav) | Ratislav |
| `test/core/api/`, `test/features/catalogue/`, `test/features/settings/` | Maxim | Ratislav |
| `test/core/storage/`, `test/features/auth/`, `test/features/collection/` | Ratislav | Maxim |
| `PROPOSAL.md`, `docs/decisions.md`, `CHANGELOG.md`, `README.md` | Ratislav | Maxim |
| Release and final submission | Maxim and Ratislav; Maxim coordinates | Each reviews the other's changes |

## Workflow

- Feature branches use `feature/<name>`; maintenance branches use `chore/<name>`.
- Each feature is submitted as a pull request and reviewed by the other teammate.
- A pull request is merged only after the reviewer approves it and leaves at least
  one substantive comment.
- Before merge, run formatting, `flutter analyze`, `flutter test`, and
  `bash tool/check_layers.sh`.

## Decisions

1. REST Countries v5 is the public read-only catalogue API. — Maxim
2. MockAPI.io hosts the trip CRUD resource so both emulator and phone can reach it. — Maxim
3. `ApiClient` centralizes HTTPS, timeouts, Bearer headers, decoding, and typed errors. — Maxim
4. `USE_FAKES=true` selects deterministic repositories for offline defence and tests. — Maxim
5. The trip repository owns the MockAPI wire format; screens never make HTTP calls. — Ratislav
6. Secure session tokens belong in `flutter_secure_storage`, not `shared_preferences`. — Ratislav
7. Dark mode and the default trip filter belong in `shared_preferences`. — Maxim
8. The catalogue cache stores the last good response in application documents for offline fallback. — Maxim
9. Profile photos are copied to application documents so they survive restarts. — Maxim
10. MockAPI does not authenticate users; the lab sign-in remains local and is not production authentication. — Ratislav

## API Evidence

- `docs/postman/restcountries-v5.png` — successful catalogue response and status.
- `docs/postman/mockapi-trips-get.png` — collection response.
- `docs/postman/mockapi-trips-post.png` — create response and generated ID.
- `docs/postman/mockapi-trips-put.png` — update response.
- `docs/postman/mockapi-trips-delete.png` — successful delete response.
