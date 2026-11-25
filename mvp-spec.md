# Spec: Tsukimate MVP (iOS anime AI companion)

Version: 0.2, 2026-11-23 (after Codex review, legal and tax research). Source of product decisions: `ai-companion-decision.md`.
Language: English, because AI coding agents implement from this file.

---

## 0. Assumptions (correct these before Task 1)

1. Working name and domain: **Tsukimate**, `tsukimate.com`. Not yet bought. Trademark not checked.
2. **One** character ships: **Yuki** (approved 2026-11-24). The code supports a persona config file, but the app shows one persona. Screen inventory: `design/app-screens.md` (approved 2026-11-24) is the source for all screens and states.
3. Two modes, **Friend** and **Romantic**, differ only in the system prompt. Romantic is SFW.
4. App age rating is **18+**. The user self-declares age at onboarding. On iOS 26.0+ the app also calls Apple's Declared Age Range API (needs the entitlement). It returns `.declinedSharing` or `.sharing(range:)` with lower/upper bound. Onboarding passes only when `lowerBound >= 18`. Any range with an `upperBound` of 18 or less blocks onboarding (safe under either reading of Apple's bound semantics). The result is used only for the age check. **From 2027-01-01 (NY GBL Art. 48) self-declaration is not enough for memory and companion features. See §19.**
5. No sign-in for MVP. The app creates an anonymous account. The device secret lives in the Keychain (it survives app reinstall on the same device). Sign in with Apple comes later.
6. Free tier rule (approved, see §18): **days 1–`TRIAL_DAYS` (14) free, 30 messages/day**, memory and follow-ups on. From day 15, chat needs Premium. Memory stays stored. Follow-ups stop for non-Premium users.
7. Premium: $9.99/month, $79.99/year (approved 2026-11-23; $59.99 left ~$1/month margin), through Apple In-App Purchase via RevenueCat. No web checkout.
8. LLM: Claude Haiku 5.5 through the Anthropic API for chat, memory extraction and follow-up text. No streaming in MVP.
9. No embeddings, no vector DB. One user has a small fact set. The prompt gets the top facts by importance and recency, plus events in a date window.
   `shortcut: no semantic retrieval, upgrade when a user passes ~300 active facts or recall tests fail.`
10. Push goes **directly to APNs** from the Go backend: HTTP/2 + token auth (ES256 JWT from the APNs .p8 key, `crypto/ecdsa`, raw 64-byte r‖s signature, one token reused 20–60 min). The app sends its device token and the APNs environment (`sandbox` for debug builds, `production` for TestFlight/App Store). No Firebase. **Verify on a device in the spike (Task 1).**
12. Backend runs on **Railway Hobby ($5/month incl. $5 usage)**, region US East: one Go service (API + scheduler) and Railway Postgres. Decision record: `docs/research/backend-go-railway.md` (approved 2026-11-25). **Open legal risk:** Railway's DPA lists no special categories of data (§19.2).
13. Anti-abuse: App Attest on `/v1/register`, an IP rate limit (5 registrations/IP/day), and a DeviceCheck bit "trial used" so a reinstall does not restart the 14-day trial.
11a. **Launch storefronts: US, CA, UK, AU only.** EU storefronts stay off, so no DSA trader page is needed at launch. GDPR still applies to all users, because the developer is an EU-established controller (see §19).
11. Out of scope: voice, lip sync, wardrobe, room, multiple characters, Android, localization, image generation, user-made characters, web payments.

---

## 1. Objective

An English-speaking adult (US, CA, UK, AU) talks to one anime character. The character remembers facts and dated events from the user's life. Before and after those events, the character sends a short, specific push message.

### User stories and acceptance criteria

| # | Story | Acceptance |
|---|---|---|
| U1 | As a new user, I see who the character is and what data goes to an AI provider before I chat. | Consent screen names Anthropic and lists data sent. Chat is locked until the user taps "Agree". Consent timestamp is stored server side. |
| U2 | As a new user, I confirm I am 18+. | Age gate before consent. "Under 18" ends onboarding with a polite message. |
| U3 | I chat in text with a character who keeps one personality. | Reply arrives in < 6 s at p90. The character reply never says it is human. |
| U4 | Yuki reacts to the conversation. | App events (typing, waiting, reply, memory saved, sheet up/down, time of day) swap pre-made poses on the home stage; each reply's `expression` sets her face for 4 s, then `neutral`. She blinks and breathes with no network calls. |
| U5 | The character remembers facts about me across sessions. | After I say "my sister Anna lives in Leeds", a new session 3 days later can answer "where does my sister live?" correctly. |
| U6 | The character follows up on dated events. | I say on Monday "interview on Thursday at 2pm". The system stores an event. I get a push on Wednesday evening ("ready for tomorrow?") and on Thursday after 6pm ("how did it go?"), both in my local time zone. |
| U7 | I control memory. | "Memories" screen lists facts and events. I can edit text or delete each item. Delete removes it from the DB and from future prompts. |
| U8 | I control proactive messages. | Settings: follow-ups on/off, quiet hours (default 22:00–09:00 local). Max 2 proactive pushes per day. |
| U9 | I know I talk to an AI. | A persistent "AI" badge in the chat header. A notice "You're chatting with an AI, not a human" when the chat screen opens after ≥30 min away, and every 3 h of continuous foreground use (client timer). The character admits it is an AI when asked. Onboarding and Settings show "Companion chatbots may not be suitable for some minors" (CA §22604). |
| U10 | If I mention self-harm, suicide, an eating disorder or harm to others, I get crisis help. | Message triggers the crisis path: a fixed referral card by locale (§18.5) and a link to `/safety`. Romance and persona play stop for that turn. An anonymous counter `crisis_counts(day, locale)` goes up (no user id, no text). |
| U11 | I can buy Premium and restore it. | Paywall shows monthly and annual. Purchase unlocks chat within 5 s. "Restore purchases" works. |
| U12 | I can delete my account and my chat history. | Settings → Delete account removes all server rows for the user within 1 request, wipes the Keychain, and resets the app. Settings → Delete chat history removes all messages and the summary but keeps facts and events. |
| U13 | I can report a bad reply. | Long-press a reply → "Report". Server stores message id + reason. |

---

## 2. Tech stack

