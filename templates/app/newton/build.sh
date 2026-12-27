#!/usr/bin/env bash
# Build the package: joins the sources into build/MyApp.ns, then makes build/MyApp.pkg with
# the shared package builder. Error messages count lines in the joined file.
# Usage: newton/build.sh [out.pkg]
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
. "$here/../bin/newton-dev.sh"
mkdir -p "$here/build"
# In the order they are needed: what a file uses comes before it.
{
    "$NEWTON_DEV/tools/newton-icon.py" "$here/src/icon.txt"
    cat "$here/src/app.ns"
} > "$here/build/MyApp.ns"
"$NEWTON_DEV/tools/newton-build.sh" "$here/build/MyApp.ns" "${1:-$here/build/MyApp.pkg}"
