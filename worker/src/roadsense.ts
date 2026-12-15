import { z } from 'zod';
import type { Env } from './types';

export const roadEventInputSchema = z.object({
  id: z.string().min(4).max(128),
  latRounded: z.number().min(-90).max(90),
  lngRounded: z.number().min(-180).max(180),
  eventType: z.enum(['pothole', 'speed_breaker', 'rough_patch']),
  severity: z.number().min(0).max(1),
  speedKmh: z.number().min(0).max(200).default(0),
  source: z.enum(['imu', 'camera']).default('imu'),
  recordedAt: z.string().min(8).max(64),
});

export const roadBatchSchema = z.object({
  events: z.array(roadEventInputSchema).min(1).max(200),
});

export const fleetVehicleSchema = z.object({
  vehicleId: z.string().min(3).max(64),
  label: z.string().min(2).max(64),
  vehicleType: z
    .enum(['auto_rickshaw', 'taxi', 'delivery_two_wheeler', 'other'])
    .default('auto_rickshaw'),
  fuelType: z.enum(['cng', 'petrol', 'diesel', 'ev']).default('cng'),
  wearScore: z.number().min(0).max(100).default(0),
  totalKm: z.number().min(0).default(0),
  latestHealth: z
    .object({
      faultLabel: z.string().min(1).max(64),
      confidence: z.number().min(0).max(1),
      urgency: z.enum(['low', 'medium', 'high']),
      reportedAt: z.string().min(8).max(64),
    })
    .optional(),
});

export function coarsenCoord(value: number): number {
  return Math.round(value * 1000) / 1000;
}

export function buildSegmentKey(lat: number, lng: number): string {
  return `${lat.toFixed(3)}_${lng.toFixed(3)}`;
}

export async function ingestRoadEvents(
  deviceId: string,
  events: z.infer<typeof roadEventInputSchema>[],
  env: Env
): Promise<{ accepted: number; segmentsUpdated: number }> {
  await env.DB.prepare(
    `INSERT OR IGNORE INTO devices (id, platform, app_version) VALUES (?, 'android', '0.1.0')`
  )
    .bind(deviceId)
    .run();

  const grouped = new Map<
    string,
    { lat: number; lng: number; count: number; potholes: number; severitySum: number }
  >();

  for (const ev of events) {
    const lat = coarsenCoord(ev.latRounded);
    const lng = coarsenCoord(ev.lngRounded);
    const segmentKey = buildSegmentKey(lat, lng);

    await env.DB.prepare(
      `INSERT OR IGNORE INTO road_events
        (id, device_id, lat_rounded, lng_rounded, segment_key, event_type, severity, speed_kmh, source, recorded_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`
    )
      .bind(
        ev.id,
        deviceId,
        lat,
        lng,
        segmentKey,
        ev.eventType,
        ev.severity,
        ev.speedKmh,
        ev.source,
        ev.recordedAt
      )
      .run();

    const prev = grouped.get(segmentKey) ?? {
      lat,
      lng,
      count: 0,
      potholes: 0,
      severitySum: 0,
    };
    prev.count += 1;
    if (ev.eventType === 'pothole') prev.potholes += 1;
    prev.severitySum += ev.severity;
    grouped.set(segmentKey, prev);
  }

  for (const [segmentKey, agg] of grouped.entries()) {
    const existing = await env.DB.prepare(
      `SELECT quality_score, pothole_count, event_count FROM road_segments WHERE segment_key = ?`
    )
      .bind(segmentKey)
      .first<{ quality_score: number; pothole_count: number; event_count: number }>();

    const avgSeverity = agg.severitySum / agg.count;
    const batchQuality = Math.max(0, Math.min(100, 100 - avgSeverity * 65));

    if (existing) {
      const nextQuality = Math.max(
        0,
        Math.min(100, Number((existing.quality_score * 0.7 + batchQuality * 0.3).toFixed(1)))
      );
      await env.DB.prepare(
        `UPDATE road_segments
         SET quality_score = ?, pothole_count = ?, event_count = ?, updated_at = datetime('now')
         WHERE segment_key = ?`
      )
        .bind(
          nextQuality,
          existing.pothole_count + agg.potholes,
          existing.event_count + agg.count,
          segmentKey
        )
        .run();
    } else {
      await env.DB.prepare(
        `INSERT INTO road_segments
          (segment_key, center_lat, center_lng, road_name, quality_score, pothole_count, event_count)
         VALUES (?, ?, ?, ?, ?, ?, ?)`
      )
        .bind(
          segmentKey,
          agg.lat,
          agg.lng,
          `Segment ${segmentKey}`,
          Number(batchQuality.toFixed(1)),
          agg.potholes,
          agg.count
        )
        .run();
    }
  }

  return { accepted: events.length, segmentsUpdated: grouped.size };
}

