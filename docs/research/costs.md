# Costs and unit economics: AI companion iOS app (research 2026-11-22)

Legend:
- **[V]** = verified. I read the number on the source page on 2026-11-22 (or the source date is given).
- **[S]** = secondary source (news, aggregator, vendor blog). The number is reported, not read on the owner's page.
- **[E]** = my estimate or calculation.

All prices are USD.

---

## 1. Apple: fees, commission, payments, review rules

### 1.1 Fees and commission
| Item | Value | Status / source |
|---|---|---|
| Apple Developer Program | $99 per year | [V] https://developer.apple.com/programs/whats-included/ |
| Small Business Program (SBP) | 15% commission on paid apps and IAP. Eligible if proceeds ≤ $1M in the prior calendar year and ≤ $1M in the current year (all Associated Developer Accounts combined). New developers qualify. Proceeds = sales net of commission and taxes. You must enroll. The rate starts 15 days after the end of the fiscal month of approval. If you pass $1M in the year, 30% applies to later sales. | [V] https://developer.apple.com/app-store/small-business-program/ |
| Subscriptions after year 1 of continuous service | 15% (standard program). The SBP page says subscriptions after year 1 and EU alternative terms get "a further reduced commission of 10%". | [V] same page. Read: SBP member + subscriber in year 2+ = 10%. Confirm in App Store Connect before you model it. |

Action: enroll in the SBP before the first sale. Without enrollment, year-1 subscriptions pay 30%.

### 1.2 US external payment links (Epic v. Apple)
- **US storefront apps can put buttons and external links to web checkout (for example Stripe).** Guideline 3.1.1 and 3.1.3 now carve out the US storefront. No entitlement is necessary. [V] https://developer.apple.com/app-store/review/guidelines/ (read 2026-11-22)
- **Apple commission on linked-out US purchases now: $0.** On 2025-12-11 the Ninth Circuit upheld the contempt order and threw out the 27% fee. Apple may later charge a "reasonable" cost-based commission plus some IP compensation, but only after the district court (Judge Gonzalez Rogers) sets a rate. Until then, no commission applies. Apple can require that the external link is not more prominent than IAP. [S] https://www.macrumors.com/2025/12/11/apple-app-store-fees-external-payment-links/
- Later events: rehearing denied in March 2026 [S] https://appleinsider.com/articles/26/03/30/the-epic-vs-apple-case-wont-get-a-rehearing-for-app-store-fees. On 2026-05-06 the Supreme Court refused to pause the order. On about 2026-06-30 the Supreme Court agreed to hear Apple's appeal (No. 25-1311) in the October 2026 term. [S] https://thenextweb.com/news/supreme-court-apple-epic-contempt-app-store-commission , https://www.pymnts.com/cpi-posts/scotus-rejects-apple-bid-to-pause-app-store-contempt-order-in-epic-games-dispute/
- **Risk [E]:** a future rate (the sources suggest some figure in the 12%-27% range, unverified) or a Supreme Court reversal can return. Treat 0% as temporary. Stripe costs ~2.9% + $0.30 per charge (my knowledge, not checked today). On $9.99 that is ~6%. Web checkout also adds conversion friction. Many apps keep IAP as the default and add a web link as an option.

### 1.3 EU (DMA), short version
- New EU terms are in force from 2026-10-01 (DPLA dated 2026-08-18). They replace the Core Technology Fee and store services fee with commissions: about 26% for App Store apps with Apple IAP, 20% with alternative payment processing (10% for developers in some programs), 5% Core Technology Commission for apps distributed outside the App Store or through web sales. [S/V] https://developer.apple.com/support/dma-and-apps-in-the-EU , https://thenextweb.com/news/apple-eu-app-store-fees-dma-core-technology-commission
- Critics say the new terms include a 15% steering fee. [S] https://www.article19.org/wp-content/uploads/2026/09/Open-letter-Apples-new-EU-business-terms-FINAL.pdf
- [E] For a solo dev at launch, the EU options add complexity with little gain. Stay on standard IAP + SBP in the EU.

