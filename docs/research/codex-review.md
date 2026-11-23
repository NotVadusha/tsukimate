Reviewed as of **2026-11-23**. No files edited. The script’s basic monthly arithmetic reproduces correctly; the larger economic errors concern omitted pricing and growth assumptions.

1. **High — GDPR compliance is missing from the launch scope.**  
   **Location:** `ai-companion-decision.md` §§3, 5; `mvp-spec.md` §§0, 5, 14.  
   **Problem:** A Czech OSVČ is an EU-established controller. GDPR applies to this processing even when all customers are outside the EU. Pseudonymous accounts remain personal data. Intimate conversations can contain health or sexual-life data; the generic “send data to Anthropic” consent does not establish every required lawful basis.  
   **Fix:** Add an explicit GDPR workstream: controller identity, purpose-specific lawful bases and Article 9 conditions, processor agreements, international-transfer safeguards, retention, rights handling, breach procedures, and DPIA screening. [GDPR Articles 3, 6, 9, 28, 35 and 44](https://eur-lex.europa.eu/eli/reg/2016/679/oj/eng/).

2. **High — Malformed LLM output bypasses the safety mechanism.**  
   **Location:** `mvp-spec.md` §7, steps 9–11; §9, step 4; §12.  
   **Problem:** Invalid JSON becomes the displayed raw reply, losing the `risk` classification. The 400-token limit can truncate a response containing prose plus memory operations. A crisis paraphrase missed by regex can therefore reach the user unchecked. Proactive generations have no specified safety post-check either. Passing a small suite at “100%” cannot establish general safety.  
   **Fix:** Fail closed on malformed/truncated output, validate all displayed generations, and test adversarial paraphrases and truncation. Apply the same safety policy to proactive messages.

3. **High — The age gate admits an under-18 range and lets known minors unblock themselves.**  
   **Location:** `mvp-spec.md` §0 assumption 4; §6 `/onboarding`; §7 following the JSON contract; §18 decision 3.  
   **Problem:** Apple defines `upperBound = 18` as confirmed **under 18**; the specified `upperBound < 18` check permits it. After a user admits being a minor, another self-confirmation restores access. The scheduler also lacks an age/consent eligibility check. New York’s enacted Article 48 adds relevant age-determination requirements from January 1, 2027—within the proposed launch window.  
   **Fix:** Use Apple’s actual boundary semantics, preserve server-side minor restrictions, and check eligibility on every generation path. Define a jurisdiction-appropriate process for unknown or disputed age. [Apple boundary documentation](https://developer.apple.com/documentation/declaredagerange/agerangeservice/agerange/upperbound), [NY §1801](https://www.nysenate.gov/legislation/laws/GBS/1801).

4. **High — The annual product materially breaks the advertised profit model.**  
   **Location:** `ai-companion-decision.md` §6, especially its annual-plan exclusion; `mvp-spec.md` §0 assumption 7; `.claude/autopilot/2026-11-22-ai-companion/notes/model.py`, lines 2–9.  
   **Problem:** The shipped $59.99/year plan yields **$4.12/month net**, versus $8.24 for monthly subscribers. Holding the model’s costs constant, base contribution falls from **$5.24 to $1.12**. An all-annual base scenario needs **518 subscribers** for $500 monthly profit, versus 111; conservative contribution becomes negative.  
   **Fix:** Model monthly and annual cohorts separately, including plan mix, renewal retention, service costs, and cash receipts versus earned monthly revenue.

5. **High — Atomic claiming does not provide exactly-once follow-ups or enforce the push cap.**  
   **Location:** `mvp-spec.md` §§5, 9; §12 integration acceptance.  
   **Problem:** If FCM accepts a push and the Worker dies before recording success, reclamation sends it again. A failed attempt already inserted an assistant message, so retries also duplicate chat history. Separately, three claimed rows for one user can all observe `proactive = 0` and send, exceeding two/day. Nullable `event_id` means the unique constraint does not deduplicate check-ins.  
   **Fix:** Persist one message per follow-up, atomically reserve per-user daily capacity, add check-in uniqueness, and use lease ownership checks. Treat external delivery as retryable with possible duplicates; add stable notification identifiers and client deduplication.

6. **High — “Delete memory” does not make the application forget it.**  
   **Location:** `mvp-spec.md` U7; §§5–8.  
   **Problem:** Deleting a fact leaves its source conversation and rolling summary intact. Both re-enter future prompts, allowing the model to repeat or recreate the deleted fact. An in-flight summary update can also restore information after deletion. This directly contradicts U7’s “removed from future prompts” promise.  
   **Fix:** Define forgetting across facts, summaries, retained context and pending work. Rebuild or invalidate derived summaries and use a memory revision to reject stale writes. Require ownership checks for every client- or model-supplied record ID.

7. **High — Czech VAT on purchased services is absent from costs and launch administration.**  
   **Location:** `ai-companion-decision.md` §§5–6; `model.py`, line 2.  
   **Problem:** Apple collecting customer taxes does not settle the founder’s VAT obligations on Apple’s commission. Foreign services can trigger Czech **identifikovaná osoba** registration and reverse-charge reporting even below the domestic turnover threshold. An identified person generally cannot deduct input VAT. At 21%, a 15% commission can add approximately **$0.31 per retained $9.99 payment**, before VAT on other foreign services.  
   **Fix:** Confirm the actual contracting entities and invoice treatment with a Czech accountant before purchases/sales; model nonrecoverable VAT separately. Full VAT-payer treatment can differ. [Financial Administration guidance](https://financnisprava.gov.cz/assets/cs/prilohy/Informace_GFR_k_danovemu_posouzeni_povinnosti_poskytovatelu_.pdf), [current Czech VAT rates](https://financnisprava.gov.cz/cs/dane/danovy-system-cr/popis-systemu).

8. **High — The global budget is an observation, not an enforceable spending limit.**  
   **Location:** `mvp-spec.md` §5 `usage_daily`; §7 steps 5–6, 13–14; §9.  
   **Problem:** Concurrent calls can all pass the same remaining-budget check. Follow-ups, summaries and billable unsuccessful attempts have no specified accounting path. Cache reads/writes are not represented, and user-local `day` values cannot reliably define one global billing day. A budget rejection also consumes a message slot under the written sequence.  
   **Fix:** Use a UTC cost ledger for every generation path, reserve estimated maximum cost atomically before dispatch, reconcile actual usage, and release reservations/message slots on rejected work.

9. **High — Billing idempotency lacks storage, ordering and entitlement semantics.**  
   **Location:** `mvp-spec.md` §§5–6; T12.  
   **Problem:** The schema has no processed-event record despite promising event-ID idempotency. A delayed expiration can overwrite a newer renewal. `CANCELLATION` does not necessarily end current access, and `TRANSFER` requires reconciling both source and destination identities. Unspecified sandbox handling can also grant production access.  
   **Fix:** Persist event IDs, enforce environment/app checks, and reconcile authoritative entitlement state for affected users with serialized or versioned updates. Define grace-period, refund and transfer behavior explicitly. RevenueCat recommends refreshing subscriber state after webhooks. [Webhook guidance](https://www.revenuecat.com/docs/integrations/webhooks), [event semantics](https://www.revenuecat.com/docs/integrations/webhooks/event-types-and-fields).

10. **High — Calendar data loses information needed for correct scheduling.**  
    **Location:** `mvp-spec.md` §§5–6, 8–9.  
    **Problem:** All-day events become noon timestamps and are rejected as “past” when mentioned later that same day. Events retain neither their original time zone nor wall-clock date. Updating the user’s zone or quiet hours does not re-plan pending reminders, so travel and settings changes leave stale schedules.  
    **Fix:** Store all-day dates as dates, retain event-zone/local-time semantics, and distinguish calendar dates from instants. Define travel behavior and re-plan affected pending jobs after settings changes. Specify handling of ambiguous and nonexistent DST times.

11. **High — Push payloads can expose sensitive information and arrive during quiet hours.**  
    **Location:** `mvp-spec.md` §9 steps 5–6 and “rules that hold always”; §10 Push.  
    **Problem:** Sending event-specific generated text as the notification body can expose health or intimate information on the lock screen. Apple explicitly restricts sensitive information in pushes. FCM acceptance also does not establish delivery time: an offline device can receive an old reminder later, including during quiet hours.  
    **Fix:** Use a generic notification body and fetch private text after opening. Set event-appropriate APNs expiration, distinguish accepted/opened delivery metrics, and describe quiet hours as a sending guarantee with best-effort delivery. [Apple §4.5.4](https://developer.apple.com/app-store/review/guidelines/), [FCM delivery and expiration](https://firebase.google.com/docs/cloud-messaging/customize-messages/setting-message-lifespan).

12. **High — AI disclosure depends on a late, bypassable chat-response step.**  
    **Location:** `mvp-spec.md` U9; §7 steps 7 and 15; §10 Chat.  
    **Problem:** `last_active_at` is overwritten before session detection unless the previous value is explicitly retained. Crisis and error returns bypass step 15. A three-hour reminder occurs only after another successful response, rather than when due during continuing interaction. The legal mapping also omits **EU AI Act Article 50**, already applicable; US-focused distribution should not substitute for assessing the Czech operator’s provider/deployer obligations.  
    **Fix:** Show disclosure when entering chat, retain previous session timestamps, and use a foreground timer for continuing interactions. Document Article 50 scope and accessible disclosure requirements. [NY §1702](https://www.nysenate.gov/legislation/laws/GBS/1702), [Commission Article 50 guidance](https://publications.europa.eu/resource/cellar/caabe0cd-de39-11f1-ba80-01aa75ed71a1.0006.01/DOC_1).

13. **Medium — The scheduler’s capacity proof covers only the bounded portion.**  
    **Location:** `mvp-spec.md` §9 steps 1 and 7; §14.  
    **Problem:** Fifty rows every fifteen minutes processes only **200/hour**. Five hundred reminders concentrated at 18:00 take approximately 2½ hours to drain. Daily check-in creation has no pagination or work bound. The “~250 queries” calculation therefore does not prove the entire invocation fits D1 limits. Unbounded message retention also eventually meets D1’s 10 GB database ceiling.  
    **Fix:** Specify peak-load assumptions, lateness targets, bounded check-in pagination and retention. Drain due work through bounded batches or a queue. D1 Paid permits 1,000 queries/invocation; Workers cron has a 15-minute wall-time limit. [D1 limits](https://developers.cloudflare.com/d1/platform/limits/), [Workers limits](https://developers.cloudflare.com/workers/platform/limits/).

14. **Medium — Sole-trader identity and DSA requirements are missing from release preparation.**  
    **Location:** `ai-companion-decision.md` §§3, 5, 11; `mvp-spec.md` §10 submission items; T14.  
    **Problem:** Commercial OSVČ activity makes “non-trader because I am an individual” an unsuitable declaration. For EU distribution, Apple requires verified trader contact information displayed publicly. Individual/sole-proprietor enrollment also exposes the founder’s legal seller name. “EU not a priority” does not explicitly configure excluded storefronts.  
    **Fix:** Set distribution territories deliberately, complete the applicable trader declaration, and arrange verifiable business contact details. Keep this storefront-dependent requirement separate from GDPR’s establishment-based scope. [Apple DSA requirements](https://developer.apple.com/help/app-store-connect/manage-compliance-information/manage-european-union-digital-services-act-trader-requirements/), [sole-proprietor enrollment](https://developer.apple.com/programs/enroll/).

15. **Medium — The six-month financial ramp and delivery schedule are overstated.**  
    **Location:** `ai-companion-decision.md` §6 conclusion 5; §8 effort estimate; §11 roadmap; `model.py`, lines 11–14.  
    **Problem:** With constant acquisition from zero, the base case reaches only **62.3% of steady-state subscribers after six months**, ignoring trial delay. About 554 downloads/month therefore produces roughly **69 payers and $282 monthly profit**, rather than $500. Reaching 95% takes approximately **18.4 months**. Separately, 120–180 coding hours at ten hours/week means **12–18 weeks**, before additional review delays.  
    **Fix:** Replace steady-state targets with a monthly cohort/cash-flow forecast, derive trial costs from actual usage and conversion, and budget calendar time for compliance and App Review.