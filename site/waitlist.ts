// POST /api/waitlist: save one email for the launch email (privacy policy §2, §7).
// Stores only the email, the landing variant and the time. No IP address.

/** The one database call we need; node:sqlite (server.ts) and test fakes both provide it. */
export interface Db { prepare(sql: string): { bind(...values: unknown[]): { run(): Promise<unknown> } } }
export type Result = { status: number; body: Record<string, unknown> };

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/** Pure handler so tests can call it with a fake DB. */
export async function handleWaitlist(input: Record<string, unknown>, db: Db, now = new Date()): Promise<Result> {
  // Honeypot: a hidden field people never fill. Pretend it worked so bots learn nothing.
  if (typeof input.website === 'string' && input.website !== '') return { status: 200, body: { ok: true } };

  const email = typeof input.email === 'string' ? input.email.trim().toLowerCase() : '';
  if (email.length > 254 || !EMAIL.test(email)) return { status: 400, body: { error: 'invalid_email' } };

  const source = typeof input.page === 'string' && /^[a-z-]{1,32}$/.test(input.page) ? input.page : 'home';
  try {
    // A repeat signup is not an error, and the answer is the same, so nobody can test which emails are on the list.
    await db.prepare('INSERT OR IGNORE INTO waitlist (email, source, created_at) VALUES (?, ?, ?)')
      .bind(email, source, now.toISOString()).run();
  } catch {
    return { status: 503, body: { error: 'unavailable' } };
  }
  return { status: 200, body: { ok: true } };
}
