# Marketing research: anime/VTuber AI companion iOS app (solo dev, near-zero budget)

Research date: 2026-11-22. Web search only. Nothing bought, posted or signed up.

Tags:
- **[V]** = verified from a primary or official source (source + date in the line).
- **[S]** = secondary report (press or analyst). Probably correct, not checked at origin.
- **[E]** = estimate, vendor blog, or anecdote. Use as a direction only.

Prices change often. Most tool price pages conflict. Check the vendor page before you pay.

---

## 0. Top findings (read this first)

1. **Apple 18+ rule is the biggest new constraint.** Apps with dating or romantic-relationship features, including AI companions with romantic or sexual content, must carry an 18+ rating. New age-rating questions appeared in App Store Connect on 2026-11-16. All apps must answer by 2027-01-12. [S] TechCrunch https://techcrunch.com/?p=3184598 , TechRepublic https://www.techrepublic.com/article/news-apple-app-store-dating-ai-companion-age-ratings/ , Cybernews https://cybernews.com/ai-news/apple-app-store-ai-companions/
   - Effect: "romantic mode" puts the app at 18+. That limits Apple Search Ads in some countries (see section 2). A "friend-only" build could stay below 18+. This is a product decision with a marketing cost.
2. **Organic TikTok creator content is the proven channel for this category.** Tolan (alien companion) grew mostly from TikTok creators: ~3M downloads, $12M run rate, $20M Series A (founder post, July 2025). [S] RevenueCat Sub Club https://revenuecat.com/blog/growth/ajay-mehta-sub-club-podcast-2025 , ARR.club https://www.arr.club/signal/tolan-arr-hit-12m , [E] Virlo https://virlo.ai/resources/tolan-app-marketing (166 creators, top video 7.27M views).
3. **Paid ads are hostile to "girlfriend" framing.** No platform bans the word "AI girlfriend" by name that I could find. But every platform bans sexually suggestive creative, and UK ASA ruled against an ad that called the bot "your AI girlfriend" for a suggestive tone (2026). Market the app as "companion / friend who remembers you". Keep the romance implicit and SFW.
4. **OpenAI Sora app is discontinued** (announced 2026-03-24). Do not plan on it. [S] Axios https://www.axios.com/2026/03/24/openai-discontinue-sora-video-app , CBS https://www.cbsnews.com/news/sora-ai-openai-discontinues
5. **Best budget stack (~$45-65/month):** Midjourney Basic $10 (Niji for anime keyframes) + Kling Standard ~$10 (image-to-video, Elements for consistent character) + CapCut free or Google AI Pro $19.99 (Veo via Flow) + Hedra Basic ~$15 for lip-sync only if needed. Higgsfield Plus at $49 is the one-subscription alternative. Details in section 3.

---

## 1. How AI companion and indie apps acquire users (2025-2026)

### 1.1 Category case studies

| App | What drove growth | Tag + source |
|---|---|---|
| Tolan | TikTok creators filming their real chats with the alien. Viral before they had a following. Founder: organic TikTok drove CPI "so low". Hard paywall moved to freemium. | [S] RevenueCat podcast https://revenuecat.com/blog/growth/ajay-mehta-sub-club-podcast-2025 ; [E] Virlo https://virlo.ai/resources/tolan-app-marketing |
| Grok "Ani" (anime companion, July 2025) | Character launch + Musk/X amplification. Grok hit #1 free app in Japan. Sensor Tower: #1 download growth in JP productivity, #2 revenue growth, July 2025. The spike faded after the novelty. | [V] Sensor Tower JP blog, Aug 2025 https://sensortower.com/ja/blog/grok-with-ani-JP ; [S] Dexerto https://jamtest.dexerto.com/entertainment/groks-popularty-surges-in-japan-after-anime-style-ai-companion-goes-viral-3227488 ; [S] pedaily (fade) https://news.pedaily.cn/202508/553065.shtml |
| Love and Deepspace (otome, female audience) | Heavy TikTok marketing + billboards. ~$65.6M revenue April 2025 (Sensor Tower via press). Audience ~90-95% women. Fans build AI versions of the characters in other apps. Proof that the "AI boyfriend" audience is large. | [S] kr-asia https://kr-asia.com/the-women-falling-in-love-with-ai-and-how-otome-game-makers-profit-from-it ; herworld https://www.herworld.com/pov/love-and-deep-space-ai-boyfriends |
| CrushOn AI | Anecdote: 50+ TikTok accounts. Format "Character AI vs Dippy AI" comparisons. | [E] Indie Hackers https://www.indiehackers.com/post/50-tiktok-accounts-ai-200-000-mrr-for-mobile-app-73c54e19ab |
| Talkie, PolyBuzz, Replika | I found no reliable public source on their acquisition tactics. Talkie and PolyBuzz are known in industry for large paid UA budgets (not verified here). Not a model for a $0 budget. | gap |
| Market note | Appfigures: 17% of active AI companion apps use "girlfriend" in the name, only 4% use "boyfriend". The boyfriend niche is less crowded. | [S] Unite.AI citing Appfigures https://www.unite.ai/ai-boyfriends/ |

