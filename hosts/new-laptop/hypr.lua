-- Host layer: MSI Thin 15 B13VE (office)
--
-- Loaded by .config/hypr/hyprland.lua via require("hosts.<id>.hypr").
-- Everything here is tied to this physical laptop; the shared config must not
-- reference a panel name, a refresh rate, or a monitor description.

WORKSPACE_COUNT = 10
-- External monitor on HDMI-A-1 is the main screen (workspaces 1-9);
-- built-in laptop panel (eDP-1) is the secondary screen (workspace 10).
-- Without an external display, all workspaces use the built-in panel.
MAIN_WORKSPACE_LIMIT = 9
MAIN_MONITOR = "HDMI-A-1"
SECONDARY_MONITOR = "eDP-1"

------------------
---- MONITORS ----
------------------

-- Built-in 144Hz panel. "auto-right" keeps it to the right of whatever else is
-- connected and still lands at 0x0 when the laptop runs on its own.
hl.monitor({
    output = "eDP-1",
    mode = "1920x1080@144",
    position = "auto-right",
    scale = 1,
})

-- Fallback for any external monitor or projector.
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})
