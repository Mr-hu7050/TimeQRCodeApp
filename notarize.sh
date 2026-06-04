#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$ROOT_DIR/build/AI 时间助手.app"
SUBMIT_ZIP="$ROOT_DIR/build/AI 时间助手-notary-submit.zip"
FINAL_ZIP="$ROOT_DIR/build/AI 时间助手-notarized.zip"

if [[ ! -d "$APP_DIR" ]]; then
  echo "App not found. Build it first with a Developer ID identity:"
  echo 'CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./build.sh'
  exit 1
fi

if ! codesign -dv "$APP_DIR" 2>&1 | grep -q "Authority=Developer ID Application"; then
  echo "This app is not signed with a Developer ID Application certificate."
  echo 'Rebuild with: CODESIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" ./build.sh'
  exit 1
fi

rm -f "$SUBMIT_ZIP" "$FINAL_ZIP"
ditto -c -k --keepParent "$APP_DIR" "$SUBMIT_ZIP"

if [[ -n "${NOTARY_PROFILE:-}" ]]; then
  xcrun notarytool submit "$SUBMIT_ZIP" --keychain-profile "$NOTARY_PROFILE" --wait
elif [[ -n "${APPLE_ID:-}" && -n "${APPLE_TEAM_ID:-}" && -n "${APP_SPECIFIC_PASSWORD:-}" ]]; then
  xcrun notarytool submit "$SUBMIT_ZIP" \
    --apple-id "$APPLE_ID" \
    --team-id "$APPLE_TEAM_ID" \
    --password "$APP_SPECIFIC_PASSWORD" \
    --wait
else
  echo "Set NOTARY_PROFILE, or set APPLE_ID, APPLE_TEAM_ID, and APP_SPECIFIC_PASSWORD."
  exit 1
fi

xcrun stapler staple "$APP_DIR"
xcrun stapler validate "$APP_DIR"

ditto -c -k --keepParent "$APP_DIR" "$FINAL_ZIP"
echo "Notarized package: $FINAL_ZIP"
