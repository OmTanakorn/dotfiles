#!/usr/bin/env bash
# ==============================================================================
# Tanakorn's Dotfiles Installer & System Setup
# ==============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config_backup_$(date +%Y%m%d_%H%M%S)"

# Colors
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
CYAN="\033[0;36m"
RED="\033[0;31m"
BOLD="\033[1m"
NC="\033[0m"

print_banner() {
    echo -e "${CYAN}"
    echo "============================================================"
    echo "          Tanakorn's Dotfiles Setup & Installer"
    echo "============================================================"
    echo -e "${NC}"
}

show_help() {
    print_banner
    echo -e "${BOLD}Usage:${NC} ./install.sh [--host ID] [OPTION]"
    echo ""
    echo -e "${BOLD}Options:${NC}"
    echo "  -l, --link             Symlink all configs and helper scripts (Default)"
    echo "  -p, --packages [CAT..] Install packages (Categories: core desktop dev, or all)"
    echo "  -z, --zsh              Install Oh-My-Zsh and custom plugins"
    echo "  -d, --dev              Configure dev tools (Git Delta, zdiff3, pre-commit)"
    echo "  -b, --build            Compile Hyprland helper binaries (waybar-fix.so)"
    echo "  -a, --all              Full automated setup (Packages + Zsh + Links + Build + Dev)"
    echo "  -H, --host ID          Pin this machine's host layer, then run the rest"
    echo "  -h, --help             Show this help message"
    echo ""
}

link_file() {
    local src="$1"
    local dest="$2"
    local name="$3"

    if [ ! -e "$src" ]; then
        echo -e "${RED}[!] Source not found: $src${NC}"
        return 1
    fi

    # Ensure parent dir exists
    mkdir -p "$(dirname "$dest")"

    # If dest exists and is not already the right symlink, back it up
    if [ -e "$dest" ] || [ -L "$dest" ]; then
        if [ "$(readlink -f "$dest" 2>/dev/null)" = "$src" ]; then
            echo -e "${GREEN}[OK] Already linked: ${name}${NC}"
            return 0
        fi

        mkdir -p "$BACKUP_DIR"
        echo -e "${YELLOW}[Backup] Moving existing $dest to $BACKUP_DIR/${NC}"
        mv "$dest" "$BACKUP_DIR/"
    fi

    ln -sfn "$src" "$dest"
    echo -e "${GREEN}[Link] Linked ${name} -> $dest${NC}"
}

build_helpers() {
    echo -e "\n${CYAN}Building Hyprland helpers...${NC}"
    local waybar_c="$DOTFILES_DIR/.config/hypr/waybar-fix.c"
    local waybar_so="$DOTFILES_DIR/.config/hypr/waybar-fix.so"

    if [ -f "$waybar_c" ]; then
        if command -v gcc >/dev/null 2>&1; then
            gcc -shared -fPIC -o "$waybar_so" "$waybar_c" -ldl
            echo -e "${GREEN}[Build] Compiled waybar-fix.so successfully.${NC}"
        elif [ ! -f "$waybar_so" ]; then
            echo -e "${YELLOW}[Warn] gcc not found; cannot compile waybar-fix.so.${NC}"
        fi
    fi
}

setup_zsh_plugins() {
    echo -e "\n${CYAN}Setting up Oh-My-Zsh and plugins...${NC}"

    if [ ! -d "$HOME/.oh-my-zsh" ]; then
        echo -e "${YELLOW}[Zsh] Installing Oh-My-Zsh...${NC}"
        git clone https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh" --depth=1 || true
    else
        echo -e "${GREEN}[OK] Oh-My-Zsh is already installed.${NC}"
    fi

    local zsh_custom="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"
    mkdir -p "$zsh_custom/plugins"

    if [ ! -d "$zsh_custom/plugins/zsh-autosuggestions" ]; then
        echo -e "${YELLOW}[Zsh] Installing zsh-autosuggestions...${NC}"
        git clone https://github.com/zsh-users/zsh-autosuggestions "$zsh_custom/plugins/zsh-autosuggestions" --depth=1 || true
    fi

    if [ ! -d "$zsh_custom/plugins/zsh-syntax-highlighting" ]; then
        echo -e "${YELLOW}[Zsh] Installing zsh-syntax-highlighting...${NC}"
        git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$zsh_custom/plugins/zsh-syntax-highlighting" --depth=1 || true
    fi
}

install_packages() {
    local cats=("$@")
    echo -e "\n${CYAN}Installing system packages...${NC}"
    if [ -x "$DOTFILES_DIR/scripts/install-packages.sh" ]; then
        "$DOTFILES_DIR/scripts/install-packages.sh" "${cats[@]}"
    else
        bash "$DOTFILES_DIR/scripts/install-packages.sh" "${cats[@]}"
    fi
}