### 1.2 Non-companion indie playbooks (method transfers)

- **Cal AI:** 300+ paid creators in ~18 months, ~20 new creators/week at peak, paid 100% upfront, plus its own cluster of brand-run TikTok accounts. $30M+/yr reported. [S] Virlo https://virlo.ai/resources/cal-ai-marketing-strategy ; FunnelFox https://blog.funnelfox.com/cal-ai-influencer-marketing/ ; [E] Operators Notebook https://operatorsnotebook.beehiiv.com/p/why-we-paid-every-influencer-100-upfront ; RevenueCat podcast https://www.revenuecat.com/blog/growth/jake-castillo-cal-ai-sub-club-podcast-2026.md
- **Faceless TikTok slideshows** (photo carousels with text overlays, no face): many indie claims. Photogenic: ~46 posts, 35M views, 10x weekly downloads [E] Superwall https://superwall.com/blog/the-secret-behind-weirdly-viral-apps . Rayz AI: $80K MRR in 75 days with faceless multi-account [E] Shortimize https://www.shortimize.com/blog/from-zero-to-80k-mrr-in-75-days-how-rayz-ai-mastered-tiktok-marketing . Indie Hackers thread https://www.indiehackers.com/post/i-had-no-idea-tiktok-slideshows-could-get-apps-to-1000s-in-mrr-05ed74d49e . All self-reported.
- I could not confirm a "Blake Anderson" or "Oliver Yu" playbook from primary sources. The general pattern (many accounts, test hooks fast, scale winners, then pay creators to copy winning formats) is consistent across every source.

### 1.3 Creator (UGC) pay rates

- Micro UGC creators for apps: **$15-20/video** at the low end; experienced creators **$500-1,500/month** retainers; common model = flat fee + bonus (example: ~$400 per 1M views). [E] SuperAppp playbook https://www.superappp.com/blog/how-to-scale-your-mobile-app-to-10k-with-ugc-everything-you-need-to-know-in-a-single-playbook
- Pay-per-view platforms (example rate ~$2 per 1,000 views; "clipping" campaigns). [E] same + https://contentrewards.com/blog/tiktok-clipping-agency
- "Daily TikTok UGC for $250/mo per account" offers exist. [E] https://lu.ma/rvudcbkz
- For a near-zero budget: one test creator at $20-50/video after you have one organic format that works. Do not pay creators before that.

### 1.4 Reddit and Discord

- Reddit has no sitewide self-promo ratio now. Each subreddit sets rules. New accounts with no history get removed. Post value first, use weekly promo threads. [E] Indie Hackers https://www.indiehackers.com/post/promote-your-startup-on-reddit-without-getting-banned-493f7ac5a4 ; Product Hunt "300 users from two Reddit posts" https://www.producthunt.com/p/self-promotion/i-got-300-users-from-two-reddit-posts-here-s-what-worked
- Target communities (rules not checked): Character.AI refugees (memory loss and filter complaints are a recurring pain), otome / anime fan subs, VTuber subs, r/iosapps, r/AppHookup (launch discounts). Your differentiator "long-term memory + she messages you first" answers a known Character.AI complaint. [E]
- Discord: use as a retention and feedback hub for first 100 users, not as acquisition. [E, no strong source]

### 1.5 Paid channels (later, not at launch)

- Apple Search Ads: cheapest intent traffic for iOS, but dating-type apps may be blocked from some placements and some countries unless the app is adults-only. [V] Apple Advertising Policies https://ads.apple.com/policies (checked via search 2026-11)
- TikTok / Meta paid: possible only with SFW "friend/companion" creative. See section 2.

---

## 2. Ad platform policies for AI companion apps