### 1.4 App Review rules for an AI companion
| Rule | What it says (short quote or summary) | Status |
|---|---|---|
| **New age-rating question "Dating and Relationships" → minimum 18+** | Announced 2026-11-02. In App Store Connect from 2026-11-16. All apps must answer by 2027-01-12. Apps with dating features, or a virtual companion that engages users in sexual or romantic content, get minimum 18+. A second new question covers "Shared Location". Brazil: A18. | [V] https://developer.apple.com/news/?id=yxkh08us (via [S] https://www.igeeksblog.com/apple-18-plus-rating-dating-apps-ai-companions/ , https://www.technobezz.com/news/apple-dating-apps-app-store-connect) |
| Age ratings 4+/9+/13+/16+/18+ | System since 2025. Apple says chatbot features count toward the rating. | [V] https://developer.apple.com/news/?id=ks775ehf |
| 1.1.4 | Bans "overtly sexual or pornographic material". Keep the companion romantic but not explicit. | [V] guidelines |
| 1.1.6 | Bans false information and features; "for entertainment purposes" does not overcome it. One AI livestream simulator got a 1.1.6 rejection because "conversations aren't real". | [V] guidelines; [S] https://developer.apple.com/forums/thread/783138 |
| 1.2 (UGC) | Requires a filter for objectionable material, a report mechanism, user blocking, published contact info. Mentions "AI content creation apps". Bans "random or anonymous chat" and pornographic use. | [V] guidelines |
| 4.7 / 4.7.1 / 4.7.5 | Chatbots are named. Requires filtering, reporting, and "an age restriction mechanism based on verified or declared age" for content above the app's rating. | [V] guidelines |
| 4.3(a)/(b) spam, saturated categories | 4.3(b) names dating among saturated categories that need "a meaningfully different or improved experience". AI companion and AI dating apps report repeated 4.3 rejections. | [V] guidelines; [S] https://developer.apple.com/forums/thread/779503 , https://developer.apple.com/forums/thread/780460 |
| 5.1.2(i) third-party AI | "You must clearly disclose where personal data will be shared with third parties, including with third-party AI, and obtain explicit permission before doing so." In force since 2025-11-13. Developers report rejections. A line in the privacy policy is not enough: show an in-app consent screen that names the AI provider. | [V] guidelines; [S] https://techcrunch.com/2025/11/13/apples-new-app-review-guidelines-clamp-down-on-apps-sharing-personal-data-with-third-party-ai , https://developer.apple.com/forums/thread/816140 |
| 2.5.19 | Bars adding features after approval that were not in the reviewed version. | [S] igeeksblog article above |
| State age laws | Texas SB2420 in force 2026-01-01 (Declared Age Range API: <13, 13-15, 16-17, 18+; PermissionKit Significant Change API). Utah from 2026-05-07, Louisiana from 2026-07-01. Apple blocks 18+ app downloads in Utah/Louisiana unless the user is confirmed adult. Data from the APIs may be used only for age verification; Texas requires deletion. | [V] https://developer.apple.com/news/?id=btkirlj8 , https://developer.apple.com/news/?id=8jzbigf4 ; [S] https://www.engadget.com/apps/apple-introduces-age-verification-for-apps-in-utah-louisiana-and-australia-080855449.html , https://www.loeb.com/fr/insights/publications/2025/12/app-store-age-verification-laws-trigger-new-federal-and-state-childrens-privacy-requirements |

Known rejections and removals:
- DreamGF AI Girlfriend: rejection appeal thread. [S] https://developer.apple.com/forums/thread/766637
- AI dating app with companion rejected under 4.3(b). [S] https://developer.apple.com/forums/thread/779503
- Ex-Human (AI adult content startup) sued Apple after removal. [S] https://apple.gadgethacks.com/news/ai-porn-startup-sues-apple-over-app-store-rules-enforcement-gap/
- I found no public case of a removal under 1.1 by name for a mainstream companion app.

[E] Consequences: an 18+ rating cuts reach (blocked for minors and unverified users in Utah/Louisiana, Texas age flows) but also matches the content. A "friendly companion" without romance may stay below 18+, per the igeeksblog reading, but Apple has not said how it treats chatbots that users steer into romance. Plan for 18+ if romance is a feature.

---

## 2. Model, embedding and TTS prices (per 1M tokens unless noted)

