# Adversarial review: ai-companion-decision.md (2026-11-22)

Verdict under test: "build, narrowed". Result: **the verdict survives, but the doc under-states legal work, over-states the model, and the hard-paywall advice conflicts with the product.** Change the verdict to "build, narrowed, **only after** the compliance items below are in the MVP and the hours are re-planned".

Issues are ranked by impact on the decision.

---

## 1. Missing: state companion-chatbot laws already in force (HIGH)

The MVP list (section 8, item 7) has only "AI consent, report, 18+". Crisis contacts appear only as an "ethics" row in section 10. Two US laws apply to any app that a user in that state can use. An 18+ rating does not exempt the app.

| Law | Status | What the app must do |
|---|---|---|
| **California SB 243** (Bus. & Prof. Code, companion chatbots) | In force 2026-01-01 | (a) Clear notice that the character is AI, if a reasonable person could think it is human. (b) A protocol that stops the bot from producing suicide/self-harm content and refers the user to crisis services (988) when they express suicidal ideation; **publish the protocol on the website**. (c) For users known to be minors: AI disclosure, break reminder every 3 hours, no sexually explicit content. (d) Annual report to the Office of Suicide Prevention from 2027-07-01. Private right of action: greater of actual damages or $1,000 per violation, plus attorney fees. You cannot pass compliance to the LLM provider. |
| **New York GBL Article 47** (AI companion models, §1700-1704) | In force 2025-11-05 | (a) Reasonable efforts to detect suicidal ideation/self-harm and refer to crisis resources. (b) Conspicuous notice that the user talks to AI, **at the start of each interaction and at least every 3 hours** (spoken, or bold capitals). AG penalties up to $15,000/day. |
| NY Article 48 (S9051B, signed 2026-10-28, AI features for minors) | Reported, **not verified** | Check before launch. An 18+ gate probably covers most of it. |

Evidence: https://legiscan.com/CA/text/SB243/2025 , https://skadden.com/insights/publications/2025/10/new-california-companion-chatbot-law , https://www.fenwick.com/insights/publications/new-yorks-ai-companion-safeguard-law-takes-effect , https://www.nysenate.gov/legislation/laws/GBS/1701 , https://www.hklaw.com/en/insights/publications/2026/11/new-york-enacts-ai-chatbot-safeguards-for-minors

Note: the "writes first" push messages are also "interactions". Each proactive push thread needs the AI notice logic too.

**Fix:** add to MVP: persistent "AI" label in chat header + session-start banner + 3-hour re-notice; self-harm classifier (cheap LLM call or keyword + LLM) that switches to a fixed crisis reply with 988 / local numbers and pauses romance mode; public `/safety` page with the protocol; log counts of crisis referrals (needed for the CA report). Add ~10-15 h to the estimate. Also Anthropic AUP (costs.md) requires AI-status disclosure at session start: the same banner covers it.

## 2. Hard paywall with 3-day trial conflicts with the product's value (HIGH)

