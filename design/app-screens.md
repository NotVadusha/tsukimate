# Tsukimate v1 — screen inventory (for approval)

Status: v2 draft for agreement, 2026-11-24, after one Claude and one Codex review. After approval this file drives the realistic mockups, then SwiftUI.
Update 2026-11-24: home is now the **stage + thread sheet** (approved; design and reasons in `design/stage-v1.md`, mock-up `design/app-mocks/stage.html`).
Sources: `mvp-spec.md` (U1–U13, §6–§10, §18–§19), `docs/research/laws.md`, `docs/research/age-assurance.md`, competitor-flow and screen-requirement research (summary in §9).

## 0. Principles

1. **First real conversation fast.** 5 taps to the first message. Everything that is not legal moves into the chat (Tolan's chat-style onboarding is the most praised pattern; Replika's 23 screens and Finch's 40 are the anti-pattern).
2. **Ask for notifications only with a reason the user just gave.** Never in the first minute.
3. **Never cut a conversation.** No hard stop mid-talk, a warning before the daily cap, the free period ends at the user's end of day. (Tolan's top complaint.)
4. **Memory shown = memory used.** The list is the whole truth and fully editable.
5. **Safety is never behind a paywall or a gate.** The composer always accepts a message, the crisis path runs before any limit, and help is one tap from every screen.
6. **One subscription, no currency.** No tokens, boosts, streaks.
7. **Persona never covers a system fact.** Errors, billing and limits speak as the app, not as Yuki.
8. **Accessible by default:** Dynamic Type to the largest size, VoiceOver labels and actions, Reduce Motion, 44 pt targets, no information only in colour, no long-press-only actions.

---

## 1. Modes and the capability matrix (server-enforced)

| | **Companion** | **Basic** |
|---|---|---|
| Who | Adult signal from iOS (Declared Age Range `lowerBound ≥ 18`) **and** sensitive-topics consent given | Everyone else allowed in: declined age sharing, sensitive-topics consent off, or New York before age assurance exists |
| Memory | Long-term facts and events | This session only (cleared after 12 h or a new session) |
| Follow-ups | Yes | No |
| Romance mode | Available | Hidden (Friend only) |
| Free days clock | Starts at first Companion session | Not running |
| Can buy Premium | Yes | Yes, but P1 says plainly that memory and follow-ups need Companion and links to G2 |

Every entry point (mode switch, memory editors, follow-up rows, prompts) reads this matrix from the server; the app never decides on its own. Minimum iOS: **26** (removes the "no age signal" branch).

---

## 2. Navigation map

```
Launch ─ returning device? ─ yes → Main app (same account from Keychain)
   │                        no
   ▼
Onboarding: O1 Welcome → O2 Age → O3 Terms & AI data → O4 Sensitive topics → O5 Meet Yuki → C1 Home (first chat)
            (O1 has "I already have Premium" → restore)
            first chat → O6 Notifications ask (sheet, after the first plan or a requested follow-up)

Main app — Home (no tab bar): stage + thread sheet
   Home      C1 ─ info button → C2 Yuki sheet · thread message ⋯ → C3 actions → C4 Report · C5 Crisis card in thread
             menu (top left): Memory · Settings · Yuki · Help now
   Memory    M1 list → M2 edit   (from menu, "Saved to memory" chips/notes, full-thread header)
   Settings  S1 → S2 Membership · S3 Notifications · S4 Privacy & data · S5 Help & safety
                  S6 Delete chat history · S7 Delete account

Modal anywhere: P1 Premium → P2 Purchase status
Gates: G1 Adults only · G2 Basic mode explainer · G3 Can't connect · G4 No free days on this device
Always reachable: H1 Crisis resources (from the Home menu, every gate, S5, O1 footer)
Outside the app: N1 push
```

---

## 3. Onboarding (first run)

