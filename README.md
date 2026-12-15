# Saarthi

**Saarthi** is an offline-first, Android-first on-device AI co-pilot for auto-rickshaw, taxi, and delivery drivers in India, paired with an optional Cloudflare edge backend and municipal/fleet web dashboard.

## Modules

1. **EchoGuard** (`mobile/packages/feature_echoguard`): On-device 16 kHz audio classifier (VAD + 75 Hz high-pass RPM conditioning + 64-bin log-mel spectrograms + LiteRT/TFLite with spectral fallback) detecting early mechanical faults (`normal`, `belt_squeal`, `brake_grind`, `engine_knock`), with personal healthy-engine baselines and 2-window alert hysteresis.
2. **RoadSense** (`mobile/packages/feature_roadsense`): Foreground IMU + GPS + optional privacy-safe camera detector separating potholes from speed breakers, computing road-quality scores, suggesting smoother routes, and syncing coarsened events via WorkManager.
3. **VaaniKhata** (`mobile/packages/feature_vaanikhata`): Multilingual voice ledger (Hindi, Marathi, Kannada, English) with on-device speech recognition, deterministic parser, optional Cloudflare Workers AI fallback (`/v1/parse`, `/v1/summary`), dues tracker, and WhatsApp/SMS reminders.
4. **Cross-Module Intelligence & Services Hub**: Combines rough-road wear, acoustic fault signals, and ledger expenses into true cost per km, maintenance forecasts, partner garage quotes, and credit/insurance readiness scores.

## Repository Layout

- `/mobile` — Flutter (Dart) Android-first app and modular packages (`core_ui`, `core_data`, `ml`, `feature_echoguard`, `feature_roadsense`, `feature_vaanikhata`)
- `/worker` — Cloudflare Worker API (TypeScript, Hono, D1, KV, R2, Workers AI)
- `/dashboard` — Cloudflare Pages web dashboard (React, Vite, Tailwind CSS, Leaflet)
- `/ml-training` — Python YAMNet/TFLite training script & Demo asset generators
- `/docs` — [architecture.md](docs/architecture.md), [api-spec.md](docs/api-spec.md), [privacy-and-safety.md](docs/privacy-and-safety.md), [business-model.md](docs/business-model.md), [demo-script.md](docs/demo-script.md), [pitch-outline.md](docs/pitch-outline.md)
- `/scripts` — Local setup and Cloudflare deploy scripts

## Quick Start

### Automated Windows Setup

```powershell
.\scripts\setup-local.ps1
```

### 1. Cloudflare Worker (`/worker`)

```bash
cd worker
npm install
cp .dev.vars.example .dev.vars
npx wrangler d1 migrations apply saarthi-db --local
npx wrangler d1 execute saarthi-db --local --file=./seeds/seed.sql
npx wrangler dev
```

Run checks:

```bash
cd worker
npm run typecheck
npm test
```

Deploy Worker:

```bash
cd worker
npx wrangler secret put DEVICE_TOKEN_SECRET
npx wrangler d1 migrations apply saarthi-db --remote
npx wrangler deploy
```

### 2. Web Dashboard (`/dashboard`)

```bash
cd dashboard
npm install
cp .env.example .env
npm run dev
```

Deploy to Cloudflare Pages:

```bash
cd dashboard
VITE_API_BASE_URL=https://<your-worker>.workers.dev npm run build
npx wrangler pages deploy dist --project-name saarthi-dashboard
```

### 3. Flutter Mobile App (`/mobile`)

```bash
cd mobile
flutter pub get
flutter analyze
flutter build apk --debug
flutter run --dart-define=SAARTHI_API_BASE_URL=http://10.0.2.2:8787
```

Run pure-Dart unit test suites:

```bash
cd mobile/packages/core_data && dart test test/cross_module_insights_test.dart
cd mobile/packages/ml && dart test
cd mobile/packages/feature_vaanikhata && dart test
```

## Privacy & Safety

See [docs/privacy-and-safety.md](docs/privacy-and-safety.md) for consent defaults, ~110 m location coarsening, zero-retention camera processing, and driving-speed UI locks (`> 10 km/h`).