| Platform | What is banned | What is allowed / conditions | Tag + source |
|---|---|---|---|
| TikTok Ads | Sexually explicit or suggestive ads. Apps for casual sex. "Live chat" apps that create sexual content (AI nudify named). Unlabeled realistic AIGC. | Dating ads only in some markets, 18+ targeting for live-chat type apps. No rule names "AI girlfriend". Enforcement is uneven (Copyleaks found 50+ suggestive companion ads Dec 2025-Feb 2026, later removed). | [V] TikTok Ads adult content policy https://ads.tiktok.com/help/article/tiktok-ads-policy-adult-content ; [S] Copyleaks via AOL https://www.aol.com/articles/tiktok-ran-ads-ai-apps-111001428.html |
| Meta | Adult content "overly suggestive or sexually provocative, AI-generated or not". Dating with emphasis on sex. | Dating ads need **prior written permission** and 18+ targeting. Unclear if Meta classes an AI companion as "dating". Romantic framing probably triggers it. | [V] Meta Dating Ads https://transparency.meta.com/policies/ad-standards/restricted-goods-services/dating-ads/ ; Meta adult content https://transparency.meta.com/policies/ad-standards/objectionable-content/adult-content |
| Google Ads | Synthetic sexually explicit content services (egregious, instant suspension, since May 2024). Compensated companionship. | Dating and Companionship Ads policy (since 2025-03-04) needs **advertiser certification**. Chat apps with nudity/suggestive content are restricted. | [V] Google https://support.google.com/adspolicy/answer/15327789 ; https://support.google.com/adspolicy/answer/14720423 |
| Apple Search Ads | Ineligible if any policy is broken. | Dating/matchmaking apps may be blocked from some placements and some countries unless adults-only. Combine with the new 18+ rating. | [V] https://ads.apple.com/policies |
| Reddit Ads | Could not reach Reddit's own policy page. Third-party guide: AI-generated creative must be disclosed; prohibited vs restricted tiers. | Unknown for companion apps. Check before you spend. | [E] https://www.auditsocials.com/blog/reddit-advertising-policy-compliance-guide-2026 |
| UK ASA (regulator, affects all UK ads) | Upheld complaints vs SoulTalk (suggestive AI female images, TikTok, Jan 2026) and vs "Dialogue: AI Friend" ad that said "your AI girlfriend", for suggestive tone. | Non-sexual "friend" framing. | [V] ASA rulings https://www.asa.org.uk/rulings/pheon-inc-g25-1293034-pheon-inc.html , https://www.asa.org.uk/rulings/optimize-business-ltd-a26-1334631-optimize-business-ltd.html |

**Practical rule for creatives (paid and organic):** no cleavage close-ups, no "spicy/NSFW/uncensored", no "she does anything you want". Use "she remembers", "she texts you first", "your anime friend who never forgets". The word "girlfriend" is not formally banned, but it raises review risk. Test it only in organic posts.

---

## 3. AI creative tools: prices and fit (Nov 2026)