### 2.1 Chat LLMs (standard tier, short prompts)
| Model | Input | Cached input | Output | Status / source |
|---|---|---|---|---|
| **Claude Haiku 5.5** (prompt ≤100K) | $0.10 | $0.01 (5-min write $0.125) | $0.50 | [V] https://platform.claude.com/docs/en/about-claude/pricing |
| Claude Haiku 5.5 (prompt >100K) | $0.50 | $0.05 | $2.50 | [V] same |
| Claude Haiku 4.5 | $1.00 | $0.10 | $5.00 | [V] same |
| Claude Sonnet 5.5 (quality reference) | $2.00 | $0.10 | $10.00 | [V] same |
| Gemini 2.5 Flash-Lite | $0.10 | $0.01 | $0.40 | [V] https://aistudio.google.com/docs/pricing |
| Gemini 3.1 Flash-Lite | $0.25 | $0.025 | $1.50 | [V] same |
| Gemini 3.5 Flash-Lite | $0.30 | $0.03 | $2.50 | [V] same |
| Gemini 3 Flash Preview | $0.50 | $0.05 | $3.00 | [V] same |
| Gemini 3.8 / 3.6 Flash | $0.75 to 2026-12-31, then $1.50 | $0.075 → $0.15 | $3.75 → $7.50 | [V] same. Note: price doubles 2027-01-01. Gemini 2.5 Flash routes to 3.5 Flash-Lite from 2026-12-01. |
| GPT-5-nano | $0.05 | $0.005 | $0.40 | [V] https://developers.openai.com/api/docs/pricing |
| GPT-5-mini | $0.25 | $0.025 | $2.00 | [V] same |
| GPT-5.4-nano | $0.20 | $0.02 | $1.25 | [V] same |
| GPT-5.4-mini | $0.75 | $0.075 | $4.50 | [V] same |
| gpt-4o-mini | $0.15 | $0.075 | $0.60 | [V] same |
| DeepSeek V4.1 Flash (direct API) | $0.30 peak / $0.15 off-peak | $0.006 / $0.003 | $1.20 / $0.60 | [V] https://api-docs.deepseek.com/quick_start/pricing . Peak = 01-04 and 06-10 UTC weekdays (US evening, so plan on peak). |
| DeepSeek V4 Pro | $1.32 / $0.66 | $0.044 / $0.022 | $3.96 / $1.98 | [V] same |
| xAI grok-build-0.1 (cheapest Grok text) | $1.00 | $0.20 | $2.00 | [V] https://docs.x.ai/docs/models |
| xAI grok-4.3 / 4.20 | $1.25 | $0.20 | $2.50 | [V] same |
| Together: Qwen3.8 Flash | $0.15 | n/a | $0.47 | [V] https://www.together.ai/pricing |
| Together: GLM-5.3-Flash | $0.15 | $0.03 | $0.50 | [V] same |
| Together: gpt-oss-120B | $0.15 | n/a | $0.60 | [V] same |
| Together: DeepSeek V4.1 Flash | $0.30 | $0.006 | $1.20 | [V] same |
| Groq: gpt-oss-120B / 20B | $0.15 / $0.075 | $0.075 / n/a | $0.60 / $0.30 | [S] https://www.morphllm.com/groq-pricing (Oct 2026) |
| Groq: Qwen3.8-27B (preview) | $0.80 | none | $4.00 | [S] same |
| Groq/Together Llama | Together lists Llama only for fine-tuning. Groq lists Llama as "Contact Sales" per one source. Old Groq rate Llama 3.1 8B $0.05/$0.08. | [S] stale |
| Mistral | Not checked today. | — |

Tokenizer note [V]: Claude 4.7+ models use a tokenizer that makes ~30% more tokens for the same text. The pricing page does not say if Haiku 5.5 uses it. Compare per-message cost, not per-token price.

### 2.2 Usage policies for romantic or NSFW-adjacent content
| Provider | Policy | Status |
|---|---|---|
| Anthropic (AUP effective 2026-11-12) | Prohibits "Engage in erotic chats" and depicting sex acts. Consumer chatbots must disclose AI status at the start of each session or in the UI. Bars sexualizing minors incl. roleplay. Romantic, non-explicit companionship is not named as banned. | [V] https://www.anthropic.com/legal/aup |
| Google (Gemini) | Generative AI Prohibited Use Policy restricts "sexually explicit content ... for the purpose of pornography or sexual gratification". | [V] https://policies.google.com/terms/generative-ai/use-policy (last modified 2024-12-17) |
| OpenAI (usage policies effective 2026-11-20) | Prohibits sexual violence, non-consensual intimate content, and exposing minors to sexual content. No explicit rule on adult romantic roleplay. ChatGPT "adult mode" was shelved in March 2026. | [V] https://openai.com/policies/usage-policies/ ; [S] https://thenextweb.com/news/openai-shelves-adult-mode-sora-disney-retreat |
| xAI | AUP page returned 403. Grok is commonly seen as the most permissive (it ships its own companions), but I did not verify the API terms. | not verified |
| Open-weight models (Qwen, GLM, gpt-oss, DeepSeek) via Together/Groq/OpenRouter | Each host has its own AUP. Open weights can be self-hosted. Not checked today. | not verified |

