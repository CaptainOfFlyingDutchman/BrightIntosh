#!/usr/bin/env bash
# Build BrightIntosh for personal use and install to ~/Applications.
# Does not require admin rights or App Store publishing.
#
# Signing: uses ad-hoc / unsigned build (no Apple Developer team required).
# Control Center widgets that rely on App Groups may not work until you sign
# with your own Apple ID; the main menu-bar app should still run.
#
# Usage: ./scripts/install-to-home-applications.sh

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SCHEME="BrightIntosh"
CONFIGURATION="${CONFIGURATION:-Release}"
DERIVED_DATA="${DERIVED_DATA:-$ROOT/.derivedData}"
DEST="${HOME}/Applications/BrightIntosh.app"

cd "$ROOT"

echo "Building $SCHEME ($CONFIGURATION)…"
xcodebuild \
  -scheme "$SCHEME" \
  -configuration "$CONFIGURATION" \
  -destination 'platform=macOS' \
  -derivedDataPath "$DERIVED_DATA" \
  CODE_SIGN_IDENTITY=- \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGNING_ALLOWED=NO \
  build

APP="$DERIVED_DATA/Build/Products/$CONFIGURATION/BrightIntosh.app"
if [[ ! -d "$APP" ]]; then
  echo "error: expected build product at $APP" >&2
  exit 1
fi

mkdir -p "${HOME}/Applications"
echo "Installing to $DEST"
ditto "$APP" "$DEST"

echo "Done. Launch from Finder or: open \"$DEST\""
echo "If macOS blocks the first launch, right-click the app → Open."