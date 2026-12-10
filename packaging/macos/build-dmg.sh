#!/usr/bin/env bash
# Wraps a release binary into Sylabl.app and puts it into a disk image with an
# Applications shortcut, so it installs by dragging like any Mac app.
# Usage: packaging/macos/build-dmg.sh <sylabl binary> <version> <output.dmg>
set -euo pipefail

BIN="$1"
VERSION="$2"
OUT="$3"
HERE="$(cd "$(dirname "$0")" && pwd)"
ROOT="$HERE/../.."

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
APP="$STAGE/Sylabl.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/sylabl"
chmod +x "$APP/Contents/MacOS/sylabl"
sed "s/@VERSION@/$VERSION/g" "$HERE/Info.plist" > "$APP/Contents/Info.plist"
cp "$ROOT/assets/icons/sylabl.icns" "$APP/Contents/Resources/sylabl.icns"
# Ad-hoc signature: no Apple developer ID yet, so the first start goes through
# "Open anyway" in System Settings, but the bundle is not reported as damaged.
codesign --force --deep --sign - "$APP"
ln -s /Applications "$STAGE/Applications"

mkdir -p "$(dirname "$OUT")"
hdiutil create -volname Sylabl -srcfolder "$STAGE" -format UDZO -ov "$OUT"