[E] For an App Store app, the model policy is not the binding limit: Apple 1.1.4 already bans overtly sexual content. Any of the cheap models above fits "romantic but SFW". All need your own moderation layer for 1.2 / 4.7.1.

### 2.3 Embeddings
| Model | Price per 1M tokens | Status |
|---|---|---|
| OpenAI text-embedding-3-small | $0.02 | [V] https://developers.openai.com/api/docs/pricing |
| OpenAI text-embedding-3-large | $0.13 | [V] same |
| Gemini Embedding 2 (text) | $0.20 ($0.10 batch) | [V] https://aistudio.google.com/docs/pricing |
| gemini-embedding-001 | $0.15 ($0.075 batch) | [V] same |
| Cloudflare Vectorize (store/query) | Paid: 50M queried dims/mo and 10M stored dims included; then $0.01 per 1M queried dims, $0.05 per 100M stored dims | [V] https://developers.cloudflare.com/workers/platform/pricing/ |

[E] Heavy user, ~250 embed tokens per message: ~$0.01/month with text-embedding-3-small. Negligible.

### 2.4 TTS
| Provider / model | Price | Status |
|---|---|---|
| ElevenLabs Flash/Turbo | $0.04 per 1K chars ($40/1M chars) | [V] https://elevenlabs.io/pricing/api |
| ElevenLabs Multilingual v2/v3 | $0.08 per 1K chars | [V] same. Plans: Starter $6 (150K Flash chars), Creator $22 (550K), Pro $99 (2.475M), Scale $299 (7.475M). |
| Cartesia Sonic (direct) | Pro $5/100K credits; Startup $49/1.25M; Scale $299/8M. 1 credit = 1 char, ~750-800 credits per audio minute. Effective ~$0.028-0.038 per minute; overage $38-65 per 1M chars. | [V] https://cartesia.ai/pricing |
| Cartesia Sonic-3 via Together | $65 per 1M chars | [V] https://www.together.ai/pricing |
| OpenAI gpt-4o-mini-tts | $0.60/1M text in + $12/1M audio tokens out | [V] https://developers.openai.com/api/docs/pricing |
| OpenAI tts-1 / tts-1-hd | $15 / $30 per 1M chars | [V] same |
| Gemini 3.8 Flash TTS | $0.50 in / $9 audio out per 1M tokens (2026); $1 / $18 from 2027-01-01 | [V] https://aistudio.google.com/docs/pricing |
| Gemini 3.8 Flash-Lite TTS | $0.50 / $6 (2026); $1 / $12 from 2027 | [V] same |
| Gemini 2.5 Flash Preview TTS | $0.50 / $10 | [V] same |
| Kokoro-82M via Together | $4 per 1M chars | [V] https://www.together.ai/pricing |
| Orpheus TTS via Together | $15 per 1M chars | [V] same |

[E] TTS per user: a 150-token reply ≈ 600 chars ≈ 40 s of audio.
- Heavy user who voices every reply (60/day): ~1.08M chars ≈ 1,200 min per month. ElevenLabs Flash ≈ $43, Cartesia ≈ $34-41, OpenAI tts-1 ≈ $16, Gemini 3.8 Flash-Lite TTS ≈ $11 (assumes ~25 audio tokens/s, not checked), Kokoro ≈ $4.3.
- **Voice on every message breaks unit economics at $6.99-14.99.** Gate voice: for example 20-50 voiced replies per month on the base tier, unlimited only on a top tier, or use Kokoro/on-device TTS (AVSpeechSynthesizer is free).

---

## 3. Compute cost per user per month [E]

Assumptions (my model, not measured):
- Chat turn: 1,500 input tokens (persona + memory retrieval + recent history) and 150 output tokens.
- With caching: 60% of input is a stable cached prefix. Cache writes: 3 sessions/day (5-min TTL).
- Memory extraction: one call every 10 messages, 2,000 in / 200 out, no cache.
- Proactive push: 2 per day, 1,500 in / 100 out.
- 30 days. Light 8 msgs/day, average 30, heavy 60. No TTS. No retries or refusals.

