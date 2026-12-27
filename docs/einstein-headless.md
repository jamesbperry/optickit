# Driving a Newton from the command line

`bin/newton` runs a Newton in a headless build of the Einstein emulator. It can
install a package, tap and drag the pen, execute NewtonScript and save the screen as a
PNG. It requires no screen-recording or accessibility permissions, never takes focus, and
is independent of the Einstein desktop app and its Newton.

## Building the emulator

Einstein's source includes a headless front end (`EINSTEIN_FRONTEND=HEADLESS`, a console
with `install`, `ns` and `power`). `tools/einstein-headless.patch` adds what it lacks:

- `screenshot PATH`: the screen as a gray PNG, read from the display memory.
- `tap X Y [MS]` and `drag X1 Y1 X2 Y2 [MS]`: pen samples every 12 ms, as a digitizer sends.
- `key CODE`, `keydown CODE` and `keyup CODE`, and `netcard` to put the Ethernet card in
  its slot.
- `ns` accepts the whole line (it previously stopped at the first space).
- User-mode networking, so that an app can reach this machine at 127.0.0.1.

    git clone https://github.com/pguyot/Einstein.git ~/src/Einstein
    cd ~/src/Einstein
    git checkout a3817cbf60476eb0ff497dc586e9a6f0f28d2147
    git apply /path/to/optickit/tools/einstein-headless.patch
    cmake --preset headless -DCMAKE_BUILD_TYPE=Release -DCMAKE_OSX_DEPLOYMENT_TARGET=13.0
    cmake --build --preset headless -j 10

The deployment target matters: with the project's default (10.13), the current SDK's
headers produce warnings, and the build treats warnings as errors. The resulting binary is
`~/src/Einstein/build/headless/Einstein`; set `EINSTEIN_HEADLESS` to use another.

## The emulated Newton

Its data lives in `~/.newton-dev/einstein`, or wherever the project or `NEWTON_HOME` says: a link to the ROM
(`~/Newton/Einstein/717006`, or `NEWTON_ROM`), `Einstein.rex` from the source tree, and
`flash`, the Newton's storage. On first start the flash is copied from the Einstein
desktop app's (`~/Library/Preferences/robowerk.com/einstein/internal.flash`), so the
headless Newton begins with the same Newton Internet Enabler configuration, packages and settings.
From then on the two are independent. `bin/newton reset` takes a fresh copy.

## Usage

    bin/newton start
    bin/newton app                 # build, replace the installed copy, open
    bin/newton shot /tmp/x.png     # then look at it

`app`, `open` and `close` work on a project's app: see [`projects.md`](projects.md). If the
app is already installed and unchanged, use `open` instead of `app`.

**A command that prints nothing has only been sent.** `tap`, `drag` and `ns` cannot tell
whether the Newton did what you intended, so take a screenshot after any step that
matters.

- **`open`** handles the system slips. An app that requests a connection from Newton
  Internet Enabler as it opens (`app_network=yes`) is held up by the Enabler's slip, which
  waits for a tap on Connect. `open` detects the slip on screen
  (`tools/ref/connect-slip.png`), taps Connect, waits for it to dismiss, and closes the
  Ethernet card's slip if present. `close` dismisses a pending slip first: one left open
  can answer "not connected" to the next launch. Use these two commands rather than
  `ns ...:Open()`. Both report on standard error whenever they dismiss a slip or an alert.
- **`wait N`** returns when two captures half a second apart are identical. An app that is
  fetching something can hold still for that long, so sleep two or three seconds before
  calling it.
- **`rotate landscape|portrait`** turns the screen through Extras > Rotate (Right, and
  Left to return), and **`buttons left|right`** moves the system buttons in landscape.
  Both check the result and print it, as does `screen`. Screenshots and pen coordinates
  follow the screen as turned (480 x 320 in landscape).
- **`type TEXT`** sends key presses as a Newton keyboard would (US layout), holding Shift
  for capitals and symbols. Tap the target field first.
- **`ns`** returns no value. To inspect one, display it on screen and capture it. A line
  takes about 2000 characters at most: a longer one fails as a syntax error (-48601).
- **`sheet`** places screenshots side by side for review, and **`double`** enlarges one.
  Both need only Python.
- `NEWTON_TRACE=FOLDER bin/newton open` saves every screen that `open` examined.

A shortcut that calls an app's methods is not how a person uses it. Give each one a test
that does the same thing with the pen and keys and requires the same screen at the end;
Proxipia's `newton/test-emulator.sh` is an example.

## Where things are on the screen

In Newton pixels, in portrait (320 x 480):

| What | Where |
|---|---|
| Extras | 20 455 |
| Scroll arrows, up and down | 309 446, 309 466 |
| Connect slip: Connect, close | 217 279, 257 279 |
| Ethernet card slip: close | 247 177 |

In landscape the system buttons take x 0 to 45 when they are on the left. If the Connect
slip looks different on your Newton, cut its reference afresh:
`tools/newton_png.py crop SHOT.png 80 195 150 14 tools/ref/connect-slip.png`.
