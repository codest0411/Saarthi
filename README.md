<div align="center">

# 🛺 Saarthi

### The offline-first, on-device AI co-pilot for India's drivers

*Listens to the engine. Feels the road. Keeps the books by voice.*

![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android&logoColor=white)
![Flutter](https://img.shields.io/badge/Flutter-Dart-02569B?logo=flutter&logoColor=white)
![Cloudflare Workers](https://img.shields.io/badge/Backend-Cloudflare%20Workers-F38020?logo=cloudflare&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-Hono-3178C6?logo=typescript&logoColor=white)
![LiteRT](https://img.shields.io/badge/AI-LiteRT%20%2F%20TFLite-FF6F00?logo=tensorflow&logoColor=white)
![Offline First](https://img.shields.io/badge/Offline-First-success)
![iQOO Builders Cup](https://img.shields.io/badge/iQOO%20Builders%20Cup-India%20Edition-ECB71F)

</div>

<div align="center">
Live link for demo: https://saarthii.pages.dev/
</div>

---

## 📖 Overview

**Saarthi** is an Android-first AI co-pilot for **auto-rickshaw, taxi and delivery drivers** in India. It runs its core intelligence **on the phone**, with no cloud, no extra hardware and no internet needed. An optional **Cloudflare edge backend** and a **municipal / fleet web dashboard** add shared road intelligence and business value.

Drivers lose income to three everyday problems: surprise breakdowns, damaged roads and messy paper accounts. Saarthi tackles all three in one app, and the modules feed each other.

> Rough roads raise a **wear score** → EchoGuard **confirms the real fault** → VaaniKhata **logs the repair cost** → the driver sees their **true cost per kilometre** and a **maintenance forecast**.

---

## 📑 Table of Contents

- [Modules](#-modules)
- [How the modules work together](#-how-the-modules-work-together)
- [Architecture](#-architecture)
- [Tech stack](#-tech-stack)
- [Repository layout](#-repository-layout)
- [Quick start](#-quick-start)
- [API overview](#-api-overview)
- [Demo mode](#-demo-mode)
- [Performance targets](#-performance-targets)
- [Privacy and safety](#-privacy-and-safety)
- [Business model](#-business-model)
- [Roadmap](#-roadmap)
- [Documentation](#-documentation)
- [Contributing and license](#-contributing-and-license)

---

## 🧩 Modules

| Module | What it does | Core tech |
|---|---|---|
| 🔊 **EchoGuard** | Hears early vehicle faults: `normal`, `belt_squeal`, `brake_grind`, `engine_knock`. Builds a personal healthy-engine baseline. | 16 kHz audio, log-mel spectrograms, quantised LiteRT/TFLite model |
| 🛣️ **RoadSense** | Detects potholes and rough roads, scores road quality and suggests smoother routes. | Accelerometer, gyroscope, GPS, optional privacy-safe camera detector |
| 🎙️ **VaaniKhata** | Voice ledger in Hindi, Marathi, Kannada and English. Tracks dues and sends reminders. | On-device speech recognition, deterministic parser, Workers AI fallback |
| 🧠 **Cross-Module Intelligence** | Combines all signals into cost per km, maintenance forecasts and credit/insurance readiness. | Local analytics on Room/SQLite |

### 🔊 EchoGuard
- Records 3–5 second windows, computes log-mel spectrograms and classifies on-device.
- Alerts only when confidence stays above threshold across consecutive windows, so city noise doesn't cause false alarms.
- Plain-language advice with **Low / Medium / High** urgency.
- Personal baseline: record "this is my healthy engine" and Saarthi learns what normal sounds like for *your* vehicle.

### 🛣️ RoadSense
- Foreground sensing with a clear notification and explicit consent.
- Separates real potholes from speed breakers using event shape plus GPS speed.
- Optional dashboard-camera mode that keeps **only detection events**, never faces or number plates.
- Suggests routes such as *"Smoother route is +4 min"* by balancing time against road quality.

### 🎙️ VaaniKhata
- Say: *"Aaj 450 ka fuel, Ramesh ne 200 udhaar liya"* and get structured ledger entries.
- Deterministic multilingual parser first; Cloudflare Workers AI fallback only when confidence is low and a network is available.
- Every entry is shown for **one-tap confirm or edit**.
- Dues tracker, daily and weekly summaries, and polite WhatsApp/SMS reminders.

---

## 🔗 How the modules work together

```mermaid
flowchart LR
    R[🛣️ RoadSense<br/>road roughness] -->|wear score| X[🧠 Cross-Module<br/>Intelligence]
    E[🔊 EchoGuard<br/>fault signals] -->|confirmed faults| X
    V[🎙️ VaaniKhata<br/>fuel & repair costs] -->|expenses| X
    X --> C[💰 True cost per km]
    X --> M[🔧 Maintenance forecast]
    X --> K[🏦 Credit & insurance readiness]
```

---

## 🏗️ Architecture

```mermaid
flowchart TB
    subgraph Phone["📱 Android device (offline-first)"]
        UI[Flutter UI<br/>glanceable, voice-first]
        EG[EchoGuard]
        RS[RoadSense]
        VK[VaaniKhata]
        ML[ml package<br/>LiteRT / TFLite]
        DB[(Local DB)]
        UI --> EG & RS & VK
        EG & RS --> ML
        EG & RS & VK --> DB
    end

    subgraph Edge["☁️ Cloudflare (optional, opt-in)"]
        W[Worker API<br/>Hono + TypeScript]
        D1[(D1)]
        KV[(KV)]
        R2[(R2)]
        AI[Workers AI]
        W --> D1 & KV & R2 & AI
    end

    subgraph Web["🖥️ Cloudflare Pages"]
        DASH[Dashboard<br/>React + Vite + Tailwind + Leaflet]
    end

    DB -. anonymised sync .-> W
    DASH --> W
```

---

## 🛠️ Tech stack

| Layer | Technology |
|---|---|
| **Mobile** | Flutter (Dart), Android-first, feature packages |
| **On-device AI** | LiteRT / TensorFlow Lite, quantised models, NNAPI/GPU delegate with CPU fallback |
| **Speech** | On-device speech recognition (offline language packs) |
| **Backend** | Cloudflare Workers, Hono, TypeScript, Zod |
| **Data** | Cloudflare D1, KV, R2 |
| **Cloud AI (fallback)** | Cloudflare Workers AI |
| **Dashboard** | Cloudflare Pages, React, Vite, Tailwind CSS, Leaflet |
| **ML training** | Python scripts exporting quantised `.tflite` models |
| **Testing** | Flutter test, Vitest |

---

## 📂 Repository layout

```text
saarthi/
├── mobile/                      # Flutter (Dart) Android-first app
│   └── packages/
│       ├── core_ui/             # Shared theme and components
│       ├── core_data/           # Local database and repositories
│       ├── ml/                  # Model loading and inference
│       ├── feature_echoguard/   # Engine fault detection
│       ├── feature_roadsense/   # Road quality sensing
│       └── feature_vaanikhata/  # Voice ledger
├── worker/                      # Cloudflare Worker API (TypeScript, Hono)
├── dashboard/                   # Cloudflare Pages web dashboard (React)
├── ml-training/                 # Training and export scripts (.tflite)
└── docs/                        # Architecture, API spec, privacy, business, demo
```

---

## 🚀 Quick start

### Prerequisites
- Flutter SDK and an Android phone or emulator
- Node.js 18+ and npm
- A free [Cloudflare account](https://dash.cloudflare.com/) and Wrangler (`npx wrangler login`)

### 1️⃣ Cloudflare Worker (`/worker`)

```bash
cd worker
npm install
cp .dev.vars.example .dev.vars
npx wrangler d1 migrations apply saarthi-db --local
npx wrangler dev
```

Run tests:

```bash
npm test
```

Deploy:

```bash
npx wrangler deploy
```

### 2️⃣ Flutter mobile app (`/mobile`)

```bash
cd mobile
flutter pub get
flutter test
flutter run
```

Point the app at a local or deployed Worker:

```bash
# Android emulator talking to local Worker
flutter run --dart-define=SAARTHI_API_BASE_URL=http://10.0.2.2:8787
```

> The app is fully usable offline. The Worker URL is only needed for optional sync and the AI parsing fallback.

### 3️⃣ Web dashboard (`/dashboard`)

> 🚧 Setup and commands will be added in **Milestone 4**.

---

## 🔌 API overview

| Method | Endpoint | Purpose |
|---|---|---|
| `POST` | `/v1/events/road` | Upload a batch of anonymised road events |
| `GET` | `/v1/roadmap?bbox=...&zoom=...` | Aggregated road-quality heatmap data |
| `POST` | `/v1/parse` | Parse ledger text into structured entries (Workers AI fallback) |
| `POST` | `/v1/summary` | Generate a weekly driver summary |
| `POST` | `/v1/fleet/vehicles` | Register fleet vehicles |
| `GET` | `/v1/fleet/health` | Fleet maintenance data for the dashboard |
| `POST` | `/v1/audio-sample` | Optional consent-based audio upload to R2 |

Security: device-bound anonymous tokens, KV rate limiting, Zod input validation, CORS locked to the dashboard origin. See [`docs/`](docs/) for the full spec.

---

## 🎬 Demo mode

Built for reliable live demos, even with no network, noise or road:

- 🎧 Bundled healthy vs faulty engine audio clips
- 📈 A recorded sensor trace of a bumpy road
- 🗣️ Sample voice transcripts

Demo mode and real mode share the **same pipeline**, so what the jury sees is what ships.

---

## ⚡ Performance targets

Targets, tracked on a hidden **Perf** screen and exportable as a log:

| Metric | Target |
|---|---|
| EchoGuard inference | under 100 ms per window (mid-range phone) |
| RoadSense background battery use | under 3% per hour |
| Cold start | under 2 seconds |
| Memory | no leaks over long sessions |

*These are goals to be validated on device, not measured results.*

---

## 🔒 Privacy and safety

- **Offline-first:** ledger, acoustic diagnosis and bump detection run locally on the device.
- **Opt-in cloud sync:** road events are coarsened in location before upload.
- **No raw audio leaves the phone** without explicit consent.
- **Camera mode** discards frames immediately and never stores faces or number plates.
- **Clear consent screens** for microphone, location and camera.
- **Driver safety:** glanceable, large-button, voice-first UI; complex interactions are locked while the vehicle is moving.

---

## 💼 Business model

| Stream | Who pays | How |
|---|---|---|
| 🆓 Core app | Nobody | Free for drivers |
| 🔧 Garage and parts | Garages, parts sellers | Booking and quote commissions triggered by EchoGuard alerts |
| 🛡️ Insurance and credit | Insurers, lenders | Referrals using the driver's maintenance and earnings readiness score |
| 🏛️ Road-health data | Municipalities, contractors | Dashboard with heatmap, worst-segment list and CSV export |

Details and assumptions live in [`docs/`](docs/).

---

## 🗺️ Roadmap

- [ ] **M1** Project skeleton, local database, Worker and D1 deployed
- [ ] **M2** VaaniKhata end to end
- [ ] **M3** EchoGuard end to end
- [ ] **M4** RoadSense, sync and dashboard heatmap
- [ ] **M5** Cross-module insights, Perf screen, Demo mode
- [ ] **M6** Hardening, tests, accessibility, battery tuning, pitch material

---

## 📚 Documentation

Everything in [`/docs`](docs/): architecture, API specification, privacy and safety notes, business model, demo script and presentation guide.

---

## 🤝 Contributing and license

Built for the **iQOO Builders Cup, India Edition** (Open Innovation track). All code is original and written during the competition; third-party models and datasets are listed with their licenses in `LICENSES.md`.

- **Team:** _add names here_
- **License:** _add license here_

<div align="center">

**Made with ❤️ for the people who keep India moving.**

</div>