Script: `/private/tmp/claude-501/-Users-vadymbondarchuk-Library-Application-Support-Claude-scratch-workspaces-b85b6bc3-d2ba-4f94-b142-d8364f863674-3fb8ace3-31f0-4580-88f9-5e4a25beb37e-scratch-2026-11-22-1d6e8d/75c1c90b-b535-46fe-848c-9be9ea8ff66b/scratchpad/calc.py`

$/user/month, **no cache / with cache**:

| Model | Light (8/day) | Average (30/day) | Heavy (60/day) |
|---|---|---|---|
| Claude Haiku 5.5 | 0.07 / 0.05 | 0.24 / 0.17 | 0.47 / 0.32 |
| Gemini 2.5 Flash-Lite | 0.07 / 0.04 | 0.23 / 0.15 | 0.44 / 0.29 |
| Gemini 3.1 Flash-Lite | 0.19 / 0.13 | 0.64 / 0.45 | 1.26 / 0.88 |
| DeepSeek V4.1 Flash (peak) | 0.21 / 0.13 | 0.68 / 0.42 | 1.32 / 0.83 |
| GPT-5-mini | 0.22 / 0.16 | 0.72 / 0.53 | 1.41 / 1.03 |
| Gemini 3.8 Flash (2026 promo) | 0.55 / 0.37 | 1.81 / 1.23 | 3.53 / 2.40 |
| Gemini 3.8 Flash (2027 price) | 1.10 / 0.73 | 3.62 / 2.46 | 7.06 / 4.81 |
| Claude Sonnet 5.5 | 1.46 / 0.99 | 4.83 / 3.23 | 9.42 / 6.28 |

Notes:
- Real context grows with long-term memory and history. At 4K input tokens per turn, multiply the input part by ~2.7. Haiku 5.5 heavy then is still under $1.
- Thinking/reasoning tokens bill as output. Claude Haiku 5.5 runs adaptive thinking by default (effort default "medium"). Set effort "low" for chat or the output cost can rise several times. GPT-5 mini and Gemini Flash also bill thinking as output.
- Proactive pushes need APNs only (free), plus one LLM call each.

Unit economics at $9.99/month [E]:
- Apple 15% → $8.49 net (SBP). RevenueCat $0 below $2.5K MTR, then 1%.
- LLM (cheap tier, heavy user, cached): $0.30-1.00. Backend share: ~$0.05-0.30 at small scale.
- **Gross margin ~85-95% without voice.** Voice on every reply alone costs $4-43 for a heavy user.
- The risk is the free tier: free users cost the same per message and pay nothing. Cap free messages (for example 20-30 per day) or use the cheapest model for free users.

---

## 4. Avatar: Live2D, Rive, art

### 4.1 Live2D Cubism SDK license
| Item | Value | Status |
|---|---|---|
| SDK download, development | Free | [V] https://www.live2d.com/en/sdk/license/ |
| Release license | Individuals and small-scale businesses are exempt from the license agreement and payment, **except Expandable Applications** | [V] same page |
| "Small-scale" definition | Annual sales < ¥10M (~$64K at ~¥157/$, my FX estimate). Middle < ¥100M, large ≥ ¥100M. | [S] Live2D help center via search: https://help.live2d.com/en/sdk ; one Live2D page mentions a ¥20M notification threshold (conflict, unresolved) |
| Fees above small-scale | One-time release fee: middle ¥100,000 (~$635), large ¥600,000 (~$3,810); running-royalty plans also exist | [S] https://www.live2d.com/en/sdk/license/purchase_plan02/ |
| Expandable Application (users load their own models) | Needs review and a special agreement even for small businesses. Small-business revenue share $1.93/sale or 20% of sales, whichever is higher. | [S] same search. [E] A fixed in-house character is NOT an expandable app. Do not let users import .moc3 files. |
| Native iOS / Metal / Swift | Cubism SDK for Native has a Metal renderer. The official iOS sample is Objective-C++ (ARC off). No official Swift API. Swift apps wrap it through a bridging header. Community Swift example: ExARLive2D. Latest SDK: Cubism 5 SDK R6 (2026-10-20), R6_1 (2026-10-29). | [S] https://docs.live2d.com/en/cubism-sdk-manual/cubism-sdk-for-native , https://github.com/Live2D/CubismNativeFramework , https://github.com/Yang-Xijie/ExARLive2D , https://community.live2d.com/discussion/comment/4346 |
| Cubism Editor PRO | Subscription only (no one-time). ~$15/month per a third party. 3-year regular $230 per the student page (student $46, offer to 2027-03-31). FREE version limits ~30 parameters / 50 deformers. 42-day PRO trial. | [S] https://www.softwaresuggest.com/live2d/pricing , https://student.live2d.com/student-discount/en/ ; official store https://store.live2d.com/en/ did not show prices to me |

