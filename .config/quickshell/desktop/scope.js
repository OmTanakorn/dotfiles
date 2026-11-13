.pragma library

// Give a launched app its own systemd scope. execDetached children otherwise stay
// in the login session's scope next to Hyprland, and when RAM and swap run out
// systemd-oomd kills that whole scope, taking the desktop down with the app.
// Bindings evaluate this once, so the unit suffix comes from the launching
// shell's $$ at click time rather than from anything computed here.
function app(command) {
    const name = String(command[0]).replace(/.*\//, "").replace(/[^A-Za-z0-9_.-]/g, "_");
    return ["sh", "-c",
            "exec systemd-run --user --scope --quiet --slice=app-graphical.slice --unit=app-quickshell-" + name + "-$$ -- \"$@\"",
            "sh"].concat(command);
}
