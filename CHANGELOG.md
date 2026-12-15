# Changelog

## [0.2.0] - Milestone 2 (VaaniKhata End-to-End)

### Added
- Implemented Cloudflare Worker `POST /v1/parse` and `POST /v1/summary` endpoints with Zod validation, Workers AI integration, and deterministic offline-safe fallbacks.
- Added atomic ledger + udhaar balance transactions and reactive summary streams in `core_data`.
- Implemented `VaaniParser` (Hindi, Marathi, Kannada, English keywords + number words), swappable `SpeechEngine` (`AndroidSpeechEngine` via `speech_to_text`), Demo Mode sample utterances, one-tap confirm/edit drafts, dues tracker, and WhatsApp/SMS reminder launcher.
- Wired Home Cockpit cards to live `VaaniKhata` summary streams.

## [0.1.0] - Milestone 1 (Foundation)

### Added
- Initialized monorepo structure (`/mobile`, `/worker`, `/dashboard`, `/ml-training`, `/docs`).
- Added GitHub Actions CI workflow covering Flutter tests/analyze and Worker tests/typecheck.
- Scaffolded Cloudflare Worker (`/worker`) with Hono, Zod, D1 migrations (`devices`, `road_events`, `road_segments`, `vehicles`, `health_reports`, `ledger_summaries`), KV rate-limit middleware, anonymous device auth, and Vitest suite.
- Scaffolded Flutter Android-first application (`/mobile`) with modular local packages (`core_ui`, `core_data`, `ml`, `feature_echoguard`, `feature_roadsense`, `feature_vaanikhata`), Material 3 glanceable theme, `go_router` navigation, Drift SQLite schema, consent onboarding, Home Cockpit skeleton, and hidden Perf screen.
