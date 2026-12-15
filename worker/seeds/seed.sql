-- Demo seed data for local development and dashboard previews

INSERT OR IGNORE INTO devices (id, platform, app_version) VALUES
  ('demo-device-blr-01', 'android', '0.1.0'),
  ('demo-device-blr-02', 'android', '0.1.0');

INSERT OR IGNORE INTO vehicles (id, device_id, label, vehicle_type, fuel_type, wear_score, total_km) VALUES
  ('veh-auto-01', 'demo-device-blr-01', 'KA-01-AA-1024', 'auto_rickshaw', 'cng', 28.5, 4210.0),
  ('veh-cab-02', 'demo-device-blr-02', 'KA-05-TC-8821', 'taxi', 'diesel', 54.0, 9840.0);

INSERT OR IGNORE INTO road_segments (segment_key, center_lat, center_lng, road_name, quality_score, pothole_count, event_count) VALUES
  ('12.971_77.594', 12.9716, 77.5946, 'MG Road Corridor', 84.0, 2, 18),
  ('12.935_77.624', 12.9352, 77.6245, 'Koramangala 80ft Rd', 58.5, 11, 42),
  ('12.969_77.750', 12.9698, 77.7500, 'Whitefield Main Rd', 41.0, 19, 63),
  ('12.914_77.641', 12.9141, 77.6412, 'HSR Sector 2', 76.0, 4, 21);

INSERT OR IGNORE INTO health_reports (id, vehicle_id, device_id, fault_label, confidence, urgency, wear_score, reported_at) VALUES
  ('hr-demo-01', 'veh-auto-01', 'demo-device-blr-01', 'normal', 0.92, 'low', 28.5, '2026-12-14T10:00:00Z'),
  ('hr-demo-02', 'veh-cab-02', 'demo-device-blr-02', 'brake_grind', 0.86, 'high', 54.0, '2026-12-14T11:30:00Z');
