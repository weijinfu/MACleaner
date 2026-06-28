#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
APP_NAME="MACleaner"
APP_BUNDLE="$ROOT_DIR/dist/$APP_NAME.app"
DMG_PATH="$ROOT_DIR/dist/$APP_NAME.dmg"
SIGN_IDENTITY="${MACLEANER_SIGN_IDENTITY:-}"

APP_BUNDLE="$("$ROOT_DIR/script/stage_app_bundle.sh")"

if [[ -n "$SIGN_IDENTITY" ]]; then
  codesign --force --options runtime --timestamp --sign "$SIGN_IDENTITY" "$APP_BUNDLE"
else
  echo "MACLEANER_SIGN_IDENTITY is not set; using ad-hoc app signature for local validation." >&2
fi

codesign --verify --deep --strict "$APP_BUNDLE" 2>/dev/null || {
  if [[ -n "$SIGN_IDENTITY" ]]; then
    echo "codesign verification failed for signed app." >&2
    exit 1
  fi
  echo "Unsigned app skipped codesign verification." >&2
}

if [[ -f "$DMG_PATH" ]]; then
  /bin/rm "$DMG_PATH"
fi

hdiutil create \
  -volname "$APP_NAME" \
  -srcfolder "$APP_BUNDLE" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

if [[ -n "$SIGN_IDENTITY" ]]; then
  codesign --force --timestamp --sign "$SIGN_IDENTITY" "$DMG_PATH"
fi

echo "$DMG_PATH"