export async function queryRoadmapSegments(
  bboxRaw: string | undefined,
  zoomRaw: string | undefined,
  env: Env
) {
  let minLng = 77.45;
  let minLat = 12.85;
  let maxLng = 77.80;
  let maxLat = 13.10;

  if (bboxRaw) {
    const parts = bboxRaw.split(',').map((v) => Number.parseFloat(v.trim()));
    if (parts.length === 4 && parts.every((n) => Number.isFinite(n))) {
      [minLng, minLat, maxLng, maxLat] = parts;
    }
  }

  const zoom = zoomRaw ? Number.parseInt(zoomRaw, 10) || 12 : 12;

  const result = await env.DB.prepare(
    `SELECT segment_key, center_lat, center_lng, road_name, quality_score, pothole_count, event_count, updated_at
     FROM road_segments
     WHERE center_lat BETWEEN ? AND ? AND center_lng BETWEEN ? AND ?
     ORDER BY quality_score ASC
     LIMIT 500`
  )
    .bind(minLat, maxLat, minLng, maxLng)
    .all<{
      segment_key: string;
      center_lat: number;
      center_lng: number;
      road_name: string | null;
      quality_score: number;
      pothole_count: number;
      event_count: number;
      updated_at: string;
    }>();

  const segments = result.results ?? [];
  return {
    zoom,
    bbox: [minLng, minLat, maxLng, maxLat],
    count: segments.length,
    segments: segments.map((s) => ({
      segmentKey: s.segment_key,
      lat: s.center_lat,
      lng: s.center_lng,
      roadName: s.road_name ?? s.segment_key,
      qualityScore: s.quality_score,
      potholeCount: s.pothole_count,
      eventCount: s.event_count,
      updatedAt: s.updated_at,
    })),
  };
}

export async function upsertFleetVehicle(
  deviceId: string,
  payload: z.infer<typeof fleetVehicleSchema>,
  env: Env
) {
  await env.DB.prepare(
    `INSERT OR IGNORE INTO devices (id, platform, app_version) VALUES (?, 'android', '0.1.0')`
  )
    .bind(deviceId)
    .run();

  await env.DB.prepare(
    `INSERT INTO vehicles (id, device_id, label, vehicle_type, fuel_type, wear_score, total_km, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, datetime('now'))
     ON CONFLICT(id) DO UPDATE SET
       label = excluded.label,
       vehicle_type = excluded.vehicle_type,
       fuel_type = excluded.fuel_type,
       wear_score = excluded.wear_score,
       total_km = excluded.total_km,
       updated_at = datetime('now')`
  )
    .bind(
      payload.vehicleId,
      deviceId,
      payload.label,
      payload.vehicleType,
      payload.fuelType,
      payload.wearScore,
      payload.totalKm
    )
    .run();

  if (payload.latestHealth) {
    const reportId = `hr_${payload.vehicleId}_${Date.now()}`;
    await env.DB.prepare(
      `INSERT INTO health_reports (id, vehicle_id, device_id, fault_label, confidence, urgency, wear_score, reported_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?)`
    )
      .bind(
        reportId,
        payload.vehicleId,
        deviceId,
        payload.latestHealth.faultLabel,
        payload.latestHealth.confidence,
        payload.latestHealth.urgency,
        payload.wearScore,
        payload.latestHealth.reportedAt
      )
      .run();
  }

  return { vehicleId: payload.vehicleId, status: 'synced' };
}

export async function getFleetHealthOverview(env: Env) {
  const vehiclesRes = await env.DB.prepare(
    `SELECT v.id, v.label, v.vehicle_type, v.fuel_type, v.wear_score, v.total_km, v.updated_at,
            h.fault_label, h.confidence, h.urgency, h.reported_at
     FROM vehicles v
     LEFT JOIN health_reports h
       ON h.id = (
         SELECT id FROM health_reports hr
         WHERE hr.vehicle_id = v.id
         ORDER BY hr.reported_at DESC
         LIMIT 1
       )
     ORDER BY v.wear_score DESC`
  ).all<{
    id: string;
    label: string;
    vehicle_type: string;
    fuel_type: string;
    wear_score: number;
    total_km: number;
    updated_at: string;
    fault_label: string | null;
    confidence: number | null;
    urgency: string | null;
    reported_at: string | null;
  }>();

  const rows = vehiclesRes.results ?? [];
  const totalVehicles = rows.length;
  const avgWear =
    totalVehicles > 0
      ? Number(
          (
            rows.reduce((sum, r) => sum + r.wear_score, 0) / totalVehicles
          ).toFixed(1)
        )
      : 0;
  const highUrgencyCount = rows.filter((r) => r.urgency === 'high').length;

  return {
    summary: {
      totalVehicles,
      averageWearScore: avgWear,
      highUrgencyAlerts: highUrgencyCount,
    },
    vehicles: rows.map((r) => ({
      id: r.id,
      label: r.label,
      vehicleType: r.vehicle_type,
      fuelType: r.fuel_type,
      wearScore: r.wear_score,
      totalKm: r.total_km,
      updatedAt: r.updated_at,
      latestFault: r.fault_label ?? 'normal',
      confidence: r.confidence ?? 1.0,
      urgency: r.urgency ?? 'low',
      reportedAt: r.reported_at,
    })),
  };
}