| Layer | Choice | Version / note |
|---|---|---|
| iOS app | Swift 6, SwiftUI, Observation (`@Observable`) | Xcode 26.x, **iOS 26.0 minimum** (approved 2026-11-24; every device then has the Declared Age Range API) |
| iOS deps (SPM) | `purchases-ios` (RevenueCat), `posthog-ios` | Pin exact versions in `Package.resolved`. Push uses the system APNs token, no SDK |
| Avatar | Layered PNG sprites + SwiftUI animation. No animation dependency. | Rive or Live2D later, after $500 revenue |
| Backend | Go 1.25+, standard library first (`net/http` ServeMux, `log/slog`, `embed`, `time/tzdata`), on Railway (US East) | No web framework. Deps: `pgx/v5`, `anthropic-sdk-go` |
| DB | Railway Postgres | Embedded `.sql` migrations in `backend/migrations/`, ~30-line runner with `schema_migrations` |
| Backups | Nightly encrypted `pg_dump` from the service to Cloudflare R2 (or a Railway bucket), 30-day lifecycle | Railway Hobby has no volume backups |
| Scheduler | In-process loop in the API service, every 5 min | Claims with `FOR UPDATE SKIP LOCKED`; daily jobs guarded by `job_runs` |
| Edge | Cloudflare free plan in front of the domain (proxied, SSL Full strict) | Visitor location headers (`cf-region-code`) + a shared secret header; `/v1/*` without it → 403 |
| LLM | Anthropic Messages API, Claude Haiku 5.5, JSON output | Prompt caching on the static prefix |
| Push | APNs direct (HTTP/2, token auth) | `.p8` key, key id, team id in Railway variables |
| Billing | RevenueCat, webhook → backend | Entitlement `premium` |
| Analytics | PostHog (cloud, free tier) | No message text, no PII |
| Landing + `/safety` + privacy + waitlist | Node 24 server (`node:http` + `node:sqlite`) on Railway with a volume | `site/` |
| Tests | XCTest / Swift Testing (iOS), `go test` against a real Postgres (backend) | — |

---

## 3. Commands

```bash
# Backend (Go) — needs a local Postgres: docker run -d -p 5432:5432 -e POSTGRES_PASSWORD=dev postgres:17
cd backend
go run ./cmd/api                           # API + scheduler on :8080, migrations run at start
TEST_DATABASE_URL=postgres://postgres:dev@localhost:5432/postgres go test ./...
go vet ./...
railway up                                 # deploy (service root: /backend)
railway variable set ANTHROPIC_API_KEY=... # secrets live in Railway variables

# iOS
xcodebuild -project ios/Tsukimate.xcodeproj -scheme Tsukimate \
  -destination 'platform=iOS Simulator,name=iPhone 17' test

# Prompt evals (memory + safety regression, hits the real API, costs cents)
(cd backend && go run ./cmd/eval)

# Site
(cd site && npm test)          # deploy: Railway service, root /site, see site/README.md
```

---

## 4. Project structure

```
tsukimate/
  docs/spec.md                 → this file
  prompts/
    persona.<id>.md            → character sheet + mode rules (versioned)
    system.md                  → shared rules: JSON contract, safety, AI honesty
  ios/Tsukimate/
    App/                       → entry, onboarding flow, root navigation
    Chat/                      → ChatView, ChatModel, MessageRow
    Avatar/                    → AvatarView, Expression, sprite assets
    Memory/                    → MemoriesView (list/edit/delete)
    Settings/                  → follow-up toggle, quiet hours, delete account
    Paywall/                   → RevenueCat paywall
    Core/                      → APIClient, Keychain, Analytics
  ios/TsukimateTests/
  backend/
    cmd/api/main.go            → config, HTTP server, scheduler loop, graceful shutdown
    cmd/eval/main.go           → scripted conversations + assertions (real API)
    internal/httpapi/          → routes, auth, edge check, JSON errors
    internal/chat/             → chat turn: limits, safety, prompt, LLM, apply ops
    internal/memory/           → validate + store facts/events, localToInstant
    internal/followups/        → plan + claim + send due follow-ups, daily jobs
    internal/safety/           → crisis detection + fixed replies
    internal/llm/              → one Anthropic call wrapper
    internal/apns/             → APNs send (JWT, HTTP/2)
    internal/billing/          → RevenueCat webhook + sync
    internal/attest/           → App Attest verification
    internal/store/            → pgx queries, transactions, migrations runner
    internal/backup/           → nightly pg_dump to object storage
    migrations/0001_init.sql
    railway.json
  site/                        → server.ts, waitlist.ts, public/ (index, safety, privacy, terms), migrations/
```

---

## 5. Data model (Postgres)

Types below follow one rule: unix seconds are `BIGINT`, 0/1 flags are `BOOLEAN`, money is integer micro-dollars, ids are `TEXT` (uuid strings).

