# Local setup script for Saarthi (Windows PowerShell)
$ErrorActionPreference = "Stop"

Write-Host "==> 1. Setting up Cloudflare Worker (/worker)" -ForegroundColor Cyan
Push-Location worker
if (-not (Test-Path ".dev.vars")) {
    Copy-Item ".dev.vars.example" ".dev.vars"
    Write-Host "Created worker/.dev.vars from example."
}
npm install
npx wrangler d1 migrations apply saarthi-db --local
npx wrangler d1 execute saarthi-db --local --file=./seeds/seed.sql
npm run typecheck
npm test
Pop-Location

Write-Host "==> 2. Setting up Cloudflare Pages Dashboard (/dashboard)" -ForegroundColor Cyan
Push-Location dashboard
if (-not (Test-Path ".env")) {
    Copy-Item ".env.example" ".env"
}
npm install
npx tsc -b
Pop-Location

Write-Host "==> 3. Setting up Flutter Mobile App (/mobile)" -ForegroundColor Cyan
Push-Location mobile
flutter pub get
flutter analyze
Pop-Location

Write-Host "Setup complete! Run 'npx wrangler dev' in /worker, 'npm run dev' in /dashboard, and 'flutter run' in /mobile." -ForegroundColor Green