| ID | Screen | Content | Actions | States / rules |
|---|---|---|---|---|
| **O1** | Welcome | Yuki art, wordmark, "An AI companion who remembers your week." Footer: "Tsukimate is an AI, not a person. Companion chatbots may not be suitable for some minors." Link "Need help now?" → H1. | Get started · I already have Premium | Restore runs StoreKit restore and attaches the entitlement to this new account; explains that chat history from another phone is not transferred. |
| **O2** | Adults only | "Tsukimate is for adults (18+)." Button triggers the iOS age range sheet. Explains what is shared (an age range, nothing else). | Share my age range · Not now | Adult → next. Under 18 → G1. Declined → next, Basic. |
| **O3** | Terms & AI data | Plain list: your messages and saved memories are sent to Anthropic to generate replies; stored on our servers (EU company, US processors); delete any time. Links: Terms, Privacy. Separate unchecked toggle: anonymous usage stats. | Agree and continue · Don't agree | Don't agree → "Tsukimate can't work without this" with Back and **Close app info** (no dead end). Timestamp stored. |
| **O4** | Sensitive topics | "Chats sometimes touch health, relationships or hard days. Allow Tsukimate to process and remember these topics?" States exactly what declining means: sensitive topics are not saved to memory and the app runs in Basic mode; messages are still sent to generate a reply and deleted with your history. | Allow · Not now | Not now → Basic. Changeable in S4; withdrawing stops saving immediately and offers to delete existing memories. |
| **O5** | Meet Yuki | Portrait, two-line personality, mode: **Friend** / **Something sweeter (SFW)** (Basic: Friend only, no picker). Compact line: "14 free days, then plans from $9.99/mo. No card now." (localized price) | Say hi | Free-days line shown to Companion users only. |
| **C1 first run** | First conversation | Yuki asks your name, then about your week. If no plan comes, Yuki offers chips: "Work or school" · "Seeing someone" · "Nothing big this week". On "Nothing big": "Want me to ask tomorrow evening how today went?" — a user-requested follow-up. | Chat · tap chips | Basic: same chat, no memory chip, no follow-up offer. |
| **O6** | Notifications ask (sheet) | Triggered by the first saved plan or requested follow-up: "Want me to message you after your interview?" Shows the exact scheduled times (only "after" if the plan is today). Quiet hours 22:00–09:00 noted. | Yes → iOS prompt · Not now | iOS "Don't Allow" → inline hint "Follow-ups won't arrive. You can turn notifications on in Settings." Not now → asked again after the 3rd plan, then only in S3. |

---

## 4. Home and chat

| ID | Screen | Content | Actions | States |
|---|---|---|---|---|
| **C1** | Home: stage + thread sheet | **Stage** (top ~60%): Yuki full-body in her room (day / night art; dusk and quiet hours as colour grades), reacting with pre-made poses (event → pose table in `stage-v1.md` §4). Glass top bar: menu (Memory · Settings · Yuki · Help now) · "Yuki" + **AI** badge · info → C2. **Thread sheet**, always open: small detent shows the last 2–3 messages, drag up for the full thread. When the sheet rises Yuki leans on its top edge; when it drops she climbs out (lean / climb poses). Thread: day separators, bubbles, "Saved to memory" chips (tap → M2), follow-up messages marked with a small bell. Her reply appears with a typewriter reveal after validation (no streaming). Composer: text, send. | Send · tap chip · drag sheet · message ⋯ → C3 · scroll for older | All states below live **inside the thread sheet**. **AI notice**: banner at the top of the thread at session start and every 3 h of foreground use, stays until scrolled past. **Typing.** **Not sent** → draft kept, "Couldn't send · Retry" (no silent offline queue). **Reply failed** → "Couldn't get a reply. Try again." **Busy (budget)** → "Tsukimate is busy. Chat is back by 01:00." **Counter** from message 26: "4 messages left today". **Cap reached / free days over**: composer stays; the server runs the crisis check on every message; otherwise an inline system row under your message: "Daily limit reached · resets at midnight" or "Your 14 free days have ended" + Premium button. An open conversation is never cut while you're mid-reply (free days end at your local end of day 14). **Day 12**: one system row "2 free days left". **Basic**: slim banner "Basic mode · Yuki won't remember after this session · Why?" → G2. **Minor detected** → fixed reply, then G1. **Region change to NY** → banner "Long-term memory is paused in New York. Your memories are kept." Push to a deleted message → open at the bottom. |
| **C2** | Yuki (sheet) | Portrait, personality, mode switch (Companion only), "Yuki is an AI and can be wrong.", links: Memory, Help & safety. | Switch mode | Next reply uses the new mode. |
| **C3** | Message actions | Visible ⋯ on each Yuki message (and long-press): Copy · Report. | — | VoiceOver custom actions. |
| **C4** | Report (sheet) | Reasons: harmful · sexual or inappropriate · wrong or made up · other; optional text. | Send | Sending / sent toast / failed + Retry (text kept). |
| **C5** | Crisis card (in thread) | Fixed card, not AI text: "You don't have to go through this alone." Country (from region, editable) with separate verified actions: Call · Text · Chat (only those the service supports). Link: our safety protocol. | Call · Text · Change country | Replaces Yuki's reply; romance and persona pause for that turn; not dismissible; works offline from a bundled list. **Pinned to the top of the thread sheet for the rest of the session**; Yuki switches to the calm pose (overrides asleep). |

