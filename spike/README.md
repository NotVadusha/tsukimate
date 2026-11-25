# Spike T1 — results (2026-11-23)

| Risk | Result | Status |
|---|---|---|
| Haiku 5.5 extracts dated events into the JSON contract | **16/16** cases pass (`node spike/dates-eval.mjs`): relative days, "next Friday", "the 3rd", "15th of next month", "tonight at 8", update, past result → `done`, and 2 negatives. One run, via `claude -p` with `--json-schema` (a proxy for the API's `output_config.format`). | Done. Re-run in the backend eval suite (`backend/cmd/eval`). |
| Push | 2026-11-25: backend moved to Go on Railway (`docs/research/backend-go-railway.md`). Go has HTTP/2, so push goes **directly to APNs**; the FCM sender spike was removed. | **Device test pending (needs your accounts).** |
| Declared Age Range API | iOS 26.0+, needs the entitlement. Returns `.declinedSharing` or `.sharing(range:)` with lower/upper bound. | Done (research). Spec updated. |

## What you must do to finish T1 (~1–2 h)

1. Apple Developer → Keys → create an APNs auth key (.p8). Note the key id and your team id. Keep the file secret.
2. Enable Push Notifications for the app id (`app.tsukimate.ios`) and add the `aps-environment` entitlement.
3. In the iOS app: `registerForRemoteNotifications`, print the hex device token on a real iPhone (debug build = sandbox).
4. Backend: `internal/apns` signs an ES256 JWT with the .p8 and POSTs to `api.sandbox.push.apple.com`; a test route sends to the token. Set `APNS_KEY`, `APNS_KEY_ID`, `APNS_TEAM_ID` as Railway variables, deploy, hit the route.
5. Pass = push arrives on the phone (repeat with a TestFlight build against `api.push.apple.com`). Fail = check the topic (bundle id) and environment; fallback library `sideshow/apns2`.
