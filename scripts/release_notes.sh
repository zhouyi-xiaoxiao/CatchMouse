#!/usr/bin/env bash
#
# Print the release notes for a version: its CHANGELOG section plus how to open
# the app. Fails if CHANGELOG.md has no section for that version.
#
# Usage: scripts/release_notes.sh <version>
#
set -euo pipefail
cd "$(dirname "$0")/.."

section="$(awk -v heading="## $1" '
    $0 == heading { on = 1; next }
    /^## / { on = 0 }
    on' CHANGELOG.md)"
[ -n "$section" ] || { echo "error: CHANGELOG.md has no section for $1" >&2; exit 1; }

cat <<NOTES
$section

### Download

\`CatchMouse-$1.zip\` runs on Apple Silicon and Intel Macs with macOS 11 or later.

The app is not notarised by Apple, so macOS blocks it the first time you open it.
See [Install](https://github.com/zhouyi-xiaoxiao/CatchMouse/blob/v$1/README.md#install)
for how to check the download and open it.
NOTES