### 4.2 Rive
| Item | Value | Status |
|---|---|---|
| Plans | Free $0; Cadet $9/seat/mo (≤3 seats); Voyager $32/seat/mo (≤25 seats); Enterprise $120/seat/mo for orgs with $10M+ revenue | [V] https://rive.app/pricing |
| Free plan | Exports .riv **with a splash screen**, 50 publishes/month, 3 files | [V] same. [E] Plan on Cadet $9/mo for clean exports. |
| iOS runtime | MIT open source, "no runtime fees", "no royalties". Native Swift package (rive-ios). | [V] same page |

[E] Rive vs Live2D: Rive has a native Swift/SwiftUI runtime and no license gate. Live2D has the anime/VTuber look, a large artist pool, and a free license under ¥10M sales, but needs a C++/Obj-C++ bridge.

### 4.3 Art and rigging (commission)
| Tier | Range | Status |
|---|---|---|
| Basic Live2D model (art + rig) | $200-500 | [S] https://news.viverse.com/post/vtuber-model-pricing-2026 |
| Mid tier | $500-1,500 | [S] same |
| Pro tier | $2,000-5,000+ | [S] same |
| Artist sheets: full body with design | $1,100-2,200+; half body ~$700 | [S] https://colourtime.carrd.co/ , artist Google Doc in search results |
| Rigging only | $500-2,000 | [S] https://new.risingsunartscentre.org/news/average-vtuber-model-cost-2026.html |
| Commercial-use surcharge | Some artists add ~30% for commercial or merch use. Many VTuber commissions are licensed for streaming only. | [S] https://lyrianoms-commissions.carrd.co/ |

[E] Budget $800-2,000 for one custom character with a commercial-app license, plus 4-8 weeks. Get written rights for in-app use, modification, and marketing.

### 4.4 Prebuilt models
- **Live2D free sample materials** (Free Material License): general users and small-scale enterprises may use them commercially and non-commercially; larger businesses need a separate deal. [S] https://www.live2d.com/eula/live2d-free-material-license-agreement_en.html . [E] Cheapest legal start for a prototype. Check each sample's own terms; some samples (for example nizima LIVE samples) are non-commercial only.
- **nizima** (official Live2D marketplace): terms are per model. You cannot buy a Live2D model and resell a modified model. [S] https://docs.nizima.com/en/?p=10033 , https://docs.live2d.com/nizimalive/en/manual/samplemodel-terms/
- **Booth**: terms per seller. Many use the VN3 license. Some forbid business use; some allow full commercial rights; some are non-exclusive "premade for commercial use". [S] https://booth.pm/en/items/6476702 , https://note.com/potatovr/n/n14f11fd53be5
- [E] A non-exclusive premade means other apps can ship the same character. Bad for brand and possibly for 4.3 spam review.

---

## 5. Backend and tools
| Service | Free tier | Paid | Status |
|---|---|---|---|
| Supabase | 500 MB DB, 50K MAU, 5 GB egress, 500K Edge Function calls, 2 projects, **paused after 1 week inactive** | Pro $25/mo: 8 GB disk, 100K MAU, 250 GB egress, 2M function calls, $10 compute credit (one Micro) | [V] https://supabase.com/pricing (pgvector is a standard Postgres extension; not on the pricing page) |
| Firebase Spark | Firestore 50K reads / 20K writes / 20K deletes per day, 1 GiB; Auth 50K MAU; FCM free; **no Cloud Functions** | Blaze: Functions 2M calls/mo free then $0.40/M; Firestore at Google Cloud rates | [V] https://firebase.google.com/pricing |
| Cloudflare Workers | 100K requests/day, 10 ms CPU | $5/mo: 10M req + 30M CPU-ms included; $0.30/M req, $0.02/M CPU-ms | [V] https://developers.cloudflare.com/workers/platform/pricing/ |
| Cloudflare D1 | 5M rows read/day, 100K written/day, 5 GB | Paid: 25B reads + 50M writes/mo included; then $0.001/M reads, $1/M writes, $0.75/GB-mo | [V] same |
| Cloudflare Queues / Durable Objects | Queues 10K ops/day; DO 100K req/day | Queues 1M ops/mo then $0.40/M; DO 1M req then $0.15/M | [V] same (useful for scheduled proactive pushes; Cron Triggers not checked) |
| RevenueCat | Free until $2.5K MTR | 1% of all MTR once ≥ $2.5K | [V] https://www.revenuecat.com/pricing/ |
| PostHog | 1M events, 5,000 web replays + 2,500 mobile replays, 1M feature-flag requests per month; stops at the limit | Pay as you go above (rates not read) | [S] https://posthog.com/faq , https://posthog.com/session-replay/pricing |
| OneSignal | Free: unlimited mobile push up to 1,000 MAU | Growth $19/mo + $0.012 per mobile MAU | [V] https://onesignal.com/pricing |
| APNs direct | Free (part of the Apple program) | — | [E] well known; send from Workers/Edge Functions. Skip OneSignal. |
| Domain .com | Cloudflare at-cost ~$10.46/yr (checked 2026-10-20); Verisign wholesale rose to $10.97 on 2026-11-01, so expect ~$11.2 | [S] https://costgoat.com/pricing/cloudflare-domains ; at-cost claim [V] https://www.cloudflare.com/products/registrar/ |
| Domain .app / .ai | Not verified today. Typical: .app ~$14-20/yr; .ai ~$70-90/yr with a 2-year minimum registration | [E] from memory, check registrar |