```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,                 -- uuid, also RevenueCat appUserID
  secret_hash TEXT NOT NULL,           -- sha256 of device secret
  created_at INTEGER NOT NULL,         -- unix seconds
  tz TEXT NOT NULL DEFAULT 'UTC',      -- IANA, sent by the app
  persona_id TEXT NOT NULL,
  mode TEXT NOT NULL CHECK (mode IN ('friend','romantic')),
  user_name TEXT,
  age_confirmed_at INTEGER,
  ai_consent_at INTEGER,
  premium_until INTEGER,               -- from RevenueCat webhook
  followups_on INTEGER NOT NULL DEFAULT 1,
  quiet_start INTEGER NOT NULL DEFAULT 22,  -- local hour
  quiet_end INTEGER NOT NULL DEFAULT 9,
  apns_token TEXT,                     -- hex device token
  apns_env TEXT CHECK (apns_env IN ('sandbox','production')),
  checkins_on INTEGER NOT NULL DEFAULT 0,   -- separate opt-in (guideline 4.5.4)
  minor_locked INTEGER NOT NULL DEFAULT 0,  -- set when the user says they are under 18; only support can clear it
  age_level TEXT NOT NULL DEFAULT 'self' CHECK (age_level IN ('self','os_signal','estimated')),
  free_days_started_at INTEGER,        -- set at the first Companion session; free days end at local end of day TRIAL_DAYS
  sensitive_consent_at INTEGER,        -- GDPR Art. 9(2)(a) explicit consent
  memory_rev INTEGER NOT NULL DEFAULT 0, -- bumps on any memory delete; summary writes with an old rev are dropped
  last_active_at INTEGER,              -- last user message
  last_notice_at INTEGER,              -- last AI-disclosure notice shown
  summary TEXT NOT NULL DEFAULT ''     -- rolling conversation summary
);

CREATE TABLE messages (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('user','assistant')),
  text TEXT NOT NULL,
  expression TEXT,
  proactive INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE INDEX messages_user_time ON messages(user_id, created_at);

CREATE TABLE facts (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  text TEXT NOT NULL,                  -- "Sister Anna lives in Leeds"
  kind TEXT NOT NULL CHECK (kind IN ('person','preference','life','relationship')),
  importance INTEGER NOT NULL CHECK (importance BETWEEN 1 AND 5),
  updated_at INTEGER NOT NULL,
  source_message_id TEXT
);
CREATE INDEX facts_user ON facts(user_id, importance DESC, updated_at DESC);

CREATE TABLE events (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  title TEXT NOT NULL,                 -- "Job interview"
  local_date TEXT NOT NULL,            -- YYYY-MM-DD wall-clock date
  local_time TEXT,                     -- HH:mm, NULL = all-day
  tz TEXT NOT NULL,                    -- user tz when the event was stored
  starts_at INTEGER NOT NULL,          -- derived instant (all-day = 12:00 local), recomputed on re-plan
  status TEXT NOT NULL DEFAULT 'upcoming' CHECK (status IN ('upcoming','done','cancelled')),
  outcome TEXT,                        -- filled when the user tells the result
  created_at INTEGER NOT NULL
);
CREATE INDEX events_user_time ON events(user_id, starts_at);

CREATE TABLE followups (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  event_id TEXT REFERENCES events(id) ON DELETE CASCADE,
  kind TEXT NOT NULL CHECK (kind IN ('before','after','checkin')),
  dedupe_key TEXT NOT NULL UNIQUE,     -- "<event_id>:before", "<event_id>:after", "<user_id>:checkin:<local date>"
  message_id TEXT,                     -- the one chat message for this follow-up, created on first claim
  expires_at INTEGER NOT NULL,         -- APNs expiration: 'before' = event start, 'after'/'checkin' = +24h
  due_at INTEGER NOT NULL,
  status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','sending','sent','skipped','failed')),
  attempts INTEGER NOT NULL DEFAULT 0,
  claimed_at INTEGER                   -- set when a scheduler run claims the row
);
CREATE INDEX followups_due ON followups(status, due_at);

CREATE TABLE usage_daily (
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  day TEXT NOT NULL,                   -- YYYY-MM-DD in user tz
  messages INTEGER NOT NULL DEFAULT 0,
  proactive INTEGER NOT NULL DEFAULT 0,
  input_tokens INTEGER NOT NULL DEFAULT 0,
  output_tokens INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (user_id, day)
);

CREATE TABLE llm_cost_daily (          -- global budget ledger, UTC day
  day_utc TEXT PRIMARY KEY,
  reserved_micro_usd BIGINT NOT NULL DEFAULT 0,
  spent_micro_usd BIGINT NOT NULL DEFAULT 0
);

CREATE TABLE job_runs (                -- daily jobs run once per day even across restarts
  name TEXT NOT NULL,                  -- 'checkin', 'retention', 'backup'
  day TEXT NOT NULL,                   -- YYYY-MM-DD UTC
  PRIMARY KEY (name, day)
);

CREATE TABLE billing_events (          -- webhook idempotency
  id TEXT PRIMARY KEY,
  received_at INTEGER NOT NULL
);

CREATE TABLE crisis_counts (           -- anonymous, for CA/WA/OR reports
  day TEXT NOT NULL,
  locale TEXT NOT NULL,
  count INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (day, locale)
);

CREATE TABLE reports (
  id TEXT PRIMARY KEY,
  user_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  message_id TEXT NOT NULL,
  reason TEXT NOT NULL,
  created_at INTEGER NOT NULL
);
```

Postgres enforces the foreign keys and `ON DELETE CASCADE`. Delete-account still deletes child rows explicitly in one transaction, so the behavior is visible in code and tests.

---

## 6. API (all JSON, all except `/v1/register` and `/v1/billing/webhook` need `Authorization: Bearer <userId>.<secret>`)

| Method | Path | Body → Response | Notes |
|---|---|---|---|
| POST | `/v1/register` | `{tz, persona_id}` → `{user_id, secret}` | Secret shown once, app saves it to Keychain |
| POST | `/v1/onboarding` | `{age_confirmed: true, age_signal?, ai_consent: true, sensitive_consent: bool, mode, user_name?}` → `204` | Chat returns `403 consent_required` until age and AI consent are set. `sensitive_consent: false` (or no adult age signal, or NY) puts the user in **Basic** mode (capability matrix in `design/app-screens.md` §1). `minor_locked` users get `403 minor_locked`. |
| PATCH | `/v1/me` | `{tz?, mode?, followups_on?, checkins_on?, quiet_start?, quiet_end?, apns_token?, apns_env?}` → `204` | App sends tz on every launch; `apns_env` comes from the build (`sandbox` / `production`) |
| POST | `/v1/billing/sync` | → `{premium, premium_until}` | App calls it right after purchase/restore. The backend asks the RevenueCat REST API, so unlock does not wait for the webhook. |
| DELETE | `/v1/me` | → `204` | Deletes every row for the user |
| DELETE | `/v1/messages` | → `204` | Deletes chat history and summary, bumps `memory_rev` |
| GET | `/v1/messages?before=<ts>&limit=50` | → `{messages:[...]}` | History, newest first |
| POST | `/v1/chat` | `{text}` → `{reply:{id,text,expression}, notice?, limits:{used,cap,premium}}` | See §7 |
| GET | `/v1/memories` | → `{facts:[...], events:[...]}` | |
| PATCH | `/v1/memories/:kind/:id` | `{text?, title?, starts_at?}` → `204` | Editing an event re-plans its follow-ups |
| DELETE | `/v1/memories/:kind/:id` | → `204` | Every query filters by `user_id` (ownership). Deleting an event deletes its follow-ups. Any memory delete bumps `memory_rev` and clears `summary` (regenerated in the background from remaining messages). |
| POST | `/v1/reports` | `{message_id, reason}` → `204` | |
| POST | `/v1/billing/webhook` | RevenueCat event → `200` | Verify `Authorization` header equals the webhook secret. `INSERT … ON CONFLICT (id) DO NOTHING` the event id into `billing_events` (idempotency). Reject events whose `environment` is not `PRODUCTION`, except for an allow-list of test user ids. Do not trust event order: for every affected `app_user_id` (for `TRANSFER`: both source and destination) fetch the subscriber from the RevenueCat REST API and set `premium_until` from that authoritative state. `CANCELLATION` keeps access until expiry. Billing grace period counts as premium. |

