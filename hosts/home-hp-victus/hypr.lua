-- Host layer: HP Victus 15-fb2xxx (home)
--
-- Loaded by .config/hypr/hyprland.lua via require("hosts.<id>.hypr").
-- Everything here is tied to this physical laptop; the shared config must not
-- reference a panel name, a refresh rate, or a monitor description.

WORKSPACE_COUNT = 10
MAIN_WORKSPACE_LIMIT = 9
MAIN_MONITOR = "eDP-1"
SECONDARY_MONITOR = "HDMI-A-1"

------------------
---- MONITORS ----
------------------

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

-- HP headset crosstalk workaround; do not apply to other laptops.
HOST_AUDIO_SETUP = function()
    hl.exec_cmd(
        "pactl set-source-volume alsa_input.pci-0000_06_00.6.HiFi__Mic2__source 60% 2>/dev/null; for c in 0 1 2 3; do amixer -c $c sset 'Mic Boost' 1 2>/dev/null; done || true"
    )
end
