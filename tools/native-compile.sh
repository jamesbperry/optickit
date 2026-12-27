#!/usr/bin/env bash
# Compile one C function for the Newton's processor and print NewtonScript that puts it in
# a slot, as a function object a package can carry.
#
# Usage: tools/native-compile.sh FILE.c FUNCTION ARGS SLOT [-O2|-Os]
#        tools/native-compile.sh sum.c Sum 2 MyLogic.nativeSum >> src/native.ns
#
# The C must stand alone; native-blob.py refuses what a Newton or Einstein would not run.
# Needs a clang that can make big-endian ARMv4 code (Apple's can; CLANG names another)
# and python3.
set -euo pipefail
[ $# -ge 4 ] || { sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//' >&2; exit 2; }
here="$(cd "$(dirname "$0")" && pwd)"
tmp="$(mktemp -d "${TMPDIR:-/tmp}/newton-native.XXXXXX")"
trap 'rm -rf "$tmp"' EXIT
# A StrongARM: ARMv4 with the high byte first. Nothing may be called from outside the
# file, so the compiler is told there is no library to lean on.
"${CLANG:-clang}" --target=armebv4-none-eabi -mcpu=strongarm "${5:--O2}" -Wall -Wextra \
    -ffreestanding -fno-builtin -fno-jump-tables -fno-unwind-tables -fno-asynchronous-unwind-tables \
    -c "$1" -o "$tmp/code.o"
python3 "$here/native-blob.py" "$tmp/code.o" "$2" "$3" "$4"
