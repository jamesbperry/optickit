#!/usr/bin/env bash
# Build a Newton package (.pkg) from an Einstein-Toolkit-style NewtonScript file,
# using the newt64 command-line tool instead of Einstein's Toolkit window.
#
# It does what the Toolkit does when you press Build: load tools/toolkit/prelude.ns
# (Newton 2.1 constants and a default package header), run your script, then write
# the package. Your script sets newt.theForm, kAppName, kAppSymbol and kAppLabel,
# exactly as in the Toolkit's sample scripts.
#
# Usage:  tools/newton-build.sh src/MyApp.ns [out.pkg]
#         NEWT64=/path/to/newt64 tools/newton-build.sh src/MyApp.ns
#
# The package goes next to the script (MyApp.pkg) unless you name another path.
# Toolkit-only functions such as MakeIconFromFile do not exist in plain newt64.
#
# AddStepForm and StepDeclare come from tools/toolkit/toolkit-ext.ns.
set -euo pipefail

if [ $# -lt 1 ]; then
    echo "usage: $0 script.ns [out.pkg]" >&2
    exit 2
fi

here="$(cd "$(dirname "$0")" && pwd)"
src_dir="$(cd "$(dirname "$1")" && pwd)"
src="$src_dir/$(basename "$1")"
out="${2:-${src%.*}.pkg}"
out_dir="$(mkdir -p "$(dirname "$out")" && cd "$(dirname "$out")" && pwd)"
out="$out_dir/$(basename "$out")"

NEWT64="${NEWT64:-$HOME/src/NEWT64/build/newt64}"
if ! command -v "$NEWT64" >/dev/null 2>&1; then
    echo "newt64 not found. Build it (see docs/newt64.md) or set NEWT64=/path/to/newt64" >&2
    exit 2
fi

# Upstream newt64 makes bytecode in two cases that a Newton refuses (docs/newt64.md).
# Newton OS only accepts pop-handlers as 07 00 07; an unpatched newt64 emits 07 00 01, and
# every try block then fails on the Newton with -48805.
# The output is kept in a variable: piped straight into grep -q, newt64 can be cut off
# when grep stops reading early, which pipefail then counts as a failure.
probe="$("$NEWT64" -b -e 'try nil onexception |evt.ex| do nil' 2>&1 || true)"
case "$probe" in *"07 0007"*) ;; *)
    echo "This newt64 lacks the pop-handlers fix; packages it builds fail on a Newton." >&2
    exit 1 ;;
esac
# An if without an else must give nil when its condition is false; upstream leaves the
# stack empty there, which is a bus error on the Newton.
probe="$("$NEWT64" -b -e 'f := func(i) if i then 3' 2>&1 || true)"
case "$probe" in *"// NIL"*) ;; *)
    echo "This newt64 lacks the if-without-else fix; packages it builds fail on a Newton." >&2
    exit 1 ;;
esac

tmp="$(mktemp "${TMPDIR:-/tmp}/newton-build.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

{
    cat "$here/toolkit/prelude.ns"
    printf '\n'
    cat "$here/toolkit/toolkit-ext.ns"
    printf '\nnewt.pkgPath := "%s";\n' "$out"
    printf 'newt.buildOK := nil;\n'
    printf 'try begin\n#line 0\n'
    cat "$src"
    printf '\n'
    cat "$here/toolkit/epilogue.ns"
} > "$tmp"

# The Toolkit runs scripts from the script's own folder, so relative paths work the same way.
cd "$src_dir"
# newt64 exits with 0 even after an error, so its last words decide.
result="$("$NEWT64" "$tmp" 2>&1 || true)"
echo "$result"
case "$result" in *"Wrote package"*) ;; *) echo "Build failed." >&2; exit 1 ;; esac
