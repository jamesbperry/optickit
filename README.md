# optickit

Tools, reference material and a Claude skill for writing Newton OS apps on a modern Mac.
Nothing here is about one app: [Proxipia](https://github.com/jamesbperry/proxipia) is the first
project built on it, and shows how the parts are used.

| Path | What it is |
|---|---|
| `bin/newton` | Drives a headless Newton: install a package, tap, type, run NewtonScript, save the screen |
| `tools/newton-build.sh`, `tools/toolkit/` | Build a package from NewtonScript with newt64 |
| `tools/native-compile.sh` | Turn a C function into machine code a package can carry |
| `tools/*.patch` | Changes that newt64 and Einstein need |
| `templates/app/` | A small working app to start a new project from |
| `skills/newtonscript/` | The Claude skill: the language, Apple's manuals by chapter, and the traps |
| `docs/` | [newt64](docs/newt64.md), [the emulator](docs/einstein-headless.md), [using this from a project](docs/projects.md) |

## Setting up

1. Build the patched [newt64](docs/newt64.md), and [headless Einstein](docs/einstein-headless.md)
   if you want to run apps from the command line. That needs a MessagePad ROM image of your own.
2. Clone this repository beside your projects, and follow [`docs/projects.md`](docs/projects.md)
   to start an app.
3. For Claude, link the skill into your skills folder (`~/.claude/skills`, or `skills` in the
   folder `CLAUDE_CONFIG_DIR` names):

       ln -s "$PWD/skills/newtonscript" ~/.claude/skills/newtonscript

## Licence

MIT ([`LICENSE`](LICENSE)), except for the files listed in [`THIRD-PARTY.md`](THIRD-PARTY.md):
some build files and examples come from Einstein (GPL) and newt64, and the manuals are
Apple's. An app built with these tools is yours to license as you like.
