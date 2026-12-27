# newt64, the NewtonScript compiler

Apps are written in NewtonScript and compiled on the host by **newt64**, an open-source
NewtonScript interpreter and compiler. No Apple development tools and no Newton are needed
to build.

newt64 requires `cmake`, a C compiler, `bison` and `flex`. On macOS the last three ship
with the command-line tools (`xcode-select --install`), and `brew install cmake` provides
the first.

## Clone, patch and build

    git clone https://github.com/MatthiasWM/NEWT64.git ~/src/NEWT64
    cd ~/src/NEWT64
    git checkout 0f1af40a847e2e6d5a620e9f9cfcd65cf45491b6
    git apply /path/to/optickit/tools/newt64-fixes.patch
    cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
    cmake --build build

This produces `~/src/NEWT64/build/newt64`, which is where `tools/newton-build.sh` looks
for it. To use a different location, set `NEWT64=/path/to/newt64`.

The patch was made against the commit shown. A later commit may work, but the patch may
need to be applied by hand.

## Why the patch is required

Unpatched newt64 generates bytecode in two cases that its own interpreter accepts and
Newton OS rejects. Packages build without warnings and then fail on the device.

| Defect | Symptom on the Newton | Fix in `NewtBC.c` |
|---|---|---|
| The end of every `try ... onexception` block is emitted as `07 00 01`. Newton OS accepts only `07 00 07`. | Error **-48805** whenever a `try` executes. The code is absent from Apple's error tables; it means "unknown bytecode". | `NBCGenCodeEnv`: operand 7 instead of 1 |
| An `if` without an `else`, in a position where its value is used (the last expression of a method, or the right-hand side of `:=`), pushes nothing when the condition is false. | "Sorry, a problem has occurred" with a large number, or `evt.ex.abt.bus` (a bus error), shortly after the method returns. | `NBCGenIfThenElse`: push `nil` in that case |

`tools/newton-build.sh` checks the tool for both fixes before building and aborts with a message
if either is missing.

Two further cases of the second defect are **not** fixed in the tool and must be avoided
in source: a bare `return;` (write `return nil;`) and a function with an empty body.

After changing or patching newt64's source, run `touch src/newt_core/NewtBC.c` before
`make`: it goes by file times, and `git stash` or `git checkout` can leave a stale binary
beside patched source.
