#!/usr/bin/env bash
# ==============================================================================
# Tanakorn's Dotfiles Installer & System Setup
# ==============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/dotfiles.sh
source "$DOTFILES_DIR/lib/dotfiles.sh"
BACKUP_DIR="$HOME/.config_backup_$(date +%Y%m%d_%H%M%S)_$$"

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
    echo "  -p, --packages [CAT..] Install packages (core desktop dev aur; all = core desktop dev)"
    echo "  -z, --zsh              Install Oh-My-Zsh and custom plugins"
    echo "  -d, --dev              Configure dev tools (Git Delta, zdiff3, pre-commit)"
    echo "  -s, --services         Enable system services (NetworkManager, Bluetooth, power profiles, Docker)"
    echo "  -b, --build            Compile Hyprland helper binaries (waybar-fix.so)"
    echo "  -a, --all              Full automated setup (Packages + Services + Zsh + Links + Build + Dev)"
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
        if [ "$(readlink -f "$dest" 2>/dev/null)" = "$(readlink -f "$src")" ]; then
            echo -e "${GREEN}[OK] Already linked: ${name}${NC}"
            return 0
        fi

        mkdir -p "$BACKUP_DIR"
        echo -e "${YELLOW}[Backup] Moving existing $dest to $BACKUP_DIR/${NC}"
        local backup="$BACKUP_DIR/files/${dest#"$HOME"/}"
        mkdir -p "$(dirname "$backup")"
        mv "$dest" "$backup"
    fi

    ln -sfn "$src" "$dest"
    echo -e "${GREEN}[Link] Linked ${name} -> $dest${NC}"
}

build_helpers() {
    echo -e "\n${CYAN}Building Hyprland helpers...${NC}"
    local waybar_c="$DOTFILES_DIR/.config/hypr/waybar-fix.c"
    local build_dir="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/build"
    local waybar_so="$build_dir/waybar-fix.so"
    mkdir -p "$build_dir"

    if [ -f "$waybar_c" ]; then
        if command -v gcc >/dev/null 2>&1; then
            gcc -shared -fPIC -o "$waybar_so.tmp" "$waybar_c" -ldl
            mv -f "$waybar_so.tmp" "$waybar_so"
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

# Enable the system services the desktop configs rely on. Each unit is skipped
# when its package is not installed, so this is safe on a partial install.
setup_services() {
    echo -e "\n${CYAN}Enabling system services...${NC}"
    if ! command -v systemctl >/dev/null 2>&1; then
        echo -e "${YELLOW}[Warn] systemctl not found; skipping services.${NC}"
        return 0
    fi

    local unit
    for unit in NetworkManager bluetooth power-profiles-daemon docker; do
        if systemctl cat "$unit.service" >/dev/null 2>&1; then
            if sudo systemctl enable --now "$unit.service"; then
                echo -e "${GREEN}[Service] Enabled ${unit}${NC}"
            else
                echo -e "${YELLOW}[Warn] Could not enable ${unit}${NC}"
            fi
        else
            echo -e "${YELLOW}[Skip] ${unit}.service is not installed${NC}"
        fi
    done

    if getent group docker >/dev/null 2>&1 && ! id -nG "$USER" | tr ' ' '\n' | grep -qx docker; then
        sudo usermod -aG docker "$USER"
        echo -e "${YELLOW}[Docker] Added ${USER} to the docker group; log out and back in to apply.${NC}"
    fi

    echo -e "${YELLOW}[Note] Choose a login method yourself: a display manager (e.g. sddm, greetd) or run 'Hyprland' from a TTY.${NC}"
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

    # Replace old whole-directory links before creating file links. Keeping
    # real directories lets applications write local state outside this repo.
    local kind source destination directory backup
    while IFS='|' read -r kind source destination; do
        [ "$kind" = config ] || continue
        [ -d "$DOTFILES_DIR/$source" ] || continue
        directory="$CONFIG_DIR/$destination"
        if [ -L "$directory" ]; then
            backup="$BACKUP_DIR/directory-links/${directory#"$HOME"/}"
            mkdir -p "$(dirname "$backup")"
            mv "$directory" "$backup"
            mkdir -p "$directory"
            # Preserve ignored local overrides and application state from the
            # old directory. Managed files are replaced by links below.
            [ ! -d "$backup" ] || cp -a "$backup/." "$directory/"
        fi
        mkdir -p "$directory"
    done <"$DOTFILES_DIR/links.manifest"

    "$DOTFILES_DIR/scripts/theme-switcher.sh" restore --no-reload
    while IFS='|' read -r source destination; do
        link_file "$source" "$destination" "${destination#"$HOME"/}"
    done < <(dotfiles_links)

    # 4. Per-machine layer
    link_host_layer

    # Keep file associations aligned with the desktop package selection.
    if command -v xdg-mime >/dev/null 2>&1; then
        if command -v nautilus >/dev/null 2>&1; then
            xdg-mime default org.gnome.Nautilus.desktop inode/directory
        fi
        if command -v papers >/dev/null 2>&1; then
            xdg-mime default org.gnome.Papers.desktop application/pdf
        fi
        if command -v imv >/dev/null 2>&1; then
            for mime in image/png image/jpeg image/jpg image/webp image/gif image/svg+xml image/bmp image/tiff image/avif image/heif image/jxl; do
                xdg-mime default imv-dir.desktop "$mime"
            done
        fi
    fi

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
            install_packages "$@"
            setup_services
            build_helpers
            setup_zsh_plugins
            sync_links
            setup_dev
            ;;
        -p | --packages | packages)
            install_packages "$@"
            ;;
        -s | --services | services)
            setup_services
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
