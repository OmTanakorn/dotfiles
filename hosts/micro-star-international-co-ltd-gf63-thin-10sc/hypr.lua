-- Host layer: MSI GF63 Thin 10SC
--
-- Loaded by .config/hypr/hyprland.lua via require("hosts.<id>.hypr").
-- Everything here is tied to this physical laptop; the shared config must not
-- reference a panel name, a refresh rate, or a monitor description.

WORKSPACE_COUNT = 10
-- Laptop panel is the main screen (workspaces 1-8); the external monitor on
-- the right gets 9-10.
MAIN_MONITOR = "eDP-1"
SECONDARY_MONITOR = "desc:AOC 24B2W1 0x000000A8"

------------------
---- MONITORS ----
------------------

-- AOC 24B2W1 (office desk monitor, placed right of the laptop)
hl.monitor({
    output = "desc:AOC 24B2W1 0x000000A8",
    mode = "1920x1080@60",
    position = "1920x0",
    scale = 1,
})

-- Acer VG220Q (desk monitor, placed left of the laptop)
hl.monitor({
    output = "desc:Acer Technologies VG220Q TFNST0018534",
    mode = "1920x1080@74.97",
    position = "0x0",
    scale = 1,
})

-- Sony 4K TV (presentation / big screen, placed left of the laptop)
hl.monitor({
    output = "desc:Sony SONY TV  *00 0x01010101",
    mode = "3840x2160@30",
    position = "0x0",
    scale = 1.5,
})

-- Built-in 144Hz panel. "auto-right" keeps it to the right of whatever else is
-- connected and still lands at 0x0 when the laptop runs on its own, which a
-- hardcoded "1920x0" could not do.
hl.monitor({
    output = "eDP-1",
    mode = "1920x1080@144",
    position = "auto-right",
    scale = 1,
})

-- Fallback for any other external monitor or projector.
hl.monitor({
    output = "",
    mode = "preferred",
    position = "auto",
    scale = 1,
})
