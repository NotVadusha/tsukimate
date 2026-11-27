# site/

Landing page, legal pages and the waitlist API, hosted on Railway as one small Node service (no dependencies).

| File | What |
|---|---|
| `server.ts` | `node:http` server: static files from `public/` (clean URLs: `/safety` → `safety.html`), `POST /api/waitlist`, `GET /healthz`. Per-IP limit of 10 signups / 10 min, same-origin check, 2 KB body limit, no IP stored |
| `waitlist.ts` | Validation and insert for one signup (`{email, page}`, lower case, deduplicated, honeypot field `website`) |
| `migrations/0001_waitlist.sql` | SQLite table, applied at start-up |
| `public/index.html` | Landing (from `design/drafts/landing-c.html`) |
| `public/safety.html` | Public crisis protocol (CA SB 243 §22602(b)(2), WA ESHB 2225, OR, CT, GA) |
| `public/privacy.html` | Privacy policy (GDPR Art. 13, UK GDPR) + WA consumer health data section (`#health`) |
| `public/terms.html` | Terms of use, with the Apple 3.1.2 subscription text |
| `public/fonts.css`, `public/fonts/` | Self-hosted M PLUS Rounded 1c + Zen Maru Gothic (OFL), latin + latin-ext only, from the Google Fonts css2 API. To add a weight, fetch the css2 URL with a Chrome user agent and keep only the `/* latin */` and `/* latin-ext */` blocks |
| `public/vendor/` | GSAP 3.12.5 + ScrollTrigger and three.js 0.170.0, self-hosted so no visitor IP goes to a CDN |
| `public/404.html` | Branded not-found page (served with status 404) |
| `railway.json` | Railpack build, `node server.ts`, health check, 1 replica (SQLite needs a single instance) |

Commands (run in `site/`, Node 24+ runs the `.ts` files directly):

```bash
npm test                      # 10 tests: waitlist logic + real HTTP server on SQLite
npm start                     # http://localhost:8080, database in site/data/waitlist.db
```

Railway setup (once): new service from this repo, root directory `/site`, add a volume mounted at `/data`
(the server reads `RAILWAY_VOLUME_MOUNT_PATH`), then generate a domain. Optional `DB_PATH` overrides the file path.
Read the list: `railway ssh` into the service and run `sqlite3 /data/waitlist.db 'select * from waitlist'`, or add an export route later.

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
- Accept Railway's data processing terms. Open legal question: Railway's DPA lists no special categories of data (mvp-spec §19.2).
