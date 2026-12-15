# Saarthi Cloudflare Worker API Specification

Base URL (local): `http://127.0.0.1:8787` (Android emulator: `http://10.0.2.2:8787`).

## Authentication & Rate Limiting

- **Device Auth**: `POST /v1/auth/device` issues a stateless HMAC-SHA256 bearer token bound to an anonymous UUID (`deviceId`).
- **Protected Routes**: Send `Authorization: Bearer <token>`.
- **Rate Limiting**: KV-backed sliding-minute limit (`120` requests/min per IP).
- **CORS**: Locked to `CORS_ORIGIN` configured in `wrangler.toml`.

## Endpoints

### `GET /v1/health`
Pings D1 (`SELECT 1`) and returns `{ service, environment, db, timestamp }`.

### `POST /v1/auth/device`
Request:
```json
{ "deviceId": "optional-uuid", "platform": "android", "appVersion": "0.1.0" }
```
Response (`201`):
```json
{ "deviceId": "...", "token": "<payload>.<hmac>" }
```

### `POST /v1/parse` (Auth required)
Workers AI fallback for low-confidence multilingual ledger utterances.
Request:
```json
{ "text": "Aaj 450 ka fuel, Ramesh ne 200 udhaar liya", "language": "hi" }
```
Response (`200`):
```json
{
  "provider": "workers_ai",
  "entries": [
    { "type": "fuel", "amount": 450, "person": null, "note": "fuel", "confidence": 0.94 }
  ]
}
```

### `POST /v1/summary` (Auth required)
Supports `mode: "weekly_summary"` or `mode: "udhaar_reminder"`. Returns `{ message, provider }`.

### `POST /v1/audio-sample` (Auth required)
Consent-gated WAV upload to R2 (`consentGranted: true` required, base64 capped at `700,000` chars).
Response (`201`): `{ "objectKey": "audio-samples/<deviceId>/...", "bytesStored": 128044 }`.

### `POST /v1/events/road` (Auth required)
Ingests up to `200` coarsened road events per batch, stores in `road_events`, and updates aggregated `road_segments`.
Response (`201`): `{ "accepted": 2, "segmentsUpdated": 1 }`.

### `GET /v1/roadmap?bbox=minLng,minLat,maxLng,maxLat&zoom=12`
Returns aggregated `road_segments` ordered by worst `qualityScore` first (`LIMIT 500`).

### `POST /v1/fleet/vehicles` (Auth required) & `GET /v1/fleet/health`
Upserts vehicle wear/distance + optional latest health report and returns fleet summary + vehicles list for the dashboard.
