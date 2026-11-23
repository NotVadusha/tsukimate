# Spike T1 — results (2026-11-23)

| Risk | Result | Status |
|---|---|---|
| Haiku 5.5 extracts dated events into the JSON contract | **16/16** cases pass (`node spike/dates-eval.mjs`): relative days, "next Friday", "the 3rd", "15th of next month", "tonight at 8", update, past result → `done`, and 2 negatives. One run, via `claude -p` with `--json-schema` (a proxy for the API's `output_config.format`). | Done. Re-run in the real Worker eval suite. |
| FCM HTTP v1 from Workers | Sender written with WebCrypto + fetch only (`spike/fcm.mjs`). Offline self-check: the RS256 JWT verifies (`node spike/fcm.selftest.mjs`). Same Web Crypto API exists in Workers. | **Device test pending (needs your accounts).** |
| APNs directly from Workers | Not proven (HTTP/2 outbound). | Dropped. Use FCM. |
| Declared Age Range API | iOS 26.0+, needs the entitlement. Returns `.declinedSharing` or `.sharing(range:)` with lower/upper bound. | Done (research). Spec updated. |

## What you must do to finish T1 (~1–2 h)

1. Firebase console → new project → add iOS app (bundle id) → upload the APNs auth key (.p8) from your Apple Developer account.
2. Firebase → Project settings → Service accounts → generate a private key (JSON). Keep it secret.
3. Minimal iOS app with FirebaseMessaging → print the FCM token on a real iPhone.
4. Worker: `wrangler secret put FCM_SERVICE_ACCOUNT` (the JSON), call `sendPush(JSON.parse(env.FCM_SERVICE_ACCOUNT), token, {...})` from a test route, deploy, hit the route.
5. Pass = push arrives on the phone. Fail = fall back to OneSignal (free tier) or a tiny APNs relay on Fly.io/Deno.
