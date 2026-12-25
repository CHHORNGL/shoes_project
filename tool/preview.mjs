import { createServer } from 'node:http';
import { readFile, stat } from 'node:fs/promises';
import { extname, resolve, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { gzipSync } from 'node:zlib';

const root = fileURLToPath(new URL('../build/web/', import.meta.url));
const port = Number(process.env.PORT || 8432);
const types = {
  '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.mjs': 'text/javascript',
  '.wasm': 'application/wasm', '.json': 'application/json', '.css': 'text/css',
  '.ttf': 'font/ttf', '.otf': 'font/otf', '.woff2': 'font/woff2', '.svg': 'image/svg+xml',
  '.webp': 'image/webp', '.png': 'image/png', '.jpg': 'image/jpeg',
};
const compressed = new Map();

try {
  await stat(resolve(root, 'index.html'));
} catch {
  console.error('Build the storefront with flutter build web --wasm --release first.');
  process.exit(1);
}

createServer(async (request, response) => {
  if (!['GET', 'HEAD'].includes(request.method)) {
    response.writeHead(405, { Allow: 'GET, HEAD' }).end();
    return;
  }
  try {
    const pathname = decodeURIComponent(new URL(request.url, 'http://localhost').pathname);
    const assetPath = pathname === '/' ? '/index.html'
      : pathname === '/favicon.ico' ? '/favicon.png' : pathname;
    const file = resolve(root, '.' + assetPath);
    if (!file.startsWith(resolve(root) + sep)) {
      response.writeHead(403).end();
      return;
    }
    const entry = await stat(file);
    if (!entry.isFile()) { response.writeHead(404).end(); return; }
    const ext = extname(file);
    const headers = { 'Content-Type': types[ext] || 'application/octet-stream',
      'Cross-Origin-Opener-Policy': 'same-origin', 'Cross-Origin-Embedder-Policy': 'credentialless',
      'Cache-Control': 'no-cache', Vary: 'Accept-Encoding' };
    let data;
    if (/\bgzip\b/.test(request.headers['accept-encoding'] || '') &&
        ['.js','.mjs','.wasm','.json','.html','.ttf','.otf'].includes(ext)) {
      let cached = compressed.get(file);
      if (!cached || cached.modified !== entry.mtimeMs) {
        cached = { modified: entry.mtimeMs, bytes: gzipSync(await readFile(file)) };
        compressed.set(file, cached);
      }
      data = cached.bytes;
      headers['Content-Encoding'] = 'gzip';
    } else {
      data = await readFile(file);
    }
    response.writeHead(200, { ...headers, 'Content-Length': data.length });
    response.end(request.method === 'HEAD' ? undefined : data);
  } catch {
    response.writeHead(404).end();
  }
}).listen(port, '127.0.0.1', () => console.log('STRIDE preview at http://127.0.0.1:' + port));
