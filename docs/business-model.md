# Saarthi Business Model & India Go-To-Market

> **Note**: All financial and adoption figures below are clearly labeled `[Assumption]` for planning and product modeling; they are not measured market actuals.

## Target Segments

1. **Primary End Users**: Auto-rickshaw, cab/taxi, and two-wheeler delivery drivers across Tier-1 and Tier-2 Indian cities (30M+ commercial & gig two/three/four-wheeler operators `[Assumption]`).
2. **B2B Fleet & Aggregator Partners**: Small-to-mid fleet owners (5–200 vehicles) needing predictive maintenance alerts and cost-per-km visibility.
3. **B2G Municipal & Smart City Bodies**: Urban Local Bodies (ULBs) and road contractors needing continuous, crowdsourced pothole and road-quality heatmaps.

## Revenue Streams

| Stream | Mechanism | Target Unit Economics (`[Assumption]`) |
| :--- | :--- | :--- |
| **1. Garage & Spare-Parts Marketplace** | EchoGuard fault alerts trigger transparent local garage quotes; Saarthi earns a lead/booking commission | Avg repair ticket ₹1,200; 8% partner fee = **₹96/booking** (`[Assumption]`) |
| **2. Sachet Insurance & Micro-Credit** | Drivers with high Readiness Scores (regular Khata + EchoGuard checks + low road wear) qualify for lower-risk repair/working-capital offers | Origination/referral fee **₹120–₹250 per policy/loan** (`[Assumption]`) |
| **3. Fleet SaaS** | Per-vehicle monthly subscription for Cloudflare Pages fleet health & wear dashboard | **₹99 / vehicle / month** (`[Assumption]`) |
| **4. Municipal Road-Health Feed** | Annual city-ward API/dashboard license for prioritized pothole repair & contractor audits | **₹3–₹8 lakh / ward or city / year** (`[Assumption]`) |

## Illustrative Driver Value & Unit Economics (`[Assumption]`)

- **Monthly Driver Value**:
  - Early EchoGuard detection prevents major breakdowns (saving ₹1,500–₹4,000 per avoided tow/seizure `[Assumption]`).
  - Udhaar WhatsApp/SMS reminders recover faster cash flow (`₹500–₹1,500/month` improved collections `[Assumption]`).
  - Smoother route selection reduces suspension/tyre wear.
- **Cloud Infrastructure Cost (Cloudflare Free/Pay-As-You-Go)**:
  - Core AI runs on-device, keeping Worker compute near zero per active driver (`< ₹2 / active driver / month` at scale `[Assumption]`).
- **Estimated LTV / CAC (`[Assumption]`)**:
  - Driver acquisition via CNG pumps, driver unions, and garage partners: **CAC ~₹45** (`[Assumption]`).
  - Blended annual ARPU (2 garage bookings + 1 financial referral): **~₹350/driver/year** (`[Assumption]`).

## India Go-To-Market (Phased)

1. **Phase 1 (Hyperlocal Seeding — Bengaluru)**: Partner with 10 CNG filling stations and 15 independent auto/taxi garages in Koramangala, HSR, and Whitefield; incentivize onboarding with free 20-point baseline engine checks.
2. **Phase 2 (Fleet & Union Distribution)**: Bundle Saarthi with regional driver associations and EV/CNG fleet operators using the Cloudflare Fleet Dashboard.
3. **Phase 3 (Municipal Civic Pilots)**: Share aggregated road-health heatmaps with city engineering wards to co-fund continuous pothole telemetry.