setup_dev() {
    echo -e "\n${CYAN}Configuring developer environment...${NC}"
    if [ -x "$DOTFILES_DIR/scripts/setup-dev-tools.sh" ]; then
        "$DOTFILES_DIR/scripts/setup-dev-tools.sh"
    else
        bash "$DOTFILES_DIR/scripts/setup-dev-tools.sh"
    fi
}

resolve_host() {
    if [ -n "${HOST_ID_OVERRIDE:-}" ]; then
        printf '%s' "$HOST_ID_OVERRIDE"
        return
    fi
    "$DOTFILES_DIR/scripts/host-id"
}

# Link the per-machine layer. Everything tied to one physical laptop -- panel
# modes, sensor paths, monitor layout -- lives in hosts/<id>/ so that both
# machines can track the same branch without conflicting. See hosts/README.md.
link_host_layer() {
    local host
    host="$(resolve_host)"
    local host_dir="$DOTFILES_DIR/hosts/$host"

    echo -e "\n${CYAN}Host layer: ${BOLD}${host}${NC}"

    if [ ! -d "$host_dir" ]; then
        echo -e "${YELLOW}[Host] No layer at hosts/${host}. Creating one from the template.${NC}"
        cp -r "$DOTFILES_DIR/hosts/_template" "$host_dir"
        echo -e "${YELLOW}[Host] Edit hosts/${host}/ before relying on it (see hosts/README.md).${NC}"
    fi

    # Waybar cannot expand a variable inside "include", so the shared config
    # points at a fixed path and we aim that path at the right layer here.
    link_file "$host_dir/waybar.jsonc" "$CONFIG_DIR/waybar/host.jsonc" "Waybar host layer"

    if [ -L "$CONFIG_DIR/kanshi" ] && [ ! -d "$CONFIG_DIR/kanshi" ]; then
        rm -f "$CONFIG_DIR/kanshi"
    fi
    mkdir -p "$CONFIG_DIR/kanshi"
    link_file "$host_dir/kanshi" "$CONFIG_DIR/kanshi/config" "Kanshi host layer"

    # hosts/<id>/hypr.lua needs no link: .config/hypr/hosts is a relative
    # symlink into hosts/, and hyprland.lua resolves the id at load time.
}

