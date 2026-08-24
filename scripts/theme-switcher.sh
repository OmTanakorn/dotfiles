#!/usr/bin/env bash
# ==============================================================================
# Tanakorn's Dynamic Theme Switcher: Rumda Dark ⇄ Rumda Light (Rainy Palette)
# ==============================================================================

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STATE_FILE="$HOME/.config/current_theme"

# Current state or default to dark
CURRENT_THEME="dark"
if [ -f "$STATE_FILE" ]; then
    CURRENT_THEME="$(cat "$STATE_FILE" | tr -d '[:space:]')"
fi

ACTION="${1:-toggle}"

case "$ACTION" in
    light)
        TARGET="light"
        ;;
    dark)
        TARGET="dark"
        ;;
    toggle)
        if [ "$CURRENT_THEME" = "light" ]; then
            TARGET="dark"
        else
            TARGET="light"
        fi
        ;;
    status)
        echo "Current theme: $CURRENT_THEME"
        exit 0
        ;;
    *)
        echo "Usage: $0 {dark|light|toggle|status}"
        exit 1
        ;;
esac

echo "Applying $TARGET theme..."

# 1. Kitty Terminal Theme
if [ -f "$DOTFILES_DIR/.config/kitty/themes/rumda-$TARGET.conf" ]; then
    cp "$DOTFILES_DIR/.config/kitty/themes/rumda-$TARGET.conf" "$DOTFILES_DIR/.config/kitty/current-theme.conf"
    # Live reload Kitty
    pkill -SIGUSR1 kitty 2>/dev/null || true
fi

# 2. Waybar Theme
if [ -f "$DOTFILES_DIR/.config/waybar/themes/style-$TARGET.css" ]; then
    cp "$DOTFILES_DIR/.config/waybar/themes/style-$TARGET.css" "$DOTFILES_DIR/.config/waybar/style.css"
    # Live reload Waybar
    if pgrep -x waybar >/dev/null 2>&1; then
        pkill -x waybar || true
        sleep 0.2
        nohup waybar </dev/null >/dev/null 2>&1 &
    fi
fi

# 3. Rofi Theme
if [ -f "$DOTFILES_DIR/.config/rofi/themes/rumda-$TARGET.rasi" ]; then
    ln -sfn "themes/rumda-$TARGET.rasi" "$DOTFILES_DIR/.config/rofi/colors.rasi"
fi

# 4. Fuzzel Launcher Theme
if [ -f "$DOTFILES_DIR/.config/fuzzel/themes/fuzzel-$TARGET.ini" ]; then
    cp "$DOTFILES_DIR/.config/fuzzel/themes/fuzzel-$TARGET.ini" "$DOTFILES_DIR/.config/fuzzel/fuzzel.ini"
fi

# 5. Mako Notification Daemon Theme
if [ -f "$DOTFILES_DIR/.config/mako/themes/config-$TARGET" ]; then
    cp "$DOTFILES_DIR/.config/mako/themes/config-$TARGET" "$DOTFILES_DIR/.config/mako/config"
    makoctl reload </dev/null >/dev/null 2>&1 || true
fi

# 6. Btop Resource Monitor Theme
if [ -f "$DOTFILES_DIR/.config/btop/btop.conf" ]; then
    sed -i "s/color_theme = .*/color_theme = \"rainy-$TARGET\"/" "$DOTFILES_DIR/.config/btop/btop.conf"
fi

# 7. Nwg-drawer Theme
if [ -f "$DOTFILES_DIR/.config/nwg-drawer/themes/drawer-$TARGET.css" ]; then
    cp "$DOTFILES_DIR/.config/nwg-drawer/themes/drawer-$TARGET.css" "$DOTFILES_DIR/.config/nwg-drawer/drawer.css"
fi

# 8. Starship Shell Prompt Theme
if [ -f "$DOTFILES_DIR/.config/starship-themes/starship-$TARGET.toml" ]; then
    cp "$DOTFILES_DIR/.config/starship-themes/starship-$TARGET.toml" "$DOTFILES_DIR/.config/starship.toml"
fi

