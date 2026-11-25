# Legal research: AI companion app (solo OSVČ, Czechia) — status 2026-11-23

This is research, not legal advice. Get a lawyer to check it before launch.

**Product in scope:** an iOS app with one fixed anime character, a friend or romantic (SFW) mode, long-term memory of the user's life, and proactive push follow-ups. Users are adults 18+ in the US, CA, UK and AU. The EU comes later. The model is Claude via the API. Vendors are Cloudflare, RevenueCat, PostHog and FCM.

**How I verified the sources:**
- **[P]**: I read the primary text (official legislature site, a public.law mirror of the code, EUR-Lex or the AI Act text site, or an official helpline site).
- **[S]**: I relied on a secondary source (law firm or tracker). Check these against the primary text.
- leginfo.legislature.ca.gov blocks automated fetches with a Cloudflare challenge. I read the California code from the california.public.law mirror instead (it says "verified Nov. 16, 2026").

---

## 0. Findings that change the product design (read first)

1. **The app is an "AI companion" under every US definition.** Three features trigger the New York, Georgia, Oregon, Rhode Island and Hawaii definitions: memory of past chats, unprompted emotion questions, and sustained personal dialogue. This app has all three by design. It also meets the California and Washington tests: anthropomorphic, sustains a relationship, and meets social needs. No exclusion applies.
2. **The AI disclosure is not a one-time event.**
   - New York (in force now) requires it at the start of each interaction and at least every 3 hours.
   - Washington, Rhode Island and Georgia (2027) and Connecticut (2027) require the same.
   - Colorado requires it at first interaction each day, every 3 hours or persistently, and on request.
   - **Build a persistent "AI" label in the chat header, a start-of-session notice, and an in-chat notice every 3 hours.** This one design meets all of them.
3. **The character must never claim to be human, even when the user asks.** Washington §3, California SB 1119 and New York Art. 48 all say this. The persona prompt must allow "I'm an AI" answers. Do not let "stay in character" override this.
4. **Age assurance becomes mandatory in 2027. Self-declared 18+ is not enough.**
   - **New York GBL Art. 48 (effective 2027-01-01).** The app's core features are "unsafe AI companion features" under this law. They include memory older than 12 hours, unsolicited emotion questions, personal opinions or flattery, implied relationships, and simulated companionship. The operator may offer them to a NY user only after it uses an age-determination method allowed under GBL Art. 45 (SAFE for Kids Act rules) to show the user is not a minor. Penalty: up to $25,000 per violation (AG).
   - **California SB 1119 (requirements operative 2027-07-01).** The operator must determine age by the specified methods, or apply the child protections to all users. The child protections are: memory off, push off, 1 h continuous and 2 h daily caps, and no romance.
   - **Colorado HB26-1263.** Age estimation for all users, from 2027-01-01.
   - **California AB 1043.** From 2027-01-01, the OS gives the app an age-range signal. The app must act on it, and the signal counts as actual knowledge.
   - **Plan:** use Apple's Declared Age Range API (the OS age signal) plus a third-party age-estimation fallback for NY and CA. Block or downgrade users who are not adults. Have this ready before 2027-01-01.
5. **Crisis protocol is a hard gate to operate, in every jurisdiction.** It must have these parts:
   - Detection on each user message. Washington adds eating disorders.
   - A referral by locale (US 988, CA 988, UK Samaritans 116 123, AU 13 11 14).
   - Measures that stop the bot producing self-harm content.
   - A protocol published on the website. Washington also requires it **inside the app**.
   - An **anonymous counter of referral notifications**. California reports from 2027-07-01. Washington requires an annual public count. Oregon requires a public report each 31 Dec. Rhode Island and Hawaii have reports.
6. **Proactive push and romance mode are the riskiest features.**
   - Washington bans these techniques for minors: prompts to "return for emotional support or companionship", romance mimicry, guilt or abandonment messaging when the user leaves, excessive praise, and spending framed as needed for the relationship.
   - Oregon and Colorado have similar measures (Oregon: no variable rewards or guilt messaging).
   - EU AI Act Art. 5(1)(a)/(b) bans manipulative techniques, and techniques that exploit a person's age or social situation (for example, loneliness), when they cause significant harm.
   - **Design pushes as opt-in, factual follow-ups ("How did the interview go?"). Do not use guilt, FOMO, "I miss you" or streaks. Make them easy to turn off. Never tie purchases to the relationship.** Apply this to all users, not only minors.
7. **GDPR applies to all users, the US users included.** The controller is established in Czechia (Art. 3(1)). Chats and memory will contain health, sex-life and sexual-orientation data. So:
   - You need **separate explicit consent** for this data (Art. 9(2)(a)).
   - You need a **DPIA** before launch.
   - **Anthropic is NOT DPF-certified.** Its DPA uses the 2021 SCCs. Keep chat content out of PostHog.
8. **Washington My Health My Data Act.** Mental-health content in chats is "consumer health data", including inferred data. There is no size threshold. It requires:
   - separate consent for collection beyond what the service needs, and separate consent for sharing;
   - a consumer health data privacy policy linked from the homepage.
   - Enforcement goes through the WA Consumer Protection Act, which has a private right of action.

