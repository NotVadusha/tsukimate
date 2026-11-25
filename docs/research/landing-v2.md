# Landing v2: research, decisions, next visuals

Raw agent notes stayed in the local run folder; this is the summary.


Sources: `notes/A1-competitors.md` (12 companion products), `notes/A2-entertainment.md` (30+ techniques from games, anime, award sites), `notes/A3-conversion-evidence.md` (benchmarks, A/B tests, PM discussions). Evidence tags: [M] measured study/A/B, [V] vendor-published, [J] judgment.

## What the evidence agrees on

| Finding | Evidence | Sources |
|---|---|---|
| The first phone screen must do the whole job: benefit line, one strong image, the email form | [M] Dvir & Gafni n=27,900: more content → fewer email submissions; NN/g: 57% of viewing time above the fold | A3 #4, A1 #1 |
| Email-only form; ask anything else after submit | [M] field-removal tests +34% to +160% (single cases) | A3 #2, A2 #4 |
| Sticky bottom CTA on mobile, hidden when a form is on screen | [V] +7% to +36%, survivor bias likely | A3 #3, A2 #2, A1 #10 |
| Fast first screen; poster image, no video/3D hero | [M, correlational] bounce +32% from 1 s to 3 s | A3 #1, A2 avoid list |
| One calm privacy line under the button (no word "spam") | [M] NextAfter 27.1% vs 18.1% (other tests mixed) | A3 #6 |
| First-person CTA ("Save my spot") | [M?] ContentVerve +25–90%, original post not found | A3 #8 |
| No live counter / fake scarcity / exit-intent / fake reviews while small | [V]/[M] counters flat or negative; dark-pattern backlash | A3, A2, A1 |
| Character face beats a chat window; Yuki big and alive in the hero | [J] competitors show chat UI or grids; anime/game sites lead with the character | A1 #4, A2 #6 |
| Proof by showing the memory moment and an editable memory panel | [J] the real differentiator; page already has both | A1 #2–3 |
| Referral/share on the thank-you screen grows the list, not first-visit conversion | [anecdote] Harry's, Robinhood | A3 #7, A1 #12 |
| Time-of-day personalisation ("still awake?") | [J] cheap, on-brand: "she notices" | A2 #1 |
| Yuki reacts to the form; first memory = your name, after email | [J] delight; name step is optional and after the email | A2 #3–4 |
| Reward keepsake after signup (lock-screen wallpaper) | [J] anime/game pre-reg pattern; needs new art | A2 #5 |

