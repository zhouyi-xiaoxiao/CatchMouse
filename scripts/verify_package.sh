#!/usr/bin/env bash
#
# Check a packed zip the way a user receives it: checksum, signature, both
# architectures, minimum macOS, version, and the read-only command-line verbs.
#
# Usage: scripts/verify_package.sh dist/CatchMouse-<version>.zip
#
set -euo pipefail

zip="$1"
name="$(basename "$zip")"
version="${name#CatchMouse-}"
version="${version%.zip}"
fail() { echo "error: $*" >&2; exit 1; }

(cd "$(dirname "$zip")" && shasum -a 256 -c "$name.sha256")

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
ditto -x -k "$zip" "$tmp"
app="$tmp/CatchMouse.app"
bin="$app/Contents/MacOS/CatchMouse"

codesign --verify --strict --all-architectures --verbose=2 "$app"

for arch in arm64 x86_64; do
    lipo "$bin" -verify_arch "$arch" || fail "no $arch slice"
    minos="$(xcrun vtool -arch "$arch" -show-build "$bin" | awk '$1 == "minos" { print $2 }')"
    [ "$minos" = 11.0 ] || fail "$arch slice needs macOS '$minos', expected 11.0"
    echo "$arch: macOS $minos or later"
done

plist="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")"
[ "$plist" = "$version" ] || fail "Info.plist says $plist, the zip is named $version"
[ "$("$bin" --version)" = "CatchMouse $version" ] || fail "--version does not say $version"
"$bin" --help > /dev/null
"$bin" --list
echo "ok: $name"
