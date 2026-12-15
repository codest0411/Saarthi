import { execFileSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import path from 'node:path';
import { build } from 'esbuild';

const root = process.cwd();
const distDir = path.join(root, 'dist');
const assetsDir = path.join(distDir, 'assets');

rmSync(distDir, { recursive: true, force: true });
mkdirSync(assetsDir, { recursive: true });

const apiBase =
  process.env.VITE_API_BASE_URL ||
  'https://saarthi-worker.chiragbhandarkar780.workers.dev';

// 1. Bundle TypeScript/React + Leaflet CSS & marker images with esbuild
await build({
  entryPoints: [path.join(root, 'src/main.tsx')],
  bundle: true,
  minify: true,
  format: 'esm',
  jsx: 'automatic',
  outfile: path.join(assetsDir, 'app.js'),
  loader: {
    '.png': 'dataurl',
    '.svg': 'dataurl',
  },
  define: {
    'import.meta.env.VITE_API_BASE_URL': JSON.stringify(apiBase),
    'process.env.NODE_ENV': '"production"',
  },
});

// 2. Compile Tailwind CSS
const twBin = path.join(
  root,
  'node_modules/.bin',
  process.platform === 'win32' ? 'tailwindcss.cmd' : 'tailwindcss'
);
execFileSync(
  twBin,
  [
    '-i',
    path.join(root, 'src/index.css'),
    '-o',
    path.join(assetsDir, 'tailwind.css'),
    '--minify',
  ],
  { stdio: 'inherit', shell: process.platform === 'win32' }
);

// 3. Emit production index.html
const rawHtml = readFileSync(path.join(root, 'index.html'), 'utf8');
const prodHtml = rawHtml.replace(
  '<script type="module" src="/src/main.tsx"></script>',
  `<link rel="stylesheet" href="/assets/app.css" />\n    <link rel="stylesheet" href="/assets/tailwind.css" />\n    <script type="module" src="/assets/app.js"></script>`
);
writeFileSync(path.join(distDir, 'index.html'), prodHtml, 'utf8');

// 4. Copy static public/ assets (favicon.png, saarthi-logo.png) & SPA fallback
const publicDir = path.join(root, 'public');
if (existsSync(publicDir)) {
  cpSync(publicDir, distDir, { recursive: true });
}
cpSync(path.join(distDir, 'index.html'), path.join(distDir, '404.html'));
console.log('Built dashboard/dist via esbuild + tailwindcss.');
