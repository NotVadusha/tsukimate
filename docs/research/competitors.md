# AI companion competitor matrix (iOS, US/CA/UK/AU focus)

Research date: 2026-11-22. Read-only web research. No accounts, no purchases.

## Evidence labels

- **V** = verified on a primary source (App Store page, iTunes Search/Lookup API run on 2026-11-22, official company or Apple page).
- **C** = company claim (press release, founder interview, TechCrunch quoting the company).
- **U** = user anecdote (App Store review, Reddit, blog reports of user posts).
- **E** = estimate (Appfigures, Sensor Tower, PitchBook, third-party blogs).
- **UNVERIFIED** = no primary source found.

App Store prices are the US "In-App Purchases" list on apps.apple.com, read 2026-11-22. Apple does not label monthly vs annual for each line. Where the period is not clear, the table says so.

---

## 1. Biggest finding first: the iOS market changed in Oct-Nov 2026

| Event | Date | Label | Source |
|---|---|---|---|
| Apple adds "Dating and Relationships" age-rating declaration. It covers "a virtual companion that engages a user in sexual or romantic content". Minimum rating becomes **18+**. Declarations open 2026-11-16, mandatory by **2027-01-12**. | announced 2026-11-02 | V | https://developer.apple.com/news/?id=yxkh08us |
| Apple App Review Guidelines update: 1.2 (UGC moderation, AI non-consensual intimate imagery), 2.5.19 (no bait-and-switch, no hidden features). | 2026-10-16 | V | https://developer.apple.com/news/?id=vvzx6cul |
| PolyBuzz removed from US/UK and other App Store storefronts. Android and web still live. No reason given. | 2026-10-15 | E/press | https://www.huxiu.com/article/4901795.html , https://www.roborhythms.com/?p=35909 |
| Tipsy Chat (H1 2026 #2 romantic app by revenue) also gone from US App Store, same period. | ~mid-Oct 2026 | press | https://www.huxiu.com/article/4901795.html |
| zeta support notice: app "unavailable for download on the Apple App Store". | 2026-11-07 | press (quotes notice) | https://www.roborhythms.com/?p=35909 |
| My iTunes Lookup check (country=us, gb, jp) returns **0 results** for zeta (id1619030760), PolyBuzz (id6449190344), Linky (id6450916631), EVA AI (id1551794721), CHAI (id1544750895). A US search for "Talkie" also finds no Talkie listing. | 2026-11-22 | V (absence) | https://itunes.apple.com/lookup?id=1619030760&country=us (same pattern for each id) |
| Talkie (com.weaver.app.prod) and EVA AI (com.ifriend.app) pages still live on Google Play US. PolyBuzz, Chai, Linky, zeta Play URLs I tried returned 404 (package ids may differ, so this is not proof of removal on Android). | 2026-11-22 | V (partial) | https://play.google.com/store/apps/details?id=com.weaver.app.prod |
| Character.AI (Character Technologies) filed Chapter 11, 2026-10-12. Disney affiliate is stalking-horse bidder ($20M for a non-exclusive IP license). App still live on App Store. | 2026-10-12 | press (TechCrunch mentions it) | https://techcrunch.com/2026/10/19/tolan-snags-30m-for-its-ai-companion-that-helps-users-navigate-life , https://betanews.com/article/character-ai-bankruptcy-chapter-11/ |
| xAI retired the 3D Grok Companions (Ani, Valentine, Mika, Rudi). Announced 2026-07-24, removal from ~2026-09-01. Personalities stay in text chat. The Grok App Store page no longer mentions Companions. | 2026-07/09 | press (no xAI primary found); App Store absence V | https://www.roborhythms.com/grok-companions-discontinued/ , https://apps.apple.com/us/app/grok/id6670324846 |
| Animation Inc (the studio that built Grok's 3D companions) launched its own app **Animates** on iOS 2026-08-28. Ani reportedly added 2026-08-29. | 2026-08 | V (App Store release date); Ani link = press | https://apps.apple.com/us/app/animates-life-companions/id6758621319 , https://www.roborhythms.com/?p=36041 |

**Meaning for a solo dev:** several of the largest anime/roleplay apps (PolyBuzz, zeta, Talkie, Linky, Chai, EVA AI, Tipsy Chat) are currently **not downloadable on iOS in the US**. That is a real distribution gap on iOS. It is also a warning: the same removal risk applies to a new adult-oriented app. Plan for 18+ rating, strong UGC/image moderation, and no NSFW image generation of real people from day 1.

---

## 2. Competitor matrix

Columns: Modes = relationship modes. Memory = memory claim. Proactive = AI messages first. Avatar = visual form. Anime = anime art style. iOS US = available on US App Store on 2026-11-22.

| App (developer) | iOS US | Modes | Memory | Proactive | Avatar | Anime | Voice | Cosmetics | US price (App Store) | Scale (source, date) | Top complaints |
|---|---|---|---|---|---|---|---|---|---|---|---|
| **Tolan** (Portola / seller "AQP, Inc.") id6477549878 | Yes, 4.78 from 192,799 ratings, 12+ (V) | Friend / life-guide only. No romance (V: 12+ rating, description) | Yes (U: review "remembers things we talked about two days ago") | Not stated on store page (UNVERIFIED) | 3D cartoon alien + planet (V/C) | No (cartoon alien) | Yes, voice-first (C) | Dress-up alien, planet building (U/V) | Lite $11.99, Plus $24.99 (period not labeled); legacy tiers $4.99-$69.99 (V) | >250k active users, >70M conversations/yr, ARR "double-digit millions", 70% women (C, TechCrunch 2026-10-19). Valuation >$268M (E, PitchBook) | Paid time runs out after 20-30 min; boosts; price too high (U, App Store) |
| **Kindroid** (Beautifully Inc) id6451038161 | Yes, 4.73 / 11,406, 18+ (V) | Any; user-defined, romance allowed (V 18+ sexual content) | "Long-term memory" (V) | **Yes**: AI messages first, voice notes, selfies, calls; user sets frequency (V) | Custom avatar + AI selfies + video selfies; live video call (V). Not Live2D. | Optional (user art) | Real-time voice calls, voice design (V) | Extra slots, selfie credits (V) | $15.99/mo, $42.99/3 mo, $159.99/yr; Ultra $28.99; MAX $68.99 (V) | No public numbers found | Memory drift (U, Feb 2026 per blog); price/tier add-ons (U) https://www.roborhythms.com/kindroid-alternatives/ |
| **Replika** (Luka) id1158555867 | Yes, 4.44 / 227,666, 18+ (V) | Friend, partner, etc. (not stated on page; known product) | "Remembers people, plans, and goals" (V) | **Yes**: "Proactive suggestions", check-ins (V) | 3D avatar, customizable look; video (V) | No (realistic 3D) | Voice calls, video (V) | Gems shop, outfits (V) | $7.99/$14.99 monthly; $49.99/$69.99 annual; Platinum $89.99; gems $0.99-$19.99 (V) | 4.4 from 228k ratings (V). No fresh user number found | Memory below category average (U, blog May 2026); Italy €5M fine (press) |
| **Nomi** (AI Glimpse) id6450270929 | Yes, 4.56 / 3,053, 17+ (V) | Friend, mentor, girlfriend/boyfriend (V) | "Short and long term memory... human-level" (C on store page) | **Yes**: proactive messages added v1.9.0 (V) | Photorealistic, static images/selfies (V) | Optional | Voice messages, calls (V) | Credits for art | $15.99/mo, $39.99/qtr, $99.99/yr; Launch $9.99/mo, $59.99/yr; credits $4.99-$99.99 (V) | No public numbers found | Message limits, image credits (U); mid-2026 "quality regression" (U, blog) |
| **Character.AI** (Character Technologies) id1671705818 | Yes, 4.26 / 561,962, 18+ (V) | Roleplay with UGC characters; romance restricted | Not on store page | Not on store page | Static character images | Many UGC anime chars | Live voice calls (V) | Charms packs (V) | c.ai+ $9.99/mo, $94.99/yr; Lite $4.99/$2.49 (V) | "Tens of millions" MAU (C, TechCrunch 2025-08). **Chapter 11 2026-10-12** (press) | Filters, under-18 lockdown, bankruptcy uncertainty |
| **zeta** (Scatter Lab, KR) id1619030760 | **No** (not found in US/GB/JP lookup, V; support notice 2026-11-07) | Romance/fiction roleplay | Not verified | Not verified | Static anime illustrations | **Yes** | Not verified | — | "Truly free, unlimited chats" (earlier listing) | H1 2026 gross $33M (E, Appfigures via Decrypt 2026-07-13); #3 global companion revenue Q1 2026 (E, Sensor Tower 2026-04); Japan >2M users (C, 2026-05); Dec 2025 Japan revenue >₩1.1B (C) | Not checked |
| **Talkie** (MiniMax) | **No US listing found** (V absence). Google Play US live (V) | Romance/roleplay | Not verified | Not verified | Static anime/realistic cards | Partly | Yes (known) | Card collecting | — | MiniMax consumer apps (Talkie + Hailuo) $42.64M H1 2026 (C, interim report via press) | Earlier removal 2024; paused iOS downloads Aug-Sep 2026 (press) |
| **BIMOBIMO** (Palette Beat) id6475955546 | Yes, 4.9 / 5,660 US; 9,923 JP (V) | Dating-style games, romance (V) | Premium "improved memory" (V) | **Yes**: morning/night messages, Good Morning/Good Night calls (V) | Not stated on page (UNVERIFIED Live2D) | Yes (anime chars, JP-origin) | Voice replies, calls, whispers (V) | Acorns currency (V) | Basic $9.99/mo, Quarterly $24.99, Pro $29.99/mo; acorns $0.99-$25 (V) | 2.8M downloads H1 2026 (E, Appfigures via Decrypt) | Not checked in depth |
| **MiraiMind** (Hello Group Japan) id6502377840 | Yes, 3.45 / 317 US; 5,389 JP (V) | Romance/story, user-made chars | "Long-context memory" (C on page) | Not stated | AI illustrations; avatar type not stated | Yes | Character voice (V) | Konpeito currency | Lite $9.99, Pro $13.99/$19.99, Pro+ $29.99 per month; currency $1.99-$99.99 (V) | 2.6M downloads H1 2026 (E, Appfigures via Decrypt) | Too expensive; free tier weak; English switches to Chinese mid-story (U, App Store) |
| **Grok companions** (xAI) id6670324846 | Grok app yes (4.87 / 1.63M, 16+, V); **3D companions retired** | Was flirt/romance (Ani) | Ani "great memory" (U) | No evidence | Was 3D animated anime (Ani) | Was yes | Grok Voice Mode (V) | — | SuperGrok Lite $10, SuperGrok $30, Plus $100, Heavy $300 (V) | — | Users upset about retirement (press/U) |
| **Animates** (Animation Inc) id6758621319 | Yes, 4.31 / 3,573, 17+, released 2026-08-28 (V) | Companion; adult 17+ (V) | "Real memory"; daily diary (V/U) | **Claim**: "keeps thinking ... coming back with something new" when app closed; text in your messenger (V wording) | Animated avatar with expressions, dances (U). 3D (press) | Ani is anime-style (press) | Real-time voice (V) | Outfits missing (U) | Whisper $7.99, Heartbeat $19.99, Presence $39.99; $63.99/$159.99/$319.99 (likely annual) (V) | 3,573 US ratings in ~12 weeks (V) | Daily limit even when paid; unclear limits; bugs; mic echo (U) |
| **Candy.ai** | No official iOS app (lookalikes only, V search) | Romance/NSFW, web | Claimed | Claimed | Realistic + anime images | Option | Voice msgs | Tokens | ~$12.99-$13.99/mo, ~$3.99-$5.99/mo annual (E, review sites) | ~$25M ARR (E/unsourced claim) | Token costs (U) |
| **CHAI** (Chai Research) | **No** (lookup 0, V; roborhythms 2026-11-09) | UGC roleplay | Weak (U) | No | Static | Some | — | — | — | #2 global companion revenue Q1 2026 (E, Sensor Tower) | — |
| **Linky** (Kunlun/SKY Interactive) | **No** (lookup 0, V) | Anime roleplay | — | — | Static anime | Yes | Yes | — | — | — | — |
| **PolyBuzz** (Cloud Whale / Zuoyebang) | **No** since 2026-10-15 (press; lookup 0, V) | UGC roleplay, 18+ | — | — | Static anime | Yes | Yes | — | — | #1 global companion revenue Q1 2026 (E, Sensor Tower); ~$5M/month both stores (E, Sensor Tower via Huxiu) | — |
| **EVA AI** (Novi) | **No** on iOS lookup (V); Google Play live (V) | AI girlfriend, 18+ | Claimed | — | Realistic | No | Yes | — | Earlier listing premium $13.99 (old listing) | — | — |
| **Hallie** | **UNVERIFIED** - no AI companion named Hallie found on US App Store (only unrelated apps) | — | — | — | — | — | — | — | — | — | — |

### Other anime / animated + memory + proactive apps found (small)

| App | iOS US data (V, 2026-11-22) | What it claims (V store text) | Notes |
|---|---|---|---|
| AeonChat - 3D AI Friend (Aeon Interactive) id6740047967 | 4.55 / 22 ratings, 17+, rel 2026-05-08 | "Deep Memory & Proactive Chat", 24/7 life simulation, 3D | Closest feature match, but tiny |
| vu: AI Companion with Soul (VuDream) id6782311905 | 4.16 / 25, 17+, rel 2026-07-23 | Memories, voice calls, 3D room | Tiny |
| OshiKoi - 3D AI Companion id6762253038 | 4.0 / 10, 12+, rel 2026-06-10 | Long-term memory, VRM import, motion, BYO model | Tiny, techy |
| VirtuAlly - Spatial AI Friend id6742395367 | 3.83 / 6, 9+ | AR 3D anime girl "Yuki", voice, remembers yesterday | Solo-dev scale |
| AOi: Live2D Character AI (Supergene) id6451235944 | 4.52 / 101, 17+ | Live2D chats, character social feed, episodes | Live2D, no memory/proactive claim |
| Chacha - AI Anime Chat (Kinkaku, JP) id6748977935 | 4.72 / 333, 9+ | Anime chars, bond system, "the more you talk, the more your character remembers" | Static art |
| Dokichat (Mengma Stars, CN) id6642711442 | 4.11 / 2,815, 17+ | Romantic character chat | Static |
| WaifuChat (Disco Labs) id6448847198 | 3,769 ratings | Anime fantasy chat | Static |
| Sakura (Sakura AI) id6467520779 | 23,014 ratings, last update 2024-05 | UGC chat | Stale |

Web/desktop only (not iOS): Kyōhansha (Live2D + memory, Product Hunt 2026-04), AnySoul (Live2D, "Heartbeat" autonomy, blog claim), Moemate (desktop Live2D/3D). HiWaifu, HakkoAI, Animai: **not in US App Store** per lookup on 2026-11-22.

---

## 3. Market numbers: lead verification

| Lead | Status | Best source | Notes |
|---|---|---|---|
| Appfigures ~$162.8M spending on romantic AI companion apps H1 2026 | **Verified as reported** (secondary: Decrypt quoting Appfigures). Appfigures primary page not found. | https://decrypt.co/373395/this-is-how-much-your-boyfriend-is-spending-on-ai-girlfriends (2026-07-13) | 214 NSFW/romance apps. Gross, before store fees. Excludes web-only (Candy, Joi, SpicyChat). PG/general companions: $164.8M H1 2026. Lifetime since late 2022: $427.3M, 165.3M downloads. |
| Top earners H1 2026 (romantic) | Reported (E) | same | Zeta $33M, Tipsy Chat $15.2M, ChatBox $13M, Crushie $8.8M, Emochi $7.5M. Top 5 = $77.5M = **~47.6%** of $162.8M (my calculation; Huxiu also says ~47%). |
| Top downloads H1 2026 (romantic) | Reported (E) | same | Emochi 7.9M, Amora 3.6M, Zeta 3M, BIMOBIMO 2.8M, MiraiMind 2.6M |
| Sensor Tower: US ~45% of companion revenue | **UNVERIFIED** | — | Not found. Closest: Sensor Tower says US = ~38% of **all GenAI app** IAP revenue (2025 Q2-2026 Q1), https://sensortower.com/blog/state-of-ai-apps-in-apac-2026-report . Older Appfigures/Statista: US 30.5% of companion spend 2023-2024, https://statista.com/statistics/1607445/top-markets-for-ai-companion-apps |
| Germany top spender | **UNVERIFIED / likely wrong** | — | Germany not in top 6 for companion spend 2023-24 (US, India, Brazil, Mexico, Pakistan, UK per Statista/Appfigures). Germany is #2-#3 for **ChatGPT / all AI apps** (Appfigures 2025-01). Possible mix-up. |
| zeta >$35M in Japan in 12 months | **UNVERIFIED, conflicts with company data** | — | Company: Japan Dec 2025 >₩1.1B (~$0.75M, E conversion), 2026 Japan target >₩20B (~$14M, projection) https://www.digitaltoday.co.kr/en/view/1075/scatterlab-ai-fiction-platform-zeta-japan-revenue-tops-1-1-billion-won-in-december ; ITmedia 2026-06: >¥100M/month in Japan https://www.itmedia.co.jp/news/articles/2606/17/news020.html . $33M is zeta's **global** H1 2026 gross (Appfigures). The $35M-Japan figure is probably a mix-up of global vs Japan. |
| Tolan >250k active users Oct 2026 | **Verified as company claim** (C) | https://techcrunch.com/2026/10/19/tolan-snags-30m-for-its-ai-companion-that-helps-users-navigate-life | ">250,000 active users", ">70M conversations past year", ARR "double-digit millions", $30M raise. |
| Tolan >100k paying users and >$1M monthly revenue | **Company claim from mid-2025, secondary only** | Dealroom / Farmer coverage (July 2025): https://dealroom.co/companies/tolan/ ; RevenueCat podcast https://revenuecat.com/blog/growth/ajay-mehta-sub-club-podcast-2025 | No 2026 paid count. arr.club frames 100k as MAU, so the metric is disputed. Third-party estimate ~$100k/month (E) conflicts. |
| Appfigures 2025: category revenue, apps, concentration | **Verified as reported** (TechCrunch, 2025-08-12) | https://techcrunch.com/2025/08/12/ai-companion-apps-on-track-to-pull-in-120m-in-2025 | H1 2025 $82M; full-year projection >$120M; 337 active revenue-generating apps (128 launched in 2025); **top 10% of apps = 89% of revenue**; 33 apps (~10%) >$1M lifetime; revenue/download $0.52 (2024) → $1.18 (2025 YTD); 220M lifetime downloads. |
| Sensor Tower companion size 2026 | Reported (E) | https://sensortower.com/blog/state-of-ai-apps-in-apac-2026-report ; https://sensortower.com/ko/blog/ai-companion-app-revenue-grows (2026-04) | Companion revenue $150M in Q1 2026 (>12x vs Q1 2023); +30% QoQ, fastest GenAI subcategory. Top revenue Q1 2026: PolyBuzz, CHAI, then zeta (#3). |
| Median app revenue | **Not found** in any Appfigures / Sensor Tower / TechCrunch source | — | Inference only: with 337 apps and top ~34 taking 89%, the other ~300 apps share ~11% (~$9M of H1 2025's $82M), i.e. about **$30k per app per half-year on average**, median lower. This is my estimate (E). |

---

## 4. Is "anime animated companion + memory + proactive" already filled?

Feature coverage on the **US App Store today** (V where marked above):

| App | Anime style | Animated avatar (Live2D/3D) | Long-term memory claim | Proactive messages | Romance | iOS US now | Scale |
|---|---|---|---|---|---|---|---|
| Kindroid | optional | no (selfies/video selfies) | yes | **yes** | yes | yes | mid |
| Nomi | optional | no | yes (strong) | **yes** | yes | yes | mid |
| Replika | no | 3D (non-anime) | yes | **yes** | yes | yes | large |
| Tolan | no (cartoon) | 3D cartoon | yes (U) | unclear | **no** | yes | large |
| BIMOBIMO | **yes** | unclear | premium | **yes** (scheduled calls) | yes | yes | mid |
| MiraiMind | **yes** | unclear | yes | not stated | yes | yes | small US |
| Animates | anime-ish (Ani) | **yes, 3D** | yes | claim | yes (17+) | yes | small-mid, growing |
| AeonChat | 3D | **yes** | yes | **yes** | — | yes | tiny |
| zeta / PolyBuzz / Talkie / Linky / Chai | **yes** | static | — | — | yes | **no** | large (off iOS) |

**Answer:** Partly filled. Every piece exists somewhere. No app at scale on US iOS combines all four: **anime art + animated (Live2D/3D) avatar + reliable memory + memory-driven proactive follow-ups**.

- Memory + proactive is solved by Western realistic/neutral apps (Kindroid, Nomi, Replika). None is anime-first or animated-avatar-first.
- Anime at scale (zeta, PolyBuzz, Talkie, Linky) is static-card UGC roleplay. Most are **off US iOS right now**.
- Animated anime companion: Grok Ani was the only scaled one, and xAI retired it. **Animates** (same studio, launched 2026-08-28) is the most direct threat. It is 3D, voice-first, claims memory and "comes back with something new", but users report hard daily limits even on paid plans, bugs and few cosmetics.
- BIMOBIMO is the nearest anime + proactive app (scheduled good-morning/good-night calls), but it is a JP-style otome/dating product, not an English-first life companion.

## 5. Gaps that look real

1. **Memory-driven proactive follow-up, specific to the user's life** ("How did Thursday's interview go?"). Competitors do generic check-ins (Replika "proactive suggestions", Kindroid frequency slider, BIMOBIMO scheduled calls). No store page found that promises event-aware follow-ups. Tolan does life/goals but no romance and no anime. (Gap = based on store text, V; quality of competitors' follow-ups not tested.)
2. **English-first, Live2D anime companion on iOS** at quality. The Live2D apps found are tiny (AOi 101 ratings) or web-only (Kyōhansha). Big anime apps are static and currently off US iOS.
3. **Post-Grok-Ani demand**: users displaced by the Companions retirement. Animates captures part of it. Its complaints (daily limits on paid tiers, missing outfits) are an opening.
4. **Transparent limits**: Tolan, Animates, MiraiMind and Nomi all draw complaints about time/message caps and confusing tiers (U). A clear "unlimited text, metered voice" plan is a positioning gap.
5. **Compliance as a moat**: after the Oct-Nov 2026 Apple actions, an app that ships 18+ declaration, UGC moderation, no real-person sexual imagery and no hidden features from day 1 can stay listed while larger rivals are absent.

## 6. Risks

- Apple removal risk is high for adult-oriented companion apps (see section 1). Romance mode forces 18+ under the new declaration (V).
- Animates has the original Ani IP team and a 17+ 3D product already live.
- Kindroid/Nomi can add anime avatars faster than a solo dev can match their memory systems.
- Market is extremely concentrated (top 10% = 89% of revenue, 2025, E). Most apps earn little.

## 7. Not checked / gaps in this research

- Did not read live Reddit threads (r/CharacterAI, r/replika, r/KindroidAI, r/NomiAI). Complaint data comes from App Store reviews and blogs that summarize Reddit (U, weak).
- Did not confirm BIMOBIMO / MiraiMind avatar type (Live2D vs static).
- Did not test any app. Memory and proactive claims are store text only.
- Appfigures and Sensor Tower primary reports are paywalled. Numbers come from press quoting them.
- Google Play absence for PolyBuzz/Chai/Linky/zeta is not proven (package ids not confirmed).
- Hallie: not found. May be a misspelling or an unlisted app.
