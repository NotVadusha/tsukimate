# site/

Static site for Cloudflare Pages (mvp-spec §2). Pages serves `safety.html` at `/safety`, and so on.

Static files live in `public/`. `functions/` holds the one API route.

| File | What |
|---|---|
| `functions/api/waitlist.ts` | `POST /api/waitlist`: saves `{email, page}` to D1 (`migrations/0001_waitlist.sql`). Honeypot field `website`, same-origin check, 2 KB limit, no IP stored |
| `public/index.html` | Landing (from `design/drafts/landing-c.html`; images point to `assets/`) |
| `safety.html` | Public crisis protocol (CA SB 243 §22602(b)(2), WA ESHB 2225, OR, CT, GA) |
| `privacy.html` | Privacy policy (GDPR Art. 13, UK GDPR) + WA consumer health data section (`#health`, linked from the landing footer) |
| `terms.html` | Terms of use, with the Apple 3.1.2 subscription text |
| `legal.css` | Shared style for the three legal pages |

Commands (run in `site/`):

```bash
node --test test/                                  # waitlist tests
pnpm dlx wrangler@4 d1 migrations apply tsukimate-waitlist --local
pnpm dlx wrangler@4 pages dev --d1 DB=00000000-0000-0000-0000-000000000000   # local; pages dev does not pick up the D1 binding from wrangler.toml
pnpm dlx wrangler@4 d1 create tsukimate-waitlist   # once: put the id in wrangler.toml
pnpm dlx wrangler@4 d1 migrations apply tsukimate-waitlist --remote
pnpm dlx wrangler@4 pages deploy                   # uses wrangler.toml
```

## Before launch

The legal pages are drafts written from `mvp-spec.md` §14/§19 and `docs/research/laws.md`. They are not legal advice. Get them reviewed.

Fill every placeholder (`grep -n '\[' site/public/*.html`):

- `[OPERATOR FULL NAME]`, `[IČO]`, `[POSTAL ADDRESS]`: the Czech sole trader (privacy, terms)
- `[PRIVACY EMAIL]`, `[SUPPORT EMAIL]`: needed for App Store guideline 1.2 too
- `[UK REPRESENTATIVE NAME AND ADDRESS]`: UK GDPR Art. 27
- `[AGE ESTIMATION VENDOR]`, `[SAFEGUARD]`: Didit or Yoti (spec §19.1)
- `[DATE]` on each page; `[12 months]` report retention (my default)
- Prices in `terms.html` §4 must match `ios/Tsukimate/Paywall/Plan.swift` and App Store Connect
- `[YEAR]` crisis-referral count on `/safety`: publish after the first full calendar year

Also check:

- Every crisis number on `/safety` (spec decision 5) and in `Fixtures.crisisServices` in the app.
- Anthropic's current API terms still say API data is not used for training (privacy §6).
- Once the domain exists: add `og:url` and `og:image` (absolute URL to a 1200×630 share image) to `public/index.html`.
- After the launch email: delete every waitlist row (privacy §7).
- Without JavaScript the form still posts, but the visitor sees a JSON reply instead of a thank-you page.
