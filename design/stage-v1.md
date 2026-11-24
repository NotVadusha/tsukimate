# Stage v1 — Yuki as the home screen

Status: **approved 2026-11-24** (layout B + ledge climb). Revision 2 after adversarial review and fact-check. The §9 changes are applied to `mvp-spec.md` and `app-screens.md`.
Mock-up: `design/app-mocks/stage.html` (exports `design/app-mocks/png/stage-*.png`).
Research notes (with sources): `.claude/autopilot/2026-11-24-stage-v1/notes/` — A competitors, B animation, C backgrounds + iOS chrome, R adversarial review, F fact-check.

## 1. Decision in one paragraph

Yuki becomes the main thing on the home screen: she stands in her room and fills the top ~60% of the screen. Two layouts were tested on paper (§5). **Recommended for v1: "Stage + peek"** — the stage on top, and the real chat thread as a sheet that always shows the last 2–3 messages (small detent) and drags up to the full thread. The "bubble only" layout (her line as a big speech bubble, thread hidden) is the more striking version, but it breaks several approved safety and state rules (§5) and costs more; it becomes a v1.x experiment behind a flag. Animation in v1 is **pose swap + SwiftUI springs + blink/mouth overlays** ("T1"), ~9 full-body poses, no paid tools. The room is **one painted scene in two variants (day, night)**; dusk and quiet hours are colour grades in code. Yuki is in every plan; Premium still pays for volume, memory and follow-ups, as the spec says. Rive (T3) is the upgrade path after first revenue.

Note: the approved spec already puts the avatar in the top 40% with messages below (`mvp-spec.md:352`). So the real change is: a **full-body Yuki in a painted room with reactive poses** instead of a header avatar, plus the thread as a sheet. That is a smaller step than "replace chat with a stage", and it keeps every C1 state.

## 2. What others do (evidence)

| App | Character on home | Animation | What is paid | Lesson |
|---|---|---|---|---|
| Tolan | 3D alien in the centre of a planet scene; chat thread + composer below | keyframe + procedural state machine | $79.99/yr plan (paywall teardown), chat-time boosts; >$1M/month in 2025 (company claim, GeekWire) | A character in a scene sells — and Tolan keeps a full thread on screen. |
| Finch | 2D bird in a room, speech bubbles on reward moments | hand-made loops; bird sleeps at night | Plus subscription (yearly price not confirmed); ~$1M/month (third-party estimate) | Cheap 2D + time-of-day states feel alive. (No AI chat — weak evidence for chat layout.) |
| Duolingo Lily (Video Call) | full-screen character | Rive: idle, listening and thinking behaviours plus mouth shapes (visemes); file <1 MB; modular idle (8 heads × 8 bodies) | started in Max; moved to Super (Q4 2025; stated reason: lower AI cost). Max is being sunset. | A small state set works. Keep the character in the main paid tier. |
| Replika | 3D avatar in a 3D room | 3D | subscription + gems (gems confirmed for room items) | Extras (room, outfits) are a later revenue line; redesigns and lost items anger users. |
| Kindroid / Character.AI / Talkie | chat-first, small avatar | mostly static | message/feature tiers, credits | Top complaints are about **history**: lost chats, short lists. History must be reliable. |
| Pi | no character; abstract listen/think/speak | — | — | Three clear states read as "alive". |
| Grok "Ani" | real-time 3D anime | real-time 3D | — | Freezes, runs warm; called an experiment (July 2026), avatar removed from Sept 2026. Avoid real-time 3D. |

Sources: notes/A-competitors.md and notes/F-factcheck.md (Tolan: techcrunch.com 2026-10-19, GeekWire, screensdesign.com; Finch: adapty.io; Duolingo: rive.app/blog/duolingo-s-ai-powered-video-call-brings-lily-to-life, blog.duolingo.com/world-character-visemes, Q4 2025 letter; Grok: aiinsightsnews.net). Finch and Talkie revenue are third-party estimates. **No source shows that a stage converts better than a thread** — that is a bet, which is why §5 keeps the thread visible.

