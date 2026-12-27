# What bin/newton needs to know about this app, and the commands the app adds to it.
# docs/projects.md in optickit describes everything that can go here.
# This file's folder is $project.
newton_api=1

app_symbol='MyApp:SIG'                      # kAppSymbol, without the bars
app_package="$project/build/MyApp.pkg"
app_build="$project/build.sh"
app_network=no                              # yes: wait for the Internet Enabler's Connect slip on opening

# A Newton of this app's own, so that two apps do not disturb each other.
NEWTON_HOME="${NEWTON_HOME:-$HOME/.newton-dev/myapp}"

#: hello NAME               an example: becomes "bin/newton hello NAME"
cmd_hello() {
    send "ns GetRoot():Notify(3, \"MyApp\", \"Hello, ${1:?bin/newton hello NAME}\")"
}
