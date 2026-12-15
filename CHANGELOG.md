# Changelog

## [0.6.0] - Milestone 6 (Hardening, Docs & Presentation Readiness)

### Added
- Added TalkBack `Semantics` labels to `GlanceCard` and `VoiceActionButton`, global `vehicleSpeedKmhProvider` driving-speed lock (`> 10 km/h`) in `VaaniKhataScreen`, and stationary battery throttling (`< 2 km/h`) in `ForegroundSensingService`.
- Completed documentation suite under `/docs` (`architecture.md`, `api-spec.md`, `privacy-and-safety.md`, `business-model.md`, `demo-script.md`, `pitch-outline.md`).
- Added `scripts/setup-local.ps1` and `scripts/deploy-cloudflare.sh` and updated `README.md` and `LICENSES.md`.

## [0.5.0] - Milestone 5 (Cross-Module Insights, Business Hub & Demo Mode)

### Added
- Implemented pure-Dart `CrossModuleInsightsCalculator` combining RoadSense wear, EchoGuard fault signals, and VaaniKhata expenses into combined wear score, true cost per km, maintenance forecast, and readiness score.
- Added `ServicesHubScreen` (`/hub`) with EchoGuard-triggered partner garage parts quotes and credit/insurance readiness tiers.
- Upgraded `PerfScreen` with target gauges (`< 100 ms` inference, `< 2000 ms` cold start, RSS memory, `battery_plus` level) and JSON export.
- Added unified `DemoRunner` executing RoadSense CSV, VaaniKhata utterances, and EchoGuard WAVs through the production pipelines.

## [0.4.0] - Milestone 4 (RoadSense, Aggregation & Dashboard)

### Added
- Implemented Cloudflare Worker `POST /v1/events/road`, `GET /v1/roadmap`, `POST /v1/fleet/vehicles`, and `GET /v1/fleet/health` with D1 segment aggregation and Vitest coverage.
- Built Cloudflare Pages dashboard (`/dashboard`) using React, Vite, Tailwind CSS, and Leaflet with road-health heatmap, worst segments list, CSV export, and fleet maintenance monitor.
- Implemented `RoadSenseClassifier` (IMU + GPS pothole vs. speed-breaker detection + coordinate coarsening) and bundled `demo_bumpy_road.csv` 50 Hz sensor trace.
- Implemented RoadSense foreground sensing, optional privacy-safe camera pothole heuristic (zero frame/PII retention), WorkManager sync, smoother-route suggestions, and Home Cockpit integration.

## [0.3.0] - Milestone 3 (EchoGuard End-to-End)

### Added
- Added `/ml-training/echoguard` YAMNet transfer-learning & quantized TFLite export pipeline plus 4 bundled 16 kHz PCM Demo WAV clips.
- Implemented Cloudflare Worker `POST /v1/audio-sample` consent-gated R2 upload endpoint and Vitest coverage.
- Implemented pure-Dart 16 kHz audio DSP (WAV/PCM decoding, VAD, 75 Hz high-pass RPM conditioning, 64-bin log-mel FFT), LiteRT/TFLite runner with NNAPI/GPU/CPU delegate fallback, spectral classifier fallback, and 2-window hysteresis in `ml`.
- Implemented EchoGuard mic capture, personal healthy-engine baseline storage, continuous 2-window monitoring, optional R2 sample upload, and Home Cockpit wiring.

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
