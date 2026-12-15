import { Hono } from 'hono';
import { cors } from 'hono/cors';
import { z } from 'zod';
import { rateLimitMiddleware, signDeviceToken, verifyDeviceToken } from './auth';
import { audioSampleSchema, storeAudioSampleInR2 } from './echoguard';
import type { Env } from './types';
import {
  generateSummaryMessage,
  parseLedgerWithAiFallback,
  parseRequestSchema,
  summaryRequestSchema,
} from './vaanikhata';

const app = new Hono<{ Bindings: Env; Variables: { deviceId?: string } }>();

app.use('/v1/*', async (c, next) => {
  const allowedOrigin = c.env.CORS_ORIGIN || 'http://localhost:5173';
  const middleware = cors({
    origin: allowedOrigin,
    allowMethods: ['GET', 'POST', 'OPTIONS'],
    allowHeaders: ['Content-Type', 'Authorization'],
    maxAge: 86400
  });
  return middleware(c, next);
});

app.use('/v1/*', rateLimitMiddleware(120));

app.get('/', (c) => {
  return c.json({
    service: 'saarthi-worker',
    status: 'ok',
    version: '0.1.0'
  });
});

app.get('/v1/health', async (c) => {
  let dbOk = false;
  try {
    const row = await c.env.DB.prepare('SELECT 1 AS ok').first<{ ok: number }>();
    dbOk = row?.ok === 1;
  } catch {
    dbOk = false;
  }

  return c.json(
    {
      service: 'saarthi-worker',
      environment: c.env.ENVIRONMENT ?? 'unknown',
      db: dbOk ? 'connected' : 'error',
      timestamp: new Date().toISOString()
    },
    dbOk ? 200 : 503
  );
});

const deviceAuthSchema = z.object({
  deviceId: z.string().min(8).max(128).optional(),
  platform: z.enum(['android', 'web']).default('android'),
  appVersion: z.string().min(1).max(32).default('0.1.0')
});

app.post('/v1/auth/device', async (c) => {
  const body = await c.req.json().catch(() => null);
  const parsed = deviceAuthSchema.safeParse(body ?? {});
  if (!parsed.success) {
    return c.json({ error: 'Invalid device registration payload', details: parsed.error.flatten() }, 400);
  }

  const deviceId = parsed.data.deviceId ?? crypto.randomUUID();

  await c.env.DB.prepare(
    `INSERT INTO devices (id, platform, app_version, last_seen_at)
     VALUES (?, ?, ?, datetime('now'))
     ON CONFLICT(id) DO UPDATE SET
       app_version = excluded.app_version,
       last_seen_at = datetime('now')`
  )
    .bind(deviceId, parsed.data.platform, parsed.data.appVersion)
    .run();

  const token = await signDeviceToken(deviceId, c.env);
  return c.json({ deviceId, token }, 201);
});

/**
 * Auth guard for device-authenticated endpoints (M2-M4).
 */
async function requireDeviceAuth(c: any, next: any) {
  const header = c.req.header('Authorization');
  if (!header || !header.startsWith('Bearer ')) {
    return c.json({ error: 'Missing bearer token' }, 401);
  }
  const payload = await verifyDeviceToken(header.slice(7).trim(), c.env);
  if (!payload) {
    return c.json({ error: 'Invalid device token' }, 401);
  }
  c.set('deviceId', payload.sub);
  await next();
}

// Placeholder endpoint contracts verified in later milestones
app.post('/v1/events/road', requireDeviceAuth, (c) =>
  c.json({ error: 'Road event ingestion lands in Milestone 4' }, 501)
);
app.get('/v1/roadmap', (c) =>
  c.json({ error: 'Roadmap tiles land in Milestone 4' }, 501)
);
app.post('/v1/parse', requireDeviceAuth, async (c) => {
  const body = await c.req.json().catch(() => null);
  const parsed = parseRequestSchema.safeParse(body);
  if (!parsed.success) {
    return c.json(
      { error: 'Invalid parse payload', details: parsed.error.flatten() },
      400
    );
  }
  const result = await parseLedgerWithAiFallback(
    parsed.data.text,
    parsed.data.language,
    c.env
  );
  return c.json(result, 200);
});

app.post('/v1/summary', requireDeviceAuth, async (c) => {
  const body = await c.req.json().catch(() => null);
  const parsed = summaryRequestSchema.safeParse(body);
  if (!parsed.success) {
    return c.json(
      { error: 'Invalid summary payload', details: parsed.error.flatten() },
      400
    );
  }
  const result = await generateSummaryMessage(parsed.data, c.env);
  return c.json(result, 200);
});
app.post('/v1/fleet/vehicles', requireDeviceAuth, (c) =>
  c.json({ error: 'Fleet vehicle sync lands in Milestone 4' }, 501)
);
app.get('/v1/fleet/health', (c) =>
  c.json({ error: 'Fleet health feed lands in Milestone 4' }, 501)
);
app.post('/v1/audio-sample', requireDeviceAuth, async (c) => {
  const body = await c.req.json().catch(() => null);
  const parsed = audioSampleSchema.safeParse(body);
  if (!parsed.success) {
    return c.json(
      {
        error: 'Invalid audio sample payload or missing explicit consent',
        details: parsed.error.flatten(),
      },
      400
    );
  }

  if (!c.env.R2) {
    return c.json({ error: 'R2 storage not configured' }, 503);
  }

  const deviceId = c.get('deviceId') ?? 'anonymous';
  const stored = await storeAudioSampleInR2(deviceId, parsed.data, c.env);
  return c.json(stored, 201);
});

export default app;