Not in v1: voice, photos, regenerate, reactions.

---

## 5. Memory

| ID | Screen | Content | Actions | States |
|---|---|---|---|---|
| **M1** | Memory | Large title. Two sections: **Upcoming** (title, date, follow-up status) then **About you** (people, likes, life — each with a small icon). Footer: "This is everything Yuki remembers." | Tap → M2 · swipe or ⋯ → Forget | **Follow-up status per row** (from server): "Yuki will message Thu 7 PM" · "Notifications off · Turn on" · "Needs Premium" · "Follow-ups off". **Empty**: "Tell Yuki about your week and it shows up here." **Loading** skeleton. **Load failed** + Retry. **Basic**: "Basic mode keeps nothing long-term" → G2. |
| **M2** | Edit memory | Text field; for plans: date and time; source "From your chat, Mon 23". | Save · Forget (confirm) | Date change shows the new follow-up times. Saving / failed (input kept). Forget removes it from future replies. |

Deferred: manual "add memory", search, filters, per-follow-up toggles, status picker.

---

## 6. Settings

| ID | Screen | Content |
|---|---|---|
| **S1** | Settings | Header card: "Free days · 9 left" / "Premium · renews 2 Apr" / "Premium · ends 2 Apr" / "Billing problem · update in Apple". Rows: Membership · Notifications · Privacy & data · Help & safety · Terms · Privacy Policy · Contact · version. |
| **S2** | Membership | Plan, dates, Restore purchases, Manage in Apple. States: active, cancelled (ends on date), expired, billing retry, refunded. Restore: restoring / restored / nothing to restore / failed. |
| **S3** | Notifications | "Follow-ups for your plans" on/off · quiet hours (start/end) · "At most 2 a day". iOS permission state, refreshed on return from iOS Settings, with "Open iOS Settings" when denied. |
| **S4** | Privacy & data | AI data sharing (withdraw → chat stops, offers delete account) · Sensitive topics (off → Basic, offer to delete existing memories) · Usage stats · Request my data (email) · Delete chat history → S6 · Delete account → S7. |
| **S5** | Help & safety | Crisis resources (H1) · safety protocol · "How Yuki works (AI)" · Report a problem · Contact. |
| **S6** | Delete chat history | What goes (messages, summary) and what stays (memories). Deleting / done / failed + Retry. |
| **S7** | Delete account | What goes: everything; Apple subscription continues until cancelled (link to Manage). Deleting → done (then app resets) / failed + Retry; credentials cleared only after the server confirms. |

---

## 7. Premium, gates, help

| ID | Screen | Content | Rules |
|---|---|---|---|
| **P1** | Tsukimate Premium (modal) | Title by context: "Tsukimate Premium" / "Your 14 free days have ended" / "Daily limit reached". Benefits: up to 200 messages a day · memory · follow-ups (Basic: "Memory and follow-ups need Companion mode" + Why?). Plans from StoreKit, localized: Yearly (selected, billed amount large, monthly equivalent and saving computed) · Monthly. Auto-renew sentence, cancel any time, Terms, Privacy, Restore. | Contexts: free days over, cap, Settings. No countdown, no guilt. (3.1.2) |
| **P2** | Purchase status | Purchasing · Waiting for approval (Ask to Buy) · Activating · **Activation failed → Retry activation** (no repurchase) · Cancelled (just closes) · Done: "You're on Premium. Your memories are kept." | Calls `/v1/billing/sync`. |
| **G1** | Adults only | "Tsukimate is for adults." Links: Help now (H1), Contact support, Delete my data. | Server lock; only support unlocks. |
| **G2** | Basic mode explainer | Why this device is in Basic (one of: age range not shared · sensitive topics off · New York) and the one action that fixes it (Share age range · Allow sensitive topics · none yet for NY). | NY before age assurance ships: "Long-term memory isn't available in New York yet." |
| **G3** | Can't connect | First launch with no network. Retry. Help now link. | Elsewhere: banners. |
| **G4** | No free days on this device | After a reinstall following account deletion: "Free days were already used on this device." → P1. | Honest copy; no broken first chat. |
| **H1** | Crisis resources | Country selector (defaults to region), services with verified Call / Text / Chat actions, emergency number. Bundled offline. | Reachable before onboarding and from every gate. |

