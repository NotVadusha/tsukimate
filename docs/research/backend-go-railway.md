# Decision draft: app backend in Go on Railway

Status: **approved 2026-11-25 ("do it on Railway, sort it out later"); applied to mvp-spec.md. Open legal risk: Railway DPA vs Art. 9 data (Risks 0, spec §19.2).** Reviewed 2026-11-25 (`.claude/autopilot/go-backend-review.md`, local); fixes applied below. Replaces mvp-spec §2 rows Backend / DB / Scheduler / Push, and every Workers / D1 / wrangler detail listed in "Spec changes" below. No backend code exists yet (only `spike/`), so the switch costs a spec edit, not a rewrite.

## Why

- One host for everything: the site already runs on Railway (`site/`), the user already pays for it.
- Go gives a single static binary, low memory (Railway bills by usage), real HTTP/2 and long-running processes. That removes three Workers workarounds in the spec: FCM instead of APNs (assumption 10), cron limits and batching math (§9), D1 query/time limits.
- Strong standard library: `net/http` routing with methods (Go 1.22+), `time` with embedded tz data (DST-safe planning), `crypto` for JWT/ES256, `encoding/json`, `embed` for prompts and migrations.

## Choices

| Area | Choice | Why / note |
|---|---|---|
| Language | Go 1.25+, standard library first | `net/http` ServeMux, `log/slog`, `embed`, `time/tzdata`. No web framework. |
| Database | **Railway Postgres**, `pgx/v5` | Concurrent writes from API + scheduler; `FOR UPDATE SKIP LOCKED` for claiming follow-ups; zero-downtime deploys of the API (a SQLite volume attaches to one instance only, so every API deploy would have a short outage; Postgres itself still restarts with downtime on upgrades). The spec's SQL (`ON CONFLICT … DO UPDATE … WHERE … RETURNING`, `UPDATE … RETURNING`, cascades) works in Postgres with small type changes. |
| Backups | **Nightly encrypted `pg_dump` from the Go service to an object store (Cloudflare R2 free tier or a Railway bucket) with a 30-day lifecycle rule.** One tested restore at T2 | Railway Hobby has **no** volume backups; Pro ($20/month) keeps daily 6 d / weekly 27 d / monthly 89 d, no point-in-time restore ([docs](https://docs.railway.com/reference/backups), [staff](https://station.railway.com/questions/request-to-increase-postgresql-manual-sn-d3c2d48b)). Privacy text changes from "point-in-time backups 30 days" to "nightly backups kept 30 days". |
| Region | **US East** | Closest to US users and Anthropic. EU West would not remove the US transfer (Railway Corp is a US company). |
| Migrations | Plain `.sql` files embedded with `embed`, a ~30-line runner with a `schema_migrations` table | No migration tool dependency. |
| Scheduler | In-process loop in the same service: every 5 min claim due follow-ups; daily check-in job; nightly retention + backup job | Claim with `SELECT … FOR UPDATE SKIP LOCKED` in one transaction, so two replicas or two overlapping runs never send twice. Daily jobs guarded by a `job_runs(name, day)` row so a restart never runs them twice. No Railway cron service needed. |
| Shutdown | `RAILWAY_DEPLOYMENT_DRAINING_SECONDS=60`; on SIGTERM stop the scheduler, `http.Server.Shutdown`, wait for background jobs (`sync.WaitGroup`) | Railway's default drain is 0 s ([docs](https://docs.railway.com/reference/deployments)); a killed chat turn would leave the cap slot and budget reservation taken. Replaces Workers `ctx.waitUntil` (§7 step 14) with a tracked goroutine on a detached context. |
| Time zones | `time` + embedded tzdata, plus one `localToInstant(date, clock, loc)` helper that implements Temporal "compatible" (gap → move forward, overlap → earlier instant) | Go `time.Date` does not say which instant it picks in a gap/overlap ([pkg.go.dev](https://pkg.go.dev/time#Date)). Keep the T5 DST tests (US + UK dates, gap and overlap). |
| Push | **Direct APNs** (HTTP/2, token auth, ES256 JWT with `crypto/ecdsa`: raw 64-byte r‖s signature, token reused 20–60 min) | FCM was chosen only because Workers could not do outbound HTTP/2 (spec assumption 10). Go can. Drops `firebase-ios-sdk` (none written yet) and Google from the processors. Needs the APNs auth key (.p8). The app sends `apns_token` + `apns_env` (`sandbox`/`production`, from its build); `410 Unregistered` / `400 BadDeviceToken` clear the token. Fallback library: `sideshow/apns2` (MIT). |
| LLM | `anthropic-sdk-go` (official), Claude Haiku 5.5, structured output, prompt caching | Same contract and limits as §7. |
| Validation | Typed structs + `json.Decoder.DisallowUnknownFields` + explicit `validate()` per request and per LLM reply | Replaces zod. |
| Billing | RevenueCat webhook + REST, plain `net/http` | Unchanged logic. |
| App Attest | Verify in Go (CBOR + x509 chain to Apple's root). Use a small maintained library if one passes review; else ~200 lines | **Risk**: needs a review at T2. |
| NY region (§19.1) | Domain behind **Cloudflare (free plan, proxied, SSL Full strict)** with the "Add visitor location headers" managed transform → `cf-region-code` (no plan restriction listed: [docs](https://developers.cloudflare.com/rules/transform/managed-transforms/reference/)). A Cloudflare rule adds a shared secret header | Railway has no geo headers. Test once at T15. Fallback: MaxMind GeoLite2. |
| Edge trust | Every `/v1/*` request without the Cloudflare secret header → 403. Client IP only from `CF-Connecting-IP`. Remove the `*.up.railway.app` domain from the API service | Otherwise anyone can skip Cloudflare and spoof `X-Forwarded-For` (rate limits) and the region. Cloudflare terminates TLS and sees traffic: the privacy table lists it as "network proxy, traffic passes through, not stored". |
| Secrets | Railway service variables | Replaces `wrangler secret`. |
| Site | Stays the separate Node service in `site/` for now; can fold into the Go service later (`http.FileServer` + the waitlist handler, ~1 h) | Not on the critical path. |

## Cost estimate (to check after a week of real load)

Railway Hobby: $5/month including $5 of usage (RAM ~$10/GB-month). Go API ~20–40 MB, Postgres ~150–250 MB ≈ $3/month of usage, inside the included $5. Backups on R2 free tier ≈ $0. Expected total **~$5–8/month** until ~1,000 MAU, in line with §14 "< $10/month". Moving to Railway Pro for its backups would be $20/month: not needed with the dump job. Hobby volumes max out at 5 GB. Domain extra. [estimate, not measured]

## Spec changes (what the approved version will edit)

- **Assumptions:** 10 (push) → direct APNs from Go; 12 (Workers Paid) → Railway Hobby.
- **§2 Tech stack:** Backend → Go on Railway; DB → Railway Postgres (`pgx`); Scheduler → in-process loop; Push → APNs; Tests → `go test` + Postgres; iOS deps drop `firebase-ios-sdk`.
- **§3 Commands:** `go test ./...` (needs `TEST_DATABASE_URL`, local Postgres in Docker or CI service container), `go run ./cmd/api`, `go run ./cmd/eval`, `railway up` from `backend/`.
- **§4 Structure:** `worker/` → `backend/` with `cmd/api`, `cmd/eval`, `internal/{httpapi,chat,memory,followups,safety,llm,apns,billing,attest,store}`, `migrations/`, `prompts/` embedded.
- **§5 Data model:** "D1" → Postgres. `INTEGER` unix seconds → `BIGINT`; 0/1 flags → `BOOLEAN`; money `REAL` → integer micro-dollars; `fcm_token` → `apns_token` + `apns_env`; add `job_runs(name, day)`; same tables, keys, cascades. Delete account = one transaction (was `batch()`).
- **§6 API:** "Worker asks RevenueCat" → "backend". `PATCH /v1/me {fcm_token}` → `{apns_token, apns_env}`. Webhook `INSERT OR IGNORE` → `INSERT … ON CONFLICT (id) DO NOTHING`.
- **§7 Chat turn:** same steps; SQL in Postgres syntax; "zod" → struct validation; step 14 `ctx.waitUntil` → tracked background goroutine.
- **§8 Memory rules:** event times via `localToInstant` (Temporal "compatible" semantics kept).
- **§9 Scheduler:** heading `Cron */15` → "in-process loop, every 5 min" (fixes an old 15/5 conflict); claim → `FOR UPDATE SKIP LOCKED` in a transaction; drop the Workers limits paragraph and the Queues note; step 7 pagination → one daily query guarded by `job_runs`; FCM → APNs (`apns-collapse-id`, `apns-expiration`, `apns-push-type: alert`, `apns-topic`).
- **§10 iOS:** push token from `registerForRemoteNotifications` sent as `apns_token` + `apns_env`; `aps-environment` entitlement; no FirebaseMessaging.
- **§11 Code style:** Go example (`planFollowups` with `time.Location`), rules: no globals except config, errors wrapped with `%w`, `context.Context` first.
- **§12 Testing:** same unit/integration cases, run with `go test` against a real Postgres; "two overlapping cron runs" → "two concurrent claim transactions"; add a backup-restore test at T2.
- **§13 Boundaries:** "secrets in `wrangler secret`" → Railway variables.
- **§14 Non-functional:** cost line; retention "keeps D1 under 10 GB" → "keeps the 5 GB Hobby volume small"; backups → nightly encrypted dump, 30 days.
- **§15/§16 Tasks:** T1 spike = APNs push from a Go binary on Railway to a real device (no Firebase); T2 = schema + auth on Postgres + backup job with one tested restore; T7 = scheduler loop + APNs + graceful shutdown; "works against `wrangler dev`" / "local Worker" → local `go run`; paths `worker/…` → `backend/…`.
- **§19:** NY detection `request.cf.regionCode` → `cf-region-code` header; vendors: Railway (SCCs + TIA, not DPF) hosts app + DB + site, Cloudflare = DNS/network proxy, Google/FCM removed. Same in `docs/research/laws.md` vendor table.
- **Other files:** `spike/README.md` (T1 steps for APNs .p8 + Go; `spike/fcm.mjs` becomes dead), `README.md` ("FCM sender"), `ai-companion-decision.md` (Workers + D1 mentions).
- **Privacy policy (`site/public/privacy.html`):** processors table: remove Google/FCM, change Cloudflare to "DNS and network proxy", Railway hosts app servers + database + website; §11 "stored by Cloudflare" → Railway. Needs the same legal review as the rest.

## Not decided here (left for the builder)

- App Attest library vs own code (decide at T2 after reading candidates).
- Whether to merge `site/` into the Go service.
- Exact Postgres backup retention on the Railway plan (must match the privacy policy).

## Risks

0. **Railway's DPA excludes special-category data (blocker).** DPA Exhibit A: "Sensitive Data or Special Categories of Data: None"; no DPF claim, so transfers rely on SCCs ([DPA](https://railway.com/legal/dpa)); staff: the standard DPA has no terms for intentionally processing health data and is not amended per customer ([forum](https://station.railway.com/questions/does-railway-s-standard-dpa-allow-proces-94437f26)). The app stores Art. 9 chat data on purpose. **Needs a lawyer's answer before approval.** The same question was never checked for Cloudflare D1 either, so it is open for the current plan too. If Railway is not acceptable for the database: keep the Go service on Railway and put Postgres at a host whose DPA covers special categories (e.g. a managed Postgres in the EU), or keep D1.
1. App Attest verification in Go has fewer battle-tested libraries than in JS. Mitigation: start T2 with it; fall back to DeviceCheck + rate limits if it slips (spec already has both).
2. Cloudflare's region header on the free plan is unverified. Mitigation: MaxMind GeoLite2.
3. Railway incident = whole product down (site + API + DB on one provider). Accepted for MVP; the nightly off-Railway dump (R2) is the recovery path.