[E] Cheapest launch stack: Cloudflare Workers free/$5 + D1 + Vectorize (or Supabase free + pgvector, but Supabase free pauses after 7 idle days), APNs direct, RevenueCat free, PostHog free. Fixed cost ≈ $0-5/month + $99/year Apple + ~$11/year domain.

---

## 6. Subscription benchmarks (RevenueCat State of Subscription Apps 2026)
Source: https://www.revenuecat.com/state-of-subscription-apps-2026/ (115K+ apps, $16B+ revenue, 2025 data, published March 2026) [V], and https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026 (2026-03-19) [V].

| Metric | Value |
|---|---|
| Download → paid (D35), all apps, median | 2.0% |
| Download → paid (D35), hard paywall vs freemium | 10.7% vs 2.1% (the blog calls this "trial-to-paid"; the report page says download-to-paid) |
| Download → paid (D35), North America | 2.6-2.8% (report gives both) |
| Download → trial, North America median | 7.1% (most non-gaming categories 5-6%; Media & Entertainment 4.0%) |
| Trial → paid, North America median | 34.2% |
| Trial → paid by trial length | ≤4 days 25.5%; 5-9 days 37.4%; 17-32 days 42.5% |
| Media & Entertainment trial → paid | range 11.5%-69.5%, no median given |
| Revenue per install (RPI), median D14 / D60 | All $0.23 / $0.34; North America $0.38 / $0.55 (top 10% D60 $3.19) |
| RPI D60 hard paywall vs freemium | $3.09 vs $0.38 |
| Year-1 realized LTV per payer, North America median | $26.07 |
| Year-1 LTV per payer, AI vs non-AI | $30.16 vs $21.37 (+41%) |
| Annual subscribers retained after 1 year | 27-28% |
| AI apps 12-month payer retention (2025) | 9.2% App Store, 11.5% Google Play |
| AI apps churn | ~30-36% faster than non-AI; AI monthly plans 36% worse 12-month retention |
| 3-day trial cancellations on day 0 | 55.4% (84% by day 1) |
| New apps reaching $1K monthly revenue in 2 years | 17.3% (median 58 days; Social & Lifestyle median 45 days) |
| New apps reaching $10K monthly revenue in 2 years | 4.6% (median 109 days) |
| Social & Lifestyle | Highest no-trial share (43.6%); weekly plans most common |

Secondary (same report, as reported by press) [S]: AI apps trial → paid 8.5% vs 5.6% non-AI; download → paid 2.4% vs 2.0%; annual retention 21.1% vs 30.7%; monthly retention 6.1% vs 9.5%; ~20% higher refund rate. https://dataconomy.com/2026/03/11/ai-apps-convert-trials-to-paid-users-52-better-than-traditional-apps/ , https://techcrunch.com/2026/03/10/ai-powered-apps-struggle-with-long-term-retention-new-report-shows
- These figures conflict with the main page definitions (for example "trial → paid 8.5%" is far below the 34% North America median), so they likely use another denominator. Use the RevenueCat page figures for planning.
- Adjust: general AI apps day-1 retention 9.3% in 2026. [S] https://www.adjust.com/blog/ai-app-trends-2026/
- **No companion-specific public conversion or churn data found** (Character.AI, Replika).

