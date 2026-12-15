# Changelog

## [0.1.0] - Milestone 1 (Foundation)

### Added
- Initialized monorepo structure (`/mobile`, `/worker`, `/dashboard`, `/ml-training`, `/docs`).
- Added GitHub Actions CI workflow covering Flutter tests/analyze and Worker tests/typecheck.
- Scaffolded Cloudflare Worker (`/worker`) with Hono, Zod, D1 migrations (`devices`, `road_events`, `road_segments`, `vehicles`, `health_reports`, `ledger_summaries`), KV rate-limit middleware, anonymous device auth, and Vitest suite.
- Scaffolded Flutter Android-first application (`/mobile`) with modular local packages (`core_ui`, `core_data`, `ml`, `feature_echoguard`, `feature_roadsense`, `feature_vaanikhata`), Material 3 glanceable theme, `go_router` navigation, Drift SQLite schema, consent onboarding, Home Cockpit skeleton, and hidden Perf screen.
