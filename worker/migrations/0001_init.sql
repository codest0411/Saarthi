-- Saarthi D1 initial schema (Milestone 1)

CREATE TABLE IF NOT EXISTS devices (
  id TEXT PRIMARY KEY,
  platform TEXT NOT NULL DEFAULT 'android',
  app_version TEXT NOT NULL DEFAULT '0.1.0',
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  last_seen_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS road_events (
  id TEXT PRIMARY KEY,
  device_id TEXT NOT NULL,
  lat_rounded REAL NOT NULL,
  lng_rounded REAL NOT NULL,
  segment_key TEXT NOT NULL,
  event_type TEXT NOT NULL CHECK (event_type IN ('pothole', 'speed_breaker', 'rough_patch')),
  severity REAL NOT NULL,
  speed_kmh REAL NOT NULL DEFAULT 0,
  source TEXT NOT NULL DEFAULT 'imu',
  recorded_at TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (device_id) REFERENCES devices(id)
);

CREATE INDEX IF NOT EXISTS idx_road_events_segment ON road_events(segment_key);
CREATE INDEX IF NOT EXISTS idx_road_events_recorded ON road_events(recorded_at);

CREATE TABLE IF NOT EXISTS road_segments (
  segment_key TEXT PRIMARY KEY,
  center_lat REAL NOT NULL,
  center_lng REAL NOT NULL,
  road_name TEXT,
  quality_score REAL NOT NULL DEFAULT 100.0,
  pothole_count INTEGER NOT NULL DEFAULT 0,
  event_count INTEGER NOT NULL DEFAULT 0,
  updated_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_road_segments_coords ON road_segments(center_lat, center_lng);

CREATE TABLE IF NOT EXISTS vehicles (
  id TEXT PRIMARY KEY,
  device_id TEXT NOT NULL,
  label TEXT NOT NULL,
  vehicle_type TEXT NOT NULL CHECK (vehicle_type IN ('auto_rickshaw', 'taxi', 'delivery_two_wheeler', 'other')),
  fuel_type TEXT NOT NULL DEFAULT 'cng',
  wear_score REAL NOT NULL DEFAULT 0.0,
  total_km REAL NOT NULL DEFAULT 0.0,
  updated_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (device_id) REFERENCES devices(id)
);

CREATE TABLE IF NOT EXISTS health_reports (
  id TEXT PRIMARY KEY,
  vehicle_id TEXT NOT NULL,
  device_id TEXT NOT NULL,
  fault_label TEXT NOT NULL,
  confidence REAL NOT NULL,
  urgency TEXT NOT NULL CHECK (urgency IN ('low', 'medium', 'high')),
  wear_score REAL NOT NULL DEFAULT 0.0,
  reported_at TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (vehicle_id) REFERENCES vehicles(id),
  FOREIGN KEY (device_id) REFERENCES devices(id)
);

CREATE TABLE IF NOT EXISTS ledger_summaries (
  id TEXT PRIMARY KEY,
  device_id TEXT NOT NULL,
  period_start TEXT NOT NULL,
  period_end TEXT NOT NULL,
  total_income REAL NOT NULL DEFAULT 0,
  total_fuel REAL NOT NULL DEFAULT 0,
  total_repair REAL NOT NULL DEFAULT 0,
  total_km REAL NOT NULL DEFAULT 0,
  cost_per_km REAL NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL DEFAULT (datetime('now')),
  FOREIGN KEY (device_id) REFERENCES devices(id)
);
