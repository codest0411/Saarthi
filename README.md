# Saarthi

**Saarthi** is an offline-first, Android-first on-device AI co-pilot for auto-rickshaw, taxi, and delivery drivers in India, paired with an optional Cloudflare edge backend and municipal/fleet web dashboard.

## Modules

1. **EchoGuard** (`mobile/packages/feature_echoguard`): On-device 16 kHz audio classifier (log-mel spectrograms + quantized LiteRT/TFLite model) detecting early mechanical faults (`normal`, `belt_squeal`, `brake_grind`, `engine_knock`) with personal healthy-engine baselines.
2. **RoadSense** (`mobile/packages/feature_roadsense`): Foreground IMU (accelerometer/gyroscope) + GPS + optional privacy-safe camera detector for potholes and rough roads, road-quality scoring, and smoother route suggestions.
3. **VaaniKhata** (`mobile/packages/feature_vaanikhata`): Multilingual voice ledger (Hindi, Marathi, Kannada, English) with on-device speech recognition, deterministic parsing, optional Cloudflare Workers AI fallback, dues tracking, and WhatsApp/SMS reminders.
4. **Cross-Module Intelligence**: Combines rough-road wear, acoustic fault signals, and ledger expenses to compute true cost per kilometre, maintenance forecasts, and credit/insurance readiness.

## Repository Layout

- `/mobile` — Flutter (Dart) Android-first app and feature packages (`core_ui`, `core_data`, `ml`, `feature_echoguard`, `feature_roadsense`, `feature_vaanikhata`)
- `/worker` — Cloudflare Worker API (TypeScript, Hono, D1, KV, R2, Workers AI)
- `/dashboard` — Cloudflare Pages web dashboard (React, Vite, Tailwind CSS, Leaflet)
- `/ml-training` — Python training/export scripts for quantized `.tflite` models
- `/docs` — Architecture, API spec, privacy & safety notes, business model, demo & presentation guides

## Quick Start

### 1. Cloudflare Worker (`/worker`)

```bash
cd worker
npm install
cp .dev.vars.example .dev.vars
npx wrangler d1 migrations apply saarthi-db --local
npx wrangler dev
```

Run tests:

```bash
cd worker
npm test
```

Deploy:

```bash
cd worker
npx wrangler deploy
```

### 2. Flutter Mobile App (`/mobile`)

```bash
cd mobile
flutter pub get
flutter test
flutter run
```

To point the app to a local or deployed Worker URL:

```bash
flutter run --dart-define=SAARTHI_API_BASE_URL=http://10.0.2.2:8787
```

### 3. Web Dashboard (`/dashboard`)

Setup and commands will be added in Milestone 4.

## Privacy & Safety

- Offline-first: all core ledger, acoustic diagnosis, and bump detection run locally on the device.
- Opt-in cloud sync: road events are geo-coarsened before upload; raw audio never leaves the device without explicit consent; camera mode discards frames immediately without storing faces or number plates.
- Driver safety: glanceable, large-button UI locks complex interactions when the vehicle is moving.
