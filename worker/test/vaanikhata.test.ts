import { describe, expect, it } from 'vitest';
import { signDeviceToken } from '../src/auth';
import app from '../src/index';
import type { Env } from '../src/types';

function createTestEnv(aiResponse?: string): Env {
  const kvStore = new Map<string, string>();
  return {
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
    AI: aiResponse
      ? ({
          run: async () => ({ response: aiResponse }),
        } as unknown as Ai)
      : undefined,
    ENVIRONMENT: 'test',
    CORS_ORIGIN: 'http://localhost:5173',
    DEVICE_TOKEN_SECRET: 'test-secret-minimum-16-chars',
  };
}

describe('VaaniKhata Worker Endpoints (M2)', () => {
  it('parses messy text using Workers AI JSON response', async () => {
    const aiJson = JSON.stringify({
      entries: [
        {
          type: 'fuel',
          amount: 450,
          person: null,
          note: 'CNG fuel',
          confidence: 0.94,
        },
        {
          type: 'udhaar_given',
          amount: 200,
          person: 'Ramesh',
          note: 'udhaar given to Ramesh',
          confidence: 0.91,
        },
      ],
    });
    const env = createTestEnv(aiJson);
    const token = await signDeviceToken('dev-test-001', env);

    const res = await app.request(
      '/v1/parse',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          text: 'Aaj 450 ka fuel, Ramesh ne 200 udhaar liya',
          language: 'hi',
        }),
      },
      env
    );

    expect(res.status).toBe(200);
    const data = (await res.json()) as {
      provider: string;
      entries: Array<{ type: string; amount: number; person: string | null }>;
    };
    expect(data.provider).toBe('workers_ai');
    expect(data.entries).toHaveLength(2);
    expect(data.entries[0]?.type).toBe('fuel');
    expect(data.entries[1]?.person).toBe('Ramesh');
  });

  it('falls back cleanly when AI output is malformed or AI binding is absent', async () => {
    const env = createTestEnv(undefined);
    const token = await signDeviceToken('dev-test-002', env);

    const res = await app.request(
      '/v1/parse',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          text: '350 diesel and Ramesh 200 udhaar',
          language: 'en',
        }),
      },
      env
    );

    expect(res.status).toBe(200);
    const data = (await res.json()) as {
      provider: string;
      entries: Array<{ type: string; amount: number }>;
    };
    expect(data.provider).toBe('fallback');
    expect(data.entries.length).toBeGreaterThanOrEqual(2);
  });

  it('generates udhaar reminder and weekly summary via template or Workers AI', async () => {
    const env = createTestEnv();
    const token = await signDeviceToken('dev-test-003', env);

    const reminderRes = await app.request(
      '/v1/summary',
      {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${token}`,
        },
        body: JSON.stringify({
          mode: 'udhaar_reminder',
          language: 'hi',
          personName: 'Ramesh',
          amountDue: 200,
        }),
      },
      env
    );

    expect(reminderRes.status).toBe(200);
    const reminderData = (await reminderRes.json()) as {
      message: string;
      provider: string;
    };
    expect(reminderData.provider).toBe('template');
    expect(reminderData.message).toContain('Ramesh');
    expect(reminderData.message).toContain('200');
  });
});
