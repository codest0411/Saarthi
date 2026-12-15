# Privacy & Driver Safety Design

## Privacy Principles

1. **Offline-First by Default**: VaaniKhata ledger entries, EchoGuard audio checks, and RoadSense bump events are stored locally in encrypted-filesystem Drift SQLite (`saarthi.sqlite`). Cloud sync is strictly **opt-in**.
2. **Explicit Granular Consent**: First-launch onboarding ([consent_screen.dart](file:///d:/projects/app/Saarthi/mobile/lib/src/screens/consent_screen.dart)) provides independent toggles for Microphone, Location/Motion, Dashboard Camera, Anonymised Cloud Sync, and Audio Sample Contribution.
3. **Anonymous Device Identity**: Cloud requests use a random device UUID signed with HMAC-SHA256—no phone number, Aadhaar, or driver name is required by the backend.
4. **Location Coarsening**: Road events are rounded to 3 decimal places (~110 m grid) on-device and re-coarsened server-side before D1 insertion, preventing exact home/trip tracking.
5. **Audio Privacy**: Raw microphone audio stays in memory for the 4-second classification window and is discarded unless the user explicitly taps sample upload with `audioSampleUploadEnabled = true`.
6. **Zero-Retention Camera Mode**: When Dashboard Camera Mode is active, only the lower 40% road-surface luminance strip is inspected in RAM and every `CameraImage` buffer is discarded immediately—no images, faces, or number plates are ever written to storage or uploaded.

## Driver Safety Rules

- **Glanceable Voice-First UI**: Large 56–64 dp touch targets, high-contrast daylight/night colors, and short action cards minimize visual load.
- **Speed-Safety Lock**: When RoadSense detects vehicle motion (`speed > 10 km/h`), [SafetyLockBanner](file:///d:/projects/app/Saarthi/mobile/packages/core_ui/lib/src/widgets/safety_lock_banner.dart) appears and manual text input/parsing buttons are locked so the driver uses voice or stops safely before editing.
- **Alert Hysteresis**: EchoGuard suppresses single-window traffic false positives by requiring 2+ consecutive anomalous windows (`confidence >= 0.70`) before raising a confirmed fault alert.
