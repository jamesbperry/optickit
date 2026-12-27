# Building and testing: newt64 and Einstein

The tools are in the repository this skill belongs to, two folders up from here
(`$NS/../..`; a project's scripts call it `$NEWTON_DEV`):

- `tools/newton-build.sh SCRIPT.ns OUT.pkg` builds a package from a script in Einstein
  Toolkit format (`kAppName`, `kAppSymbol`, `newt.theForm`, `AddStepForm`, `StepDeclare`).
- `bin/newton` runs a headless Newton: install, tap, type, run NewtonScript, take
  screenshots. `docs/einstein-headless.md` describes it and `docs/projects.md` how a project
  adds its app and commands. Prefer a project's own `bin/newton`, which knows its app.
- `tools/native-compile.sh` turns a C function into machine code a package can carry.
- `docs/newt64.md` says how newt64 is built and patched.

## What each can check

- newt64 runs the language only. A build runs the top level of the script, so it catches
  syntax errors and unknown names in templates. Code inside methods is only compiled: a
  misspelled function shows up on the Newton.
- Keep logic that needs no views and no Newton OS calls in a file of its own and test it with
  newt64. Check everything else in Einstein, by looking at screenshots, before reporting.
- newt64 stops silently on an error and still exits 0. Have tests print `ALL PASSED` at the end
  and look for that. A build worked only if it printed `Wrote package`.

## Compiles, then fails on the Newton

- **Unpatched newt64.** Upstream emits pop-handlers as `07 00 01`; Newton OS accepts only
  `07 00 07`, so every `try ... onexception` fails with -48805 (unknown bytecode, missing from
  Apple's error table). It also compiles an `if` without an `else`, where its value is used, to
  push nothing when the condition is false: `evt.ex.abt.bus` a little later.
  `newton-build.sh` refuses a newt64 without both fixes.
- **Not patched:** a bare `return;` and an empty function body also leave nothing on the
  stack. Write `return nil;` and give every function a value.
- **Names that exist only during the build.** Top-level `name := value` variables (such as
  `kAppSymbol`) fail in a method with -48807. `vfPen(n)`, `vfInset(n)` and the other functions
  in `prelude.ns` fail there with -48808; in a template's slot value they are fine. In
  methods use `constant` or a literal.
- **`<<` and `>>`** compile to calls of `shiftLeft` and `shiftRight`, which a Newton does not
  have (-48808), and a `constant` defined with a shift is not folded, so it fails wherever a
  method uses it. Multiply, or use `div`.
- **Desktop-only functions:** newt64's file I/O, `MakeBinaryFromHex`, `MakePkg`,
  `SaveBinary`, `MakeNSOF`, `MakeIconFromFile`. Fine at the top level of a build where newt64
  has them, never in a method.
- **Reserved words** (`Do`, `End`, `Loop`) cannot be slot or method names: a syntax error.
- **Not understood:** the same source can fail in Einstein depending on where things fall in
  the package. With a function's literals lying across a 4 KB boundary of the package file, a
  call failed with -48411 ("expected a function") although the literals read back right.
  Moving everything by 40 bytes cured it. If a build fails oddly and the source looks right,
  add a few bytes anywhere and try again before hunting further. Whether a real MessagePad does
  this is not known.

## newt64 against a Newton

- `P(x)` prints any object and `Print(x)` prints a string, in newt64.
- `"\n"` is 10 in newt64 and 13 on a Newton, which draws a 10 as a box: use `unicodeCR`.
- Code meant for both cannot use `NumberStr`, `Min` or `StringToNumber`, and needs `StrLen`
  in place of `Length` for strings. newt64 has no `Bxor` (a Newton does); a test can define one.
- `ReadPkg(LoadBinary(path))` reads a built package back in newt64. It shows negative
  integers as large positive ones.
- Two builds of the same source differ only in bytes 33 to 36, the build time.

## On the Newton

- Installing over an installed copy fails ("Part 0, Type form"): remove the old one first
  (`bin/newton app` does).
- -48221 means a reference to a deactivated package: something held on to the old copy. A
  restart clears it.
- Calling an endpoint's `Output` from inside its input script, with the input spec still set,
  reboots the Newton. Clear the spec, send from a deferred call, and set the spec again after.
- `Random` starts from the clock, so it is no source of secrets.

## Machine code in a package

A package can carry a function object of class `BinCFunction` (`numArgs`, `offset`, `code`).
`native-compile.sh` makes one from C with clang, as big-endian ARMv4.

- The code must stand alone: no calls out, no data outside the function, no `BX`.
  `native-blob.py` refuses anything else. It does fill in calls between functions of the same
  file.
- Einstein does not run the long multiplies (UMULL and its kin), which a StrongARM has, and
  `native-blob.py` refuses them. The compiler can also make one out of a loop whose turns it
  can count by dividing, so a refusal may mean rewriting the loop.
- Each argument arrives as a pointer to a pointer to the Ref, and objects are read by their
  headers. That layout is from Apple's `objects.h`, not from the manuals here; Proxipia's
  `newton/native/sha1.c` has it in comments.
- Keep a NewtonScript version where one is practical: it is what newt64 can test, and the two
  can be checked against each other on the Newton.
