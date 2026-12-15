import { describe, expect, it } from 'vitest';
import app from '../src/index';
import type { Env } from '../src/types';

function createMockEnv(): Env {
  const kvStore = new Map<string, string>();

  const mockDb = {
    prepare(sql: string) {
      return {
        bind(..._args: unknown[]) {
          return {
            async run() {
              return { success: true };
            },
            async first<T>() {
              if (sql.includes('SELECT 1')) {
                return { ok: 1 } as T;
              }
              return null;
            },
            async all<T>() {
              return { results: [] as T[] };
            }
          };
        },
        async first<T>() {
          if (sql.includes('SELECT 1')) {
            return { ok: 1 } as T;
          }
          return null;
        }
      };
    }
  } as unknown as D1Database;

  const mockKv = {
    async get(key: string) {
      return kvStore.get(key) ?? null;
    },
    async put(key: string, value: string) {
      kvStore.set(key, value);
    }
  } as unknown as KVNamespace;

  return {
    DB: mockDb,
    KV: mockKv,
    ENVIRONMENT: 'test',
    CORS_ORIGIN: 'http://localhost:5173',
    DEVICE_TOKEN_SECRET: 'test-secret-minimum-16-chars'
  };
}

describe('Saarthi Worker M1 Foundation', () => {
  it('returns service info on GET /', async () => {
    const res = await app.request('/', undefined, createMockEnv());
    expect(res.status).toBe(200);
    const body = (await res.json()) as { service: string; status: string };
    expect(body.service).toBe('saarthi-worker');
    expect(body.status).toBe('ok');
  });

  it('checks D1 connectivity on GET /v1/health', async () => {
    const res = await app.request('/v1/health', undefined, createMockEnv());
    expect(res.status).toBe(200);
    const body = (await res.json()) as { db: string };
    expect(body.db).toBe('connected');
  });

  it('issues and validates an anonymous device token', async () => {
    const env = createMockEnv();
    const authRes = await app.request(
      '/v1/auth/device',
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ platform: 'android', appVersion: '0.1.0' })
      },
      env
    );
    expect(authRes.status).toBe(201);
    const authData = (await authRes.json()) as { deviceId: string; token: string };
    expect(authData.deviceId.length).toBeGreaterThan(8);
    expect(authData.token).toContain('.');

    const unauthRes = await app.request('/v1/events/road', { method: 'POST' }, env);
    expect(unauthRes.status).toBe(401);

    const badPayloadRes = await app.request(
      '/v1/events/road',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${authData.token}`
        },
        body: JSON.stringify({})
      },
      env
    );
    expect(badPayloadRes.status).toBe(400);
  });
});
