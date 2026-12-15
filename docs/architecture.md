# Saarthi Architecture

## Overview

Saarthi is an offline-first, Android-first mobile application built with **Flutter (Dart)** and backed by an optional **Cloudflare** edge API and web dashboard.

```text
+-----------------------------------------------------------------------+
|                       SAARTHI FLUTTER APP (Android)                   |
|                                                                       |
|  Home Cockpit  <──>  Cross-Module Insights Engine (core_data)         |
|   ├── VaaniKhata     (SpeechRecognizer + VaaniParser + Drift + WA/SMS)|
|   ├── EchoGuard      (16kHz Mic + VAD/RPM + Log-Mel + TFLite/Spectral)|
|   ├── RoadSense      (Foreground IMU/GPS + Camera + WorkManager Sync) |
|   ├── Services Hub   (Partner Garage Quotes + Readiness Score)        |
|   └── Perf Screen    (Inference ms, Cold Start ms, RSS MB, Battery %) |
+-----------------------------------+-----------------------------------+
                                    | HTTPS (Opt-In, Anonymous Token)
                                    v
+-----------------------------------------------------------------------+
|                     CLOUDFLARE WORKER API (/worker)                   |
|  Hono + Zod + HMAC Device Auth + KV Rate Limiter                      |
|   ├── D1 (SQLite): devices, road_events, road_segments, vehicles,     |
|   │                health_reports, ledger_summaries                   |
|   ├── R2: Consent-gated audio sample uploads                          |
|   └── Workers AI: Optional messy ledger fallback & summary messages   |
+-----------------------------------+-----------------------------------+
                                    |
                                    v
+-----------------------------------------------------------------------+
|                CLOUDFLARE PAGES DASHBOARD (/dashboard)                |
|  React + Vite + Tailwind CSS + Leaflet                                |
|   └── Road-Health Heatmap, Worst Segments CSV, Fleet Maintenance View |
+-----------------------------------------------------------------------+
```

## Mobile Package Boundaries (`/mobile/packages`)

| Package | Responsibility |
| :--- | :--- |
| `core_ui` | Material 3 daylight/night theme, accessible `Semantics`, `GlanceCard`, `VoiceActionButton`, `SafetyLockBanner`. |
| `core_data` | `SaarthiDatabase` (Drift SQLite), `ConsentRepository`, `DeviceAuthRepository` (`flutter_secure_storage`), `CrossModuleInsightsCalculator`, `PerfLogger`. |
| `ml` | Pure-Dart 16 kHz DSP (`AudioDsp` VAD, 75 Hz high-pass RPM filter, 64-bin log-mel FFT), `EchoGuardClassifier` (LiteRT/TFLite NNAPI/GPU/CPU delegate fallback + `SpectralEchoGuardClassifier`), `EchoGuardHysteresis`, and `RoadSenseClassifier`. |
| `feature_vaanikhata` | Swappable `SpeechEngine` (`AndroidSpeechEngine`), deterministic `VaaniParser` (`hi/mr/kn/en`), `/v1/parse` AI fallback, dues tracker, WhatsApp/SMS reminders. |
| `feature_echoguard` | 16 kHz PCM capture (`record`), personal healthy-engine baseline storage, 2-window continuous monitoring, consent-gated R2 upload. |
| `feature_roadsense` | Android foreground sensing (`flutter_foreground_task` + `sensors_plus` + `geolocator`), luminance-only zero-retention camera heuristic, WorkManager batch sync, smoother route suggestions. |

## Hardware Acceleration & Threading

- Heavy DSP and classification execute off the UI thread (`Isolate.run`), keeping UI frames smooth.
- `EchoGuardClassifier.tryLoadTfliteModel` attempts Android `NNAPI` first, then `GPU`, then multi-threaded `XNNPACK CPU`, with a deterministic spectral classifier fallback if `.tflite` assets are absent.
- Cold-start latency, inference duration, RSS memory, and battery snapshots are persisted locally and exportable as JSON from the hidden **Perf** screen (long-press the `Saarthi` app bar title).
