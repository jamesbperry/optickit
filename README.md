# optickit

**Write Newton apps on a modern Mac, with a Claude that can drive an emulated Newton.**

Claude knows Newton development from Apple's own manuals. It writes NewtonScript, builds the application package,
and installs it on an emulated MessagePad. Then it picks up the pen, taps through the app,
looks at the screen, and fixes what it sees. Automated tests guard against regression.

## Full circle

This happened while making the example [starter app](templates/app/newton/src/app.ns). The code
compiled and the button counted. Then Claude turned the screen:

| `bin/newton tap 60 93` | `bin/newton rotate landscape` | Fixed, rebuilt, turned again |
|---|---|---|
| <img src="docs/img/loop-1-tapped.png" width="200" alt="The starter app in portrait, showing Taps: 1"> | <img src="docs/img/loop-2-turned.png" width="300" alt="The app in landscape: the label has gone back to Tap the button"> | <img src="docs/img/loop-3-fixed.png" width="300" alt="The app in landscape, still showing Taps: 1"> |
| One tap, counted. | The label forgot it. | The label now comes from the count. |

No compiler catches that. Reading does.

## What's in the kit

- **A Newton on the command line.** [`bin/newton`](docs/einstein-headless.md) runs the
  [Einstein](https://github.com/pguyot/Einstein) emulator without a visible window. It taps, drags,
  types, turns the screen, runs NewtonScript, gets past the system's own slips and takes
  screenshots. 
  - The harness is extensible, so the apps you develop should
    [add their own commands](docs/projects.md#commands) to do the actions they need. For example,
    [Proxipia](https://github.com/jamesbperry/proxipia) can `bin/newton go https://example.com/`.
    Claude knows how and when to use the extensibility.
- **A package builder.** NewtonScript in, `.pkg` out, using a [patched newt64](docs/newt64.md).
  No Apple development tools.
- **Native code.** `tools/native-compile.sh` turns a C function into ARM machine code that a
  package can carry, and refuses what a Newton or Einstein could not run.
- **[A Claude skill](skills/newtonscript/SKILL.md).** The language, Apple's manuals by
  chapter, 760 error codes, and [the traps](skills/newtonscript/toolchain.md): code that
  compiles without complaint and then fails on a Newton.
- **[A starter app](docs/projects.md#starting-a-new-app).** From an empty folder to an icon in
  Extras in a few commands.

<p>
<img src="docs/img/extras.png" width="250" alt="The starter app, Hello, among the icons in Extras">
<img src="https://raw.githubusercontent.com/jamesbperry/proxipia/master/docs/img/wikipedia-apple-newton.png" width="250" alt="Wikipedia's Apple Newton article in Proxipia">
</p>

Left, the starter app, "Hello", in Extras. Right, how far it goes:
[Proxipia](https://github.com/jamesbperry/proxipia), a web browser with X25519 pairing in native
code, and an [emulator test](https://github.com/jamesbperry/proxipia/blob/master/newton/test-emulator.sh)
that opens it, types an address and checks the page.

## Setting up

You need a Mac and a MessagePad 2x00 ROM image of your own.

1. Build [newt64](docs/newt64.md) and [headless Einstein](docs/einstein-headless.md).
2. Clone this repository into the folder that holds your projects.
3. Give Claude the skill:

       ln -s "$PWD/optickit/skills/newtonscript" ~/.claude/skills/newtonscript

4. [Start an app](docs/projects.md#starting-a-new-app), or ask Claude to.

## Licence

MIT ([`LICENSE`](LICENSE)), except for the files listed in [`THIRD-PARTY.md`](THIRD-PARTY.md):
some build files and examples come from Einstein (GPL) and newt64, and the manuals are
Apple's. An app built with these tools is yours to license as you like.
