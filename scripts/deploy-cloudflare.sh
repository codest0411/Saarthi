#!/usr/bin/env bash
set -euo pipefail

# Deploy Saarthi Worker + D1 + Pages Dashboard to Cloudflare.
# Prerequisite: npx wrangler login, and update database_id / kv id in worker/wrangler.toml.

echo "==> 1. Applying remote D1 migrations & deploying Worker"
cd worker
npm ci
npm run typecheck
npm test
npx wrangler d1 migrations apply saarthi-db --remote
npx wrangler deploy
cd ..

echo "==> 2. Building & deploying Dashboard to Cloudflare Pages"
cd dashboard
npm ci
npm run build
npx wrangler pages deploy dist --project-name saarthi-dashboard
cd ..

echo "Cloudflare deployment complete."
