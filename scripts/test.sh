#!/usr/bin/env bash
#
# Run the unit tests. With Xcode this is plain `swift test`. The Command Line
# Tools ship Swift Testing too, but SwiftPM does not look for it there, so the
# paths are passed explicitly.
#
set -euo pipefail
cd "$(dirname "$0")/.."

dev="$(xcode-select -p)"
flags=()
if [ -d "$dev/Library/Developer/Frameworks/Testing.framework" ]; then
    frameworks="$dev/Library/Developer/Frameworks"
    flags=(--disable-xctest
        -Xswiftc -F -Xswiftc "$frameworks"
        -Xswiftc -plugin-path -Xswiftc "$dev/usr/lib/swift/host/plugins/testing"
        -Xlinker -F -Xlinker "$frameworks"
        -Xlinker -rpath -Xlinker "$frameworks"
        -Xlinker -rpath -Xlinker "$dev/Library/Developer/usr/lib")
fi
exec swift test ${flags[@]+"${flags[@]}"} "$@"
