# Yuki — character bible

Master references (2752×1536, Higgsfield, Nano Banana Pro, 2026-11-24):
- `design/drafts/art/ref/yuki-turnaround-master.png` — full body, four views (heavy indigo underlayer). The earlier subtle version is kept as `yuki-turnaround-master-v1-subtle.png`, not to be used.
- `design/drafts/art/ref/yuki-expressions.png` — 12 expressions, mouth shapes, blink set.

Every new image of Yuki is generated **from these files as references**, never from text alone.

## Who she is

A moon-cat girl: an adult woman in her early 20s, calm and a little teasing, a night owl who notices small things and writes them down. Same Yuki every day. Warm, never sexualized, never guilt-tripping.

## Locked design (do not change)

| Part | Spec |
|---|---|
| Hair | Messy shoulder-length silver-white, one ahoge, 6–8 big clumps |
| Front lock | One deep-indigo face-framing lock on **her left side** (right side of the image in front view), with a moon-yellow crescent clip. Curved in front, straight along the jaw in side view, **not visible from the back** |
| Underlayer | **Strong** deep-indigo lower layer of hair (approved 2026-11-24): the lower half of the hair is indigo under the silver-white top. Visible below the jaw on both sides of the neck in front and 3/4, clearly at the nape in side and back views. Expression sheet `design/drafts/art/ref/yuki-expressions.png` shows the intended amount |
| Eyes | Warm moon-yellow, round pupils |
| Ears / tail | Black cat ears; **exactly one** black tail from the lower back, yellow ribbon + gold bell near the tip |
| Outfit | Oversized deep-indigo hoodie with a small white crescent on the chest, grey shorts, long grey knitted socks, yellow slippers |
| Prop | Small deep-indigo notebook with a crescent clasp + short pencil ("Yuki's moon notebook") |

Palette: `#f2f0f5` hair · `#2c2a6a` indigo · `#9a98a6` grey · `#f5c542` moon yellow · `#1a1a24` ears/tail.

## App states → art needed

Animation is code-driven (pose swaps + springs + blink/mouth overlays), never generated at runtime. Each state below needs the listed art.

| App event (code) | Yuki state | Expression head | Chibi / body pose |
|---|---|---|---|
| App opens | Enter | happy | jumps in from the screen edge (2 frames: crouch, airborne) |
| Idle | Idle | neutral smile + blink set | standing, breathing, tail sway (code) |
| User is typing | Listening | attentive, ears perked | leaning slightly toward the composer |
| Waiting for the reply | Thinking | thinking | finger on chin |
| Reply streaming in | Talking | expression from reply + mouth shapes | — |
| Reply `expression` field | Reacting | happy · laughing · teasing · surprised · embarrassed · gentle concern | — |
| Memory saved | Writing | focused | sitting, writing in the notebook |
| Follow-up push opened | Greeting | happy | waving |
| Evening (after 21:00 local) | Sleepy | yawning | rubbing eye |
| Quiet hours | Asleep | eyes closed | curled up asleep, tail around her |
| Hard topic / crisis card | Calm, present | gentle concern | sitting quietly — **no playful motion** |
| Empty memory list | Waiting | neutral | sitting with the closed notebook |

Never: crying when the user returns, pleading on the paywall, sulking, any "I missed you" body language.

## Sheets to produce (in order)

1. **Turnaround** — done (master).
2. **Expression sheet** — done (`yuki-expressions.png`). 12 heads (front, same angle): neutral smile, happy, laughing, teasing smirk with tiny fang, surprised, embarrassed blush, thinking, attentive/listening, gentle concern, sympathetic, yawning, asleep. Plus a blink set (open, half, closed) and mouth shapes (closed, A, I, U, E, O) on the neutral head.
3. **Chibi pose sheet** — done (`yuki-chibi-poses.png`). 8 poses: jump-in crouch, jump-in airborne, waving, thinking, writing in the notebook, rubbing eye sleepy, curled up asleep, sitting with the closed notebook.
4. **Portraits** — onboarding (O5), landing hero cut-out, App Store hero.

## Model test (2026-11-24)

Same prompt (O5 portrait: waist-up, 3/4, holding the notebook), same two references (master turnaround + expression sheet), 3:4, 2K, 1 image per model. Files: `design/drafts/art/model-test/` (`comparison.png` side by side).

| Rank | Model | Credits | Lock side + clip | Underlayer both sides | One tail | Framing / outfit | Line art vs master |
|---|---|---|---|---|---|---|---|
| 1 | GPT Image 2.6 Sunburst | 2 (Unlimited-eligible) | ✓ | ✓ | ✓ | ✓ best 3/4, grey shorts visible | crisp, closest |
| 2 | Seedream 5.5 | 3.5 | ✓ | ✓ strong | ✓ | ✓ but almost frontal | crisp; also has transparent backgrounds |
| 3 | Nano Banana 2.1 | 2 | ✓ | partial (weak on her right) | ✓ | ✓ | clean |
| 4 | Kling Image 4.0 | 2 | ✓ | ✓ | ✓ | ✓ frontal | softer, less crisp lines |
| 5 | Nano Banana Pro | 2 | ✓ | partial | ✓ | ✗ ignored waist-up, no shorts (bare thighs) | clean |

One sample per model: a signal, not proof. Next: confirm the top two on a harder shot (full body or side view) before the portrait batch.

