# Saarthi 3-Minute Live Demo Script

> **Pre-Demo Setup**: Open the Saarthi Android app (turn **Demo Mode** ON via the top-right flask icon so the entire flow works offline with zero ambient noise issues). Optionally have the Cloudflare Pages dashboard open in a browser tab alongside.

## 0:00 – 0:30 | Hook & Problem
- Introduce **Saarthi**: *"India's 30M+ auto, cab, and delivery drivers lose thousands of rupees each year to sudden vehicle breakdowns, pothole damage, and forgotten cash/udhaar entries—while driving in noisy traffic with poor connectivity."*
- Show the **Privacy & Offline-First Consent screen**: point out that microphone, location, camera, and cloud sync are strictly opt-in and all core AI runs on-device.

## 0:30 – 1:15 | VaaniKhata (Multilingual Voice Ledger)
- Tap **Khata** tab, select **हिन्दी** (or show Marathi/Kannada chips).
- Tap the demo sample *"Aaj 450 ka fuel, Ramesh ne 200 udhaar liya"* (or speak live).
- Show instant on-device extraction into two cards (`Fuel: ₹450`, `Udhaar Given: ₹200 • Ramesh`). Tap **One-Tap Confirm & Save All**.
- Scroll to **Udhaar Tracker** and tap **WhatsApp** to preview the polite localized reminder intent.

## 1:15 – 2:00 | EchoGuard + RoadSense (Cross-Module Intelligence)
- Tap **EchoGuard** tab -> tap **Record Baseline** (records healthy engine spectral profile) -> tap **Brake Grind** demo clip twice to show **2-window hysteresis** confirming the fault (`< 100 ms` inference latency shown on card).
- Tap **RoadSense** tab -> tap **Replay Demo Bumpy Road Trace** -> point out separated **Potholes** vs **Speed Breakers**, coarsened `~110 m` grid keys, and **"Smoother route is +4 min • Saves ~18% wear"**.

## 2:00 – 2:35 | Home Cockpit, Business Hub & Perf Telemetry
- Tap **Home** -> show how all 3 modules feed each other: **True Cost/km**, **Combined Wear Score**, **Maintenance Forecast**, and **Next Action: Book inspection for brake grind**.
- Tap the action card to open **Services Hub** -> show transparent partner garage quote (`₹1,150`) and **Credit & Insurance Readiness Score**.
- Long-press **Saarthi** in the top bar to open the hidden **Perf** screen -> show `< 100 ms` inference latency, memory RSS, battery snapshot, and JSON export.

## 2:35 – 3:00 | Civic & Fleet Dashboard (Cloudflare Pages)
- Switch to the **Cloudflare Pages Dashboard**: show the Leaflet **Road-Health Heatmap**, worst road segments table, one-click **CSV export**, and fleet maintenance alerts.
- Close: *"Saarthi turns every commercial driver's phone into an offline-first mechanic, voice accountant, and civic road sensor."*
