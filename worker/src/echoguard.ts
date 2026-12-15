import { z } from 'zod';
import type { Env } from './types';

export const audioSampleSchema = z.object({
  label: z.enum(['normal', 'belt_squeal', 'brake_grind', 'engine_knock']),
  vehicleType: z
    .enum(['auto_rickshaw', 'taxi', 'delivery_two_wheeler', 'other'])
    .default('auto_rickshaw'),
  sampleRate: z.number().int().min(8000).max(48000).default(16000),
  durationMs: z.number().int().min(500).max(10000).default(4000),
  consentGranted: z.literal(true),
  audioBase64: z.string().min(64).max(700_000),
});

function decodeBase64(base64: string): Uint8Array {
  const clean = base64.replace(/\s+/g, '');
  const binary = atob(clean);
  const bytes = new Uint8Array(binary.length);
  for (let i = 0; i < binary.length; i++) {
    bytes[i] = binary.charCodeAt(i);
  }
  return bytes;
}

export async function storeAudioSampleInR2(
  deviceId: string,
  payload: z.infer<typeof audioSampleSchema>,
  env: Env
): Promise<{ objectKey: string; bytesStored: number }> {
  if (!env.R2) {
    throw new Error('R2 bucket binding is not configured');
  }

  const bytes = decodeBase64(payload.audioBase64);
  const timestamp = Date.now();
  const objectKey = `audio-samples/${deviceId}/${timestamp}_${payload.label}.wav`;

  await env.R2.put(objectKey, bytes, {
    httpMetadata: { contentType: 'audio/wav' },
    customMetadata: {
      deviceId,
      label: payload.label,
      vehicleType: payload.vehicleType,
      sampleRate: String(payload.sampleRate),
      durationMs: String(payload.durationMs),
    },
  });

  return { objectKey, bytesStored: bytes.byteLength };
}
