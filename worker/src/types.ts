export interface Env {
  DB: D1Database;
  KV: KVNamespace;
  R2?: R2Bucket;
  AI?: Ai;
  ENVIRONMENT: string;
  CORS_ORIGIN: string;
  DEVICE_TOKEN_SECRET?: string;
}

export interface DeviceTokenPayload {
  sub: string;
  iat: number;
}
