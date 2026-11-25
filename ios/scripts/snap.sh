#!/bin/zsh
# Build once, then screenshot screens by id on one simulator.
# Usage: scripts/snap.sh <simulator-udid> <out-dir> [screen-id ...]   (no ids = every id in the catalog)
set -euo pipefail
UDID=${1:?udid}; OUT=${2:?out dir}; shift 2
cd "${0:A:h}/.."
mkdir -p "$OUT"
DD="build-$UDID"
xcodegen generate -q
xcodebuild -project Tsukimate.xcodeproj -scheme Tsukimate -destination "id=$UDID" -derivedDataPath "$DD" build -quiet
APP="$DD/Build/Products/Debug-iphonesimulator/Tsukimate.app"
xcrun simctl boot "$UDID" 2>/dev/null || true
xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl status_bar "$UDID" override --time "9:41" --batteryState charged --batteryLevel 100 --cellularBars 4 --wifiBars 3 2>/dev/null || true
xcrun simctl install "$UDID" "$APP"
IDS=("$@")
if (( ${#IDS} == 0 )); then
  # ask the app for its catalog
  xcrun simctl launch --terminate-running-process --console-pty "$UDID" app.tsukimate.ios -listScreens > "$OUT/.ids" 2>/dev/null &
  sleep 6; kill %1 2>/dev/null || true
  IDS=(${(f)"$(grep -E '^SCREEN ' "$OUT/.ids" | sed 's/^SCREEN //' | tr -d '\r')"})
fi
for id in "${IDS[@]}"; do
  xcrun simctl launch --terminate-running-process "$UDID" app.tsukimate.ios -screen "$id" >/dev/null
  sleep "${SNAP_WAIT:-3}"
  xcrun simctl io "$UDID" screenshot --type=png "$OUT/$id.png" >/dev/null 2>&1
  echo "shot $id"
done