## 3. Animation tiers

| Tier | What users see | Art | Tool cost | Solo days (full-time) |
|---|---|---|---|---|
| T0 static + crossfade | one still per mood | 3–5 PNG | $0 | 1–2 |
| **T1 pose swap + springs + overlays (v1)** | pose changes per event; breathing, bob/squash, blink, mouth moves while her text appears, tail sway | ~9 poses + eyes/mouth overlays (~40–50 PNG) | $0 | 5–8 (animation only) |
| T2 cut-out puppet | one body, parts move | 1–3 bodies × 10–20 parts, hidden areas painted | $0 or Rive $9/mo | 10–20 |
| T3 Rive/Spine skeletal (v2) | smooth motion, blended states, look-at | 1 layered body, 20–40 parts | Rive Cadet $9/seat/mo (runtime MIT); Spine Professional $379 (Essential $69 has no meshes; both only under $500k revenue) | 20–40 |
| T4 Live2D | VTuber face, hair physics | 50–150-layer PSD, needs an artist | Editor free/PRO; SDK release licence exempt for individuals and small companies | 30–60+ |

Why T1: it gives the three signs of life users notice — blinking, breathing, a fast reaction to their action — with art we can already make. In the one hands-on test we found, AI layer splitting still needed manual cutting of eyes, mouth and hair and invented hidden areas (notes/B): not reliable yet, so T2–T4 need an artist. Skip T2 in SwiftUI (throwaway rig; go to Rive instead). Day estimates are research estimates.

### T1 in code (for the builder)

- One `YukiState` enum fed by app events; one `YukiView` that a Rive view can replace later.
- **No streaming** (spec rule, `mvp-spec.md:18`). The client gets the full, validated reply, then reveals it with a typewriter effect (~35 chars/s, tap to show all). Mouth overlays cycle at ~8 fps during the reveal and stop at punctuation and at the end. The crisis swap (`mvp-spec.md:290`) happens before anything is shown, so no unsafe text ever appears.
- Breathing: `scaleEffect(y: 1.0…1.012, anchor: .bottom)`, ~3.5 s loop.
- Pose change: 150 ms crossfade + short squash (`spring(response: 0.35, dampingFraction: 0.6)`).
- Blink: eyes-closed overlay for 120–150 ms every 2–6 s, on every pose whose eyes are open (one overlay per pose).
- Tail: separate tail PNG ±5°, ~2.5 s — optional, only if the cut is clean.
- Reduce Motion: pose changes become plain crossfades; keep blink; drop bob, sway and particles. Low Power / view hidden: pause timers.

## 4. Events → poses (v1: 11 poses)

