#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DMG_PATH="$ROOT_DIR/dist/MACleaner.dmg"

if [[ ! -f "$DMG_PATH" ]]; then
  echo "Missing $DMG_PATH. Run script/build_distribution.sh first." >&2
  exit 1
fi

if [[ -z "${MACLEANER_NOTARY_PROFILE:-}" ]]; then
  cat >&2 <<MSG
MACLEANER_NOTARY_PROFILE is not set.

Create a notarytool keychain profile first, then rerun:
  xcrun notarytool store-credentials <profile-name> --apple-id <id> --team-id <team> --password <app-specific-password>
  MACLEANER_NOTARY_PROFILE=<profile-name> script/notarize_distribution.sh
MSG
  exit 2
fi

xcrun notarytool submit "$DMG_PATH" --keychain-profile "$MACLEANER_NOTARY_PROFILE" --wait
xcrun stapler staple "$DMG_PATH"
spctl -a -vv -t open --context context:primary-signature "$DMG_PATH"
