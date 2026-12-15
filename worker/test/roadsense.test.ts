import { describe, expect, it } from 'vitest';
import { signDeviceToken } from '../src/auth';
import app from '../src/index';
import type { Env } from '../src/types';

function createRoadTestEnv() {
  const segments = new Map<
    string,
    {
      segment_key: string;
      center_lat: number;
      center_lng: number;
      road_name: string;
      quality_score: number;
      pothole_count: number;
      event_count: number;
      updated_at: string;
    }
  >();

  const vehicles = new Map<string, Record<string, unknown>>();
  const kvStore = new Map<string, string>();

  const mockDb = {
    prepare(sql: string) {
      return {
        bind(...args: unknown[]) {
          return {
            async run() {
              if (sql.includes('INSERT INTO road_segments')) {
                const [key, lat, lng, name, quality, potholes, count] = args as [
                  string,
                  number,
                  number,
                  string,
                  number,
                  number,
                  number,
                ];
                segments.set(key, {
                  segment_key: key,
                  center_lat: lat,
                  center_lng: lng,
                  road_name: name,
                  quality_score: quality,
                  pothole_count: potholes,
                  event_count: count,
                  updated_at: '2026-12-15T12:00:00Z',
                });
              } else if (sql.includes('UPDATE road_segments')) {
                const [quality, potholes, count, key] = args as [
                  number,
                  number,
                  number,
                  string,
                ];
                const prev = segments.get(key);
                if (prev) {
                  prev.quality_score = quality;
                  prev.pothole_count = potholes;
                  prev.event_count = count;
                }
              } else if (sql.includes('INSERT INTO vehicles')) {
                const [id, _dev, label, vType, fType, wear, km] = args as [
                  string,
                  string,
                  string,
                  string,
                  string,
                  number,
                  number,
                ];
                vehicles.set(id, {
                  id,
                  label,
                  vehicle_type: vType,
                  fuel_type: fType,
                  wear_score: wear,
                  total_km: km,
                  updated_at: '2026-12-15T12:00:00Z',
                  fault_label: 'normal',
                  confidence: 0.95,
                  urgency: 'low',
                  reported_at: '2026-12-15T12:00:00Z',
                });
              }
              return { success: true };
            },
            async first<T>() {
              if (sql.includes('FROM road_segments WHERE segment_key')) {
                const key = args[0] as string;
                return (segments.get(key) ?? null) as T;
              }
              if (sql.includes('SELECT 1')) {
                return { ok: 1 } as T;
              }
              return null as T;
            },
            async all<T>() {
              if (sql.includes('FROM road_segments')) {
                return { results: [...segments.values()] as T[] };
              }
              return { results: [] as T[] };
            },
          };
        },
        async all<T>() {
          if (sql.includes('FROM vehicles')) {
            return { results: [...vehicles.values()] as T[] };
          }
          return { results: [] as T[] };
        },
      };
    },
  } as unknown as D1Database;

  const env: Env = {
    DB: mockDb,
    KV: {
      get: async (k: string) => kvStore.get(k) ?? null,
      put: async (k: string, v: string) => {
        kvStore.set(k, v);
      },
    } as unknown as KVNamespace,
    ENVIRONMENT: 'test',
    CORS_ORIGIN: 'http://localhost:5173',
    DEVICE_TOKEN_SECRET: 'test-secret-minimum-16-chars',
  };

  return { env, segments };
}

describe('RoadSense & Fleet Endpoints (M4)', () => {
  it('ingests batch road events, aggregates segments, and returns roadmap', async () => {
    const { env } = createRoadTestEnv();
    const token = await signDeviceToken('dev-road-01', env);

    const postRes = await app.request(
      '/v1/events/road',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          events: [
            {
              id: 're-001',
              latRounded: 12.9716,
              lngRounded: 77.5946,
              eventType: 'pothole',
              severity: 0.85,
              speedKmh: 34,
              source: 'imu',
              recordedAt: '2026-12-15T10:00:00Z',
            },
            {
              id: 're-002',
              latRounded: 12.9718,
              lngRounded: 77.5949,
              eventType: 'rough_patch',
              severity: 0.55,
              speedKmh: 28,
              source: 'imu',
              recordedAt: '2026-12-15T10:00:05Z',
            },
          ],
        }),
      },
      env
    );

    expect(postRes.status).toBe(201);
    const postData = (await postRes.json()) as {
      accepted: number;
      segmentsUpdated: number;
    };
    expect(postData.accepted).toBe(2);
    expect(postData.segmentsUpdated).toBe(1);

    const mapRes = await app.request(
      '/v1/roadmap?bbox=77.45,12.85,77.80,13.10&zoom=13',
      undefined,
      env
    );
    expect(mapRes.status).toBe(200);
    const mapData = (await mapRes.json()) as {
      count: number;
      segments: Array<{ potholeCount: number; qualityScore: number }>;
    };
    expect(mapData.count).toBe(1);
    expect(mapData.segments[0]?.potholeCount).toBe(1);
    expect(mapData.segments[0]?.qualityScore).toBeLessThan(70);
  });

  it('syncs fleet vehicle and returns fleet health overview', async () => {
    const { env } = createRoadTestEnv();
    const token = await signDeviceToken('dev-fleet-01', env);

    const syncRes = await app.request(
      '/v1/fleet/vehicles',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          vehicleId: 'veh-auto-99',
          label: 'KA-01-SA-9901',
          vehicleType: 'auto_rickshaw',
          fuelType: 'cng',
          wearScore: 37.5,
          totalKm: 1240,
          latestHealth: {
            faultLabel: 'normal',
            confidence: 0.95,
            urgency: 'low',
            reportedAt: '2026-12-15T12:00:00Z',
          },
        }),
      },
      env
    );
    expect(syncRes.status).toBe(200);

    const healthRes = await app.request('/v1/fleet/health', undefined, env);
    expect(healthRes.status).toBe(200);
    const healthData = (await healthRes.json()) as {
      summary: { totalVehicles: number; averageWearScore: number };
      vehicles: Array<{ label: string }>;
    };
    expect(healthData.summary.totalVehicles).toBe(1);
    expect(healthData.summary.averageWearScore).toBe(37.5);
    expect(healthData.vehicles[0]?.label).toBe('KA-01-SA-9901');
  });
});