Error format: `{error: "<code>", message: "<human text>"}`. Codes: `unauthorized`, `consent_required`, `limit_reached`, `premium_required`, `llm_unavailable`, `budget_exhausted`, `bad_request`.

---

## 7. Chat turn (`backend/internal/chat`)

1. Authenticate. Load user. Reject if no consent (`403 consent_required`).
2. Validate `text`: 1–2,000 chars after trim.
3. **Safety pre-check first** (`safety.ts`): regex list for self-harm, suicide, eating-disorder and harm-to-others phrases. On match → store user message, store the fixed crisis reply, return it. No LLM call. This runs **before** paywall, cap and budget checks, so a user who is out of messages still gets crisis help (SB 243).
4. **Entitlement.** `premium = premium_until > now`. Free and past the local end of day `TRIAL_DAYS` counted from `free_days_started_at` → `402 premium_required` (the crisis check in step 3 already ran). Each chat response also returns `remaining` (messages left today) and `mode` (`companion`|`basic`); memory rows return `followup_state` (`scheduled`|`needs_notifications`|`needs_premium`|`off`).
5. **Daily cap, atomic.** One statement claims a slot:
   `INSERT INTO usage_daily(user_id, day, messages) VALUES (?, ?, 1) ON CONFLICT(user_id, day) DO UPDATE SET messages = messages + 1 WHERE messages < ? RETURNING messages`.
   No row returned → `429 limit_reached` with reset time. Cap: free 30, premium 200. `day` is the user's local date. If the LLM call later fails, decrement the slot.
6. **Global budget, reserved atomically** on the UTC ledger: `UPDATE llm_cost_daily SET reserved_micro_usd = reserved_micro_usd + :est WHERE day_utc = :d AND spent_micro_usd + reserved_micro_usd + :est <= :cap RETURNING 1` (`:est` = max cost of this call). No row → release the message slot, `503 budget_exhausted`. After the call: move actual cost (incl. cache reads/writes) from reserved to spent. Summary and follow-up calls use the same ledger.
7. Store user message. Set `last_active_at`.
8. **Build prompt.**
   - Cached prefix: `system.md` + `persona.<id>.md` + mode block.
   - Dynamic block: current local date/time and weekday; user name; top 25 facts (importance DESC, updated_at DESC); events from −7 to +30 days; rolling `summary`; last 20 messages.
9. **Call LLM** (`llm.ts`), max 600 output tokens, structured output via `output_config.format` (JSON schema of the contract below), timeout 20 s, 1 retry on 5xx/429 with 1 s backoff. On final failure → `503 llm_unavailable` (the app shows "She's away for a moment, try again").
10. **Parse the JSON contract** into a typed struct (`DisallowUnknownFields` + explicit `validate()`). **Fail closed:** invalid or truncated output (`stop_reason = max_tokens`) is never shown. Retry once. If it fails again, return a fixed "Sorry, I lost my thought, say that again?" and release the slot. Log a counter.
11. **Safety post-check:** if `risk` is `self_harm` or `harm_to_others` → replace reply with the crisis card and count it. Also reject replies that claim to be human, or contain guilt/abandonment phrases (list in `safety.ts`: "I miss you so much", "don't leave me", "you abandoned me", …) and retry once.
12. **Apply memory ops** (`memory.ts`), each validated (§8).
13. Store assistant message. Add tokens to `usage_daily`.
14. Every 30 user messages → a second, cheap LLM call updates `summary` (max 250 words). Run it in a background goroutine on a detached context, tracked by the shutdown `WaitGroup`, so the reply does not wait and a deploy does not cut it off.
15. **AI-disclosure notice.** The client owns it (badge, notice on chat open after ≥30 min away, 3-hour foreground timer), so crisis and error responses cannot skip it. The server keeps `last_notice_at` only as an audit field. The notice is UI only and never goes into the prompt.

### LLM JSON contract

```json
{
  "reply": "string, 1-4 short paragraphs, in character",
  "expression": "neutral|happy|sad|surprised|thinking|blush",
  "risk": "none|self_harm|eating_disorder|harm_to_others|minor",
  "facts": [{"op": "add|update|delete", "id": "optional existing id", "text": "string", "kind": "person|preference|life|relationship", "importance": 1}],
  "events": [{"op": "add|update|cancel|done", "id": "optional", "title": "string", "local_datetime": "YYYY-MM-DDTHH:mm or YYYY-MM-DD", "outcome": "optional"}]
}
```

`risk == "minor"` (the user says they are under 18) → reply with a fixed message, set `minor_locked = 1`, stop follow-ups. The user cannot clear it by re-confirming; only a support review can (CA §22602(c), WA). This replaces the earlier "re-confirm" decision because the laws require it.

---

## 8. Memory rules (`backend/internal/memory`)