[E] Planning case for a freemium companion app in the US: download → paid 2-3%; RPI D60 $0.40-0.60; year-1 LTV per payer ~$25-35 (net of Apple ~$21-30); monthly churn high (AI apps). Hard paywall can lift download → paid toward ~10% but cuts top-of-funnel.

---

## 7. Paid UA benchmarks
| Metric | Value | Status |
|---|---|---|
| iOS CPI, global, all categories | $3.03 (one quarter, 2026) | [S] Singular quarterly report https://www.singular.net/quarterly-report-2026-q2/ |
| iOS CPM trend | +21% in Q3 2026 | [S] https://www.singular.net/quarterly-report-2026-q3/ |
| Meta (Facebook) CPI range | $2.00-5.50 | [S] Business of Apps via https://business.mistplay.com/resources/user-acquisition-cost |
| TikTok CPI range | $1.75-4.00 | [S] same |
| TikTok CPM | ~$10 starting rate, $500 min campaign spend | [S] same (starting rate, not a benchmark) |
| Apple Ads US CPT, all categories (search results) | median $1.91 (2025 data); top-15 category avg $2.25 (SplitMetrics); CPT fell 4-6% after extra US placements from March 2026 | [S] https://www.apptweak.com/en/aso-blog/apple-ads-benchmarks , https://splitmetrics.com/blog/apple-search-ads-cost |
| Apple Ads US CPT, Entertainment | $1.09-2.42 (sources disagree) | [S] AppTweak; RocketShip HQ https://www.rocketshiphq.com/?p=5321 |
| Apple Ads US CPT, Social Networking | $0.90-1.65 (sources disagree) | [S] same |
| Apple Ads CPT for "ai girlfriend" / "ai companion" | No public data. Competitor/dating keywords can run $6-8+. | [S] RocketShip example; [E] test with a $100-300 budget |

[E] Payback check: at CPI ~$3 and download → paid ~2.5%, CAC per payer ≈ $120. Year-1 net LTV per payer ≈ $21-30. **Paid UA does not pay back at freemium conversion rates.** Launch on organic (TikTok/short-form content with the character, ASO, Reddit/Discord communities). Use paid only after the hard-paywall or trial funnel reaches ~8-10% download → paid.

### Ad platform policies
- **Meta:** Online dating ads need Meta's prior written permission and must target 18+. The adult content policy bans nudity and sexually suggestive ads. Meta removed thousands of "AI girlfriend" ads in 2024 for adult-content breaches. The UK ASA upheld a complaint against an AI companion ad (tyan.ai) on Meta in 2026. A translated Meta page says dating ads can't claim users will meet fictional people (not verified in English). [V] https://transparency.meta.com/policies/ad-standards/restricted-goods-services/dating-ads/ ; [S] https://www.asa.org.uk/rulings/animcha-ltd.html , https://foxbusiness.com/technology/ads-facebook-instagram-ai-girlfriends-meta-crackdown
- **Google Ads:** Dating and Companionship Ads policy enforced from 2025-03-04. Certification is required. Bans sexually suggestive chat apps. Requires clear disclosure for AI-generated profiles and chatbots. Updated August 2025 (country list). [V] https://support.google.com/adspolicy/answer/15327789 , https://support.google.com/adspolicy/answer/16473212
- **TikTok:** Ad policy prohibits promoting adult products or services. No companion-specific 2025-2026 rule found. [S] https://www.nbcnews.com/tech/social-media/ai-girlfriend-ad-instagram-tiktok-chat-pics-chatgpt-dose-rcna97547 (2023)
- [E] Position ads as "anime companion / virtual friend with memory", SFW creatives, no "girlfriend" wording, no sexual framing. Expect manual review and possible rejection on Meta/Google regardless.

---

## Gaps and things not checked
- Mistral pricing, OpenRouter pass-through prices, xAI AUP (403), open-model host AUPs.
- .app / .ai domain prices; Stripe fee (from memory).
- Official Cubism Editor PRO USD price; exact Live2D small-scale threshold (¥10M vs ¥20M conflict).
- US-specific entertainment CPI on Meta/TikTok (Singular full report is gated).
- Whether Haiku 5.5 uses the newer tokenizer (affects tokens per message).
- Final rate for US external-link commission (open; Supreme Court case No. 25-1311 pending).
