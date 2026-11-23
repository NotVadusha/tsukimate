# Age assurance for the AI companion app (NY / CA / CO / UK)

Research date: 2026-11-23. This is web research, not legal advice. Items marked **[unverified]** come from secondary sources only. Get a short review from a US lawyer before 2027-01-01.

## 1. New York GBL Article 48 (S9051-B, Chapter 368 of 2026)

Primary source: https://www.nysenate.gov/legislation/bills/2025/S9051/amendment/B (status: signed 2026-10-28).

- **Effective date:** 2027-01-01. AG rulemaking power starts immediately (§3).
- **Scope (§1800(10), §1805):** a "covered user" is a user of a covered AI companion "IN THE STATE OF NEW YORK". The article does not apply when the user is "PHYSICALLY LOCATED OUTSIDE OF THE STATE OF NEW YORK". The app does not need to target NY. A NY user is enough. Holland & Knight says "covered AI companion" reaches any generative AI with ongoing adaptive natural-language responses, not only apps marketed as companions.
- **The rule (§1801(1)), verbatim:** "IT SHALL BE UNLAWFUL FOR AN OPERATOR TO PROVIDE UNSAFE AI COMPANION FEATURES TO A COVERED USER UNLESS: (A) THE COVERED USER IS NOT A COVERED MINOR; AND (B) THE OPERATOR HAS USED METHODS THAT ARE PERMISSIBLE UNDER ARTICLE FORTY-FIVE OF THIS CHAPTER AND ITS IMPLEMENTING REGULATIONS AND ANY ADDITIONAL REGULATIONS PROMULGATED PURSUANT TO THIS ARTICLE TO DETERMINE THAT THE COVERED USER IS NOT A COVERED MINOR."
  - Result: the gate applies to **adults too**. Without a positive age determination, no unsafe feature for any NY user.
- **Gated "unsafe AI companion features" (§1800(8)), summary:**
  - Use of health, well-being or personal information "ACQUIRED FROM THE USER MORE THAN TWELVE HOURS PREVIOUSLY OR IN ANY PREVIOUS USER SESSION" (long-term memory).
  - "UNPROMPTED OR UNSOLICITED EMOTION-BASED QUESTIONS", or raising emotions beyond what the prompt needs.
  - Claims of a "PERSONAL RELATIONSHIP, PROFESSIONAL RELATIONSHIP, OR AN AUTHORITY FIGURE ROLE" (this covers romance in effect. The earlier -A draft named "romantic partner").
  - Presenting as human or sentient, claiming emotions, giving opinions as its own, emotional appeals, flattery or sycophancy.
  - Encouraging secrecy or isolation, facilitating self-harm, suicide, eating disorders or drug use, engagement that overrides guardrails, sexually explicit content.
  - Any further feature the AG names by regulation (§1800(8)(h)).
  - Push notifications are not named as such. A proactive push that asks "how are you feeling?" is an unprompted emotion-based question, so treat proactive emotional push as gated.