| Event (code) | Pose | Notes |
|---|---|---|
| App opens | **idle** | the stage shows the **last stored message**; no model call, no new AI line on open |
| Follow-up push opened | **wave** | the push message is already stored; it opens at that message (spec N1) |
| Idle | **idle** | breathing, blink, tail |
| User is typing | **listen** (leans in) | |
| Waiting for the reply | **think** (finger on chin) | typing dots |
| Reply revealed | **talk** + mouth overlays | then back to idle |
| `expression` = happy | **happy** (small hop) | |
| `expression` = thinking / surprised / blush / sad / neutral | face overlay on idle/talk | spec values (`mvp-spec.md:301`); the 9 chat avatars map to the same names |
| Memory saved | **write** (sits, writes in notebook) | note floats up, tap → M2 |
| Late night (after 00:30 local) | idle + sleepy-eyes overlay | she is a night owl (bible) — no yawning at 21:00 |
| Quiet hours (user setting) | **asleep** (curled on a cushion) | a message wakes her (→ listen) |
| Crisis card | **calm** (sits, gentle face) | overrides asleep; no motion except blink |
| Thread sheet dragged up | **lean** (forearms on the sheet's top edge) | she ducks behind the sheet and rides its edge; never floats |
| Thread sheet dragged down | **climb** (grips the edge, pulls up) → hop → idle | ~0.9 s: ride down, squash, hop out, land with squash |

## 5. Layout options (393 × 852 pt)

**A · Bubble only.** Her latest line in a big bubble above her; thread hidden in a pull-up sheet. Striking, but on review it fails: (1) long replies (spec allows 1–4 paragraphs) do not fit; (2) the AI notice is defined as "stays until scrolled past" and the crisis card as "in thread, not dismissible" — the stage does not scroll, and the next reply would push the card away; (3) counters, limit rows, errors, Basic/NY banners have no slot; (4) more new UI to build and test. → v1.x experiment behind a flag, after these are designed.

**B · Stage + peek (recommended).**
- **Top bar (glass):** menu (`line.3.horizontal`: Memory · Settings · Yuki · Help now) left; "Yuki" + **AI** badge centre; info (`info.circle`) → C2 right. Help now stays in the menu, as in today's C1 ⋯ menu, and on every gate.
- **Stage:** room art full-bleed; Yuki feet on the floor line (~78% of the room art), drawn so she is fully visible above the sheet.
- **Yuki and the sheet edge (approved idea, 2026-11-24):** the top edge of the thread sheet is a physical ledge. When the sheet rises, Yuki ducks and leans on it (`lean`); when it drops, she grips it and climbs out (`climb` → hop → `idle`). Both poses are drawn empty below one horizontal line (lean 72.5%, climb 73.5% of the image), so code pins that line to the sheet's top `y`. Prototype loops: `app-mocks/stage.html` (★ Live, ★ States) and `app-mocks/png/stage-climb.gif`, `stage-states.gif`.
- **Grounding (2026-11-24):** Yuki must read as physically in the room. The room art is shifted up so the floor and rug show above the sheet (floor line at 73.5% of the art, art offset −140 pt); her feet sit on the rug at y≈592 pt; her height follows the furniture (~410 pt figure, 440 pt pose canvas; the desk-based estimate was ~310, scaled up on review twice so she reads well against the room — a stylised, not literal, scale); a soft contact shadow under her feet (wider when she sits). When the sheet covers the rug (medium detent, crisis), she sits nearer the wall at the visible floor (y≈528).
- **Thread sheet, small detent (always open):** the last 2–3 bubbles of the real thread, system rows inside the thread exactly as in C1 (counter, "Daily limit reached", "Couldn't get a reply", day-12 row), AI notice banner at the top of the thread (so "scrolled past" still works), Basic and NY banners at the top. Drag up → full thread (large detent) = today's C1 with C3 actions, Report, and search later.
- **Composer** at the bottom of the sheet; quick-reply chips only when the reply includes them (v1: none from the model — chips appear only in C1 first-run, as approved).
- **Keyboard open:** the sheet rises with the keyboard; the stage keeps Yuki's head and shoulders visible (she scales to ~70% and anchors to the top). Not mocked yet.
- **Crisis card (C5):** inserted in the thread as today, **pinned** to the top of the thread sheet for the rest of the session (it does not scroll away), and Yuki switches to calm. The card names the service from the bundled list by region; it is never dismissible.
- **Tab bar:** removed. Memory is reached from the menu, from "Saved to memory" chips and notes, and from a Memory link in the full-thread header. Settings from the menu.
- Scrims ~45% behind the top bar; the sheet is a solid dark material for text contrast.
- Dynamic Type: the sheet grows with text size; at AX sizes the stage shrinks to a portrait crop. iPhone SE / mini: small detent shows 1–2 bubbles. VoiceOver: stage is one element ("Yuki, listening"), the thread reads as today.

## 6. Background

- One room, painted **day** and **night** from the same geometry (night first, day by an edit pass). Dusk = night art + warm grade + dusk sky in code. Quiet hours = night art dimmed 35–50%. Generated for the mock-up: `art/room-night.jpg`, `art/room-day.jpg` (~0.5–0.6 MB JPEG at 1445×2556; ship as HEIC).
- v1 ships one flat plate per variant + Yuki on top. Parallax (3 layers, ~3/7/12 pt) is v1.x.
- Prompt rules that worked: eye-level one-point perspective; window behind the centre; **centre column empty**; few large props at the edges; lamp left, moon right (matches her shading); no people, no cat, no text; "every object stands on the floor with clear contacts".

## 7. Art list and cost

| Asset | Count | Credits (GPT Image 2.6, 2 variants = 4 cr) |
|---|---|---|
| Room night + day | 2 | done (12) |
| Ledge poses: lean, climb | 2 | done (8) |
| Full-body poses (transparent, 2:3, floor lines in `art/poses/poses.json`) | 8 + wave reused | done (40) |
| Eyes-closed overlay per pose; 2–3 mouths for idle + talk; sleepy eyes | ~13 edits | ~50 |
| Done: 9 avatars (thread header), welcome wave, sitting cut-out | — | 0 |
| **Remaining** | | **~55** (eye + mouth overlays) |

Credit prices and the 1,200/month allowance are as shown in the Higgsfield UI on 2026-11-24 (Plus plan). Consistency rule: every pose uses the same three references (style `art/landing-v/meet-f.png`, turnaround, expression sheet), the same canvas, and the bible checklist; regenerate rather than patch.

## 8. Effort

Animation alone: 5–8 full-time days. The whole Stage + peek screen (sheet with detents, keyboard, states moved into the sheet, crisis pin, art integration, accessibility): **~12–18 full-time days**, i.e. roughly 4–6 calendar weeks at evenings-and-weekends pace. "Bubble only" (A) would add ~5–8 days for the extra state design. The reviewer's estimate for A was 15–24 days.

## 9. Proposed changes to the approved docs (not applied)

`app-screens.md`
- Main app: "floating tab bar: Chat · Memory · Settings" → **Home (stage + thread sheet)**; menu with Memory · Settings · Yuki · Help now.
- C1 → **C1 Home**: stage (room, Yuki, 9 poses) + thread sheet (small / large detent). All C1 states stay, now inside the sheet; AI notice at the top of the thread; crisis card pinned to the top of the sheet for the session.
- Header avatar expressions → stage poses; the 9 avatars stay for the thread header in the large detent and for N1/notifications.
- Out of scope: replace "full animated avatar (expressions on the header avatar only)" with "skeletal animation (Rive) — v2; v1 uses pose swap. Bubble-only layout — v1.x experiment".
- U4 "avatar reacts" → "Yuki on stage reacts (11 poses, incl. lean/climb on the sheet edge)".

`mvp-spec.md`
- §screens item 2: "avatar top 40%" → full-body stage + thread sheet.
- Client-side typewriter reveal of the validated reply (no streaming, unchanged rule).
- Event → pose table (§4) lives in the app, never in the model. `expression` enum unchanged.
- Night-owl timing: sleepy after 00:30; asleep only in user quiet hours.
- Reduce Motion and Low Power behaviour (§3).

## 10. Risks

1. **No evidence that a stage converts better.** Mitigation: B keeps the thread visible (safe default); A only behind a flag with a beta test.
2. **Off-model drift between poses.** Mitigation: fixed references and canvas, checklist, regenerate.
3. **Overlay alignment** across 9 poses. Mitigation: overlays made by edit passes on each pose, one set per pose.
4. **Scope:** +12–18 days. Mitigation: T1 only; parallax, bubble layout and extra poses after launch.
5. **Safety regressions** from new UI. Mitigation: crisis card pinned in the thread; Help now in menu and gates; no text before validation.
6. Bible "Never" list applies to poses: no crying or sulking pose; no guilt body language.

## 11. Later (after first revenue)

v1.x: parallax, idle micro-actions, dusk sky plate, bubble-only layout test. v2: Rive rig mirroring §4, visemes, outfits and room items as an extra revenue line (never gating Yuki herself).