| Tool | Price/month (entry paid) | Best for | Commercial use | Watermark | Tag + source |
|---|---|---|---|---|---|
| **Higgsfield** | Starter $15 (200 cr), Plus $49 (1,000 cr, all models), Ultra $129 (3,000 cr). Prices vary by country. | All-in-one hub: aggregates Kling, Veo 3, Seedance, Wan. Soul (image model), Soul ID (reusable character, paid only), Higgsfield Speak lip-sync (Plus+), UGC builder (Plus+). Per clip on Plus: Veo 3 Fast 8s ≈22 cr (~$1.08), Seedance 5s 720p 35 cr (~$1.72), UGC ad 10s 70 cr (~$3.43), Wan Speak 5s ≈6 cr. | Yes on paid | None on paid, can appear on free | [V] Higgsfield blog, 2026-10-24 https://higgsfield.ai/blog/higgsfield-pricing-explained |
| Higgsfield agents | Marketing Studio / "Hermes Agent" (UGC ad generator, Apr 2026); Supercomputer 2.0 enterprise marketing agent (June 2026). Enterprise-oriented. | Turns product page into ad set. Overkill for this budget. | – | – | [S] TNW https://thenextweb.com/news/higgsfield-supercomputer-enterprise-marketing-nvidia ; [V] https://higgsfield.ai/ai-ad-generator |
| **Kling** | Standard ~$10 (660 cr; first month ~$6.99), Pro ~$37 (3,000 cr). Free ~66 cr/day. | Image-to-video, strong motion. Kling 3.0 Omni **Elements** = 2-4 reference images to lock a character. ~10 cr per 5s Standard-mode clip, ~35 in Pro mode → Standard covers ~60 clips/month. | Paid yes; free no | Paid none; free yes | [E] Zemith (checked 2026-11-12) https://www.zemith.com/learn/kling-pricing ; [E] eesel https://www.eesel.ai/en/blog/kling-ai-pricing ; Kling Elements guide https://invideo.io/blog/kling-omni-elements/ |
| Hailuo (MiniMax) | Standard ~$10-15 (1,000 cr ≈ 143s of H3 768p). Credits expire, no refund. | Cheap expressive motion, good for anime. | Paid yes (assumed) | Paid none (assumed) | [E] Zemith https://www.zemith.com/en/learn/hailuo-pricing |
| Runway | Standard $15 ($12 yearly); Gen-4.5 60 cr per 5s. | Editing tools, Act-style performance transfer. Pricier per second. | Paid yes | Paid none | [E] eesel https://eesel.ai/blog/runway-ai-pricing ; https://www.runwayml.com/pricing |
| **Google AI Pro (Veo in Flow)** | $19.99, 1,000 Flow credits/month. Veo 3.1 Lite 10 cr (~100 clips), Veo 3.1 Fast 20 cr (~50 clips). No rollover. Also includes Gemini + 2TB storage. | Native audio (voice + SFX) in one shot. Good for "character talks to camera". Third parties say some Veo models retire from Flow 2026-12-05 (not confirmed). | Yes per Google terms (check) | Visible watermark on some tiers + SynthID invisible | [V] Google Flow help https://support.google.com/flow/answer/16526234 |
| OpenAI Sora 2 app | **Discontinued** (announced 2026-03-24). | Do not use. | – | – | [S] Axios / CBS (links in section 0) |
| Hedra | Basic ~$15 (1,500 cr), Creator ~$30 (5,400 cr). Character-3 ~6 cr/second → Basic ≈ 4 min talking video. | Lip-sync talking head from 1 image + audio. Works on anime images. | Paid yes | Paid none | [E] Activepieces https://www.activepieces.com/blog/hedra-pricing-2026-plans-credits-and-cost-per-video.md ; fluxnote https://fluxnote.io/guides/hedra-ai-review |
| Arcads | Talking-actor plans from ~$77-110; 800 cr per billed minute per actor. Price page hidden. | Realistic human UGC actors ("I found this app…"). Not anime. Too expensive. | Yes | None | [E] Creatify (competitor) https://creatify.ai/blog/arcads-pricing-(2026)-plans-credits-and-what-you-ll-actually-pay |
| Creatify | ~$19-39 entry (conflicting). | URL-to-ad human avatars. Not anime. | Paid yes | Paid none | [E] same source family |
| HeyGen | Creator $29 (600 cr). Free = 3 watermarked videos. | Human avatars, translation. Not anime. | Paid yes | Paid none | [E] https://creatify.ai/blog/heygen-pricing-(2026)-plans-and-what-you-ll-actually-pay |
| **CapCut** | Free; Pro ~$19.99 US (price changed in 2026; varies by country). | Editing, captions, templates, TikTok-native. | Free = limited commercial; Pro = broader. Stock music is the main licensing trap. ToS grants broad license on uploaded content. | Free exports may add end-card | [E] BigVU https://bigvu.tv/blog/capcut-free-vs-pro-what-2026s-restructure-gives-you/ ; [V] CapCut help https://www.capcut.com/help/how-much-does-capcut-pro-cost |
| Viggle | ~$29.99 Pro (unverified). Free tier exists. | Put a character onto a dance / meme motion template. Good for anime meme trends. | Check | Free has watermark | [E] https://flowith.io/blog/viggle-ai-pricing-2026-free-vs-premium-credits |
| **Midjourney (Niji)** | Basic $10, Standard $30 (relax mode unlimited images). Niji 7 (Jan 2026) for anime. Omni-reference (`--oref`) in v7 for consistency. | Master character sheet, keyframes, slideshow images. | Paid yes (companies >$1M revenue need Pro) | None | [E] eesel https://eesel.ai/blog/midjourney-pricing ; DEV https://dev.to/techsifted/midjourney-pricing-2026-basic-standard-pro-is-the-10-plan-enough-5gmo |

### 3.1 Consistent anime character: workflow that sources agree on