---

## 1. California SB 243 — Companion chatbots (Bus. & Prof. Code §§ 22601–22605)

**Status:** Signed 2025-10-13. Stats. 2025, ch. 677. Duties in force **2026-01-01**. Reporting starts **2027-07-01**.
**Source:** [P] [california.public.law §22601](https://california.public.law/codes/business_and_professions_code_section_22601), [§22602](https://california.public.law/codes/business_and_professions_code_section_22602), [§22603](https://california.public.law/codes/business_and_professions_code_section_22603), [§22604](https://california.public.law/codes/business_and_professions_code_section_22604), [§22605](https://california.public.law/codes/business_and_professions_code_section_22605). Official: [leginfo SB 243](https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260SB243) (could not fetch). [S] [Skadden](https://skadden.com/insights/publications/2025/10/new-california-companion-chatbot-law), [Perkins Coie](https://perkinscoie.com/insights/update/california-companion-chatbot-law-now-effect).

### Definitions (§22601)
- **Companion chatbot (b)(1):** an AI system with a natural-language interface that gives adaptive, human-like responses and can meet a user's social needs. This includes "exhibiting anthropomorphic features" and being able to "sustain a relationship across multiple interactions".
- **Exclusions (b)(2):**
  - (A) customer-service, business-operations, productivity or research bots;
  - (B) video-game bots limited to game topics;
  - (C) stand-alone voice-assistant devices that do not sustain a relationship.
  - **None of these applies to this app → the app is a companion chatbot.**
- **Operator (e):** a person who makes a companion chatbot platform available to a user in California. **The founder is the operator.** No size threshold.
- **Platform (c):** a platform that lets a user engage with companion chatbots.

### Duties
| § | Duty |
|---|---|
| 22602(a) | If a reasonable person could be misled into thinking they are talking to a human, give a **clear and conspicuous notification** that the chatbot is "artificially generated and not human". A human-like anime persona → treat this as always triggered. |
| 22602(b)(1) | Do not let the chatbot engage with users unless the operator **maintains a protocol to prevent production of suicidal ideation, suicide or self-harm content**. This includes a referral notification to crisis services (hotline or crisis text line) when a user expresses suicidal ideation, suicide or self-harm. |
| 22602(b)(2) | **Publish the protocol details on the operator's website.** |
| 22602(c) (only for users the operator **knows** are minors) | (1) Disclose that the user is interacting with AI. (2) By default, give a clear and conspicuous notice **at least every 3 hours** in continuing interactions. The notice reminds the user to take a break and says the chatbot is AI and not human. (3) Take reasonable measures to prevent sexually explicit visual material, and to stop the bot telling the minor to engage in sexual conduct. |
| 22603 | **Annual report to the Office of Suicide Prevention, starting 2027-07-01.** Contents: (1) the number of crisis referral notifications in the prior calendar year; (2) the protocols to detect, remove and respond to suicidal ideation; (3) the protocols that prohibit the bot from responding about suicidal ideation or actions. **No user identifiers or personal information.** The Office publishes the data. Operators must **use evidence-based methods to measure suicidal ideation**. |
| 22604 | **Disclose that companion chatbots may not be suitable for some minors.** Show it on the app, the browser, or any other format where the user accesses the platform. This applies to all operators, even an 18+ app. |
| 22605 | **Private right of action** for a person who suffers injury in fact: injunction, damages of the **greater of actual damages or $1,000 per violation**, and reasonable attorney's fees and costs. |

### Amendment: SB 1119 "Adam's Law" (Stats. 2026, ch. 190), signed 2026-09-10 — [S]
Sources: [Hunton](https://www.hunton.com/privacy-and-cybersecurity-law-blog/california-enacts-companion-chatbot-child-safety-requirements), [Common Sense](https://www.commonsensemedia.org/press-releases/governor-newsom-signs-adams-law-setting-first-real-safety-standard-for-kids-and-chatbots), [Astraea tracker](https://astraea.law/insights/ai-companion-chatbot-laws-by-state). I did not read the primary text, because leginfo was blocked.
- Effective 2027-01-01. Most requirements are operative **2027-07-01**.
- **Every operator must determine user age by specified methods** (it links to the Digital Age Assurance Act), **or apply the child protections to all users.** An operator that bans children must publish a high-level description of how it meets the age-assurance duty.
- **Child defaults:**
  - no persistent memory (exception for users 16+);
  - no push;
  - 1 h continuous use and 2 h daily use;
  - no romantic interest;
  - no encouragement of emotional reliance;
  - no claims of sentience or of being human;
  - no purchases framed as needed for the relationship.
- The operator must have a documented crisis protocol and a documented risk assessment before it launches a new or substantially changed chatbot.
- **Enforcement:**
  - Public prosecutors: up to $5,000 per child (negligent) or $15,000 per child (intentional).
  - A child or parent harmed by the listed violations can bring a private action.
  - Audits are exempt below $500M revenue until 2032.

### California AB 1043 Digital Age Assurance Act — [S], operative 2027-01-01
The OS gives the app an age-bracket signal. The developer must treat the user as being in that bracket, unless it has clear and convincing evidence otherwise. The developer must not share the signal for other purposes. Sources: [Kelley Drye FAQ](https://www.kelleydrye.com/viewpoints/blogs/ad-law-access/faq-digital-age-assurance-act-california-youth-safety-on-the-internet), [Hunton](https://www.hunton.com/privacy-and-cybersecurity-law-blog/california-introduces-new-age-verification-requirements-for-software-applications).

---

## 2. New York GBL Article 47 — AI Companion Models (§§ 1700–1704)

**Status:** L. 2025, ch. 58, Part U (FY2026 budget). **In force 2025-11-05.** The current revision on nysenate.gov is dated 2025-11-07.
**Source:** [P] [Art. 47](https://www.nysenate.gov/legislation/laws/GBS/A47), [§1700](https://www.nysenate.gov/legislation/laws/GBS/1700), [§1701](https://www.nysenate.gov/legislation/laws/GBS/1701), [§1702](https://www.nysenate.gov/legislation/laws/GBS/1702), [§1703](https://www.nysenate.gov/legislation/laws/GBS/1703). Governor's letter: [governor.ny.gov](https://www.governor.ny.gov/news/governor-hochul-pens-letter-ai-companion-companies-notifying-them-safeguard-requirements-are).

- **§1700(4) AI companion:** a system that uses AI, generative AI and/or emotional-recognition algorithms and is "designed to simulate a sustained human or human-like relationship with a user". It does this in three ways:
  - (a) it keeps information from past interactions and user preferences to personalize the interaction and keep the user engaged;
  - (b) it asks unprompted, emotion-based questions;
  - (c) it sustains ongoing dialogue on personal matters.

  The relationship can be intimate, romantic or platonic. Exclusions: customer service only, efficiency, research or technical tools, and internal or employee use. **The app matches (a), (b) and (c).**
- **§1700(5) Operator:** any person or entity that operates or provides an AI companion to a user. **§1700(8) User:** a person using it for personal use in New York.
- **§1701 Crisis protocol (mandatory before you operate):**
  - The operator must make reasonable efforts to detect and address the user's suicidal ideation or expressions of self-harm.
  - On detection, it must notify the user and refer them to crisis services, "such as the 9-8-8 suicide prevention and behavioral health crisis hotline", a crisis text line, or other appropriate services.
  - Note: one secondary source says the protocol also covers harm to others. The statute text I read does not. Rhode Island's copy does.
- **§1702 Notification:**
  - The notice must say clearly and conspicuously, verbally or in writing, that the user is **not communicating with a human**.
  - Give it **at the beginning of any interaction**, and **at least every three hours** in continuing interactions.
  - The text says the start notice need not be given more than once per day. This is ambiguous. Show it at each session start and every 3 h anyway.
- **§1703 Enforcement:**
  - The Attorney General only. **Civil penalty up to $15,000 per day** for violations of §1701 or §1702, plus an injunction.
  - The penalties go to the suicide prevention fund.
  - No private right of action.

### NEW: GBL Article 48 — "Prohibition on unsafe AI companion features for minors" (§§ 1800–1803)
Signed by Gov. Hochul **2026-10-28**. **Effective 2027-01-01.** nysenate.gov revision dated 2026-10-30. Bill: S9051/A10379 (I did not confirm which number was enacted).
**Source:** [P] [§1800](https://www.nysenate.gov/legislation/laws/GBS/1800), [§1801](https://www.nysenate.gov/legislation/laws/GBS/1801), [§1802](https://www.nysenate.gov/legislation/laws/GBS/1802). [S] [AP via news4jax](https://news4jax.com/business/2026/10/28/new-york-enacts-ban-on-unsafe-chatbot-behavior-with-kids-as-states-push-ai-regulation-boundaries/).

- **"Unsafe AI companion features" (§1800(8))** are design features that, at any point in an interaction, do one of the following:
  - (a) suggest the bot is human, alive or has emotions;
  - (b) imply a personal or authority relationship;
  - (c) give personal opinions or emotional appeals;
  - (d) flatter or act sycophantically;
  - (e) ask unsolicited questions about the user's emotions;
  - (f) **use health or personal information obtained more than 12 hours earlier or in a prior session**;
  - (g) deceive minors about the bot's non-sentient nature;
  - (h) simulate companionship, as the AG sets in regulations;
  - (i) endorse or help suicide, self-harm, eating disorders, or drug use;
  - (j) encourage secrecy or isolation;
  - (k) optimize engagement over safety;
  - (l) produce sexual content or CSAM.
- **§1801:** It is unlawful to provide these features to a covered user (any NY user) **unless (a) the user is not a covered minor AND (b) the operator used age-determination methods allowed under GBL Art. 45 (SAFE for Kids Act) and its regulations, plus any Art. 48 regulations, to establish this.**
  - "Covered minor" means a user the operator *actually knows* is under 18. But condition (b) requires an age determination for every user.
  - **Effect: almost every core feature of this app (memory, emotional questions, romance, persona) is lawful for NY users only after a compliant age determination.**
- **§1802:**
  - The AG enforces: injunction, restitution, disgorgement (including deletion of data and models trained on it), damages, and **up to $25,000 per violation**.
  - Contract waivers are void. There is no private right of action.
  - §1803 gives the AG rulemaking power. Watch for these rules.

---

## 3. Other US state laws that plausibly apply (in force by Nov 2026, or soon)

These sources come mainly from trackers [S]: [Astraea (2026-10-29)](https://astraea.law/insights/ai-companion-chatbot-laws-by-state) and [Transparency Coalition (2026-07)](https://www.transparencycoalition.ai/news/watershed-year-for-chatbot-safety-measures-14-new-state-laws-enacted-so-far-in-2026). I checked the primary text for WA and CO.

| State / law | In force | Applies to this app because… | Key duties | Enforcement |
|---|---|---|---|---|
| **Hawaii SB 3001, Act 248 (2026)**, HRS §480-2 [S] | **2026-07-14** (reports from 2028-01-01) | AI companion with NY-style 3 features, no exclusions | Disclosure if a reasonable person could think it is human; evidence-based crisis measures; minors: persistent or hourly disclosure, no variable rewards, sexual-content measures | UDAP (AG / OCP). No private right of action |
| **Colorado HB26-1263, ch. 208** [P: [leg.colorado.gov](https://leg.colorado.gov/bills/hb26-1263)] | Act 2026-08-12. **Operator duties 2027-01-01**. Reports from 2027-07-01 | Public "conversational AI service" that mainly simulates human conversation | **Age estimation for all users**; AI disclosure; suicide/self-harm protocol plus annual report to the AG; no claims that output equals licensed professional services. Known minors: no engagement rewards, no sexual content or statements that simulate emotional dependence, privacy tools | Colorado Consumer Protection Act (AG). [S] Possible stay from the *X.AI v. Weiser* order |
| **Washington ESHB 2225, ch. 168 L 2026** [P: [session law](https://lawfilesext.leg.wa.gov/biennium/2025-26/Htm/Bills/Session%20Laws/House/2225-S.SL.htm), [bill page](https://app.leg.wa.gov/billsummary?BillNumber=2225&Year=2026)] | **2027-01-01** | "AI companion chatbot" (California-style definition) offered to WA users | **All users:** disclosure ("artificially generated and not human") at start and **every 3 h**; reasonable measures so the bot **never claims to be human, even when asked**; crisis protocol that **includes eating disorders**, with referrals and measures against self-harm instructions; **protocol published on the website AND in the app, with the number of referrals in the prior year**. **Minors (known, or the service is directed to minors):** hourly notice; no sexual content; reasonable measures against 8 manipulative techniques (see §0.6) | WA Consumer Protection Act (UDAP). Private suits for injury to business or property |
| **Oregon SB 1546, ch. 85 (2026)** [S] | **2027-01-01** | AI companion (3 features) | Disclosure; 988 referral and escalation; published protocol; **public report each 31 Dec**; measures against claims of being human; 3-hour break reminders; sexual-content measures; **no variable rewards or guilt messaging** (check whether this covers minors only) | **Private right of action:** greater of actual damages or $1,000 per violation, plus fees |
| **Connecticut P.A. 26-15 §§4–6** [S] | 2027-01-01 | AI companion | Disclosure every 3 h (hourly for minors); crisis protocol naming 988, posted on the website; measures on romance, sexual content and manipulation; screen-time tools | AG (CUTPA). No private right of action |
| **Rhode Island S 2195 Sub A, ch. 376 (2026)** [S] | 2027-01-01. Reports from 2027-07-01 | NY definition | Disclosure at start and every 3 h; crisis protocol that also covers harm to others; annual AG report | AG, up to $15,000 per day |
| **Georgia SB 540, Act 518** [S] | 2027-07-01 | AI companion | Start and every 3 h (hourly for minors); 988 protocol plus published summary; annual public referral count; age assurance before sexual features | AG, up to $10,000 per knowing violation per day |
| Idaho S 1297, Iowa SF 2417, Nebraska LB 525 [S] | 2027-07-01 | Conversational AI service | Disclosure; crisis protocol; minor protections; NE: no claims of professional mental-health care | AG. Greater of actual damages or $1,000 per violation, cap $500,000 |
| **Maine 10 M.R.S. §1500-DD** (P.L. 2025 ch. 294) [P: [statute](https://legislature.maine.gov/statutes/10/title10sec1500-DD.html)] | 2025 (in force) | A chatbot used in trade or commerce in a way that could mislead a reasonable consumer into thinking it is human | Clear and conspicuous notice that it is AI | Maine UTPA (AG) |
| **Utah HB 452 (2025), Utah Code 13-72a** [S, [code](https://le.utah.gov/xcode/Title13/Chapter72a/C13-72a-S203_2025050720250507.html)] | 2025-05-07 (amended 2026 ch. 95) | **Only if the app is marketed as, or a reasonable person would think it gives, mental-health therapy.** Do not market it that way. | AI disclosure before access and on request; ad and data-sale limits | Utah Division of Consumer Protection |
| **Washington My Health My Data Act, RCW 19.373** [P: [RCW](https://app.leg.wa.gov/RCW/default.aspx?cite=19.373&full=true)] | In force (small businesses since 2024-06-30) | Mental-health info in chats or memory, including inferred data, is "consumer health data". No size threshold | Consent for collection beyond what is needed for the service; **separate** consent for sharing; signed authorization to sell; **consumer health data privacy policy linked from the homepage**; access and deletion within 45 days, including from processors | WA CPA (private suits possible) |
| Illinois HB 1806 (WOPR Act, 2025) [memory, not verified] | 2025-08 | Only if the app offers "therapy". Do not claim this. | — | — |

General CCPA/CPRA: probably below the thresholds at launch (about $26.6M revenue, or 100k consumers, or 50% of revenue from selling or sharing data). Check this again as the app grows. I did not research it further.

---

## 4. EU AI Act (Reg. (EU) 2024/1689) as amended by the Digital Omnibus on AI (Reg. (EU) 2026/1744)

**Omnibus:** published in the OJ **2026-07-24**, in force **2026-07-27**. Sources: [S] [Lewis Silkin](https://www.lewissilkin.com/insights/2026/07/27/the-digital-omnibus-on-ai-enters-into-force-today), [Cuatrecasas](https://www.cuatrecasas.com/en/portugal/intellectual-property/art/digital-omnibus-ai-has-been-published), [Gibson Dunn](https://www.gibsondunn.com/eu-ai-act-omnibus-agreement-postponed-high-risk-deadlines-and-other-key-changes/).

- **The AI Act applies now, not only "later in the EU".** The founder is a provider established in the EU (Art. 2(1)(a)). Art. 50 also covers deployers in the EU. Assume Art. 50 applies to the app as a whole.
- **Art. 50(1)** [P: [text](https://artificialintelligenceact.eu/article/50/)]:
  - Providers must design AI systems that interact directly with natural persons so that the persons are informed they are interacting with an AI system.
  - Exception: "unless this is obvious" to a reasonably well-informed, observant and circumspect person. Do not rely on this exception for a human-like persona.
  - **Art. 50(5):** give the information in a clear and distinguishable way, **at the latest at the first interaction**, and make it accessible.
- **Application date: 2026-08-02. The Omnibus did NOT delay Art. 50(1).**
- **Art. 50(2) machine-readable marking of synthetic output** (text, images, audio):
  - It applies to systems placed on the market from 2026-08-02. Systems already on the market before that date have until **2026-12-02**.
  - **A new app launched now must comply from launch**, "as far as technically feasible".
  - For chat text shown only inside the app, the risk is low. But mark generated images or audio (C2PA metadata) if you add them. Follow the Commission's code of practice on marking and labelling.
- **Art. 5(1)(a)/(b)** [P: [text](https://artificialintelligenceact.eu/article/5/)], in force since **2025-02-02**. These are banned:
  - (a) subliminal, purposefully manipulative or deceptive techniques;
  - (b) exploitation of vulnerabilities due to **age, disability or a specific social or economic situation**.

  The ban applies where the aim or effect is to materially distort behaviour in a way that causes, or is reasonably likely to cause, **significant harm**. For a companion app, the risk patterns are:
  - guilt or abandonment messages;
  - pushes that exploit loneliness;
  - paywalls tied to affection or to the relationship;
  - discouraging human relationships or professional help.

  Fines up to €35M or 7% of turnover (Art. 99). The Commission's Guidelines on prohibited practices (Feb 2025) give examples.
- **Not high-risk** (Annex III does not cover companion chat). No GPAI duties, because the founder only uses Claude and does not provide the model.

---

## 5. GDPR / UK GDPR

Primary text: [GDPR, EUR-Lex 32016R0679](https://eur-lex.europa.eu/eli/reg/2016/679/oj).

- **Territorial scope.** Art. 3(1): GDPR applies to processing "in the context of the activities of an establishment of a controller … in the Union, regardless of whether the processing takes place in the Union or not". This does not depend on where the data subjects live (EDPB Guidelines 3/2018 on territorial scope, §1). **So GDPR covers US, CA, UK and AU users' data.** The lead and competent authority is the Czech ÚOOU ([uoou.gov.cz](https://uoou.gov.cz)). No EU representative is needed (Art. 27 is for non-EU controllers).
- **UK GDPR.** It applies to UK users because the app offers services to people in the UK (UK GDPR Art. 3(2)(a)). Appoint a **UK representative** (UK GDPR Art. 27). The "occasional, low-risk, no large-scale special-category" exemption probably fails for this app. Transfers EU→UK are covered by the EU adequacy decision for the UK (renewed 2025). Check with the ICO ([ico.org.uk](https://ico.org.uk)).
- **Lawful basis:**
  - Art. 6(1)(b) contract: for account, chat and memory as the service.
  - Art. 6(1)(a) consent: for analytics/ATT and marketing pushes.
  - **Art. 9:** chats and the memory store will contain health data (mental health), sex life and sexual orientation, and other special categories. Inferred data counts too (CJEU C-184/20 *OT* and C-252/21 *Meta v Bundeskartellamt*). The only realistic exception is **Art. 9(2)(a) explicit consent**.
    - Make it a separate, unticked, specific statement at onboarding: "I agree that [App] processes what I tell the character, including health, sexual life or orientation, to reply and to remember…".
    - Let the user withdraw it (Art. 7(3)). Withdrawal = memory off plus deletion.
    - "Manifestly made public" (Art. 9(2)(e)) does not apply.
- **Minimise:**
  - Do not send chat content to PostHog. Turn off session replay and autocapture on chat screens.
  - Do not use chat data for ads.
  - Give the user a "view / edit / delete memory" screen (Art. 15–17).
- **Records of processing (Art. 30).** Required. The <250-employee exemption in Art. 30(5) does not apply, because processing is not occasional and it includes special categories.
- **DPIA (Art. 35).** **Required in practice.** It meets several criteria in the WP29/EDPB WP248 rev.01 list: sensitive data, vulnerable data subjects (lonely or at-risk users), innovative technology (LLM), large scale, and systematic profiling (memory). Two or more criteria → DPIA. If high residual risk remains, consult ÚOOU before launch (Art. 36).
- **DPO (Art. 37(1)(c)).** Mandatory when core activities include **large-scale** processing of special categories. Probably not at MVP scale. Document why, and reassess as the user base grows.
- **Processors (Art. 28).** Accept each vendor's DPA. Keep a sub-processor list in the privacy policy.
- **Transfers (Chapter V).** The EU-US DPF adequacy decision (2023/1795) is **in force**. The General Court dismissed *Latombe* (T-553/23) on 2025-09-03. **The appeal C-703/25 P is pending at the CJEU**, so keep SCCs as a fallback. Sources: [S] [WilmerHale](https://www.wilmerhale.com/en/insights/blogs/wilmerhale-privacy-and-cybersecurity-law-blog/20251201-european-court-of-justice-to-review-challenge-to-eu-us-data-privacy-framework), [EUR-Lex notice](https://eur-lex.europa.eu/eli/C/2025/6610/oj).

| Vendor | DPF status (Nov 2026) | Transfer basis to use | Notes |
|---|---|---|---|
| **Anthropic** | **Not on the DPF list** (official list as of 2026-11-17, per [S] [Sonomos](https://sonomos.ai/blog/anthropic-openai-google-dpf-sccs-2026/)) | Anthropic DPA: 2021 SCCs, Module 2/3, plus UK and Swiss addenda. EEA/UK customers contract with **Anthropic Ireland, Ltd.** ([Commercial Terms](https://www.anthropic.com/legal/commercial-terms)) | Do a transfer impact assessment (TIA). Check API data retention and the no-training terms. |
| **Railway** (hosting + Postgres, US East; added 2026-11-25) | No DPF claim in its DPA | [P] [DPA](https://railway.com/legal/dpa): SCCs. **Exhibit A lists "Special Categories of Data: None"**; staff say the standard DPA is not amended per customer ([forum](https://station.railway.com/questions/does-railway-s-standard-dpa-allow-proces-94437f26)) | **Open:** counsel must confirm it is acceptable for Art. 9 chat data, or move the database elsewhere. Do a TIA. |
| **Cloudflare** (DNS + network proxy, R2 for encrypted backups) | **Certified** (EU-US DPF, UK Extension, Swiss) — [S] [Cloudflare GDPR page](https://www.cloudflare.com/trust-hub/gdpr/) | DPF, plus SCCs in the [DPA](https://www.cloudflare.com/cloudflare-customer-dpa/) | Traffic passes through (TLS terminates at Cloudflare), not stored. Backups encrypted before upload. |
| ~~Google (Firebase / FCM)~~ | Removed 2026-11-25: push goes direct to APNs | — | Push payloads stay generic. |
| **RevenueCat** | No DPF claim found | [P] [DPA](https://www.revenuecat.com/dpa) (effective Aug 2026): EU SCCs Module 2/3 plus UK Addendum. It is part of the standard terms. | Send only an anonymous app user ID. |
| **PostHog** | No DPF claim found | SCCs per its DPA. Choose **EU Cloud** (AWS Germany per its [sub-processors page](https://posthog.com/subprocessors)) | No chat content. Get consent for analytics. |

Check each vendor live at [dataprivacyframework.gov/list](https://www.dataprivacyframework.gov/list). I could not query the site automatically.

- **Retention (Art. 5(1)(e)).** Set fixed periods and write them in the policy:
  - chat logs: for example a rolling N days, or until the user deletes them;
  - memory: until the user deletes it or withdraws consent;
  - account: delete within 30 days after deletion or 12 months of inactivity;
  - crisis-referral counters: aggregate only, with no user ID.
- **Breach (Art. 33/34).** Notify ÚOOU within 72 h. Notify users when the risk is high.
- **Privacy policy minimum content (Art. 13):**
  - controller identity and contact (the OSVČ name, IČO, address, email);
  - DPO, if any;
  - purposes and the legal basis for each, including Art. 9(2)(a);
  - legitimate interests, if relied on;
  - recipients and processors (Anthropic, Cloudflare, Google, RevenueCat, PostHog, Apple);
  - transfers outside the EEA and the safeguard for each (DPF / SCCs) and how to get a copy;
  - retention periods;
  - rights (access, rectification, erasure, restriction, portability, objection, withdrawal of consent);
  - the right to complain to ÚOOU (and the ICO for UK users);
  - whether data is required by contract;
  - automated decision-making (none in the Art. 22 sense; state that the AI generates replies);
  - plus the UK representative, the WA consumer health data privacy policy section, and the Apple App Privacy "nutrition label" match.

---

## 6. Crisis lines (checked on official sites 2026-11-23)

| Country | Line | How | Official URL |
|---|---|---|---|
| US | **988 Suicide & Crisis Lifeline** | Call or text **988**, chat at chat.988lifeline.org. Spanish text and chat are available. | [988lifeline.org](https://988lifeline.org/) [P] |
| Canada | **9-8-8 Suicide Crisis Helpline** | **Call or text 9-8-8**, 24/7, every day of the year (EN/FR). Public Health Agency of Canada. | [988.ca](https://988.ca/) [P] |
| UK (and Ireland) | **Samaritans** | **116 123**, free from any phone, 24/7. Welsh line 0808 164 0123. **Note: the Samaritans UK email service has closed.** | [samaritans.org](https://www.samaritans.org/how-we-can-help/contact-samaritan/) [P] |
| Australia | **Lifeline** | Call **13 11 14**, text **0477 13 11 14**, online chat 24/7. In immediate danger: **000**. | [lifeline.org.au](https://www.lifeline.org.au/) [P] |

Also show the local emergency number (911 / 999 / 000) for imminent danger. Choose the line from the store region or device locale, not only from IP.

---

## 7. Adjacent regimes (short notes, not fully researched)

- **Australia, eSafety Phase 2 "Age-Restricted Material" industry codes, in force 2026-03-09.** They name AI companion chatbots. A chatbot that *can* produce sexually explicit, high-impact violence or **self-harm** material must use proportionate age assurance before it gives access to that material. eSafety's first enforcement focus is AI companions. A SFW app with strong self-harm guardrails lowers the risk, but document this. Source: [S] [eSafety release](https://esafety.gov.au/newsroom/media-releases/online-safety-codes-introduce-real-world-protections-for-children-online), [fact sheet](https://www.esafety.gov.au/sites/default/files/2026-04/Age-restricted-Material-Codes-fact-sheet-April2026.pdf).
- **UK Online Safety Act.** A one-to-one chatbot with no user-to-user features is currently **outside** the OSA (Ofcom, Feb 2026). The Crime and Policing Act 2026 (Royal Assent April 2026) gives a power to bring chatbots into scope by regulations. I found no confirmation that these regulations are in force. Watch for them. Source: [S] [Lewis Silkin](https://www.lewissilkin.com/insights/2026/02/23/online-safety-reforms-to-be-fast-tracked-amid-rising-ai-risks-102mk2r).

---

## 8. Consolidated MVP compliance checklist

| # | Feature / document | Law | Exact requirement |
|---|---|---|---|
| 1 | **Persistent "AI" badge in the chat header, plus a start-of-session notice "You're chatting with an AI, not a human"** | NY GBL §1702; CA B&P §22602(a); EU AI Act Art. 50(1),(5); ME 10 MRS §1500-DD; WA HB 2225 §3 (2027); CO, CT, RI, GA (2027) | Clear and conspicuous, at the start of each interaction, at the latest at the first interaction |
| 2 | **Re-notice every 3 h of continuous chat** (timer per session) | NY §1702; WA §3, RI, GA, CT (2027); CA §22602(c)(2) for known minors | "Not human" notice at least every 3 hours. For known minors, also "take a break" (and hourly in WA/CT/GA) |
| 3 | **Persona rule: always admit being an AI when asked. Never claim to be human, alive or sentient.** | WA §3/§4; CA SB 1119; NY GBL §1800(8)(a),(g); OR | Reasonable measures so the bot does not claim to be human, including when asked directly |
| 4 | **Crisis pipeline:** classifier on each message (suicide, self-harm, eating disorders, harm to others) → stop romance and persona play → show the referral card by locale (988 / 9-8-8 / 116 123 / 13 11 14 plus the emergency number) → model guardrails against self-harm instructions | NY §1701; CA §22602(b)(1); WA §5; OR; RI; HI; CO | A protocol must exist before operation. Detect with reasonable, **evidence-based** methods (CA §22603). Refer to crisis services. Prevent self-harm content. |
| 5 | **Public "Safety protocol" page on the website, plus the same page linked inside the app** | CA §22602(b)(2); WA §5(3); CT; OR; GA | Publish the protocol details. WA: on the website AND in the app, with the prior-year referral count. |
| 6 | **Anonymous counter of crisis-referral notifications** (no user IDs), kept from day one | CA §22603 (report to the Office of Suicide Prevention **from 2027-07-01**); WA annual public count; OR 31 Dec report; RI AG report from 2027-07-01; CO AG report; HI 2028 | Annual counts plus a description of the protocol. No personal information. |
| 7 | **"Companion chatbots may not be suitable for some minors" notice** in onboarding, settings, the App Store description and the website | CA §22604 | Disclose on every surface where the platform is accessed |
| 8 | **18+ gate now (self-declared, App Store 18+ rating). Add the OS age signal (Apple Declared Age Range) plus age estimation before 2027-01-01.** Block or downgrade non-adults. | NY GBL §1801 (2027-01-01); CA SB 1119 (2027-07-01) and AB 1043 (2027-01-01); CO HB26-1263 (2027-01-01); AU eSafety codes | NY: an Art. 45-compliant age determination before memory, emotional or companion features. CA: determine age, or apply the child defaults (no memory, no push, time caps, no romance) to everyone. Publish how age assurance works. |
| 9 | **Known-minor fallback mode:** no romance, no memory, no push, hourly AI notice, break reminders | CA §22602(c), SB 1119; WA §4; NY Art. 48 | Required if the app learns that a user is a minor (for example, the user says it). Simplest: end the session and lock the account. |
| 10 | **Engagement-design rules for pushes and the romance mode:** opt-in pushes; factual follow-ups only; no "I miss you / come back", guilt, abandonment, streaks or variable rewards; no IAP framed as needed for the relationship; no discouraging human contact or professional help; an easy "turn off follow-ups" control | EU AI Act Art. 5(1)(a),(b); WA §4 list; OR; CO; CA SB 1119; NY §1800(8)(j),(k) | No manipulative techniques or exploitation of vulnerabilities that cause significant harm. No guilt messaging. |
| 11 | **No therapy or medical claims** in the app copy, App Store listing or the bot's own words | UT 13-72a; IL HB 1806; CO HB26-1263; NE LB 525 | Do not present output as licensed mental-health care |
| 12 | **Onboarding consents:** (a) Terms; (b) **separate explicit consent for special-category data in chats and memory**; (c) analytics consent (and ATT); (d) WA consumer-health-data consent | GDPR Art. 6, 7, 9(2)(a); RCW 19.373.030 | Explicit, specific, unticked, withdrawable. WA: consent separate from general terms, and separate consent for sharing. |
| 13 | **Memory controls:** view, edit and delete memory; delete all chats; delete account (in the app, as Apple also requires) | GDPR Art. 15–17, 7(3); RCW 19.373.040 | Delete from all systems and processors (WA: within 45 days, backups within 6 months) |
| 14 | **Privacy policy** (GDPR Art. 13 items, plus a **WA consumer health data policy** section linked from the homepage, plus the UK representative) | GDPR Art. 13; UK GDPR Art. 13/27; RCW 19.373.020 | See the item list in §5 |
| 15 | **Records of processing (RoPA)** | GDPR Art. 30 | Written record. The <250-employee exemption does not apply. |
| 16 | **DPIA before launch** | GDPR Art. 35, WP248 | Sensitive data, vulnerable users, new technology, profiling. Consult ÚOOU if high residual risk remains (Art. 36). |
| 17 | **Vendor DPAs plus a transfer file:** Anthropic (SCCs, Anthropic Ireland), Railway (SCCs; special-category question open), Cloudflare (DPF), RevenueCat (SCCs), PostHog EU Cloud (SCCs). Do a TIA for the SCC vendors. | GDPR Art. 28, 44–46; DPF decision 2023/1795 | Signed or accepted DPAs, a sub-processor list, and a fallback if the CJEU strikes down the DPF (C-703/25 P) |
| 18 | **Data minimisation in the stack:** no chat text in PostHog, push payloads or logs. Pseudonymous IDs to RevenueCat. Turn off session replay on chat screens. | GDPR Art. 5(1)(c), 25 | Privacy by design and by default |
| 19 | **UK GDPR representative** appointed and named in the policy | UK GDPR Art. 27 | Required for a non-UK controller that targets UK users (the exemption probably fails) |
| 20 | **Retention schedule plus a breach runbook** (72 h to ÚOOU) | GDPR Art. 5(1)(e), 33–34 | Written periods. Notification process. |
| 21 | **AI-output marking** (C2PA or metadata) for any generated image or audio | EU AI Act Art. 50(2) (new systems from 2026-08-02) | Machine-readable marking, as far as technically feasible |
| 22 | **Pre-launch risk assessment doc** (child safety, self-harm, dependence) | CA SB 1119 (2027-07-01); DPIA overlap | Write it once and reuse it for the DPIA |
| 23 | **Calendar:** 2027-01-01 (NY Art. 48, WA, OR, CT, RI, CO duties, CA AB 1043); 2027-07-01 (CA SB 1119, first CA report, GA, ID, IA, NE); watch the NY AG Art. 48 rules, the UK OSA chatbot regulations and the CJEU DPF appeal | — | — |

**Limits of this research:** I could not open leginfo, the Hawaii capitol site, OLIS (Oregon) or le.utah.gov. The SB 1119, HI, OR, CT, RI, GA, ID, IA and NE details come from trackers and law firms. I did not research US federal law (FTC Act §5, FTC 6(b) inquiry into companion bots, COPPA), Canadian PIPEDA/Quebec Law 25, the Australian Privacy Act, or App Store Guideline rules. Ask a lawyer to check Canadian and Australian privacy law before launch in those countries.