- The product's core value is time-delayed: "he asked about the interview on Wednesday", "remembers the cat after 3 weeks" (section 7 hooks). A 3-day trial ends before most follow-ups and before memory has anything to recall. The user pays before the "magic" happens.
- Direct evidence in our own notes: **Tolan moved from hard paywall to freemium** (marketing.md line 31, RevenueCat Sub Club podcast https://revenuecat.com/blog/growth/ajay-mehta-sub-club-podcast-2025). Tolan is the closest analog the doc uses.
- The 10.7% vs 2.1% benchmark is across all categories and has selection bias (hard-paywall apps are utilities with clear intent). costs.md line 239 notes the blog calls it "trial-to-paid" and the report "download-to-paid": the number is ambiguous.
- The model does not model the recommended path. Base scenario uses 3% conversion **and** a free-user cost, which is a freemium shape. Hard paywall scenario = no free burden, but also trial LLM cost and far fewer installs reaching the "wow".
- App Store: a hard paywall is allowed, but 3.1.2(c) needs clear trial terms (price after trial, renewal period) on the paywall, and 18+ apps already lose reach. Not a blocker, just review-rejection risk if the text is unclear.

**Fix:** soft paywall. Free tier with a small daily message cap but **memory and follow-ups on** for ~7-14 days, paywall at message cap or after the first follow-up lands. Or 7-day trial minimum. Add a fourth scenario to `model.py` with hard-paywall numbers so the two paths compare.

## 3. Unit-economics model is optimistic and partly inconsistent (MEDIUM-HIGH)

| Problem | Effect | Fix |
|---|---|---|
| **Churn 15%/mo base is low** for a monthly AI-companion subscription. Doc itself cites "AI apps churn 30-36% faster". First-renewal drop for monthly subs is usually far above the steady rate. | At 30% churn, base LTV = $5.24/0.30 = **$17**, not $35. Downloads needed for $500/mo double (~1,100/mo). | Use cohort churn: month 1 ~40%, then 15%. Or base 25%. |
| **All revenue at $9.99 monthly.** Paywall offers $59.99/yr (=$5.00/mo gross, $4.25 net at 15%). | If 40% pick annual, blended net/payer falls ~20% (annual churn is lower, so LTV partly recovers, but monthly cash drops). | Add an annual-mix parameter. |
| **Apple 10% note.** Apple SBP page: "For developers on the alternative terms in the EU in the App Store Small Business Program and for subscriptions after their first year, Apple will offer a further reduced commission of 10%." The 10% is an EU-alternative-terms rate. In the US, SBP and year-2 subscriptions are both 15%. costs.md line 19 reads it as "SBP + year 2 = 10%": that reading is likely wrong outside the EU. | The doc's 15% is correct for US. Remove the "10%?" question mark in section 5 so nobody plugs 10% later. | https://developer.apple.com/app-store/small-business-program/ |
| **Taxes not in the model.** US prices are tax-exclusive (Apple collects sales tax), so US net is right. UK/AU/CA prices include VAT/GST; Apple tier pricing roughly offsets this, so the effect is small. **Not modelled: the developer's own income tax** (country-dependent, e.g. a Ukrainian FOP single-tax rate) and bank/FX fees on Apple payouts. | ~5-10% off profit. | One `tax` line in fixed or % costs. Stripe is irrelevant (IAP only). RevenueCat: $0 under $2.5K MTR: correct. |
| **Downloads formula** `payers*churn/conv` is steady-state replacement only. Ramp to N payers takes ~1/churn months (6-7 months at 15%). | "$500/mo in weeks 9-16" (roadmap) is not reachable at 554 downloads/mo; steady state arrives ~month 6+ after launch. | Say so in the roadmap or simulate months. |
| Free-user burden $1.50/payer at 3% conversion = ~$0.05 per free user/month. Plausible only if free users churn fast; proactive pushes + memory extraction for free users raise it. | Small. | Measure in beta; cap free follow-ups. |

## 4. 60-100 hours and 6-8 weeks do not fit the stated time budget (MEDIUM-HIGH)

- Stage 0 asks for 2 accounts × 2 posts/day = **28 videos/week for 3 weeks**. Section 7 budgets 5 h/week for 10-14 videos. So content alone needs ~10 h/week, which is the user's whole 10-12 h/week. Coding in weeks 1-3 gets ~0-2 h/week.
- 60-100 h is low for: SwiftUI chat, layered animated avatar (art prep + 4-6 expressions), memory extraction + editable memory screen, event JSON + cron + APNs, RevenueCat paywall, consent screen (5.1.2(i)), moderation + report/block, 18+ declaration, crisis protocol + AI notices (issue 1), privacy policy/terms, backend auth, TestFlight external review, at least one App Store rejection cycle (4.3(b) risk the doc names). My estimate [E]: **120-180 h**.
- **Fix:** either one TikTok account for stage 0 (one persona, 1 post/day), or move the persona test to 2 weeks and accept 10-14 weeks to launch. State the realistic date: launch ~week 12-16 at 10-12 h/week.

## 5. Removal wave: reason is unknown, but the evidence points at a different risk profile (MEDIUM)

- No official reason. Known facts: Talkie said "technical reasons" (an earlier iOS pause); Botify AI / Photify AI developer (Ex-Human) sued Apple, the notice cited only "dishonest or fraudulent activity" (https://9to5mac.com/2026/04/03/developer-behind-controversial-ai-apps-sues-apple-over-app-store-takedowns/). PolyBuzz gone since mid-Oct 2026 with no reason (https://www.roborhythms.com/?p=35909).
- Common pattern of the removed apps [H, inferred]: **UGC character creation** (users make bots, often sexual, often used by minors), static anime cards, large minor audiences, several Chinese owners (PolyBuzz/Zuoyebang, Talkie/MiniMax). Context: FTC 6(b) inquiry (2025-09-11) into chatbots as companions asks about minors, monetisation of engagement, and character approval (https://www.ftc.gov/news-events/news/press-releases/2025/09/ftc-launches-inquiry-ai-chatbots-acting-companions); Apple's new "Dating and Relationships" 18+ question (https://developer.apple.com/news/?id=yxkh08us).
- So the plan (one fixed first-party character, SFW, no UGC, 18+) is a **lower-risk shape** than the removed apps. The doc lists removal as "medium / critical" without this analysis. The removal wave is not a reason to stop, but it is a reason to avoid UGC characters and image generation forever, not only in the MVP.
- **Fix:** add one paragraph to section 5 item 6 with this comparison. Add "no user-created characters, no image generation" as a permanent rule.

## 6. Age-verification laws: the cited dates are stale (MEDIUM)

- **Texas SB 2420:** enjoined 2025-12-23 (Judge Pitman). Fifth Circuit stayed the injunction in June 2026; Supreme Court refused to vacate the stay in July 2026; merits appeal pending. So the law **can be in effect now**, but enforcement status is unconfirmed. https://ccianet.org/litigation/ccia-v-paxton/ , https://www.texastribune.org/2025/12/23/texas-app-store-child-ban-age-verification/
- **Utah:** 2026 amendment (HB 498) **delays developer obligations to 2027-05-06**; parental private right of action from 2026-12-31. costs.md says "Utah from 2026-05-07": stale. https://le.utah.gov/Session/2026/bills/enrolled/HB0498.pdf , https://le.utah.gov/xcode/Title13/Chapter76/C13-76-S202_2026031820260318.html
- What the app must do: declare 18+; call Apple's Declared Age Range API at onboarding for TX/UT (and LA) users; use the data **only** for age gating; delete it where Texas requires; re-check at most once per 12 months (Utah). Good-faith reliance on store age signals gives a safe harbor (Utah). This is ~4-8 h of work and is not in the MVP list.

## 7. Otome / female "anime boyfriend" niche: hypothesis, weakly supported (LOW-MEDIUM)

- The only cited support is Tolan "70% women" [C]. Tolan is non-romantic, non-anime, 12+. That is evidence that women pay for a warm companion, not for an anime boyfriend.
- The doc does label it [H] and says "test it first". Good. But the stage-0 test measures **clicks per 10k views**, which shows content appeal, not willingness to pay. Anime-boyfriend content may get views from people who will never pay $9.99.
- Market evidence not used: BIMOBIMO and MiraiMind (otome-leaning, $9.99-29.99) are in the competitor table with 2.6-2.8M H1 downloads. Their audience split is unknown. That data would support or reject the niche better than Tolan.
- **Fix:** keep as hypothesis. Add a pay-intent signal to stage 0: show the price on the landing page ("$9.99/mo after trial, join waitlist") or use App Store pre-order per persona. Check BIMOBIMO/MiraiMind review text for gender signals before choosing.

## 8. Smaller items

- Apple 18+ + "romance only by prompt switch": Apple says chatbot features count toward the rating (https://developer.apple.com/news/?id=ks775ehf). A friend mode in the same binary does not drop the rating. Decide one rating per binary.
- Proactive pushes: Apple 4.5.4 forbids using push for marketing without opt-in. "Your character misses you, come back" pushes that drive paywall views are close to that line and are the exact engagement pattern the FTC 6(b) asks about. Keep pushes event-driven only (already in the plan), no "missing you" re-engagement pushes.
- Probability numbers (60-70% / 20-30% / 5-10%) are [H] with no derivation; with issues 3 and 4 applied, $500/mo profit is closer to 10-20%.

## What I did not check

- SB 243 full statutory text (used law-firm summaries + legiscan link).
- NY Article 48 content.
- Whether Texas SB 2420 is being enforced today.
- Live App Store review outcomes for single-character SFW companion apps after 2026-11-16.
- RevenueCat 2026 report raw page for the hard-paywall metric definition.