sync_links() {
    echo -e "\n${CYAN}Syncing configs to ~/.config and home directory...${NC}\n"

    # 1. Config directories
    link_file "$DOTFILES_DIR/.config/hypr" "$CONFIG_DIR/hypr" "Hyprland"
    link_file "$DOTFILES_DIR/.config/waybar" "$CONFIG_DIR/waybar" "Waybar"
    link_file "$DOTFILES_DIR/.config/kitty" "$CONFIG_DIR/kitty" "Kitty"
    link_file "$DOTFILES_DIR/.config/rofi" "$CONFIG_DIR/rofi" "Rofi"
    link_file "$DOTFILES_DIR/.config/fuzzel" "$CONFIG_DIR/fuzzel" "Fuzzel"
    link_file "$DOTFILES_DIR/.config/mako" "$CONFIG_DIR/mako" "Mako"
    link_file "$DOTFILES_DIR/.config/btop" "$CONFIG_DIR/btop" "Btop"
    link_file "$DOTFILES_DIR/.config/waypaper" "$CONFIG_DIR/waypaper" "Waypaper"
    link_file "$DOTFILES_DIR/.config/nwg-drawer" "$CONFIG_DIR/nwg-drawer" "Nwg-drawer"
    link_file "$DOTFILES_DIR/.config/gtk-3.0" "$CONFIG_DIR/gtk-3.0" "GTK-3.0"
    link_file "$DOTFILES_DIR/.config/gtk-4.0" "$CONFIG_DIR/gtk-4.0" "GTK-4.0"
    link_file "$DOTFILES_DIR/.config/fish" "$CONFIG_DIR/fish" "Fish"
    link_file "$DOTFILES_DIR/.config/zed" "$CONFIG_DIR/zed" "Zed"
    link_file "$DOTFILES_DIR/.config/atuin" "$CONFIG_DIR/atuin" "Atuin"
    link_file "$DOTFILES_DIR/.config/quickshell" "$CONFIG_DIR/quickshell" "Quickshell"
    link_file "$DOTFILES_DIR/.config/easyeffects" "$CONFIG_DIR/easyeffects" "EasyEffects"
    link_file "$DOTFILES_DIR/.config/fontconfig" "$CONFIG_DIR/fontconfig" "Fontconfig"

    if [ -f "$DOTFILES_DIR/.config/starship.toml" ]; then
        link_file "$DOTFILES_DIR/.config/starship.toml" "$CONFIG_DIR/starship.toml" "Starship"
    fi

    # 2. Shell RC files
    link_file "$DOTFILES_DIR/shell/.zshrc" "$HOME/.zshrc" "Zsh RC"
    link_file "$DOTFILES_DIR/shell/.zprofile" "$HOME/.zprofile" "Zsh Profile"
    link_file "$DOTFILES_DIR/shell/.bashrc" "$HOME/.bashrc" "Bash RC"

    # 3. User scripts
    mkdir -p "$HOME/.local/bin"
    link_file "$DOTFILES_DIR/scripts/audio-switch" "$HOME/.local/bin/audio-switch" "Audio output switcher"
    link_file "$DOTFILES_DIR/scripts/battery-saver" "$HOME/.local/bin/battery-saver" "Battery saver controller"
    link_file "$DOTFILES_DIR/scripts/dashboard" "$HOME/.local/bin/dashboard" "Quick settings dashboard (Quickshell)"
    link_file "$DOTFILES_DIR/scripts/doctor.sh" "$HOME/.local/bin/dotfiles-doctor" "Dotfiles doctor"
    link_file "$DOTFILES_DIR/scripts/hotkey-cheatsheet" "$HOME/.local/bin/hotkey-cheatsheet" "Hotkeys cheat sheet"
    link_file "$DOTFILES_DIR/scripts/host-id" "$HOME/.local/bin/dotfiles-host-id" "Host id resolver"
    link_file "$DOTFILES_DIR/scripts/install-packages.sh" "$HOME/.local/bin/install-dotfiles-packages" "Package installer"
    link_file "$DOTFILES_DIR/scripts/mise-project-init" "$HOME/.local/bin/mise-project-init" "Mise project initializer"
    link_file "$DOTFILES_DIR/scripts/network-menu" "$HOME/.local/bin/network-menu" "Network menu (Fuzzel)"
    link_file "$DOTFILES_DIR/scripts/ocr-snip" "$HOME/.local/bin/ocr-snip" "OCR screenshot helper"
    link_file "$DOTFILES_DIR/scripts/powermenu" "$HOME/.local/bin/powermenu" "Power menu (Fuzzel)"
    link_file "$DOTFILES_DIR/scripts/setup-dev-tools.sh" "$HOME/.local/bin/setup-dev-tools" "Developer tool setup"
    link_file "$DOTFILES_DIR/scripts/smart-snip" "$HOME/.local/bin/smart-snip" "Smart screenshot snip"
    link_file "$DOTFILES_DIR/scripts/theme-switcher.sh" "$HOME/.local/bin/theme-switcher" "Theme switcher"
    link_file "$DOTFILES_DIR/scripts/waybar" "$HOME/.local/bin/waybar" "Waybar watchdog wrapper"
    link_file "$DOTFILES_DIR/scripts/waybar-fan" "$HOME/.local/bin/waybar-fan" "Power profile & fan controller"

    # 4. Per-machine layer
    link_host_layer

    # Optional checks
    if [ -d "$BACKUP_DIR" ]; then
        echo -e "\n${YELLOW}Existing configs were backed up to: ${BACKUP_DIR}${NC}"
    fi
}

main() {
    print_banner

    # --host pins the per-machine layer before anything else runs, so a fresh
    # clone can name itself in the same command that links the configs.
    if [ "${1:-}" = "--host" ] || [ "${1:-}" = "-H" ]; then
        [ $# -ge 2 ] || {
            echo -e "${RED}--host needs an id${NC}"
            exit 1
        }
        HOST_ID_OVERRIDE="$2"
        "$DOTFILES_DIR/scripts/host-id" --pin "$HOST_ID_OVERRIDE"
        shift 2
    fi

    local action="${1:-link}"
    shift || true

    case "$action" in
        -h | --help | help)
            show_help
            exit 0
            ;;
        -a | --all | all)
            build_helpers
            install_packages "$@"
            setup_zsh_plugins
            sync_links
            setup_dev
            ;;
        -p | --packages | packages)
            install_packages "$@"
            ;;
        -z | --zsh | zsh)
            setup_zsh_plugins
            ;;
        -b | --build | build)
            build_helpers
            ;;
        -d | --dev | dev)
            setup_dev
            ;;
        -l | --link | link | "")
            build_helpers
            sync_links
            ;;
        *)
            echo -e "${RED}Unknown option: $action${NC}\n"
            show_help
            exit 1
            ;;
    esac

    echo -e "\n${GREEN}============================================================${NC}"
    echo -e "${GREEN} Setup completed successfully!                             ${NC}"
    echo -e "${GREEN}============================================================${NC}"
}

main "$@"
