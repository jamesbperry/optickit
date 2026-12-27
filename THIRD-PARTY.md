# Files that are not under this repository's MIT License

Everything not listed here is under the MIT License in [`LICENSE`](LICENSE).

## From Einstein: GPL, version 2 or later

[Einstein](https://github.com/pguyot/Einstein), copyright Paul Guyot and Matthias Melcher. The
licence is in [`LICENSES/GPL-2.0.txt`](LICENSES/GPL-2.0.txt).

| File | Where it comes from | Changes |
|---|---|---|
| `tools/toolkit/prelude.ns` | `Toolkit/TToolkitPrototypes.cpp`. The constants in it are Apple's (below) | 2026-12-22: output is not redirected; constants written with shifts are numbers. 2026-12-27: another default icon |
| `tools/toolkit/toolkit-ext.ns` | `Toolkit/TToolkitScriptExt.cpp` | 2026-12-22: two functions ported from C++ to NewtonScript |
| `tools/toolkit/epilogue.ns` | Follows the package settings and error report of Einstein's Toolkit | 2026-12-22: writes no package after an error. 2026-12-27: `kAppIcon` |
| `tools/einstein-headless.patch` | Changes to `app/TCLIApp.cpp` and `app/TCLIApp.h` | The patch is the changes |
| `skills/newtonscript/errors.md` | The error table in `Toolkit/TToolkitPrototypes.cpp` | Made into a table |
| `skills/newtonscript/examples/HelloWorld.ns`, `mpg.ns`, `mpg.png` | `Toolkit/SampleScripts/` | A licence line added to the scripts |

The builder puts `prelude.ns`, `toolkit-ext.ns` and `epilogue.ns` around an app's source to
build it. They run then, on the desktop. The default icon used to be the one piece of
Einstein's that ended up in every package; it has been replaced.

## From newt64 and NEWT/0: GPL version 2, or NEWT/0's own terms

[newt64](https://github.com/MatthiasWM/NEWT64) by Matthias Melcher, from NEWT/0, copyright
Makoto Nukui. Its terms are in [`LICENSES/NEWT0.txt`](LICENSES/NEWT0.txt).

| File | Where it comes from |
|---|---|
| `tools/newt64-fixes.patch` | Changes to `src/newt_core/NewtBC.c`, offered under the same terms |
| `skills/newtonscript/examples/exception.newt`, `fib.newt`, `inherit.newt` | `sample/` |

## Apple's and others': no licence is given here

These are kept for reference by people writing for a computer discontinued in 1998. They
remain their owners', and nothing in this repository gives permission to reuse them.

| File | Whose |
|---|---|
| `skills/newtonscript/references/`, except `INDEX.md` and `nie/README.md` | Converted from Apple's Newton manuals, engineering documents, Internet Enabler guides and sample code, and an article from Apple's *develop* by Ray Rischpater |
| The platform constants in `tools/toolkit/prelude.ns` | Apple's "Newton 2.1" platform file, copyright 1993-1997 Apple Computer, Inc. |
