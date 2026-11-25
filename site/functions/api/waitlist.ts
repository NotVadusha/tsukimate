// POST /api/waitlist: save one email for the launch email (privacy policy §2, §7).
// Stores only the email, the landing variant and the time. No IP address.

interface Env { DB: D1Database }
type Result = { status: number; body: Record<string, unknown> };

const EMAIL = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

/** Pure handler so tests can call it with a fake DB. */
export async function handleWaitlist(input: Record<string, unknown>, db: Pick<D1Database, 'prepare'>, now = new Date()): Promise<Result> {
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

export const onRequestPost: PagesFunction<Env> = async ({ request, env }) => {
  const json = (r: Result) => Response.json(r.body, { status: r.status, headers: { 'cache-control': 'no-store' } });

  // Only our own pages may post here.
  const origin = request.headers.get('origin');
  if (origin && new URL(origin).host !== new URL(request.url).host) return json({ status: 403, body: { error: 'forbidden' } });
  if (Number(request.headers.get('content-length') ?? 0) > 2048) return json({ status: 413, body: { error: 'too_large' } });

  let input: Record<string, unknown>;
  try {
    input = (request.headers.get('content-type') ?? '').includes('application/json')
      ? await request.json()
      : Object.fromEntries(await request.formData());
  } catch {
    return json({ status: 400, body: { error: 'bad_request' } });
  }
  return json(await handleWaitlist(input ?? {}, env.DB));
};
