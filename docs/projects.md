# Using bin/newton from a project

`bin/newton` knows how to run a Newton. A project tells it about one app, and can add
commands of its own, in a file called `newton.sh`.

## Starting a new app

You need the patched [newt64](newt64.md) and [headless Einstein](einstein-headless.md).
From the folder that holds `optickit`, with your own names in the first line (`SIG` is
your developer signature):

    app=Hello sig=SIG dir=hello
    mkdir "$dir" && cp -R optickit/templates/app/. "$dir" && cd "$dir"
    find . -type f -exec sed -i '' -e "s/MyApp:SIG/$app:$sig/g" -e "s/MyApp/$app/g" -e "s/myapp/$dir/g" {} +
    bin/newton start
    bin/newton app                 # build, install, open
    bin/newton tap 60 93           # the app's button
    bin/newton shot /tmp/x.png     # then look at it
    bin/newton stop

(`sed -i ''` is the Mac's; elsewhere it is `sed -i`.) That gives you:

| File | What it is |
|---|---|
| `newton/src/app.ns` | The app: start here |
| `newton/src/icon.png` | Its icon in Extras: black, white and transparent, 25 by 25 pixels or so (`tools/newton-icon.py`) |
| `newton/build.sh` | Builds the package. Add further source files beside `app.ns` there |
| `newton/newton.sh` | The app's settings and its own `bin/newton` commands |
| `bin/newton` | Runs the shared `bin/newton` with that file |
| `bin/newton-dev.sh` | Finds the shared tools, beside the project or where `NEWTON_DEV` says |

For a project that exists already, copy the last three and fill in `newton.sh`.

The project file is bash and is run on every command. So `bin/newton` takes it only from
`NEWTON_PROJECT`, which the project's own `bin/newton` sets; it never looks for one in the
current folder.

## Settings

| Name | Meaning |
|---|---|
| `newton_api` | The interface the file is written for. Required; now `1`. A different number stops with a message. |
| `app_symbol` | The app's symbol without bars, as in `GetRoot().\|MyApp:SIG\|`. `open`, `close` and `app` need it. |
| `app_name` | The package's name (`kAppName`). Default: `app_symbol`. |
| `app_package`, `app_build` | The package, and the script that builds it. `app` needs both. |
| `app_network` | `yes` if the app asks the Internet Enabler for a connection when it opens: `open` then waits for the Connect slip and taps it. Default `no`. |
| `app_refs` | A folder of reference pictures, looked in before `tools/ref`. |
| `app_alert`, `app_alert_close` | A picture that identifies the app's own alert (its title), and how far from the picture's top left its close box is, as `"X Y"`. With these, `open` fails if it ends in an alert, and `close` puts one away. |
| `NEWTON_HOME` | Where this app's Newton is kept. Write it as `"${NEWTON_HOME:-...}"` so that the environment still wins. Default `~/.newton-dev/einstein`, which projects that do not set it share. |

`$project` is the folder the file is in.

## Commands

A function called `cmd_NAME` becomes `bin/newton NAME`. A comment line starting `#:` is
shown in the help. A function with the name of a built-in command, or of one of
`bin/newton`'s own functions, stops with an error.

Commands run under `set -euo pipefail`, and can use:

| Function | What it does |
|---|---|
| `send "LINE"` | One command to the emulator (`tap X Y`, `ns CODE`, `screenshot PATH`...). Stops if it fails. |
| `settle [SECONDS]` | Waits until the screen stops changing; false if it does not. |
| `shows REF.png` | Is that picture on the screen? Sets `at_x` and `at_y` to where. |
| `shows_still REF.png` | The same, once it has stopped moving. Use it before tapping anything that slides in. |
| `tap_from DX DY` | Taps at a distance from where `shows` last found its picture. |
| `screen` | Sets `screen_w`, `screen_h`, `turned` (portrait, landscape) and `side` (where the system buttons are). |
| `alert_up`, `no_alert "TEXT"` | Is the app's alert up? Stop with that text, and keep the picture, if it is. |
| `open_app`, `close_app`, `type_text TEXT` | As the commands. |
| `die "TEXT"` | Stops with a message. |

`$look` is where `shows` and `screen` leave their screenshot, `$data` is the Newton's folder
and `$png` is `tools/newton_png.py`. Anything else in `bin/newton` may change without
`newton_api` changing.

## Reference pictures

Cut one from a screenshot of the headless Newton:

    bin/newton shot /tmp/x.png
    tools/newton_png.py crop /tmp/x.png X Y W H newton/ref/my-title.png

Pick something that does not change while tapped and is found nowhere else on screen: the
words of a title, not a button.
