// node --test site/test/  (Node 23+ runs TypeScript directly)
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { handleWaitlist } from '../functions/api/waitlist.ts';

function fakeDB(fail = false) {
  const rows = new Map<string, { source: string; created_at: string }>();
  return {
    rows,
    prepare(sql: string) {
      return { bind: (email: string, source: string, at: string) => ({ run: async () => {
        if (fail) throw new Error('D1 down');
        assert.match(sql, /INSERT OR IGNORE/);
        if (!rows.has(email)) rows.set(email, { source, created_at: at });
      } }) };
    },
  } as any;
}

test('saves a normalized email with its landing variant', async () => {
  const db = fakeDB();
  const r = await handleWaitlist({ email: '  Ana@Example.COM ', page: 'friend' }, db, new Date('2026-11-25T10:00:00Z'));
  assert.deepEqual(r, { status: 200, body: { ok: true } });
  assert.deepEqual(db.rows.get('ana@example.com'), { source: 'friend', created_at: '2026-11-25T10:00:00.000Z' });
});

test('a repeat signup answers the same and keeps one row', async () => {
  const db = fakeDB();
  await handleWaitlist({ email: 'a@b.co' }, db);
  const r = await handleWaitlist({ email: 'A@b.co', page: 'boyfriend' }, db);
  assert.equal(r.status, 200);
  assert.equal(db.rows.size, 1);
  assert.equal(db.rows.get('a@b.co').source, 'home');
});

test('rejects bad emails and ignores odd page values', async () => {
  const db = fakeDB();
  for (const email of ['', 'nope', 'a@b', 'a b@c.d', 42, `${'x'.repeat(250)}@b.co`]) {
    assert.equal((await handleWaitlist({ email }, db)).status, 400, String(email));
  }
  await handleWaitlist({ email: 'c@d.co', page: '<script>' }, db);
  assert.equal(db.rows.get('c@d.co').source, 'home');
});

test('honeypot filled: pretends success, saves nothing', async () => {
  const db = fakeDB();
  const r = await handleWaitlist({ email: 'bot@spam.co', website: 'http://x' }, db);
  assert.equal(r.status, 200);
  assert.equal(db.rows.size, 0);
});

test('database error gives 503, not a false success', async () => {
  const r = await handleWaitlist({ email: 'a@b.co' }, fakeDB(true));
  assert.deepEqual(r, { status: 503, body: { error: 'unavailable' } });
});
