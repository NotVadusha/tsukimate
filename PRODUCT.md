# Product

<!-- impeccable:product-schema 1 -->

## Platform

web (this record covers the marketing site; the companion app itself is native iOS, see `mvp-spec.md`)

## Stack

Astro for the production site (user choice, 2026-11-23), deployed to Cloudflare Pages. Design drafts are plain static HTML in `design/drafts/` until a direction is chosen.

## Users

English-speaking adults (18+) in the US, CA, UK and AU who want a warm companion that remembers their life. They arrive mostly from TikTok and YouTube Shorts on a phone. Two persona hypotheses are tested: women who like anime boyfriends (otome audience) and men who like anime girlfriends. A neutral "AI friend" reading also exists. Which persona leads is decided by the TikTok test, not assumed.

## Product Purpose

One fixed anime character who remembers facts and dated events from the user's life and sends a short, specific message before and after those events ("ready for tomorrow?", "how did it go?"). The site turns curious visitors into waitlist sign-ups and, after launch, App Store installs.

## Positioning

Competitors either have memory and check-ins without an anime character (Kindroid, Nomi, Replika), or anime art without real memory and follow-ups (zeta, Talkie, MiraiMind). Tsukimate is the one that remembers Thursday: follow-ups tied to the user's own events, from one consistent anime character.

## Operating Context

Visitors land from a short video on a phone, often at night. Separate landing variants (`/boyfriend`, `/girlfriend`, `/friend`) share one design and differ in the lead character and copy. The site also hosts the legally required `/safety` (crisis protocol), `/privacy` and `/terms` pages.

## Capabilities and Constraints

- Text chat, persistent memory the user can view, edit and delete, proactive follow-ups (max 2/day, quiet hours, opt-in).
- Friend and Romantic modes; romance is strictly SFW.
- Always discloses it is an AI. Never claims therapy or medical expertise. No guilt or "I miss you" engagement tricks.
- 18+ only. Basic mode until age is assured; Companion mode after (NY law from 2027-01-01).
- Pricing: 14 days free (30 messages/day), then $9.99/month or $79.99/year.
- Not launched yet. Voice, outfits and multiple characters are out of MVP scope.

## Brand Commitments

- Working name: Tsukimate ("tsuki" = moon). Domain not bought yet.
- Character art is anime, mature and warm, not childish and not sexualized.
- The user likes Tolan (characters interacting with large type), Kindroid (soft peach light, call/phone mockup) and Replika (proactive message bubble over a character card). Animates' dark glowing-silhouette style is explicitly not wanted.

## Evidence on Hand

- No users, ratings, testimonials or press yet. Do not invent any.
- No final character art yet. Pages use labelled art slots until art exists.
- Spike result: date-extraction eval 16/16 (`spike/README.md`), internal only, not a public claim.

## Product Principles

1. Show the follow-up, don't describe memory: the Monday → Wednesday → Thursday story is the product.
2. Warm and adult, never toy-like and never seductive.
3. Honest by design: AI disclosure, user-controlled memory and visible safety are part of the pitch, not fine print.
4. One character done well beats a catalogue.

## Accessibility & Inclusion

WCAG 2.2 AA. Respect reduced motion. Mobile-first: most visitors arrive on a phone.