1. Design one master character in Midjourney Niji (or your own app's avatar renderer, which is better: the marketing character then matches the product exactly).
2. Make a 4-image reference set (front, 3/4, side, expression).
3. Use the set as **Kling Elements** (or Higgsfield Soul ID / Midjourney omni-reference) for every new shot.
4. Lip-sync talking shots in Hedra, Higgsfield Speak, or Veo with audio.
5. Prompts alone do not hold identity. Always attach the reference images.
Sources [E]: https://kling.ai/blog/ai-character-consistency-guide , https://magichour.ai/blog/kling-30-reference-guide , https://openart.ai/blog/consistent-characters-in-ai-video/

If the app uses a Live2D / VRM avatar, **screen-record the real app** (character reacting, memory recall, proactive push notification). That costs $0, shows the real product, and avoids "AI ad" misrepresentation risk. This should be ~50% of content. [E, my recommendation]

### 3.2 Budget combinations for 20-30 shorts/month

| Budget | Stack | Monthly | Notes |
|---|---|---|---|
| Minimal | Midjourney Basic $10 + Kling Standard ~$10 + CapCut Free + app screen recordings | ~$20 | Slideshows (MJ images) + 5-10 Kling clips. Enough for 30 posts if half are slideshows. |
| **Recommended** | Midjourney Basic $10 + Kling Standard ~$10 + Google AI Pro $19.99 (Veo with voice) + Hedra Basic ~$15 + CapCut Free | ~$55 | Covers keyframes, motion, talking clips with audio, lip-sync. |
| One subscription | Higgsfield Plus $49 + CapCut Free (+ MJ $10 optional) | $49-59 | One credit pool for Kling/Veo/Seedance/Speak/Soul ID. ~1,000 cr ≈ 30-45 short clips. Less control over each vendor's newest features. |
| Upper | Higgsfield Plus $49 + Midjourney Standard $30 + CapCut Pro ~$20 | ~$100 | Only after a format is proven. |

---

## 4. TikTok AI-content rules, shadowban risk, warm-up, cadence

- **AIGC label:** creators must label content that is fully AI-generated or significantly AI-edited and shows realistic images, audio or video. TikTok auto-labels content with C2PA Content Credentials and content made with TikTok AI effects. An auto-label cannot be removed. Nov 2025: TikTok testing invisible watermarking. [V] TikTok support https://support.tiktok.com/en/using-tiktok/creating-videos/ai-generated-content ; TikTok newsroom 2025-11-24 https://newsroom.tiktok.com/more-ways-to-spot-shape-and-understand-ai-generated-content?lang=en-GB
  - Anime-style content is not "realistic", so the label is less critical, but **label anyway** (toggle "AI-generated content"). Many tools (Google, Higgsfield models) embed C2PA, so TikTok may label it automatically.
- **Penalty for unlabeled AIGC:** I found no official statement on reach reduction. Violating content can be removed under the Edited Media and AIGC policy. [V same source]
- **Shadowban / faceless AI accounts:** no official TikTok statement. Vendor guides describe a "newborn" low-reach phase on new accounts. [E] https://influencermarketinghub.com/tiktok-account-warm-up/ , https://www.superscale.ai/learn/the-right-way-to-warm-up-new-tiktok-instagram-accounts
- **Warm-up (anecdotal consensus):** 3-7 days of normal use on a new account before the first post: watch, like, comment in the niche (anime, VTuber, otome, AI). Use a real phone, one account per device/SIM, no VPN hopping. [E] Airbridge handbook https://www.airbridge.io/en/resources/handbook/ugc/06-account-setup-and-posting-rhythm
- **Cadence:** most cited = **1-2 posts/day per account**. Not 3+. Ramp gradually. [E] Airbridge (same)
- **Recommendation for 5h/week:** 1 main TikTok account (+ mirror to YouTube Shorts and Instagram Reels) at 1 post/day = 7/week. Add a second account (girlfriend vs boyfriend audience) only once the first gets consistent >1k views.

---

## 5. Weekly workflow: one person, ~5 hours/week

Goal: 7 posts/week on one account, mirrored to Shorts + Reels. Batch everything on one weekend block plus 15 min/day.

| Block | Time | Task |
|---|---|---|
| Sat 1 | 45 min | Research: scroll niche FYP, save 10 trending sounds/formats. Check last week's stats (3-second hold, average watch %, profile visits, link clicks). Pick 2 winning formats to repeat, 1 new to test. |
| Sat 2 | 60 min | Write 7 hooks + scripts (use your own app's LLM to draft character lines). |
| Sat 3 | 90 min | Produce: 3 app screen recordings (free), 2 slideshows (MJ images), 2 AI video clips (Kling/Veo/Hedra). |
| Sun | 60 min | Edit in CapCut: captions, sound, first 1s hook text. Schedule with TikTok's native scheduler. |
| Daily | 10-15 min ×7 | Reply to comments (reply-with-video to good comments = free next post), engage in niche. |

Total ≈ 5h.

### 5.1 Formats and hooks

**Universal (memory + proactive = your product's edge):**
- "I told my AI one thing 3 weeks ago. Today she brought it up." (screen recording of memory recall)
- "POV: your AI texts you first after you said your exam was today" (push notification shot)
- "Testing if my AI actually remembers me" (series, Day 1 / Day 7 / Day 30)
- "Character.AI forgot me. This one didn't." (comparison format, cited for CrushOn [E])
- Reply-to-comment: "@user asked what she'd say if…"

**AI girlfriend (male audience, keep SFW):**
- Anime/VTuber clip: character reacts to "I'm going to sleep without saying goodnight".
- "She gets jealous when I mention my gym crush" (light, comedic).
- "Rating my AI's reactions to my bad jokes" (slideshow).
- VTuber-style "just chatting" short with lip-sync.

**AI boyfriend (female audience, otome/anime fans; less crowded niche [S Appfigures]):**
- POV text-message style: "He remembered my coffee order from 2 weeks ago".
- "Otome boy but he actually texts back" (references the Love and Deepspace audience, do not use their IP).
- "Rating my AI boyfriend's comfort after a bad day" (slideshow, soft voice).
- "He noticed I didn't open the app for 2 days" (proactive follow-up = the hook).
- ASMR-style voice line over an anime keyframe.

**AI friend (broad, safest for ads):**
- "My anime friend checked in before my job interview".
- "Day 30 of talking to an AI friend every day: what it remembers".
- "Lonely in a new city? I tried this for a week" (vulnerability hook, then app).

Avoid real VTuber or anime IP (copyright, takedowns). Use only your own character.

---

## 6. Landing page / waitlist validation

| Item | Cost | Tag + source |
|---|---|---|
| Carrd Pro | Pro Lite $9/**year**, Pro Standard $19/year (forms + custom domain), Pro Plus $49/year | [E] https://www.softwares.com/software/carrd/pricing ; official plan doc https://carrd.co/docs/pro/plans |
| Framer | Free (framer.website subdomain); Basic $10/mo yearly (~$15 monthly) | [E] https://dupple.com/learn/framer-pricing |
| Cloudflare Pages | Free tier (static site; you pay only the domain ~$10/yr) | [E, well known; not re-checked] |
| PostHog | Free 1M events/month + 5,000 session replays/month | [V] https://posthog.com/pricing |

Cheapest real setup: Carrd Pro Standard ($19/yr) or Cloudflare Pages ($0) + PostHog free + domain.

- **Typical visitor → email conversion** (all vendor data, wide range): average waitlist 2-5%, top 10-15% [E]; consumer apps 4-8% [E]; cold traffic 10-20%, warm 25-45%, paid ads 3-10% [E]; generic landing pages ~9.7% (Mailchimp) / 10.76% (Landingi). Sources: https://www.seedprod.com/coming-soon-page-conversion-rate/ , https://app.getlaunchlist.com/tools/waitlist-benchmark , https://medium.com/@soyzamudio/maximizing-waitlist-conversion-rates-data-driven-strategies-6856cb91f83b
- **Fake-door tests:** no hard data found. My read [E]: a landing page alone is weak validation for a consumer companion app, because the funnel that matters is TikTok view → install → day-7 retention → paywall. A better cheap test: post 10-20 TikToks of the character **before** launch with "link in bio = waitlist" and measure (a) views and saves per format, (b) bio-link clicks, (c) email signups. That validates the channel and the character at the same time. Treat <2% of profile visitors signing up as a weak signal, >10% as strong.
- Compare like with like: some "waitlist conversion" figures are signup→paid (25-85%), not visitor→signup.

---

## 7. Gaps and risks

- Not verified: Talkie/PolyBuzz/Replika acquisition tactics; Reddit Ads policy text; Viggle and Hailuo official prices; Veo-in-Flow retirement date 2026-12-05; Midjourney revenue-cap rule current wording.
- Apple 18+ rating for romantic mode: decide before submission (answers due 2027-01-12).
- Multi-account TikTok farming (dozens of accounts) is what many case studies use, but it can violate TikTok's spam and inauthentic-behavior rules. For one person, 1-2 honest accounts is safer. [E]
- AI disclosure: also say in captions that the character is AI. Undisclosed AI personas in ads are a misleading-advertising risk (FTC/ASA). [E, not checked against a specific ruling]
