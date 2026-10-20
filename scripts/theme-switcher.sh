#!/usr/bin/env bash
# Render active themes outside the checkout; only theme sources live in Git.
set -euo pipefail
SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
DOTFILES_DIR="$(cd "$(dirname "$SCRIPT_PATH")/.." && pwd)"
# shellcheck source=lib/dotfiles.sh
source "$DOTFILES_DIR/lib/dotfiles.sh"
STATE_FILE="$THEME_DIR/current"
LEGACY_STATE="$CONFIG_DIR/current_theme"
mkdir -p "$THEME_DIR"
exec 9>"$THEME_DIR/lock"
flock 9

CURRENT_THEME=dark
if [ -r "$STATE_FILE" ]; then
    CURRENT_THEME="$(cat "$STATE_FILE")"
elif [ -r "$LEGACY_STATE" ]; then
    CURRENT_THEME="$(tr -d '[:space:]' <"$LEGACY_STATE")"
fi
case "$CURRENT_THEME" in dark | light) ;; *) CURRENT_THEME=dark ;; esac
case "${1:-toggle}" in
    dark | light) TARGET="$1" ;;
    toggle) [ "$CURRENT_THEME" = light ] && TARGET=dark || TARGET=light ;;
    restore) TARGET="$CURRENT_THEME" ;;
    status)
        printf 'Current theme: %s\n' "$CURRENT_THEME"
        exit 0
        ;;
    *)
        echo "Usage: theme-switcher {dark|light|toggle|restore|status} [--no-reload]" >&2
        exit 2
        ;;
esac
[ $# -le 2 ] && { [ $# -lt 2 ] || [ "$2" = --no-reload ]; } || exit 2
# Atomic replacement keeps readers from seeing partial config files.
activate_file() {
    local source="$1" destination="$THEME_DIR/$2"
    mkdir -p "$(dirname "$destination")"
    cp "$source" "$destination.tmp"
    mv -f "$destination.tmp" "$destination"
}
activate_file "$DOTFILES_DIR/.config/kitty/themes/rumda-$TARGET.conf" kitty/current-theme.conf
activate_file "$DOTFILES_DIR/.config/waybar/themes/style-$TARGET.css" waybar/style.css
activate_file "$DOTFILES_DIR/.config/fuzzel/themes/fuzzel-$TARGET.ini" fuzzel/fuzzel.ini
activate_file "$DOTFILES_DIR/.config/mako/themes/config-$TARGET" mako/config
activate_file "$DOTFILES_DIR/.config/starship-themes/starship-$TARGET.toml" starship.toml
# Btop writes preferences on exit. Preserve them while changing only its theme.
if [ ! -f "$THEME_DIR/btop/btop.conf" ]; then
    btop_seed="$DOTFILES_DIR/.config/btop/btop.conf"
    [ ! -f "$CONFIG_DIR/btop/btop.conf" ] || btop_seed="$CONFIG_DIR/btop/btop.conf"
    activate_file "$btop_seed" btop/btop.conf
fi
sed "s/color_theme = .*/color_theme = \"rainy-$TARGET\"/" "$THEME_DIR/btop/btop.conf" >"$THEME_DIR/btop/btop.conf.tmp"
mv -f "$THEME_DIR/btop/btop.conf.tmp" "$THEME_DIR/btop/btop.conf"
for gtk in gtk-3.0 gtk-4.0; do
    mkdir -p "$THEME_DIR/$gtk"
    printf '@import url("%s");\n' "$CONFIG_DIR/gtk-3.0/themes/gtk-$TARGET.css" >"$THEME_DIR/$gtk/gtk.css.tmp"
    mv -f "$THEME_DIR/$gtk/gtk.css.tmp" "$THEME_DIR/$gtk/gtk.css"
done
printf '%s\n' "$TARGET" >"$STATE_FILE.tmp"
mv -f "$STATE_FILE.tmp" "$STATE_FILE"

if [ "${2:-}" != --no-reload ]; then
    pkill -SIGUSR1 -x kitty 2>/dev/null || true
    # Quickshell reads the active theme from the shared status stream.
    makoctl reload >/dev/null 2>&1 || true
    if [ "$TARGET" = light ]; then
        active="rgba(8E86C6ff) rgba(6E64A6ff) 45deg"
        inactive="rgba(C8B9ACff)"
        gtk_theme=Adwaita
    else
        active="rgba(9890D0ff) rgba(817BBEff) 45deg"
        inactive="rgba(423E63ff)"
        gtk_theme=Adwaita-dark
    fi
    hyprctl keyword general:col.active_border "$active" >/dev/null 2>&1 || true
    hyprctl keyword general:col.inactive_border "$inactive" >/dev/null 2>&1 || true
    gsettings set org.gnome.desktop.interface color-scheme "prefer-$TARGET" >/dev/null 2>&1 || true
    gsettings set org.gnome.desktop.interface gtk-theme "$gtk_theme" >/dev/null 2>&1 || true
    notify-send "Theme" "Switched to $TARGET" -u low >/dev/null 2>&1 || true
fi
printf 'Theme: %s\n' "$TARGET"
