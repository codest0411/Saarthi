# Saarthi Presentation Outline (10 Slides)

1. **Title & Vision**: *Saarthi — On-Device AI Co-Pilot for India's Commercial Drivers*.
2. **The Problem**: Unplanned mechanical breakdowns, hidden pothole suspension wear, fragmented cash/udhaar records, and noisy/offline driving conditions.
3. **Solution Overview**: One Flutter Android app combining three closed-loop modules — **EchoGuard**, **RoadSense**, and **VaaniKhata** — powered by on-device ML + optional Cloudflare edge sync.
4. **Module 1 — VaaniKhata**: Offline Hindi/Marathi/Kannada/English voice ledger, deterministic multilingual parser, optional Workers AI fallback (`/v1/parse`), and 1-tap WhatsApp/SMS udhaar reminders.
5. **Module 2 — EchoGuard**: 16 kHz audio capture, VAD & engine-RPM conditioning, 64-bin log-mel spectrogram + quantized LiteRT/TFLite (`NNAPI`/`GPU`/`CPU`), personal healthy-engine baseline, and 2-window alert hysteresis.
6. **Module 3 — RoadSense**: Foreground IMU/GPS bump detection separating potholes from speed breakers, zero-retention Y-plane camera mode, coarsened WorkManager sync, and smoother-route comparison.
7. **Cross-Module Intelligence Moat**: Rough roads + acoustic faults + fuel/repair expenses -> **True Cost per km**, **Maintenance Forecast**, and **Credit/Insurance Readiness Score**.
8. **Engineering Performance & Privacy**: `< 100 ms` audio window inference, stationary battery throttling, speed-lock safety (`> 10 km/h`), ~110 m coordinate coarsening, and live Perf telemetry export.
9. **Business Model & India GTM**: Garage booking commissions, sachet insurance/micro-credit referrals, fleet SaaS, and municipal road-health feeds (with unit economics assumptions).
10. **Roadmap & Live Demo**: Next milestones (expanded field acoustic dataset, OSRM/MapLibre live routing, Bengaluru CNG pump pilot) + live walkthrough.