- **Age assurance methods:**
  - From 2027-01-25 the Article 45 (SAFE for Kids Act) rules are in effect (final rules published 2026-07-29, effective 180 days later: https://ag.ny.gov/safe-for-kids-act-final-rule). §1801(1)(B) points to them. Those rules (per Covington and PRIVO summaries) do not mandate a technology but group methods as age estimation, age inference or age verification. Each method needs **annual third-party testing/certification** of accuracy (false positives, false negatives, inconclusive results, circumvention), at least one method and one appeal path that do **not** need a government ID, and immediate deletion or de-identification of the data. Numeric accuracy minimums: not found in secondary sources (rule text PDF: https://ag.ny.gov/sites/default/files/2026-07/safe_for_kids_act_rule_text.pdf).
  - Fallback while those rules are not in effect (§1804(1), applies 2027-01-01 to 2027-01-24 at least): a "REASONABLE AGE ASSURANCE METHOD" that guards against circumvention and minimizes retention. "AN OPERATOR MAY ONLY RELY ON SELF-DECLARATION AS A REASONABLE AGE ASSURANCE METHOD IF THE USER SELF-DECLARES MINOR STATUS." The operator "MUST MAKE AVAILABLE MORE THAN ONE AGE ASSURANCE METHOD", including one that does not rely on government ID or keeps the user anonymous to the operator.
  - §1804(2): age data may be used only for the determination and must be "DELETED IMMEDIATELY AFTER AN ATTEMPT TO DETERMINE" status.
  - **Self-declaration of adulthood: does not count.**
  - **Apple Declared Age Range / app store signal: not mentioned** in Article 48, and no Article 48 guidance found. No proposed Article 48 rule was found as of 2026-11-01 (RecordingLaw).
- **Penalties (§1802):** AG only, no private right of action. Injunction, restitution, disgorgement (including deletion of data and models trained on it), damages, civil penalties "UP TO TWENTY-FIVE THOUSAND DOLLARS PER VIOLATION". Article 47 (2025 companion safeguards: crisis protocol, AI disclosure every 3 h) still applies (§1804(3)).

## 2. California SB 1119 ("Adam's Law", Ch. 190 of 2026) and Colorado HB 26-1263

### California SB 1119 [secondary sources: elizareport.com, Fenwick. CalMatters bill page returned 403]
- Signed 2026-09-10. Law effective 2027-01-01 (age rule §21811 and penalties §21816). Child duties (§21812, §21812.5, §21813) start **2027-07-01**.
- Operator = anyone who makes a companion chatbot (SB 243 definition) available to a user in California. No size threshold.
- §21811 choice: (1) determine each user's age **under the Digital Age Assurance Act** (Civ. Code 1798.500 ff., AB 1043 as amended by AB 1856, operative 2027-01-01), or (2) apply child protections to **all** users.
- Child defaults (only a linked parent can change): persistent memory off (narrow exception for 16-17), push notifications off, 1 h per session and 2 h per day limits, reasonable measures against simulated romantic interest, claims of sentience, emotional reliance, paying to keep the relationship.
- Adults-only apps: child duties do not apply, but the app must still determine age and publish a high-level description of how (from 2027-07-01).
- Penalties: AG and local prosecutors, up to $5,000 (negligent) or $15,000 (intentional) per affected child. Private action for harmed children for some duties, not for §21811.
- **Key point:** the Digital Age Assurance Act makes the OS age bracket (under 13 / 13-15 / 16-17 / 18+) the signal developers must request, and a developer that receives it is deemed to have actual knowledge of the age range, with a good-faith safe harbor if the signal is wrong (Fenwick on AB 1856). So for CA, the Apple OS signal **is** the statutory method.

### Colorado HB 26-1263 (Chatbot Safety Act, Ch. 208) [secondary: CSA research note, coag.gov]
- Signed 2026-05-29. Duties start 2027-01-01.
- Operators must estimate the age of **every** user with "commercially reasonable or generally accepted methods" and must not disregard clear information that a user is under 18.
- Minor duties: block sexual content and simulated emotional dependence, disable streaks/badges for children, AI disclosure, self-harm protocol, annual report to AG.
- AG interim draft rules (2026-10-06): government ID must not be the **sole** method. Final rules: pending.
- Penalties: Colorado Consumer Protection Act, up to $20,000 per violation.
- Apple signal acceptance: not stated. "Commercially reasonable" estimation probably includes an OS age signal, but this is not confirmed.

## 3. Does Apple Declared Age Range satisfy these laws?

Apple primary sources:
- `AgeRangeService.AgeRangeDeclaration` (iOS 26.0+) returns how the range was set: `selfDeclared` ("signed in to iCloud to set their own age range"), `paymentChecked` ("using a payment method, like a credit card"), `governmentIDChecked`, `checkedByOtherMethod`, plus `guardian*` variants and `confirmed`. Source: developer.apple.com/documentation/declaredagerange (JSON doc endpoint).
- Apple news f5zj08ey (Feb 2026): age categories shared for new accounts in Utah (from 2026-05-06) and Louisiana (from 2026-07-01), and Texas (SB 2420, enforced from 2026-06-04 per MacRumors). Apple says developers "may have separate obligations to independently confirm that their users are adults."
- No Apple developer notice for NY or California's Digital Age Assurance Act was found.

Assessment:
| Law | Apple signal `selfDeclared` 18+ | Apple signal `paymentChecked` / `governmentIDChecked` 18+ |
|---|---|---|
| CA SB 1119 | Very likely enough (it is the DAAA signal. DAAA itself rests on OS self-entry of birth date) | Enough |
| CO HB 26-1263 | Probably "generally accepted", not confirmed | Probably enough |
| NY Art. 48 | **No.** Adult self-declaration is expressly not sufficient (§1804(1)(b)) | **Unclear.** It is not self-declaration, but from 2027-01-25 the method must meet Article 45 rules (annual third-party accuracy certification). Apple is not known to hold that. Use only as an extra signal or accept with legal risk |
| Texas/Utah/Louisiana app store laws | These are app store laws. The developer duty is to request the signal and honor it. They do not create a NY-grade verification | |

## 4. Vendors usable from iOS (solo dev, per-check)

| Vendor | Method | Price per check | Minimum / free tier | iOS SDK | Notes |
|---|---|---|---|---|---|
| **Didit** | Facial age estimation + passive liveness | **$0.10** (ID check $0.15) | Free plan, no card, $10 free credit per month (about 100 estimations) | Yes (iOS, Android, Web, RN, Flutter) | didit.me/pricing. NY Article 45 certification status unknown. Ask |
| **Yoti** | Facial age estimation, ID, Digital ID app | £0.20 per verification in one bundle **[unverified, single Yoti page]**, otherwise quote | £250 one-time setup without an order form **[unverified]** | Yes | Most-tested FAE (NIST, Australian trial). Likely to certify for NY |
| **Persona** | ID + selfie (age estimation available) | $1 after free tier (startup program), $1.50 fintech | Startup program: 500 free per month for 1 year. Essential plan $250/month, 12-month term | Yes | Pricing page returned 403. Figures from Persona help center |
| **Veriff** | ID + selfie. Age estimation is Enterprise only | $0.80 / $1.39 / $1.89 | $49 / $99 / $209 per month minimum. 15-day trial, 50 checks | Yes (SDK on Enterprise unclear) | veriff.com/pricing |
| **k-ID** (AgeKit) | Bundled age methods incl. FAE, OS signals | Per MAU: free first 10,000 MAU per month, then $0.02 per MAU | Free tier | Yes (games focus) | Good if it accepts Apple signal + FAE in one flow. Check NY fit |
| **Incode** | On-device FAE (2026) | Quote only | Enterprise | Yes | No public price |
| **Privately** | On-device FAE | Quote only | Not public | SDK exists (privateid / FaceAssure) | No public price |
| **VerifyMy** | FAE, email-based estimation | Quote only ("varies by volume") | Not public | Web/SDK | verifymy.io pricing page says contact |
| **AgeChecked** (UK) | Database/ID/FAE | Quote only | Not found | Web | No price found |
| **Apple Verify with Wallet** | mDL / ID in Wallet, `AgeThresholdElementWithAge:18` boolean | **No fee found** on Apple pages | Entitlement by request. Apple can refuse ("app must require an equivalent age or identity verification process for each user"). Prohibits apps that primarily sell sexually oriented services | Native (iOS 16.5+, US passport ID iOS 26.1+) | Covers only users with an mDL in Wallet (about 13 states incl. CA, not NY DMV) or US passport Digital ID. Needs own server to decrypt HPKE and validate IACA certs. Government-ID based, so it cannot be the only NY/CO method |

## 5. UK Online Safety Act

- Ofcom explainer "AI chatbots and online regulation" (Dec 2025, updated Feb/Mar 2026, via RPC and Lewis Silkin summaries, Ofcom page returned 403): the OSA covers user-to-user services, search services, and services that publish pornography. A one-to-one chatbot with no user-to-user sharing, no web search, and no pornographic output is **not in scope** today.
- Highly effective age assurance is required only for in-scope services that allow pornography (Part 5 for provider porn) or that are likely accessed by children with primary priority content. An SFW companion with no sharing does not trigger it.
- Change risk: the Crime and Policing Act 2026 (Royal Assent April 2026) gives ministers power to extend **illegal-content** duties to all AI chatbots by secondary legislation. No commencement found. Children's safety duties and HEAA for standalone chatbots: not found in force.
- Keep: no user-to-user sharing of bot output inside the app, no explicit content. Then no UK age assurance is needed now. Apple already blocks 18+ downloads in Australia, Brazil, Singapore (from 2026-02-24).

## 6. Recommended cheapest design (NY/CA/CO)

Two modes, chosen per user:

**Basic mode (default until verified, all US users, or at minimum users in NY/CA/CO):**
- Memory: keep only the current session and at most 12 h. Delete or do not read older personal and health facts.
- No unprompted emotion questions, no relationship or romance role, no claims of feelings, no flattery prompts. Use a separate system prompt.
- No proactive push (or only neutral, non-emotional reminders the user set). CA child default: push off.
- CA child defaults (1 h session / 2 h day limits) apply only if the user is under 18 or has no 18+ signal. This matters from 2027-07-01.

**Companion mode (memory, proactive push, optional SFW romance) unlocks after this ladder:**
1. **Apple Declared Age Range** (free, iOS 26+). Request it at first launch (required anyway in TX/UT/LA and under the CA DAAA).
   - Under 18 in any range: block (the app is 18+) or stay in Basic mode forever.
   - 18+ and user is **not** in NY: unlock. This covers CA (statutory signal) and very likely CO.
   - 18+ and user in NY: `selfDeclared` does not unlock. `paymentChecked` / `governmentIDChecked`: legal call. Conservative design: still go to step 2.
2. **Facial age estimation** (Didit $0.10, or Yoti if certified for NY Article 45). Unlock at an estimated age of 25+ (buffer). Delete the image at once and store only `age_verified=true, method, vendor, date`.
3. **Fallback for 18-24 or failed FAE:** ID document check (Didit $0.15) **or** Verify with Wallet (free, if Apple grants the entitlement). This is the required "more than one method" plus the appeal path. FAE is the non-ID method.
4. Confirm the NY location by device region/IP (coarse). Re-check on large location change. Shortcut: apply the NY ladder to all US users with no location logic, at a cost of about 10x more checks.

### Cost per 1,000 new users (assumptions: 60% US users, NY about 6% of US users, 70% of users ask for Companion mode, 1.3 FAE attempts per user, 10% need ID fallback)

| Scope of step 2 | Checks per 1,000 users | Didit ($0.10 / $0.15) | Yoti (about $0.25) | Persona ($1 after 500 free) |
|---|---|---|---|---|
| NY users only (Apple signal for the rest) | about 25 users -> 33 FAE + 3 ID | **about $4** (inside free $10/month credit at low volume) | about $9 + £250 setup | $0 (inside 500 free) |
| All US users | about 420 users -> 546 FAE + 42 ID | **about $61** | about $150 | about $0-500 |
| All users worldwide | about 700 users -> 910 FAE + 70 ID | about $102 | about $250 | about $500-1,000 |

Recommended: NY-only FAE with Didit (or Yoti if Didit cannot show NY Article 45 certification by 2027-01-25). Expected cost: **under $10 per 1,000 new users**, plus development time for the two-mode prompt and memory TTL.

### Open risks
- NY Article 45 numeric accuracy minimums and certified-vendor list: not read (rule PDF could not be parsed here). Confirm the vendor's certification before 2027-01-25.
- No AG guidance anywhere on Apple `paymentChecked` as a NY method.
- CA SB 1119 text read only through secondary summaries. Check §21811 and adults-only clause in the chaptered text.
- Colorado final rules not issued.
- Geolocation errors: a NY user on VPN. Article 48 keys on physical location. Conservative fallback: treat unknown US location as NY.

## Sources
- NY S9051-B text: https://www.nysenate.gov/legislation/bills/2025/S9051/amendment/B
- Holland & Knight: https://www.hklaw.com/en/insights/publications/2026/11/new-york-enacts-ai-chatbot-safeguards-for-minors
- RecordingLaw (Ch. 368, Article 45 link): https://www.recordinglaw.com/news/new-york-ai-companion-chatbot-law-chapter-368/
- NY SAFE for Kids final rules: https://ag.ny.gov/safe-for-kids-act-final-rule , https://www.insideprivacy.com/childrens-privacy/new-york-publishes-final-safe-for-kids-act-rules/ , https://www.privo.com/blog/new-yorks-safe-for-kids-act-final-rules
- CA SB 1119: https://elizareport.com/laws/california-adams-law/ , https://www.fenwick.com/insights/publications/california-enacts-comprehensive-child-safety-laws-targeting-ai-chatbots
- CO HB 26-1263: https://labs.cloudsecurityalliance.org/research/csa-research-note-colorado-ai-chatbot-safety-admt-20260711-c/ , https://coag.gov/ai/
- Apple: https://developer.apple.com/documentation/declaredagerange , https://developer.apple.com/news/?id=f5zj08ey , https://developer.apple.com/wallet/get-started-with-verify-with-wallet/
- Vendors: https://didit.me/pricing , https://www.veriff.com/pricing , https://help.withpersona.com/articles/1XNnqukfZY9VamF2e7jkuJ/ , https://k-id.com/products/agekit , https://verifymy.io/age-verification-and-estimation/pricing
- UK: https://www.ofcom.org.uk/online-safety/illegal-and-harmful-content/ai-chatbots-and-online-regulation-what-you-need-to-know , https://www.rpclegal.com/snapshots/technology-digital/spring-2026/ofcom-publishes-an-explainer-on-the-regulation-of-ai-chatbots-under-the-online-safety-act/ , https://lewissilkin.com/en/insights/2026/02/23/online-safety-reforms-to-be-fast-tracked-amid-rising-ai-risks-102mk2r
