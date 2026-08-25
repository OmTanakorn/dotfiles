#!/usr/bin/env bash
# ==============================================================================
# Tanakorn's Dotfiles Installer & Symlink Manager
# ==============================================================================

set -e

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$HOME/.config"
BACKUP_DIR="$HOME/.config_backup_$(date +%Y%m%d_%H%M%S)"

# Colors
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
CYAN="\033[0;36m"
RED="\033[0;31m"
NC="\033[0m"

echo -e "${CYAN}"
echo "============================================================"
echo "          Tanakorn's Dotfiles Setup & Sync"
echo "============================================================"
echo -e "${NC}"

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

echo -e "${CYAN}Syncing configs to ~/.config and home directory...${NC}\n"

# 1. Config directories
link_file "$DOTFILES_DIR/.config/hypr" "$CONFIG_DIR/hypr" "Hyprland"
link_file "$DOTFILES_DIR/.config/waybar" "$CONFIG_DIR/waybar" "Waybar"
link_file "$DOTFILES_DIR/.config/kitty" "$CONFIG_DIR/kitty" "Kitty"
link_file "$DOTFILES_DIR/.config/rofi" "$CONFIG_DIR/rofi" "Rofi"
link_file "$DOTFILES_DIR/.config/fuzzel" "$CONFIG_DIR/fuzzel" "Fuzzel"
link_file "$DOTFILES_DIR/.config/mako" "$CONFIG_DIR/mako" "Mako"
link_file "$DOTFILES_DIR/.config/btop" "$CONFIG_DIR/btop" "Btop"
link_file "$DOTFILES_DIR/.config/kanshi" "$CONFIG_DIR/kanshi" "Kanshi"
link_file "$DOTFILES_DIR/.config/waypaper" "$CONFIG_DIR/waypaper" "Waypaper"
link_file "$DOTFILES_DIR/.config/nwg-drawer" "$CONFIG_DIR/nwg-drawer" "Nwg-drawer"
link_file "$DOTFILES_DIR/.config/gtk-3.0" "$CONFIG_DIR/gtk-3.0" "GTK-3.0"
link_file "$DOTFILES_DIR/.config/gtk-4.0" "$CONFIG_DIR/gtk-4.0" "GTK-4.0"
link_file "$DOTFILES_DIR/.config/fish" "$CONFIG_DIR/fish" "Fish"
link_file "$DOTFILES_DIR/.config/zed" "$CONFIG_DIR/zed" "Zed"
link_file "$DOTFILES_DIR/.config/atuin" "$CONFIG_DIR/atuin" "Atuin"

if [ -f "$DOTFILES_DIR/.config/starship.toml" ]; then
    link_file "$DOTFILES_DIR/.config/starship.toml" "$CONFIG_DIR/starship.toml" "Starship"
fi

# 2. Shell RC files
link_file "$DOTFILES_DIR/shell/.zshrc" "$HOME/.zshrc" "Zsh RC"
link_file "$DOTFILES_DIR/shell/.bashrc" "$HOME/.bashrc" "Bash RC"

# 3. User scripts
mkdir -p "$HOME/.local/bin"
link_file "$DOTFILES_DIR/scripts/ocr-snip" "$HOME/.local/bin/ocr-snip" "OCR screenshot helper"
link_file "$DOTFILES_DIR/scripts/theme-switcher.sh" "$HOME/.local/bin/theme-switcher" "Theme switcher"
link_file "$DOTFILES_DIR/scripts/doctor.sh" "$HOME/.local/bin/dotfiles-doctor" "Dotfiles doctor"
link_file "$DOTFILES_DIR/scripts/install-packages.sh" "$HOME/.local/bin/install-dotfiles-packages" "Package installer"
link_file "$DOTFILES_DIR/scripts/setup-dev-tools.sh" "$HOME/.local/bin/setup-dev-tools" "Developer tool setup"

echo ""
if ! command -v tesseract >/dev/null 2>&1; then
    echo -e "${YELLOW}[Optional] OCR dependencies are missing.${NC}"
    echo "  Install them with: sudo pacman -S --needed tesseract tesseract-data-eng tesseract-data-tha"
    echo ""
fi

missing_dev_tools=()
for command_name in atuin delta mise pre-commit shellcheck shfmt stylua watchexec; do
    if ! command -v "$command_name" >/dev/null 2>&1; then
        missing_dev_tools+=("$command_name")
    fi
done
if ((${#missing_dev_tools[@]} > 0)); then
    echo -e "${YELLOW}[Optional] Developer tools are missing: ${missing_dev_tools[*]}${NC}"
    echo "  Install them with: install-dotfiles-packages dev"
    echo ""
fi

if [ -d "$BACKUP_DIR" ]; then
    echo -e "${YELLOW}Existing configs were backed up to: ${BACKUP_DIR}${NC}"
fi

echo -e "${GREEN}============================================================${NC}"
echo -e "${GREEN} All dotfiles successfully linked & ready to customize!    ${NC}"
echo -e "${GREEN}============================================================${NC}"
