# Spike T1 — results (2026-11-23)

| Risk | Result | Status |
|---|---|---|
| Haiku 5.5 extracts dated events into the JSON contract | **16/16** cases pass (`node spike/dates-eval.mjs`): relative days, "next Friday", "the 3rd", "15th of next month", "tonight at 8", update, past result → `done`, and 2 negatives. One run, via `claude -p` with `--json-schema` (a proxy for the API's `output_config.format`). | Done. Re-run in the backend eval suite (`backend/cmd/eval`). |
| Push | 2026-11-25: backend moved to Go on Railway (`docs/research/backend-go-railway.md`). Go has HTTP/2, so push goes **directly to APNs**; the FCM sender spike was removed. | **Device test pending (needs your accounts).** |
| Declared Age Range API | iOS 26.0+, needs the entitlement. Returns `.declinedSharing` or `.sharing(range:)` with lower/upper bound. | Done (research). Spec updated. |

## T1 push: what is built (2026-11-25)

- `backend/` — Go service: `GET /healthz`, `POST /spike/push` (off unless `SPIKE_SECRET` is set; send it as `X-Spike-Secret`). APNs client in `backend/internal/apns` (ES256 JWT, HTTP/2, token reused 40 min). `go test ./...` covers the JWT signature, HTTP/2 headers, dead-token handling and the route.
- iOS — `Core/Push.swift` registers for APNs and logs `APNS_TOKEN <hex> ENV sandbox|production`. Launch argument `-pushSpike` also asks for notification permission. Entitlement `aps-environment` added.
- Checked: the iOS Simulator already returns a sandbox token. Delivery is not checked yet (needs your Apple key).

## What you must do to finish T1 (~30–60 min)

1. **Apple Developer → Identifiers →** register `app.tsukimate.ios` with **Push Notifications** on. **Keys →** create an APNs key (.p8), note the **Key ID** and your **Team ID**. The .p8 downloads once: keep it safe.
2. **Xcode:** set your team in `ios/project.yml` (`DEVELOPMENT_TEAM`), run `xcodegen generate`, run the app on the Simulator (Apple Silicon) or an iPhone with the launch argument `-pushSpike`, allow notifications, copy the `APNS_TOKEN` line from the console.
3. **Railway:** new service from this repo, root directory `/backend`. Variables: `APNS_KEY` (the .p8 contents, or base64 of the file), `APNS_KEY_ID`, `APNS_TEAM_ID`, `SPIKE_SECRET` (any long random string), `RAILWAY_DEPLOYMENT_DRAINING_SECONDS=60`. Generate a domain.
4. Send a push:
   ```bash
   curl -X POST https://<your-service>.up.railway.app/spike/push -H "X-Spike-Secret: <secret>" -H "content-type: application/json" -d '{"token":"<APNS_TOKEN>","env":"sandbox"}'
   ```
   `{"ok":true}` + a banner "Yuki sent you a message" on the device = **T1 passes**. Repeat later with a TestFlight build and `"env":"production"`.
5. If APNs rejects it, the reply shows Apple's reason: `BadDeviceToken` (token/env mismatch), `TopicDisallowed` (bundle id has no push capability), `InvalidProviderToken` (key id / team id / key file).