# 9. Hyprland Border Colors (Live + Config update)
HYPR_CONF="$DOTFILES_DIR/.config/hypr/hyprland.lua"
if [ "$TARGET" = "light" ]; then
    hyprctl keyword general:col.active_border "rgba(8E86C6ff) rgba(6E64A6ff) 45deg" </dev/null >/dev/null 2>&1 || true
    hyprctl keyword general:col.inactive_border "rgba(C8B9ACff)" </dev/null >/dev/null 2>&1 || true
    if [ -f "$HYPR_CONF" ]; then
        sed -i 's/active_border   = { colors = {.*}, angle = 45 }/active_border   = { colors = {"rgba(8E86C6ff)", "rgba(6E64A6ff)"}, angle = 45 }/' "$HYPR_CONF"
        sed -i 's/inactive_border = "rgba(.*)"/inactive_border = "rgba(C8B9ACff)"/' "$HYPR_CONF"
    fi
else
    hyprctl keyword general:col.active_border "rgba(9890D0ff) rgba(817BBEff) 45deg" </dev/null >/dev/null 2>&1 || true
    hyprctl keyword general:col.inactive_border "rgba(423E63ff)" </dev/null >/dev/null 2>&1 || true
    if [ -f "$HYPR_CONF" ]; then
        sed -i 's/active_border   = { colors = {.*}, angle = 45 }/active_border   = { colors = {"rgba(9890D0ff)", "rgba(817BBEff)"}, angle = 45 }/' "$HYPR_CONF"
        sed -i 's/inactive_border = "rgba(.*)"/inactive_border = "rgba(423E63ff)"/' "$HYPR_CONF"
    fi
fi

# 10. System-Wide Color Scheme (XDG Portal, GTK 3/4, Browsers, VSCode, Electron)
if [ "$TARGET" = "light" ]; then
    # FreeDesktop & GNOME Portal (Broadcasts to Firefox, Chrome, Brave, VSCode, Discord, etc.)
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-light' </dev/null >/dev/null 2>&1 || true
    dconf write /org/gnome/desktop/interface/color-scheme "'prefer-light'" </dev/null >/dev/null 2>&1 || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita' </dev/null >/dev/null 2>&1 || true

    # GTK 3 & GTK 4 Palettes & Settings
    if [ -f "$DOTFILES_DIR/.config/gtk-3.0/themes/gtk-light.css" ]; then
        echo '@import "themes/gtk-light.css";' > "$DOTFILES_DIR/.config/gtk-3.0/gtk.css"
        echo '@import "../gtk-3.0/themes/gtk-light.css";' > "$DOTFILES_DIR/.config/gtk-4.0/gtk.css"
    fi
    if [ -f "$DOTFILES_DIR/.config/gtk-3.0/settings.ini" ]; then
        sed -i 's/gtk-application-prefer-dark-theme = .*/gtk-application-prefer-dark-theme = 0/' "$DOTFILES_DIR/.config/gtk-3.0/settings.ini"
        sed -i 's/gtk-theme-name = .*/gtk-theme-name = Adwaita/' "$DOTFILES_DIR/.config/gtk-3.0/settings.ini"
    fi
else
    # FreeDesktop & GNOME Portal
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark' </dev/null >/dev/null 2>&1 || true
    dconf write /org/gnome/desktop/interface/color-scheme "'prefer-dark'" </dev/null >/dev/null 2>&1 || true
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita-dark' </dev/null >/dev/null 2>&1 || true

    # GTK 3 & GTK 4 Palettes & Settings
    if [ -f "$DOTFILES_DIR/.config/gtk-3.0/themes/gtk-dark.css" ]; then
        echo '@import "themes/gtk-dark.css";' > "$DOTFILES_DIR/.config/gtk-3.0/gtk.css"
        echo '@import "../gtk-3.0/themes/gtk-dark.css";' > "$DOTFILES_DIR/.config/gtk-4.0/gtk.css"
    fi
    if [ -f "$DOTFILES_DIR/.config/gtk-3.0/settings.ini" ]; then
        sed -i 's/gtk-application-prefer-dark-theme = .*/gtk-application-prefer-dark-theme = 1/' "$DOTFILES_DIR/.config/gtk-3.0/settings.ini"
        sed -i 's/gtk-theme-name = .*/gtk-theme-name = Adwaita-dark/' "$DOTFILES_DIR/.config/gtk-3.0/settings.ini"
    fi
fi

# 11. Save current state
echo "$TARGET" > "$STATE_FILE"

# 12. Send notification
notify-send "🎨 Theme Switcher" "Switched to ${TARGET^^} Theme (System & Apps updated)" -u low -a "Theme Switcher" </dev/null >/dev/null 2>&1 || true

echo "✓ Theme switched to $TARGET successfully!"
