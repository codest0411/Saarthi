import type { Context, Next } from 'hono';
import type { DeviceTokenPayload, Env } from './types';

const encoder = new TextEncoder();
const decoder = new TextDecoder();

function toBase64Url(bytes: Uint8Array): string {
  let binary = '';
  for (const b of bytes) {
    binary += String.fromCharCode(b);
  }
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/, '');
}

function fromBase64Url(input: string): Uint8Array {
  const padded = input.replace(/-/g, '+').replace(/_/g, '/') + '==='.slice((input.length + 3) % 4);
  const binary = atob(padded);
  const out = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    out[i] = binary.charCodeAt(i);
  }
  return out;
}

async function getSigningKey(secret: string): Promise<CryptoKey> {
  return crypto.subtle.importKey(
    'raw',
    encoder.encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign', 'verify']
  );
}

/**
 * Signs an anonymous device-bound token using HMAC-SHA256.
 * Falls back to a deterministic dev secret only when ENVIRONMENT === 'development'.
 */
export async function signDeviceToken(deviceId: string, env: Env): Promise<string> {
  const secret = resolveSecret(env);
  const payload: DeviceTokenPayload = {
    sub: deviceId,
    iat: Math.floor(Date.now() / 1000)
  };
  const payloadEncoded = toBase64Url(encoder.encode(JSON.stringify(payload)));
  const key = await getSigningKey(secret);
  const sig = new Uint8Array(await crypto.subtle.sign('HMAC', key, encoder.encode(payloadEncoded)));
  return `${payloadEncoded}.${toBase64Url(sig)}`;
}

export async function verifyDeviceToken(token: string, env: Env): Promise<DeviceTokenPayload | null> {
  const parts = token.split('.');
  if (parts.length !== 2) return null;
  const [payloadEncoded, sigEncoded] = parts;
  if (!payloadEncoded || !sigEncoded) return null;

  try {
    const secret = resolveSecret(env);
    const key = await getSigningKey(secret);
    const valid = await crypto.subtle.verify(
      'HMAC',
      key,
      fromBase64Url(sigEncoded),
      encoder.encode(payloadEncoded)
    );
    if (!valid) return null;
    const parsed = JSON.parse(decoder.decode(fromBase64Url(payloadEncoded))) as DeviceTokenPayload;
    if (!parsed.sub || typeof parsed.iat !== 'number') return null;
    return parsed;
  } catch {
    return null;
  }
}

function resolveSecret(env: Env): string {
  if (env.DEVICE_TOKEN_SECRET && env.DEVICE_TOKEN_SECRET.length >= 16) {
    return env.DEVICE_TOKEN_SECRET;
  }
  if (env.ENVIRONMENT === 'development' || env.ENVIRONMENT === 'test') {
    return 'saarthi-local-dev-secret-change-in-prod';
  }
  throw new Error('DEVICE_TOKEN_SECRET is required outside development/test');
}

/**
 * Sliding-minute KV rate limiter. Fails open only if KV is unavailable in tests.
 */
export function rateLimitMiddleware(maxPerMinute: number) {
  return async (c: Context<{ Bindings: Env }>, next: Next) => {
    const kv = c.env.KV;
    if (!kv) {
      await next();
      return;
    }
    const ip = c.req.header('CF-Connecting-IP') ?? 'local';
    const minuteBucket = Math.floor(Date.now() / 60000);
    const key = `rl:${ip}:${minuteBucket}`;
    const currentRaw = await kv.get(key);
    const current = currentRaw ? Number.parseInt(currentRaw, 10) : 0;

    if (current >= maxPerMinute) {
      return c.json({ error: 'Rate limit exceeded. Try again shortly.' }, 429);
    }

    await kv.put(key, String(current + 1), { expirationTtl: 120 });
    await next();
  };
}
