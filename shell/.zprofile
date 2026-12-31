# ~/.zprofile: sourced by zsh login shells (e.g. display managers like SDDM)

# Ensure user binaries are in PATH for graphical session
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    export PATH="$HOME/.local/bin:$PATH"
fi

# Hybrid laptops: make Hyprland render on the integrated GPU, with the NVIDIA dGPU
# as secondary. The dGPU stays listed so ports wired to it (e.g. HDMI) work even
# when plugged in after login; the cost is that it cannot power off (~14 W idle).
# Override by exporting AQ_DRM_DEVICES before login.
if [[ -z $WAYLAND_DISPLAY && -z $AQ_DRM_DEVICES ]]; then
    () {
        local card driver igpu="" dgpu=""
        for card in /sys/class/drm/card<->(N); do
            driver=${$(readlink -f $card/device/driver):t}
            case $driver in
                amdgpu|i915|xe) [[ -z $igpu && $(cat $card/device/boot_vga 2>/dev/null) == 1 ]] && igpu=/dev/dri/${card:t} ;;
                nvidia|nouveau) dgpu=/dev/dri/${card:t} ;;
            esac
        done
        [[ -n $igpu && -n $dgpu ]] || return
        export AQ_DRM_DEVICES="$igpu:$dgpu"
    }
fi
