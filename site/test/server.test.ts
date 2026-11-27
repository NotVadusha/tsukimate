// End-to-end: real HTTP server on a random port with an in-memory SQLite database.
import { test, before, after } from 'node:test';
import assert from 'node:assert/strict';
import type { AddressInfo } from 'node:net';
import { createApp, openDb } from '../server.ts';

const db = openDb(':memory:');
const app = createApp(db);
let base = '';
before(() => new Promise<void>(r => app.listen(0, () => { base = `http://127.0.0.1:${(app.address() as AddressInfo).port}`; r(); })));
after(() => new Promise<void>(r => app.close(() => r())));

const post = (body: string, headers: Record<string, string> = { 'content-type': 'application/json' }) =>
  fetch(base + '/api/waitlist', { method: 'POST', headers, body });

test('serves pages, clean URLs and assets', async () => {
  for (const [p, type] of [['/', 'text/html'], ['/safety', 'text/html'], ['/privacy', 'text/html'], ['/legal.css', 'text/css'], ['/assets/yuki-peek.webp', 'image/webp']]) {
    const r = await fetch(base + p);
    assert.equal(r.status, 200, p);
    assert.match(r.headers.get('content-type') ?? '', new RegExp(type), p);
  }
  const miss = await fetch(base + '/nope');
  assert.equal(miss.status, 404);
  assert.match(await miss.text(), /isn.t in her notebook/);
});

test('never serves files outside public/', async () => {
  for (const p of ['/../server.ts', '/%2e%2e/server.ts', '/..%2fwaitlist.ts', '/assets/../../package.json']) {
    const r = await fetch(base + p);
    assert.notEqual(r.status, 200, p);
  }
});

test('saves a signup once, JSON and plain form posts both work', async () => {
  let r = await post(JSON.stringify({ email: ' Mia@Example.com ', page: 'friend' }));
  assert.deepEqual([r.status, await r.json()], [200, { ok: true }]);
  r = await post(JSON.stringify({ email: 'mia@example.com' }));
  assert.equal(r.status, 200);
  r = await post('email=form%40example.com&website=', { 'content-type': 'application/x-www-form-urlencoded' });
  assert.equal(r.status, 200);
  const rows = db.prepare('SELECT email, source FROM waitlist ORDER BY email').all();
  assert.deepEqual(rows.map(x => ({ ...x })), [{ email: 'form@example.com', source: 'home' }, { email: 'mia@example.com', source: 'friend' }]);
});

test('rejects bad input, other origins, big bodies and wrong methods', async () => {
  assert.equal((await post(JSON.stringify({ email: 'nope' }))).status, 400);
  assert.equal((await post('{not json')).status, 400);
  assert.equal((await post('[1]')).status, 400);
  assert.equal((await post(JSON.stringify({ email: 'x@y.co' }), { 'content-type': 'application/json', origin: 'https://evil.example' })).status, 403);
  assert.equal((await post(JSON.stringify({ email: 'a@b.co', pad: 'x'.repeat(3000) }))).status, 413);
  assert.equal((await fetch(base + '/api/waitlist')).status, 405);
  assert.equal((await fetch(base + '/healthz')).status, 200);
});

test('rate limit: the 11th signup from one IP in 10 minutes gets 429', async () => {
  const h = { 'content-type': 'application/json', 'x-forwarded-for': '203.0.113.9' };
  const codes = [];
  for (let i = 0; i < 11; i++) codes.push((await post(JSON.stringify({ email: `r${i}@example.com` }), h)).status);
  assert.deepEqual(codes.slice(0, 10), Array(10).fill(200));
  assert.equal(codes[10], 429);
});