Vadym's ranking (wins over mine): 1 GPT Image 2.6 Sunburst, 2 Seedream 5.5, 3 Kling Image 4.0 (style differs a bit, but the detail is nicer), then Nano Banana Pro and Nano Banana 2.1 last. Round 2: GPT vs Seedream only.

### Round 2 — full body, side view (walking right), 9:16, 2K, 2 variants each

Files: `design/drafts/art/model-test/r2-*.png`, side by side in `r2-comparison.png`.

| Check | GPT Image 2.6 A / B | Seedream 5.5 A / B |
|---|---|---|
| Front lock straight along the jaw + clip | ✓ / ✓ | ✓ / weak, thin |
| Underlayer at the nape | ✓ medium / ✓ | ✓ strong / ✓ strong |
| Head turned to the viewer (as asked) | ✓ / ✓ | ✓ / ✗ pure profile |
| Notebook under the arm (as asked) | ✓ / ✓ | in hand / in hand |
| Crescent on the hoodie | ✓ / ✓ | hidden / hidden |
| One tail, ribbon + bell, shorts, socks, slippers | ✓ / ✓ | ✓ / ✓ |
| Indigo colour vs `#2c2a6a` | too bright violet | too dark navy |
| Usable | 2 of 2 | 1 of 2 |

Cost: GPT 4 credits, Seedream 7. Both models need the hex palette in the prompt to fix the indigo.

**Decision: GPT Image 2.6 Sunburst is the main model for Yuki art.** Seedream 5.5 is the backup and the option for transparent-background cut-outs. GPT "Unlimited" works only with batch size 1; quality in that mode is not tested yet.

## Landing art (2026-11-24, GPT Image 2.6, 8 credits)

- `design/drafts/art/yuki-cut.png` — sitting on the "m" of the wordmark (wide flat top, both hands rest on it), legs over the letter. Transparent background straight from GPT (Background: Transparent). Source variants: `art/landing-v/cut-a.png` (in use), `cut-b.png`.
- `design/drafts/art/yuki.jpg` — "Meet Yuki" portrait: cozy night room, desk by the moonlit window, blanket on the armchair, writing in the notebook. Variant `art/landing-v/meet-i.png` (in use: `meet-f` with the mug made twice as big by an edit pass), `meet-f.png`, `meet-e.png`. Edits need blunt numbers ("TWICE as big"); "bigger" changed it only ~10%. Made by giving `meet-a` as a reference and asking for the same scene with fixes. Rejected: `meet-a/b` (notebook through the desk, asymmetric chair), `meet-c/d` (clean but empty, no cosy feeling). Rule: keep the room, but few objects with clear contacts, and name the likely mistakes in the prompt.
- `design/drafts/art/landing-v/peek-a.png` (2026-11-25) — phone hero: head, shoulders and folded forearms with a flat cut under the arms, transparent. Refs: turnaround sheet + front pose. Used as `site/public/assets/yuki-peek.webp` behind the wordmark on phones (letters hide the cut).
- Perch: `--w: 1.48em` so her hands (57% of the image width) land on both ends of the "m".

## App art (2026-11-24, GPT Image 2.6, 8 credits)

References for every app image: `art/landing-v/meet-f.png` (style: crisp lines, flat cel) + turnaround + expression sheet. The old expression sheet is softer and painted; do not use its heads directly next to the new art.

- `design/drafts/art/avatars/*.png` — chat header avatars (C1), 240px, background `#dbe3f3`: neutral, happy, laughing, teasing, surprised, embarrassed, thinking, concern, sleepy. Cut from a 3×3 sheet `art/app-v/avatars-a.png` (rejected `avatars-b`: cell borders). Code maps the reply `expression` field to the file name.
- `design/drafts/art/yuki-welcome.png` — O1 Welcome, full body, waving, transparent. Source `art/app-v/welcome-a.png` (alt `welcome-b`).
- O5 Meet Yuki and C2 Yuki sheet reuse `design/drafts/art/yuki.jpg` (same portrait as the landing).
- Still to do: chibi poses as transparent cut-outs (empty states, animation), App Store hero.

## Stage poses (home screen, approved 2026-11-24)

Plan and event table: `design/stage-v1.md` §4. Done: `art/yuki-lean.png` (forearms on the sheet edge, edge line at 72.5%), `art/yuki-climb.png` (grips the edge, line at 73.5%); sources `art/app-v/lean-a.png`, `climb-a.png` (alts `-b`). Rooms: `art/room-night.jpg`, `art/room-day.jpg`.
Done (2026-11-24, 40 credits): `art/poses/` — idle, listen, think, talk, happy, write, asleep, calm (+ wave = welcome-a, lean, climb), 2:3 canvas, transparent, ~1100 px tall. `art/poses/poses.json` gives each pose's floor line (fraction of image height) for code. Variants in `art/poses-v/`. All pass the checklist (lock + clip on the right of the image, one tail, underlayer).
Overlays done (2026-11-25, 18 credits): `art/overlays/` — blink for idle, listen, think, talk, write, calm, wave; mouth closed + half-open for talk. Made by single-change edits of each pose, aligned in code (the model shifts the image ~10 px), cut as feathered patches; `overlays.json` gives each patch rect as a fraction of the pose image. happy and asleep need no blink (eyes already closed). Checks: `art/overlays-v/overlay-check.png`, `in-place-check.png`.
Rule learned: an edit is never pixel-identical — always diff against the original, find the shift, and cut only the changed area.
