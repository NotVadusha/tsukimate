# Spec review: Tsukimate MVP (mvp-spec.md v0.1)

Date: 2026-11-23. Read-only review. Sources were checked on this date.

## A. Fact checks

| # | Question | Finding | Effect on spec | Source |
|---|---|---|---|---|
| A1 | APNs direct from Workers | APNs accepts HTTP/2 only. Cloudflare docs do not state that Workers `fetch()` uses HTTP/2 to an origin. One community fork (`@fivesheepco/cloudflare-apns2`) claims Workers support but does not document its transport. Not proven. | Keep FCM (§0.10). Do not spend spike time on direct APNs. | https://developer.apple.com/documentation/usernotifications/sending-notification-requests-to-apns , https://www.npmjs.com/package/@fivesheepco/cloudflare-apns2 |
| A2 | FCM HTTP v1 from Workers | Workable. Workers WebCrypto supports RSASSA-PKCS1-v1_5 `sign` + `importKey` (RS256 JWT for the service-account OAuth exchange). Scope `https://www.googleapis.com/auth/firebase.messaging`. The access token lives about 1 h. | Cache the access token (module scope or KV, TTL 55 min). Do not fetch a new token for each push. That costs 1 subrequest per push. | https://developers.cloudflare.com/workers/runtime-apis/web-crypto/ , https://firebase.google.com/docs/cloud-messaging/auth-server |
| A3 | D1 foreign keys | **Spec §5 is wrong.** D1 enforces foreign keys by default (same as `PRAGMA foreign_keys = on`). User queries cannot turn it off. `ON DELETE CASCADE` works. | Fix the sentence in §5. `DELETE FROM users WHERE id=?` alone removes all child rows. The explicit batch is optional. | https://developers.cloudflare.com/d1/sql-api/foreign-keys/ |
| A4 | D1 Time Travel | Free plan: 7 days. Paid plan: 30 days. | §14 "30 days" is true only on Workers Paid. Put the plan in the privacy policy text. | https://developers.cloudflare.com/d1/reference/time-travel/ |
| A5 | D1 `batch()` | Batch is one SQL transaction. A failed statement rolls back the full batch. | OK for delete and for "store message + usage" writes. | https://developers.cloudflare.com/d1/worker-api/d1-database/ |
| A6 | Declared Age Range | `AgeRangeService.requestAgeRange(ageGates:...)`: iOS/iPadOS 26.0+. Needs the Declared Age Range entitlement. Returns `.declinedSharing` or `.sharing(range:)`. `AgeRange` has optional `lowerBound`, `upperBound`, `ageRangeDeclaration` (how the range was set, e.g. self vs guardian), `activeParentalControls`. Forum reports: errors and `.notAvailable` on some accounts. | iOS 18 min target means wrap in `if #available(iOS 26, *)`. Self-declared age stays the main gate. Treat API errors as "unknown", not as "adult". | https://developer.apple.com/documentation/declaredagerange/agerangeservice/requestagerange(agegates:_:_:in:)-2go8c , https://developer.apple.com/documentation/declaredagerange/agerangeservice/agerange |
| A7 | Cron limits | Free: 5 cron triggers/account, **10 ms CPU** per cron, **50 subrequests**, **50 D1 queries** per invocation. Paid: 1,000 crons, 30 s CPU default (max 5 min), **10,000 subrequests** (the brief's "1000" is outdated), **1,000 D1 queries** per invocation. Wall clock for a cron: 15 min. Max 6 simultaneous open connections. Waiting on `fetch` is not CPU time. | 200 follow-ups = 200 LLM calls + 200 FCM calls (+ token) > 50: **free plan cannot run §9**. On Paid, subrequests are fine, but ~5 D1 queries x 200 rows = ~1,000 = at the D1 cap. See issue 2. | https://developers.cloudflare.com/workers/platform/limits/ , https://developers.cloudflare.com/d1/platform/limits/ |
| A8 | Temporal / Intl | `Intl` is available. Temporal: compat flag `temporal`, default on for `compatibility_date >= 2026-12-01`. | Set `compatibility_flags = ["temporal"]` now (date is before 2026-12-01). Use `Temporal.ZonedDateTime` for all tz math. Drop the "if available" text in §11. | https://developers.cloudflare.com/workers/configuration/compatibility-flags/ (section "Enable the Temporal API") , https://developers.cloudflare.com/workers/runtime-apis/web-standards/ |
| A9 | Structured JSON for Haiku 5.5 | Documented. `claude-haiku-5-5` is on the supported list. Use `output_config.format = {type: "json_schema", schema}` (GA, no beta header). Some JSON Schema constraints (`minimum`, `maxLength`, ...) are not enforced by the API. | Use structured outputs instead of "JSON mode by prompt". The §7.9 invalid-JSON fallback becomes rare. Keep zod for range checks (importance 1-5, text lengths). | https://platform.claude.com/docs/en/build-with-claude/structured-outputs |

## B. Issues, ranked (highest risk first)

### 1. Plan: Workers Free cannot run this backend
- Problem: Free cron = 10 ms CPU and 50 subrequests. §9 needs ~400 subrequests per run. The chat turn on Free also has 10 ms CPU (zod + JSON + JWT is at risk). Time Travel 30 days needs Paid.
- Fix: State "Workers Paid ($5/month) required" in §2 and §14. The $10/month infra target still holds.
- Source: https://developers.cloudflare.com/workers/platform/limits/

### 2. Scheduler: duplicate pushes from overlapping cron runs, and D1 query cap
- Problem: 200 sequential LLM calls at ~3 s = ~10 min. Retries make it longer. The next `*/15` run starts and selects the same `pending` rows. This sends duplicates (breaks success criterion 3). ~5 D1 queries per row x 200 also hits the 1,000 query cap.
- Fix: Claim rows atomically before work: `UPDATE followups SET status='sending', attempts=attempts+1 WHERE id IN (SELECT id FROM followups WHERE status='pending' AND due_at<=? ORDER BY due_at LIMIT 50) RETURNING *`. Add `'sending'` to the CHECK. Reset rows stuck in `sending` for > 30 min back to `pending`. Process with concurrency 5 (connection cap is 6). Lower the batch to 50 per run. Move to Cloudflare Queues only if volume grows.
- Source: https://developers.cloudflare.com/workers/platform/limits/ , https://developers.cloudflare.com/d1/platform/limits/

### 3. Quiet hours across midnight (22 -> 9) sends pushes at night
- Problem: "shift `due_at` to `quiet_end`" is ambiguous. If code builds 09:00 of the *same* local date for a 23:00 due time, the result is in the past. The next cron sends it at 23:15. The §9 step 2 "move to quiet_end" has the same bug.
- Fix: One pure function used by planner and scheduler:
  `inQuiet(h) = start > end ? (h >= start || h < end) : (h >= start && h < end)` (`start == end` = no quiet hours).
  Shift = the *next* `quiet_end:00` local strictly after `due_at`, built with `Temporal.ZonedDateTime` (handles DST). Unit tests: 23:00, 02:00, 08:59, 09:00, 21:59 with 22->9, plus a non-wrapping window 13->15.
- Source: https://developers.cloudflare.com/workers/configuration/compatibility-flags/

### 4. "After" follow-up almost never fires (U6 fails for active users)
- Problem: §9 step 3 skips `after` if the user sent *any* message after `starts_at`. A daily user always does. So "how did it go?" is skipped for the most engaged users. This contradicts U6 and success criterion 3.
- Fix: Delete the time-based skip. Skip `after` only when `events.status = 'done'` (the chat model already emits a `done` op when the user tells the result, §8).

### 5. Daily caps and cron sends: check-then-write races
- Problem: §7 checks the cap at step 3 and writes `usage_daily` at step 12, after a 2-6 s LLM call. Parallel requests (double tap, retry, script) all pass the check. Same for the 2/day proactive cap if two follow-ups for one user are in one batch.
- Fix: Reserve first, atomically: `INSERT INTO usage_daily(user_id,day,messages) VALUES(?,?,1) ON CONFLICT(user_id,day) DO UPDATE SET messages=messages+1 WHERE messages < ? RETURNING messages`. No row returned -> `429`. On LLM failure, decrement. Use the same pattern for `proactive` before the push. On iOS, disable the send button while `isWaiting`.

### 6. Safety path runs after paywall, limits and budget
- Problem: §7 step 5 (crisis regex) runs after steps 3-4. A user in crisis on day 15, at the cap, or during budget exhaustion gets `402`/`429`/`503`, not 988. This is the worst failure for review and press. California SB 243 (in force 2026-01-01) also requires a crisis protocol for companion chatbots.
- Fix: Move the safety pre-check to step 2b, right after auth + text validation. It needs no LLM and no quota. Publish the protocol on `/safety`.
- Source: https://leginfo.legislature.ca.gov/faces/billNavClient.xhtml?bill_id=202520260SB243

### 7. Free-trial and budget abuse through unauthenticated `/v1/register`
- Problem: Anyone can script `/v1/register` and get a new 14-day trial with 30 msgs/day. Delete account + register also resets the trial. A few scripts use the global `DAILY_LLM_BUDGET_USD` ($10), and then **all** users get `503`. A client-sent `tz` change also gives a new "day" and resets the cap.
- Fix: (a) Require Apple App Attest (DeviceCheck) assertion on `/v1/register`, and rate-limit by IP (Workers Rate Limiting binding). (b) Store a DeviceCheck 2-bit flag "trial used" so delete + re-register does not reset the trial. (c) Allow a `tz` change at most once per 24 h for the cap key, or key the cap on a rolling 24 h window.
- Source: https://developer.apple.com/documentation/devicecheck

### 8. Purchase unlock and restore depend on the webhook only
- Problem: U11 says unlock in < 5 s. RevenueCat webhooks can arrive later. "Restore" on a new device (new anonymous user id) makes RevenueCat send a `TRANSFER` event. §6/T12 handle only "webhook sets `premium_until`", so the new user stays locked.
- Fix: Add `POST /v1/billing/sync`. The app calls it after purchase/restore. The Worker calls RevenueCat `GET /v1/subscribers/{id}` and sets `premium_until`. Handle the `TRANSFER` webhook event (move entitlement to `transferred_to`).
- Source: https://www.revenuecat.com/docs/integrations/webhooks/event-types-and-fields

### 9. 3-hour AI notice: "session" is not defined, and notice rows pollute the prompt
- Problem: §7.14 stores `system_notice` rows in `messages`, but no code defines a session. Step 7 sends "last 20 messages" to the LLM. The Messages API has no `system_notice` role, so the rows break the call or waste context. Notice rows also shift the "every 30 user messages" count if counting is not by role.
- Fix: Add `users.last_notice_at` and `users.last_active_at`. Rule: a new session starts when `now - last_active_at > 30 min` -> notice. In a session, notice when `now - last_notice_at >= 3 h`. Return `notice` in the response. Do not store it in `messages`. NY GBL Art. 47 asks for notice at start and at least every 3 h.
- Source: https://www.nysenate.gov/legislation/laws/GBS/A47

### 10. Follow-up planning edge cases
- `before` shifted out of quiet hours can land after the event (for example quiet 17->10, event 08:00). Fix: drop `before` if the shifted time is later than `starts_at - 1 h`.
- Re-plan on event edit hits `UNIQUE(event_id, kind)`. Fix: `INSERT ... ON CONFLICT(event_id,kind) DO UPDATE SET due_at=excluded.due_at WHERE followups.status='pending'`.
- Duplicate events: two turns (or the model) add "interview Thursday" twice -> two events -> 4 pushes. Fix: before insert, match same `user_id` + same local date + case-insensitive title, and update instead.
- DST gap/overlap: `local_datetime` 02:30 on a spring-forward day. Fix: `Temporal.ZonedDateTime.from(..., {disambiguation: "compatible"})`, test US 2027-03-14 and UK 2027-03-28.
- User changes `tz` (travel): pending `due_at` stays on the old tz. Fix: on `tz` change in `PATCH /v1/me`, re-plan pending follow-ups for upcoming events.
- Proactive cap reached: §9 marks the row `skipped` forever. Fix: move `due_at` to the next day 18:00 local and keep `pending` (once), then skip.
- Check-in "minute 0 of 12:00 UTC" inside a `*/15` cron: add a second cron `0 12 * * *` and branch on `controller.cron`.

### 11. App Review blockers and requirements
- 5.1.2(i): disclose sharing with third-party AI and get explicit permission. U1 covers this. Keep the consent screen before the first LLM call and name Anthropic. Also list FCM/Google, RevenueCat and PostHog in the privacy policy.
- 1.2 UGC (now includes "AI content creation apps"): needs a content filter, report, and **published contact info**. Report exists. Add a support email in Settings and on the site. Add an output check (the `risk` field + post-check) as the "filter".
- 3.1.2 subscriptions: paywall must show price, period, auto-renew text, and links to Terms (EULA) and Privacy Policy. Put the same links in App Store metadata. "Restore Purchases" exists (Settings + paywall).
- 5.1.1(v) account deletion: exists. Also: after delete, remove the Keychain secret (else the app re-uses a dead user id), and tell the user that the Apple subscription continues until cancelled, with a link to manage subscriptions.
- 4.5.4 push: the `checkin` push (no event, "come back" style) can read as engagement marketing. Fix: ask for explicit opt-in for check-ins in the UI (separate toggle, default off), keep event follow-ups on the main toggle.
- Privacy nutrition label: declare User Content (chat messages, linked to user), Identifiers (user id, push token), Purchases, Usage Data (PostHog), Diagnostics. Not used for tracking. Add the app's `PrivacyInfo.xcprivacy` (for example `UserDefaults` reason `CA92.1`). The SDKs ship their own manifests.
- Age rating: answer the new App Store Connect age-rating questions for 18+. Verify in App Store Connect the exact name of any "relationship/companion" declaration. The spec's "Dating and Relationships declaration" label was not confirmed in this review.
- Source: https://developer.apple.com/app-store/review/guidelines/

### 12. Smaller corrections
- §5 note on cascade: rewrite (see A3).
- Global budget uses `SUM(usage_daily)`. Account delete removes those rows, so today's spend drops. Fix: keep a separate `llm_spend_daily(day, usd)` row with no user id.
- Auth `userId.secret`: OK if the secret is 32 random bytes and the lookup compares `sha256(secret)` to `secret_hash` with a constant-time compare. Compare the webhook `Authorization` header in constant time too.

## Not checked
- Real Workers `fetch()` behavior against APNs (needs a deployed test).
- Current enforcement status of the Texas age-verification law.
- Exact SB 243 reporting duties (annual report from 2027-07-01) beyond the crisis protocol.
