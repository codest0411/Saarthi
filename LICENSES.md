# Licenses & Attributions

All original source code in this repository is original work written for Saarthi.
Third-party packages, pretrained models, and datasets used are documented below with their licenses.

## Mobile Dependencies (Flutter / Dart)

| Package | Purpose | License |
| :--- | :--- | :--- |
| `flutter_riverpod` | State management & DI | MIT |
| `go_router` | Declarative navigation | BSD-3-Clause |
| `drift` / `sqlite3_flutter_libs` | Local SQLite database | MIT |
| `flutter_secure_storage` | Encrypted anonymous token storage | BSD-3-Clause |
| `dio` | HTTP client for optional Worker sync | MIT |
| `tflite_flutter` | On-device LiteRT/TFLite inference | Apache-2.0 |
| `shared_preferences` | Local consent & Demo Mode flags | BSD-3-Clause |
| `speech_to_text` | Android on-device SpeechRecognizer wrapper | BSD-3-Clause |
| `url_launcher` | WhatsApp & SMS reminder intents | BSD-3-Clause |
| `record` | 16 kHz mono PCM audio window capture | Apache-2.0 |
| `sensors_plus` | Accelerometer & gyroscope stream | BSD-3-Clause |
| `geolocator` | GPS speed & coordinates | MIT |
| `camera` | Optional privacy-safe road camera mode | BSD-3-Clause |
| `flutter_foreground_task` | Android foreground sensing notification service | MIT |
| `workmanager` | Periodic background sync to Cloudflare Worker | MIT |
| `battery_plus` | Battery level telemetry for Perf diagnostics | BSD-3-Clause |

## Dashboard Dependencies (Cloudflare Pages)

| Package | Purpose | License |
| :--- | :--- | :--- |
| `react` / `react-dom` | UI framework | MIT |
| `leaflet` | Interactive road-health map | BSD-2-Clause |
| `lucide-react` | Dashboard icons | ISC |
| `tailwindcss` | Utility CSS styling | MIT |
| `vite` | Frontend bundler | MIT |

## Backend Dependencies (Cloudflare Worker)

| Package | Purpose | License |
| :--- | :--- | :--- |
| `hono` | Edge HTTP router | MIT |
| `zod` | Request/response schema validation | MIT |
| `wrangler` | Cloudflare CLI & local dev | MIT / Apache-2.0 |
| `vitest` | Unit & API testing | MIT |
| `typescript` | Type checking | Apache-2.0 |

## Pretrained Models & Public Datasets (Planned / Used)

| Asset | Source | License | Usage Notes |
| :--- | :--- | :--- | :--- |
| YAMNet (Audio Embedding Base) | TensorFlow Hub / Google Research | Apache-2.0 | Base audio feature extractor for EchoGuard transfer learning (M3) |
| MIMII Dataset | Hitachi, Ltd. | CC BY-SA 4.0 | Reference anomalous industrial/fan/valve acoustic patterns (M3) |
| ToyADMOS Dataset | NTT Corporation | CC BY-SA 4.0 | Reference anomalous machine operating sounds (M3) |
