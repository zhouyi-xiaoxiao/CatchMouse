#!/usr/bin/env bash
#
# Build the universal app and pack it as dist/CatchMouse-<version>.zip plus a
# .sha256 file. File times come from the commit and the zip holds no extra
# metadata, so the same toolchain gives the same zip.
#
set -euo pipefail
cd "$(dirname "$0")/.."

REQUIRE_UNIVERSAL=1 ./build_app.sh

app="build/CatchMouse.app"
version="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")"
zip="CatchMouse-${version}.zip"

export TZ=UTC
epoch="${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct)}"
stamp="$(date -r "$epoch" +%Y%m%d%H%M.%S)"
chmod -R u=rwX,go=rX "$app"
find "$app" -exec touch -h -t "$stamp" {} +

mkdir -p dist
rm -f "dist/$zip" "dist/$zip.sha256"
(cd build && find CatchMouse.app | LC_ALL=C sort | zip -q -X -@ "../dist/$zip")
(cd dist && shasum -a 256 "$zip" > "$zip.sha256")
cat "dist/$zip.sha256"