Realistic conversion for cold TikTok traffic: ~1–5% (A3). Waitlist value decays after 1–3 months (Lenny's poll, A3 #10).

## Plan (this run)

1. **Hero on phones:** Yuki ~2× larger on the wordmark (fills the empty sky), shorter hero copy, form and privacy line inside the first 844 px screen.
2. **Time-aware greeting:** a small chip above the headline with the visitor's real local time; 21:00–4:59 says Yuki is still up, otherwise a neutral line. No layout change, no fake data.
3. **CTA + trust line:** button "Save my spot"; line under both forms: "Coming to iPhone · 18+ · One email at launch, never shared." (meaning unchanged vs current + privacy policy).
4. **Sticky bottom bar on phones:** tiny moon/Yuki avatar, "Save my spot" button; shows after the hero form leaves the screen, hides while the closing form is on screen; tap scrolls to the closing form and focuses the email field. Safe-area aware.
5. **Yuki reacts to the form:** her name tag above her changes on focus ("hi!"), on error ("hm?") and on success ("see you!"); small hop on success. Text-only, no new art.
6. **After-submit step:** success message turns into a mini chat bubble from Yuki: "You're on the list. What should I call you?" with an optional name field (kept in the browser only, never sent — privacy policy unchanged). On answer, Yuki replies using the name ("Nice to meet you, Alex. I'll remember."). Then a share button (Web Share API, copy-link fallback).
7. **Idle life:** keep existing float; add slow breathing scale on the perch; all motion off under prefers-reduced-motion.
8. **Performance:** hero image to WebP with `fetchpriority="high"` and preload; keep PNG fallback via `<picture>`; lazy everything below.
9. **Layout polish from QA** (e.g. empty desktop pricing area) after rendering.

Not this run (needs new art or backend; go into `visuals.md` / questions): wallpaper reward, Yuki expression variants for form reactions, referral queue, sound, milestone track, Railway port of `/api/waitlist`.


---

## Proposed new visuals

All prompts follow `design/character/yuki.md`: generate **from the references** (`art/ref/yuki-turnaround-master.png`, `art/ref/yuki-expressions.png`, and `art/landing-v/cut-a.png` for the hero pose), GPT Image 2.6 Sunburst, crisp lines, flat cel shading, never from text alone. Cost estimate assumes 2 credits per image and 2–4 tries each.

Ranked by expected effect on signups / "wow", highest first.

**Done 2026-11-25:** phone hero peek (`art/landing-v/peek-a.png`, 4 credits for 2 variants). The reaction set below is now cheapest on the peek image (head only), so do #1 on `peek-a.png` first.

## 1. Hero reaction set (same pose, 4 faces) — ~16 credits
**Where:** the hero perch. Today only the name tag reacts ("hi!", "hm?", "yay!"). Swapping the face makes Yuki visibly react to the visitor: the strongest "she notices you" moment on the page (A2 #3).
**Spec:** 4 transparent PNGs, exactly the framing of `yuki-cut.png` (672×900, sitting, hands on both ends of the "m", legs over the letter). Only the face and ears change. Diff each against the original and cut only the feathered head patch, as with the app overlays.
**Prompt:** "Same image as the reference, same pose, same framing, same lighting, transparent background. Change only her face: (a) bright 'hi!' smile with eyebrows up and ears perked; (b) curious head tilt, one eyebrow raised, small 'hm?' mouth; (c) eyes closed in a big happy grin, ears up; (d) sleepy half-closed eyes and a small yawn. Do not move her hands, legs, hoodie or tail."

## 2. Share image 1200×630 — ~6 credits
**Where:** `og:image` for link previews (DMs, TikTok bio link, iMessage). The page has no share image yet; a preview with Yuki's face gets far more taps than a bare link.
**Spec:** Yuki on the wordmark as in the hero, on the soft morning sky, headline space on the left or under. Export JPG ≤ 200 KB. Needs the domain for an absolute URL.
**Prompt:** "Wide 1200×630 banner. The reference character sits on the letter 'm' of the bold rounded lowercase wordmark 'tsukimate' in deep navy, hands on both ends of the letter, against a soft morning sky with blurred clouds (pale blue to peach). Leave clean space for one line of text under the wordmark. Flat cel shading, crisp lines."

## 3. Night hero for late visitors — ~8 credits
**Where:** hero, 21:00–04:59 local time (the code already knows it is night and says "still up?"). Same pose, night lighting, holding her moon mug. The sky shader can start on its dusk/night palette at the same time.
**Prompt:** "Same image as the reference, same pose and framing, transparent background. Night version: cool moonlight from the upper right with a soft lilac rim light, warm glow on her face from the moon mug she holds in her right hand resting on the letter. Keep the outfit and colours exactly."

## 4. Lock-screen wallpapers (signup reward) — ~12 credits
**Where:** after signup, "Want Yuki on your lock screen?" with a download. A keepsake gives a reason to sign up now and gets shared (A2 #5). Day and night versions.
**Spec:** 1290×2796, no UI, Yuki in the lower third, empty sky in the top 40% for the clock.
**Prompt:** "Phone wallpaper 1290×2796. The reference character's cosy bedroom by the window (match `room-night.jpg` / `room-day.jpg`), Yuki small in the lower third sitting on the rug with her moon notebook, big calm sky through the window in the top 40% with nothing in it. No text, no UI."

## 5. Story stickers for Mon / Wed / Thu — ~10 credits
**Where:** next to the day chips in the three story scenes and in the header clock: chibi Yuki writing (Mon), holding her phone (Wed), cheering (Thu). Adds character to text-only areas and ties the story to her.
**Spec:** 3 transparent PNGs, 512×512, chibi proportions from `yuki-chibi-poses.png`.
**Prompt:** "Chibi version of the reference character, transparent background, centred, thick clean outline: (a) sitting and writing in her moon notebook; (b) looking at a glowing phone with a small smile; (c) jumping with both fists up, happy closed eyes."

## 6. Short vertical loop (later, after revenue) — Rive or a 3–4 s video
**Where:** reused in TikTok ads and as an optional hero loop on desktop only (A2 avoid list: no video as the phone hero). Blink, ear twitch, tail sway on the hero pose. Needs the layered art from #1 first.

## Not recommended
- A grid of several characters (A1 anti-pattern).
- Photoreal or 3D renders (break the flat cel style; A2 warns that AI-looking art hurts trust).
- Any art that makes Yuki look younger or sexualised (18+ app, bible rule).


## Phone hero variants for an A/B test (2026-11-25)

Live now: **peek-hands** (`art/landing-v/peek-hands-a.png` → `site/public/assets/yuki-peek.*`): head and shoulders above the wordmark, hands holding the top edge of the letters; the hoodie's straight cut lies on the x-height line. Biggest face on the first screen.

Kept for a test once the page has traffic and measurement (see the measurement question):
- **sit** (`art/landing-v/sit-a.png`, `sit-b.png`): sits on the "ma" of the wordmark, one hand up. Covers almost nothing, face ~25 px.
- **stand** (`art/landing-v/stand-a.png`, `stand-b.png`): stands on "ma", leaning. Covers nothing, face smallest.
- **peek-a** (`art/landing-v/peek-a.png`): arms folded on the letters.

Placement rule for any variant: the part of her that rests on the letters must sit exactly on the x-height line (`--seat + .065em` at the wordmark's font size), in front of the letters. Tall letters (t, k, i dot) rise only ~0.22 em above that line, so a hand can only "hold" them at seat height.