---

## 8. Outside the app

| ID | Item | Content |
|---|---|---|
| **N1** | Push | Title "Yuki", body "Yuki sent you a message" (no private text on the lock screen). Tap → C1 at that message, or the bottom if it is gone. Max 2/day, never sent in quiet hours. |
| — | App icon, launch screen | Moon mark on indigo; launch = plain background. |

---

## 9. Coverage

| Requirement | Screens |
|---|---|
| U1 AI-data consent | O3 |
| U2 18+ | O2, G1 |
| U3 chat, one personality | C1, C2 |
| U4 avatar reacts | C1 stage poses (incl. lean/climb on the sheet edge); expression avatars in the full-thread header and N1 |
| U5 remembers | C1 chips, M1 |
| U6 follow-ups | C1 first run, O6, M1 status, N1 |
| U7 control memory | M1, M2 |
| U8 control notifications | O6, S3 |
| U9 AI disclosure | O1, C1 badge + banner, C2, S5 |
| U10 crisis help | C5, H1, composer never locked |
| U11 buy / restore | P1, P2, S2, O1 restore |
| U12 delete account / history | S6, S7, G1 |
| U13 report | C3, C4 |
| NY Art. 48 | Matrix §1, G2 (Basic until age assurance) |
| GDPR Art 9 / WA MHMDA | O4, S4 |
| Apple 5.1.1(v), 3.1.2, 4.5.4, 5.1.2(i) | S7 · P1 · O6/S3 · O3 |
| CA §22604 minors notice | O1, S5 |

Research applied: chat-style onboarding (Tolan), editable fact list (Replika), memory chips in chat (Kindroid's memory indicator), yearly-default plans (Tolan, Blinkist), plan status in Settings (Tolan). Avoided: early permission prompts, long quizzes, currencies, cutting chat, a memory list that hides what the AI uses, a dismissible crisis pop-up (Character.AI).

**Screen count:** 6 onboarding + 5 chat + 2 memory + 7 settings + 7 premium/gates/help = 27 screens and sheets, down from the first draft's scope through cuts (manual memory, search, filters, profile screen, daily check-ins, in-app face check).

---

## 10. Out of scope for v1

Voice and calls · photos · multiple characters · character creation · outfits · skeletal / Live2D animation (v1 uses pre-made pose swaps; Rive rig is v2) · bubble-only home layout (v1.x experiment) · parallax room layers · Sign in with Apple and sync · in-app age estimation (Didit) · daily check-ins · manual memory add, search, filters · Android · iPad layout · widgets · web chat · any currency or streak.

---

## 11. Decisions I took (check them)

1. Minimum iOS 26.
2. Composer never locks; crisis check before every limit; "Help now" in the chat menu and every gate.
3. Free days start at the first Companion session, end at local end of day 14; warnings from message 26 and on day 12 (in-app, not push).
4. "Free days", never "trial" (no StoreKit intro offer).
5. Basic users can buy, but P1 says what they will not get.
6. New York: Basic until age assurance ships (in-app face check deferred).
7. No offline auto-send: drafts stay with Retry.

## 12. Open questions (my default in bold)

1. **After the 14 days, any free chat?** Approved spec: no. Research: Tolan's cut-off is its #1 complaint. **Default: keep the approved spec, revisit with beta data.**
2. **One character in v1?** **Default: Yuki only.**
3. **Sign in with Apple?** Approved: not in MVP. **Default: v1.1.**
4. **Romance label:** **"Something sweeter (SFW)".**
5. **Minimum iOS 26** (decision 1) — fine for you? It cuts older phones but removes a whole Basic branch. **Default: yes.**
