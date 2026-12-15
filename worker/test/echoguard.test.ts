import { describe, expect, it } from 'vitest';
import { signDeviceToken } from '../src/auth';
import app from '../src/index';
import type { Env } from '../src/types';

function createR2TestEnv(): { env: Env; storedKeys: string[] } {
  const storedKeys: string[] = [];
  const kvStore = new Map<string, string>();
  const env: Env = {
    DB: {
      prepare: () => ({
        bind: () => ({
          run: async () => ({ success: true }),
          first: async () => ({ ok: 1 }),
        }),
      }),
    } as unknown as D1Database,
    KV: {
      get: async (k: string) => kvStore.get(k) ?? null,
      put: async (k: string, v: string) => {
        kvStore.set(k, v);
      },
    } as unknown as KVNamespace,
    R2: {
      put: async (key: string) => {
        storedKeys.push(key);
        return null;
      },
    } as unknown as R2Bucket,
    ENVIRONMENT: 'test',
    CORS_ORIGIN: 'http://localhost:5173',
    DEVICE_TOKEN_SECRET: 'test-secret-minimum-16-chars',
  };
  return { env, storedKeys };
}

describe('EchoGuard Audio Sample Upload (M3)', () => {
  it('rejects uploads without explicit consentGranted: true', async () => {
    const { env } = createR2TestEnv();
    const token = await signDeviceToken('dev-audio-01', env);
    const dummyWavB64 = btoa('RIFF' + '0'.repeat(80));

    const res = await app.request(
      '/v1/audio-sample',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          label: 'belt_squeal',
          consentGranted: false,
          audioBase64: dummyWavB64,
        }),
      },
      env
    );

    expect(res.status).toBe(400);
  });

  it('stores consent-granted audio sample in R2', async () => {
    const { env, storedKeys } = createR2TestEnv();
    const token = await signDeviceToken('dev-audio-02', env);
    const dummyWavB64 = btoa('RIFF' + '0'.repeat(80));

    const res = await app.request(
      '/v1/audio-sample',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          label: 'belt_squeal',
          vehicleType: 'auto_rickshaw',
          sampleRate: 16000,
          durationMs: 4000,
          consentGranted: true,
          audioBase64: dummyWavB64,
        }),
      },
      env
    );

    expect(res.status).toBe(201);
    const body = (await res.json()) as { objectKey: string; bytesStored: number };
    expect(body.objectKey).toContain('audio-samples/dev-audio-02/');
    expect(body.objectKey).toContain('_belt_squeal.wav');
    expect(body.bytesStored).toBeGreaterThan(60);
    expect(storedKeys).toHaveLength(1);
  });
});
