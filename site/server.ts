// Tsukimate site server for Railway: static pages from public/ and POST /api/waitlist into SQLite.
// No dependencies: node:http + node:sqlite, Node 24+ runs this TypeScript file directly.
import { createServer, type IncomingMessage, type ServerResponse, type Server } from 'node:http';
import { readFile } from 'node:fs/promises';
import { readFileSync, mkdirSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { handleWaitlist, type Db, type Result } from './waitlist.ts';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const PUBLIC = path.join(HERE, 'public');
const TYPES: Record<string, string> = {
  '.html': 'text/html; charset=utf-8', '.css': 'text/css; charset=utf-8', '.js': 'text/javascript; charset=utf-8',
  '.png': 'image/png', '.jpg': 'image/jpeg', '.webp': 'image/webp', '.svg': 'image/svg+xml', '.ico': 'image/x-icon',
  '.txt': 'text/plain; charset=utf-8', '.json': 'application/json',
};
const SECURITY = { 'x-content-type-options': 'nosniff', 'referrer-policy': 'strict-origin-when-cross-origin', 'x-frame-options': 'DENY' };
const MAX_BODY = 2048;

/** Opens (and creates) the SQLite file and applies the migration. */
export function openDb(file: string): DatabaseSync {
  if (file !== ':memory:') mkdirSync(path.dirname(file), { recursive: true });
  const db = new DatabaseSync(file);
  db.exec('PRAGMA journal_mode = WAL; PRAGMA busy_timeout = 3000;');
  db.exec(readFileSync(path.join(HERE, 'migrations', '0001_waitlist.sql'), 'utf8'));
  return db;
}

/** Wraps node:sqlite in the small prepare/bind/run shape handleWaitlist expects. */
export const asDb = (db: DatabaseSync): Db => ({
  prepare: sql => { const st = db.prepare(sql); return { bind: (...v: unknown[]) => ({ run: async () => st.run(...(v as [])) }) }; },
});

// Simple per-IP limit against scripted signups. In memory: resets on deploy, fine for one instance.
const hits = new Map<string, { n: number; at: number }>();
function limited(ip: string, now = Date.now()): boolean {
  const h = hits.get(ip);
  if (!h || now - h.at > 10 * 60_000) { hits.set(ip, { n: 1, at: now }); if (hits.size > 10_000) hits.clear(); return false; }
  return ++h.n > 10;
}

function send(res: ServerResponse, status: number, body: string | Buffer, headers: Record<string, string> = {}) {
  res.writeHead(status, { ...SECURITY, ...headers });
  res.end(body);
}
const json = (res: ServerResponse, r: Result) => send(res, r.status, JSON.stringify(r.body), { 'content-type': 'application/json', 'cache-control': 'no-store' });

async function readBody(req: IncomingMessage): Promise<string | null> {
  let size = 0; const chunks: Buffer[] = [];
  for await (const c of req) { size += c.length; if (size > MAX_BODY) return null; chunks.push(c); }
  return Buffer.concat(chunks).toString('utf8');
}

async function waitlist(req: IncomingMessage, res: ServerResponse, db: Db) {
  if (req.method !== 'POST') return send(res, 405, 'Method not allowed', { allow: 'POST' });
  const origin = req.headers.origin;
  if (origin) { try { if (new URL(origin).host !== req.headers.host) return json(res, { status: 403, body: { error: 'forbidden' } }); } catch { return json(res, { status: 403, body: { error: 'forbidden' } }); } }
  if (Number(req.headers['content-length'] ?? 0) > MAX_BODY) return json(res, { status: 413, body: { error: 'too_large' } });
  const ip = String(req.headers['x-forwarded-for'] ?? '').split(',')[0].trim() || req.socket.remoteAddress || '?';
  if (limited(ip)) return json(res, { status: 429, body: { error: 'too_many' } });
  const raw = await readBody(req);
  if (raw === null) return json(res, { status: 413, body: { error: 'too_large' } });
  let input: Record<string, unknown>;
  try {
    input = String(req.headers['content-type'] ?? '').includes('application/json') ? JSON.parse(raw || '{}') : Object.fromEntries(new URLSearchParams(raw));
    if (!input || typeof input !== 'object' || Array.isArray(input)) throw new Error('not an object');
  } catch { return json(res, { status: 400, body: { error: 'bad_request' } }); }
  return json(res, await handleWaitlist(input, db));
}

async function serveStatic(req: IncomingMessage, res: ServerResponse) {
  if (req.method !== 'GET' && req.method !== 'HEAD') return send(res, 405, 'Method not allowed', { allow: 'GET, HEAD' });
  let rel: string;
  try { rel = decodeURIComponent(new URL(req.url ?? '/', 'http://x').pathname); } catch { return send(res, 400, 'Bad request'); }
  if (rel.includes('\0')) return send(res, 400, 'Bad request');
  if (rel.endsWith('/')) rel += 'index.html';
  const candidates = path.extname(rel) ? [rel] : [rel + '.html', rel + '/index.html']; // /safety -> safety.html
  for (const c of candidates) {
    const file = path.join(PUBLIC, path.normalize(c));
    if (!file.startsWith(PUBLIC + path.sep)) return send(res, 404, 'Not found');
    try {
      const data = await readFile(file);
      const type = TYPES[path.extname(file)] ?? 'application/octet-stream';
      const cache = type.startsWith('text/html') ? 'no-cache' : 'public, max-age=86400';
      res.writeHead(200, { ...SECURITY, 'content-type': type, 'cache-control': cache, 'content-length': String(data.length) });
      return res.end(req.method === 'HEAD' ? undefined : data);
    } catch { /* try the next candidate */ }
  }
  try {
    const page = await readFile(path.join(PUBLIC, '404.html'));
    return send(res, 404, req.method === 'HEAD' ? '' : page, { 'content-type': TYPES['.html'], 'cache-control': 'no-cache' });
  } catch { send(res, 404, 'Not found', { 'content-type': 'text/plain; charset=utf-8' }); }
}

export function createApp(sqlite: DatabaseSync): Server {
  const db = asDb(sqlite);
  return createServer(async (req, res) => {
    try {
      const url = req.url ?? '/';
      if (url === '/healthz') { sqlite.prepare('SELECT 1').get(); return send(res, 200, 'ok'); }
      if (url.split('?')[0] === '/api/waitlist') return await waitlist(req, res, db);
      return await serveStatic(req, res);
    } catch (err) {
      console.error(err);
      if (!res.headersSent) send(res, 500, 'Server error');
    }
  });
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const dbFile = process.env.DB_PATH ?? path.join(process.env.RAILWAY_VOLUME_MOUNT_PATH ?? path.join(HERE, 'data'), 'waitlist.db');
  const port = Number(process.env.PORT ?? 8080);
  createApp(openDb(dbFile)).listen(port, () => console.log(`tsukimate site on :${port}, db ${dbFile}`));
}