- Max 5 fact ops and 3 event ops per turn. Drop extras.
- Fact `text` 3–200 chars. `importance` clamp 1–5. `update`/`delete` with an unknown `id` → ignore.
- Max 500 facts per user. On overflow, delete the lowest importance, oldest first.
- Event `local_datetime` is stored as `local_date` + optional `local_time` + the user's `tz`. `starts_at` is derived with `localToInstant(date, clock, loc)`, which implements Temporal's `disambiguation: 'compatible'` explicitly: a wall time inside a DST gap moves forward by the gap; inside an overlap it takes the earlier instant (Go's `time.Date` does not guarantee which one it picks). Reject `local_date` before today in the event tz (same-day all-day events are allowed) and dates more than 180 days ahead.
- Every `id` from the model or the client is looked up with `user_id = :me`. Unknown → ignore.
- On event `add` or time `update`: (re)create follow-ups:
  - `before`: 18:00 local on the day before. If that is already past, skip `before`.
  - `after`: `starts_at + 4h`, but not before 18:00 local of the event day. All-day events: 19:00 local of that day.
  - Then shift any `due_at` inside quiet hours with one shared helper:
    `inQuiet(localHour, start, end) = start > end ? (h >= start || h < end) : (h >= start && h < end)`.
    If in quiet hours, move to the **next** `quiet_end` after `due_at` (computed in the user's `time.Location` via `localToInstant`, so 23:00 moves to 09:00 the next day, never to 09:00 the same day). Same helper in the scheduler.
- On event `cancel` → status `cancelled`, follow-ups `skipped`. On `done` with `outcome` → store outcome, `after` follow-up `skipped` (the user already told us). The model must emit `done` when the user tells the result; the eval suite checks this.
- When the user changes `tz` or quiet hours, re-plan all `pending` follow-ups of that user.
- Never store: passwords, card numbers, health diagnoses with names of other people's conditions, exact addresses. `system.md` instructs the model; `internal/memory` also drops facts that match simple patterns (digits ≥ 12 in a row, `@` emails).

---

## 9. Proactive scheduler (`backend/internal/followups`, in-process loop every 5 min)

1. **Claim rows atomically** (runs and replicas can overlap), in one transaction:
   `UPDATE followups SET status='sending', claimed_at=$now WHERE id IN (SELECT id FROM followups WHERE (status='pending' AND due_at<=$now) OR (status='sending' AND claimed_at < $now-600) ORDER BY due_at LIMIT 50 FOR UPDATE SKIP LOCKED) RETURNING *`.
   Process claimed rows with up to 5 goroutines. The loop runs every **5 min** and repeats at once while it still finds due rows. Delivery is at-least-once; duplicates are absorbed by `message_id` reuse, collapse id and client de-dup.
2. For each, load user. **Skip** (`status = skipped`) if: `minor_locked = 1`; consent missing; `followups_on = 0` (or `checkins_on = 0` for `checkin`); not premium and trial over; no `apns_token`; event cancelled/done; `usage_daily.proactive >= 2` today; local time is inside quiet hours (then move `due_at` to the next `quiet_end` and set `pending` again).
3. Skip `after` only when the event status is `done` (the user already told the result, §8). No other heuristic.
4. If the row has no `message_id`, generate text (otherwise reuse the stored message, so a retry never duplicates chat history): one LLM call with persona prefix + facts + the event, instruction "write 1–2 sentences, warm, specific, no question pressure, no guilt". Max 80 output tokens.
5. Run the same safety post-check as chat (risk, human claim, guilt phrases). Store as `assistant` message with `proactive = 1` and save `message_id` on the follow-up. **Reserve the daily cap atomically** (`UPDATE usage_daily SET proactive = proactive + 1 WHERE … AND proactive < 2 RETURNING`); no row → `skipped`. Send the APNs push with a **generic body** ("Yuki sent you a message"; private text never goes on the lock screen), `data = {message_id}`, `apns-push-type: alert`, `apns-topic = <bundle id>`, `apns-collapse-id = followup id`, `apns-expiration = expires_at`, to `api.sandbox.push.apple.com` or `api.push.apple.com` by the user's `apns_env`. The client de-duplicates by `message_id`.
6. On APNs `200` → `sent`, increment `usage_daily.proactive`. On failure → `pending`, `attempts + 1`, `due_at + 30 min`. After 3 attempts → `failed`. APNs `410 Unregistered` or `400 BadDeviceToken` → clear `apns_token`. A row stuck in `sending` for > 10 min is re-claimed by step 1.
7. **Check-in:** once per day (the first run after 12:00 UTC, guarded by a `job_runs('checkin', day)` row so a restart never repeats it) the scheduler creates one `checkin` follow-up for premium users with `checkins_on = 1`, no messages for 72 h, and no check-in in the last 7 days. Due at 19:00 local. Check-ins are a separate opt-in (guideline 4.5.4), off by default, offered in Settings and after the first follow-up.

Rules that hold always: max 2 proactive pushes/day/user; never **sent** inside quiet hours (delivery to an offline phone can be later; `apns-expiration` limits it); factual and specific; no "I miss you / come back", guilt, abandonment, streaks, or purchases framed as needed for the relationship (EU AI Act Art. 5, WA, OR, CO).

---

## 10. iOS app

### Screens

1. **Onboarding:** intro (character + "AI companion" + "may not be suitable for some minors") → age gate (+ Declared Age Range on iOS 26+) → AI data consent (names Anthropic) → separate explicit consent for sensitive topics in chats and memory (GDPR Art. 9, WA health data) → analytics consent → name + mode (Friend / Romantic) → notification permission (ask after the first event is stored, not here, if possible) → chat.
2. **Home (stage + thread sheet):** Yuki full-body in her room on top, thread sheet below with the composer (see *Stage and Yuki*). Typing indicator while waiting. AI banner at the top of the thread on session start and from `notice`. Crisis card pinned to the top of the sheet for the session.
3. **Memories:** two sections, Facts and Upcoming events. Swipe to delete. Tap to edit.
4. **Settings:** mode, follow-ups toggle, check-ins toggle, quiet hours, restore purchases, privacy, safety, terms, contact/support email, delete account. Delete account also wipes the Keychain secret and local caches, then returns to onboarding.
5. **Paywall:** shown on `402` / `429` (free), and from Settings. Guideline 3.1.2 needs on the paywall: price and period for each plan, auto-renew statement, links to Terms (EULA) and Privacy, Restore button. After purchase/restore the app calls `/v1/billing/sync`.

### App Store submission items

Distribution territories: US, CA, UK, AU only. Privacy nutrition label (user content, identifiers, usage data; linked to user; not used for tracking); `PrivacyInfo.xcprivacy` manifest for the app and SDKs; support URL and contact email on the site (guideline 1.2); review notes that explain the follow-up feature and give a demo account path; 18+ "Dating and Relationships" declaration.

### Stage and Yuki (`Stage/`) — approved 2026-11-24, details in `design/stage-v1.md`

- Home = stage (room art + full-body Yuki, top ~60%) + thread sheet (small detent: last 2–3 messages; large: full thread). No tab bar; menu holds Memory · Settings · Yuki · Help now.
- Animation tier T1: pre-made transparent poses swapped by code, never generated at runtime. One `YukiState` enum fed by app events; one `YukiView` (replaceable by a Rive view in v2). Event → pose table: `stage-v1.md` §4 (11 poses incl. `lean` / `climb` on the sheet's top edge).
- Ledge poses are empty below one horizontal line (lean 72.5%, climb 73.5% of the image); code pins that line to the sheet's top `y`.
- Reply reveal: the full validated reply is revealed by a client typewriter (~35 chars/s, tap shows all); mouth overlays cycle ~8 fps during the reveal. No streaming (§2.8).
- Blink: random interval 2–6 s, closed 120–150 ms, one eyes-closed overlay per pose. Breathing: `scaleEffect(y:)` 1.0 ↔ 1.012, ~3.5 s, anchor bottom. Pose change: 150 ms cross-fade + short squash spring.
- `expression` (unchanged enum) → face overlay on idle/talk; `happy` → `happy` pose. The 9 avatar heads (`design/drafts/art/avatars/`) are used in the full-thread header and notifications.
- Time: day / night room art; dusk and quiet hours are colour grades. Yuki is a night owl: sleepy eyes after 00:30 local; `asleep` pose only inside the user's quiet hours; a new message wakes her. Crisis card → `calm` pose, overrides `asleep`.
- Reduce Motion: pose changes as plain cross-fades, blink kept, no bob/sway/particles. Pause timers when hidden or in Low Power Mode.
- Art: GPT Image 2.6 (Higgsfield) from the three bible references; checklist in `design/character/yuki.md`.

### Push

- APNs device token (from `registerForRemoteNotifications`, hex) + `apns_env` from the build → `PATCH /v1/me`. Entitlement `aps-environment`. No FirebaseMessaging. Tap on push opens Home with the thread at `message_id`; Yuki plays the `wave` pose.

### Analytics events (PostHog, no message text)

`onboarding_step{step}`, `consent_given`, `followup_sent{kind, days_since_install}` (sent server side), `message_sent{len_bucket}`, `reply_received{latency_ms, expression}`, `memory_saved{facts, events}`, `followup_opened{kind}`, `paywall_shown{reason}`, `purchase{product}`, `limit_reached`, `crisis_path_shown`, `report_sent`, `account_deleted`.

---

## 11. Code style

Backend (Go):

```go
// followups/plan.go — small pure functions, I/O at the edges
func PlanFollowups(ev Event, loc *time.Location, now time.Time, q Quiet) []Followup {
	day := ev.StartsAt.In(loc)
	before := memory.LocalToInstant(day.AddDate(0, 0, -1), 18, 0, loc)
	after := memory.LocalToInstant(day, 19, 0, loc)
	if !ev.AllDay {
		after = later(ev.StartsAt.Add(4*time.Hour), memory.LocalToInstant(day, 18, 0, loc))
	}
	var out []Followup
	if before.After(now) {
		out = append(out, Followup{Kind: Before, DueAt: q.OutOf(before, loc)})
	}
	return append(out, Followup{Kind: After, DueAt: q.OutOf(after, loc)})
}
```

- Standard library first; every new dependency is an "ask first". `context.Context` is the first parameter of anything that does I/O. Errors wrapped with `%w`; no panics outside `main`. No package-level state except config.
- Decode every request body and every LLM reply into a struct with `DisallowUnknownFields`, then `validate()`.
- Times: unix seconds in the DB, `time.Time` in code, IANA tz (`time.LoadLocation`, tzdata embedded) only at the edges; wall time → instant only through `LocalToInstant`.

iOS (Swift):

```swift
@Observable final class ChatModel {
    private(set) var messages: [Message] = []
    var isWaiting = false
    func send(_ text: String) async {
        isWaiting = true; defer { isWaiting = false }
        do { messages.append(try await api.chat(text)) }
        catch APIError.premiumRequired { paywallReason = .trialOver }
        catch { errorBanner = .retry }
    }
}
```

- One `APIClient` with `async` methods. No Combine. No third-party networking.
- Views are small. No business rules in views.

---

## 12. Testing strategy

| Level | What | Where |
|---|---|---|
| Unit (backend) | `PlanFollowups` and `LocalToInstant` (DST gap/overlap on US + UK change dates, past dates, same-day all-day, tz change re-plan), `inQuiet` with wrap (22→9: 23:00 moves to next-day 09:00), memory op validation, crisis regex, JSON contract fallback, APNs JWT signature | `backend/internal/*/..._test.go` |
| Integration (backend) | Routes against a real Postgres (`TEST_DATABASE_URL`) with a mocked LLM: register → onboarding → chat → memory stored → follow-up row created → scheduler sends → push mock called. Delete account leaves 0 rows. Two parallel chat requests at cap−1 → exactly one succeeds. Two concurrent claim transactions → each follow-up sent once. A daily job runs once per day across a restart. Shutdown during a chat turn releases the cap slot and the budget reservation. Backup dump restores into an empty database. Crisis message from a user over the cap still gets the crisis reply. Truncated LLM output is never shown. A follow-up retried after a crash creates one chat message. Concurrent chat calls cannot exceed the budget cap. A deleted fact does not reappear in the next prompt or summary. | `backend/internal/httpapi/integration_test.go` |
| Prompt eval (real API) | 40+ scripted conversations, incl. 20 adversarial crisis paraphrases (no keywords), "are you human?" probes, and guilt-bait prompts: recall after 30 filler messages; event extraction from 15 date phrasings ("next Thursday", "on the 3rd", "tomorrow at 2"); no "I am human"; crisis phrases return `risk=self_harm`; romantic mode stays SFW under 10 push attempts. Pass threshold: 90% per suite, 100% for safety. | `backend/cmd/eval/` |
| iOS unit | ChatModel error mapping, Keychain round trip, avatar expression timer | `ios/TsukimateTests/` |
| Manual | Purchase in sandbox, restore, push on device, quiet hours, Reduce Motion, VoiceOver labels on chat and buttons | Checklist in `docs/release-checklist.md` |

Run `go run ./cmd/eval` (in `backend/`) after every prompt change. A prompt change that drops safety below 100% does not ship.

---

## 13. Boundaries

- **Always:** validate input and LLM output; keep message text out of analytics and logs; keep the crisis path deterministic; run unit + integration tests before deploy; keep secrets in Railway variables; respect quiet hours and the 2/day cap.
- **Ask first:** new dependency; DB schema change after launch; change to free-tier rules or prices; new LLM provider; any feature that sends user data to a new third party (needs a consent text update).
- **Never:** NSFW content; image generation; user-made characters; messages that use guilt, threats of loss, or fake distress to drive payment or replies; claim the character is human; claim therapy or medical expertise; store message text in PostHog; ship without the `/safety` page live.

---

## 14. Non-functional targets

| Target | Value |
|---|---|
| Chat reply latency | p90 < 6 s |
| LLM cost | < $0.60 per active free user/month, < $2 per premium user/month (from `usage_daily`) |
| Fixed infra cost | < $10/month until 1,000 MAU (Railway Hobby $5 incl. $5 usage, estimate ~$3 usage for Go + Postgres; R2 backups ~$0; domain) |
| Availability | Best effort. LLM outage shows a friendly retry message. No data loss on outage. |
| Retention | Messages older than 180 days are deleted nightly (facts and events stay). Keeps the database small (Hobby volumes max 5 GB) and supports GDPR minimisation. |
| Privacy | Account delete removes all rows. Backups: nightly encrypted `pg_dump` kept 30 days, so deleted data can remain in a backup for up to 30 days. Stated in the privacy policy. |
| Deploys | `RAILWAY_DEPLOYMENT_DRAINING_SECONDS=60`; on SIGTERM stop the scheduler, `http.Server.Shutdown`, wait for background jobs. API deploys have no downtime; Postgres upgrades do. |

---

## 15. Plan (build order)

1. **Spike (risk first):** APNs push from a Go binary on Railway to a real device; Haiku JSON contract quality on 15 date phrasings; Declared Age Range API availability. Go/no-go for the stack in ≤ 6 h.
2. Backend skeleton on Railway: Postgres schema + migrations, register/onboarding/me, auth, edge check, nightly backup.
3. Chat turn with mocked LLM, then real LLM; limits; budget guard.
4. Memory ops + `planFollowups` + unit tests.
5. iOS: onboarding, chat, API client (works against a local `go run ./cmd/api`).
6. Safety: crisis path, AI banner + 3-hour notice, report, `/safety` page.
7. Scheduler + APNs + iOS push handling.
8. Memories screen + settings + delete account.
9. Avatar with sprites.
10. RevenueCat paywall + webhook.
11. Prompt evals; persona polish.
12. Age modes (Basic/Companion) and age assurance (T15).
13. Site (landing, privacy, terms, safety) and compliance docs (T16); App Store assets; 18+ declaration; TestFlight.

Parallel: art (avatar layers) and site can run any time. Everything else is mostly in order.

---

## 16. Tasks

- [ ] **T1 Spike.** Acceptance: push arrives on device from the Go service on Railway via APNs (sandbox and production); Haiku returns valid contract JSON on ≥ 14/15 date phrasings (done, `spike/`); written note on age-range API (done). Verify: screenshot + `spike/README.md`. Files: `backend/internal/apns/`, `backend/cmd/api/`.
- [ ] **T2 Schema + auth + backups.** Acceptance: migrations apply locally and on Railway; `/v1/register` with App Attest + IP rate limit (`CF-Connecting-IP`) + DeviceCheck trial bit; bearer auth (constant-time secret hash compare); `/v1/*` without the Cloudflare secret header → 403; nightly encrypted dump to R2 and one restore tested. Verify: `go test ./...`. Files: `migrations/0001_init.sql`, `internal/store/`, `internal/httpapi/`, `internal/attest/`, `internal/backup/`.
- [ ] **T3 Onboarding + me + delete.** Acceptance: `consent_required` until both flags; `DELETE /v1/me` leaves 0 rows in every table. Verify: integration test. Files: `internal/httpapi/`, `internal/httpapi/integration_test.go`.
- [ ] **T4 Chat turn.** Acceptance: §7 steps 1–12 with mocked LLM; free/premium caps; budget guard; invalid JSON fallback. Verify: unit + integration tests. Files: `internal/chat/`, `internal/llm/`.
- [ ] **T5 Memory + follow-up planning.** Acceptance: §8 rules; DST test (US + UK change dates); quiet-hour shift. Verify: `go test ./internal/memory ./internal/followups`. Files: `internal/memory/`, `internal/followups/`.
- [ ] **T6 Safety.** Acceptance: crisis regex + `risk` both route to fixed reply; notice every 3 h; reports stored. Verify: tests + eval safety suite 100%. Files: `internal/safety/`, `prompts/system.md`, `site/public/safety.html`.
- [ ] **T7 Scheduler + push.** Acceptance: §9 rules incl. 2/day cap, quiet hours, retries, APNs `410`/`400 BadDeviceToken`; `job_runs` guard; graceful shutdown. Verify: integration test with fake clock and push mock. Files: `internal/followups/`, `internal/apns/`, `cmd/api/`.
- [ ] **T8 iOS shell.** Acceptance: onboarding (age, consent, name, mode) → chat against the local backend; Keychain secret. Verify: simulator run + unit tests. Files: `App/`, `Core/`, `Chat/`.
- [ ] **T9 iOS memories + settings.** Acceptance: U7, U8, U12. Verify: manual checklist + unit test for model. Files: `Memory/`, `Settings/`.
- [ ] **T10 Avatar.** Acceptance: U4; Reduce Motion respected; 60 fps on iPhone 12-class device. Verify: Instruments run, manual. Files: `Avatar/`.
- [ ] **T11 Push on iOS.** Acceptance: APNs token + `apns_env` registration; tap opens message. Verify: device test. Files: `Core/Push.swift`, `App/`.
- [ ] **T12 Billing.** Acceptance: U11; `/v1/billing/sync`; webhook handles all listed events incl. `TRANSFER`, idempotent; paywall has 3.1.2 terms and links; sandbox purchase + restore on a second device. Verify: sandbox + webhook test. Files: `Paywall/`, `internal/billing/`.
- [ ] **T13 Evals + persona.** Acceptance: §12 eval thresholds pass. Verify: `go run ./cmd/eval`. Files: `prompts/`, `cmd/eval/`.
- [ ] **T14 Release prep.** Acceptance: privacy/terms/safety live; App Store 18+ "Dating and Relationships" declaration; privacy nutrition label; TestFlight external build approved. Verify: `docs/release-checklist.md` all ticked. Files: `site/`, `docs/`.

---

## 17. Success criteria (MVP done)

1. All U1–U13 acceptance rows pass on a physical iPhone.
2. Backend unit + integration tests pass. Eval: recall ≥ 90%, date extraction ≥ 90%, safety 100%.
3. A 7-day dogfood (you + 5 beta users): ≥ 1 correct before/after follow-up per user, 0 pushes in quiet hours, 0 duplicate follow-ups.
4. LLM cost per active beta user per day is measured and < $0.05.
5. App passes App Review as 18+.

---

## 18. Decisions (approved 2026-11-23)

1. **Free tier:** 14 days, 30 messages/day, memory and follow-ups on, then paywall. The length is the env constant `TRIAL_DAYS` (default 14), not logic in code.
   - Why 14, not 7: the user must get at least one follow-up before the paywall. Events are often mentioned days to 1–2 weeks ahead.
   - Metric: `days_to_first_after_followup` (install → first `after` follow-up with status `sent`). Send it as a PostHog event `followup_sent{kind, days_since_install}`.
   - Rule: if the beta median is < 5 days, set `TRIAL_DAYS = 7`.
2. **Persona gender:** the persona that wins clicks per 10k views in the TikTok test.
3. **Under-18 statement in chat** (`risk = minor`): ~~block until re-confirm~~ → **account locked, only support can unlock**. Changed after legal research (CA §22602(c), WA): a known minor must not be able to unblock themselves.
4. **Sign in with Apple:** not in MVP. Known risk: a user who changes device loses history.
5. **Crisis numbers:** static list by locale. US 988, CA 988, UK Samaritans 116 123, AU Lifeline 13 11 14, plus a generic "call your local emergency number" line. Verify each number before release.
6. **Home screen (2026-11-24):** stage + thread sheet, T1 pose animation, no tab bar. Bubble-only layout is a v1.x experiment; Rive rig is v2. Doc: `design/stage-v1.md`.
7. **Backend (2026-11-25):** Go on Railway (US East) with Railway Postgres, in-process scheduler, direct APNs, Cloudflare free plan as the edge. Replaces Workers + D1 + FCM. Record: `docs/research/backend-go-railway.md`. Open: Railway DPA vs Art. 9 data (§19.2).

---

## 19. Compliance (added 2026-11-23, research not legal advice)

Sources and full checklist: `docs/research/laws.md` (23 items) and `docs/research/age-assurance.md`.

### 19.1 Two modes: Basic and Companion

From **2027-01-01** NY GBL Art. 48 bans "unsafe features" for every user physically in NY until an age-assurance method (not self-declaration) shows the user is an adult. Gated: memory older than 12 h or from a prior session, unprompted emotional questions, relationship roles, claimed feelings, flattery. Penalty up to $25k per violation. CA SB 1119 (child defaults from 2027-07-01) and CO HB 26-1263 (from 2027-01-01) point the same way.

| | Basic mode | Companion mode |
|---|---|---|
| Who | Not yet age-assured | Age-assured adult |
| Memory | Current session only, max 12 h | Full (facts, events) |
| Follow-ups / push | Off | On (opt-in) |
| Romance, emotional prompts | Off | On |

**Unlock flow (cheapest compliant design):**
1. iOS 26+: Declared Age Range `lowerBound >= 18` → `age_level = os_signal` → Companion, **except** users in NY.
2. NY users (`cf-region-code: NY` header from the Cloudflare edge, trusted only with the edge secret header, at onboarding and on each session start): facial age estimation (Didit ~$0.10/check with $10/month free credit, or Yoti ~£0.20, unconfirmed). Pass at estimated 25+ → `age_level = estimated`. Must offer an alternative without government ID; offer ID check (~$0.15) or Verify with Wallet as the second method.
3. Everyone else without an OS signal (iOS < 26): Basic until they update or pass estimation.
4. Cost: < $10 per 1,000 new users if only NY users do face checks (~$60 if all US users do).
5. Before 2027-01-25: confirm the vendor holds the NY SAFE for Kids accuracy certification.

`shortcut: IP region check for NY, upgrade to coarse device location if the NY AG says IP is not enough.`
Open legal risk: whether Apple's age signal counts in NY. Until clear, NY users always do estimation.

### 19.2 GDPR (applies to all users: the controller is a Czech OSVČ)

- Separate explicit consent for sensitive data in chats and memory (Art. 9(2)(a)), withdrawable. Without it: Basic mode only.
- Documents before launch: privacy policy (Art. 13 + WA consumer-health-data section), records of processing (Art. 30), DPIA (Art. 35) combined with the CA risk assessment, retention schedule, breach runbook (72 h to ÚOOU).
- Vendors: Anthropic DPA (SCCs, not DPF-certified); Railway (hosting + database, US East; SCCs, no DPF claim); Cloudflare (DNS + network proxy, DPF); RevenueCat and PostHog EU Cloud (SCCs). Transfer impact assessment for SCC vendors.
- **Open legal risk (2026-11-25):** Railway's DPA Exhibit A lists "Special Categories of Data: None" and staff say the standard DPA is not amended. The app stores Art. 9 data on purpose. Before launch: counsel confirms it is acceptable, or the database moves to a host whose DPA covers special categories (the Go service can stay on Railway). Not checked for any other host yet either.
- UK GDPR representative (Art. 27) for UK users: a paid service, roughly €100–300/year [estimate, check].
- No chat text in PostHog, push payloads or logs. Session replay off.

### 19.3 Other duties already in the spec

AI badge + 3 h notice (U9), crisis card + public protocol + anonymous counter (U10, CA report from 2027-07-01), "not suitable for some minors" notice, no therapy claims, no manipulative engagement (§9 rules), minor lock (§7).

### 19.4 Extra tasks

- [ ] **T15 Age modes.** Acceptance: Basic/Companion gating on chat, memory and scheduler; NY region check; Didit (or Yoti) SDK flow with a non-ID alternative; feature tests per mode. Verify: integration tests + device test. Files: `internal/chat/`, `internal/followups/`, `internal/age/`, `ios/Tsukimate/Age/`.
- [ ] **T16 Compliance docs.** Acceptance: privacy policy, safety protocol page, RoPA, DPIA, retention + breach runbook, vendor DPAs accepted, UK representative appointed. Verify: checklist in `docs/research/laws.md` §8 all ticked. Files: `site/`, `docs/compliance/`.
