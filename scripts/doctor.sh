#!/usr/bin/env bash

set -uo pipefail

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
readonly SCRIPT_PATH
REPO_DIR="$(cd "$(dirname "$SCRIPT_PATH")/.." && pwd)"
readonly REPO_DIR

passes=0
warnings=0
failures=0

pass() {
    passes=$((passes + 1))
    printf '[OK]   %s\n' "$1"
}

warn() {
    warnings=$((warnings + 1))
    printf '[WARN] %s\n' "$1"
}

fail() {
    failures=$((failures + 1))
    printf '[FAIL] %s\n' "$1"
}

check_command() {
    local command_name="$1"
    local importance="${2:-required}"

    if command -v "$command_name" >/dev/null 2>&1; then
        pass "command: $command_name"
    elif [ "$importance" = "optional" ]; then
        warn "optional command missing: $command_name"
    else
        fail "required command missing: $command_name"
    fi
}

check_link() {
    local destination="$1"
    local expected="$2"

    if [ "$(readlink -f "$destination" 2>/dev/null)" = "$expected" ]; then
        pass "linked: $destination"
    else
        warn "not linked to dotfiles: $destination"
    fi
}

DOTFILES_DIR="$REPO_DIR"
# shellcheck source=lib/dotfiles.sh
source "$REPO_DIR/lib/dotfiles.sh"

host_id="$("$REPO_DIR/scripts/host-id")"

printf 'Dotfiles doctor: %s\n\n' "$REPO_DIR"

printf 'Core Commands:\n'
for command_name in git jq zsh starship hyprctl quickshell python3 kitty fuzzel mako grim slurp swappy wl-copy powerprofilesctl checkupdates xdg-user-dir; do
    check_command "$command_name"
done
check_command "${FILEMANAGER:-nautilus}"

printf '\nOptional / Developer Commands:\n'
for command_name in papers imv sushi brightnessctl hyprpicker wf-recorder atuin delta easyeffects lazygit luac mise node pre-commit shellcheck shfmt stylua tesseract uv watchexec yq xh dust difft grex tokei lazydocker; do
    check_command "$command_name" optional
done

printf '\nConfiguration Symlinks:\n'
while IFS='|' read -r source destination; do
    check_link "$destination" "$(readlink -f "$source")"
done < <(dotfiles_links)

printf '\nHost Layer (%s):\n' "$host_id"
if [ -d "$REPO_DIR/hosts/$host_id" ]; then
    pass "hosts/$host_id exists"
else
    fail "hosts/$host_id missing (cp -r hosts/_template hosts/$host_id)"
fi
check_link "$CONFIG_DIR/waybar/host.jsonc" "$REPO_DIR/hosts/$host_id/waybar.jsonc"
check_link "$CONFIG_DIR/kanshi/config" "$REPO_DIR/hosts/$host_id/kanshi"
check_link "$CONFIG_DIR/hypr/hosts" "$REPO_DIR/hosts"

printf '\nConfiguration Syntax:\n'
bash_ok=0
for bash_file in "$REPO_DIR/install.sh" "$REPO_DIR"/scripts/* "$REPO_DIR"/lib/*.sh "$REPO_DIR/shell/.bashrc"; do
    bash -n "$bash_file" || bash_ok=1
done
if [ "$bash_ok" -eq 0 ]; then
    pass "Bash syntax"
else
    fail "Bash syntax"
fi

if zsh -n "$REPO_DIR/shell/.zshrc"; then
    pass "Zsh syntax"
else
    fail "Zsh syntax"
fi

if python "$REPO_DIR/lib/config_check.py"; then
    pass "JSONC configuration and host workspace agreement"
else
    fail "JSONC configuration or host workspace agreement"
fi

if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v hyprctl >/dev/null 2>&1; then
    config_errors="$(hyprctl configerrors 2>/dev/null || true)"
    if [ -z "$config_errors" ]; then
        pass "Hyprland runtime config"
    else
        fail "Hyprland runtime config: $config_errors"
    fi
fi

if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        pass "Docker daemon"
    else
        warn "Docker is installed but the daemon is unavailable"
    fi
fi

if command -v delta >/dev/null 2>&1; then
    if [ "$(git config --global --get core.pager 2>/dev/null)" = "delta" ]; then
        pass "Git Delta pager"
    else
        warn "Delta is installed but Git is not configured; run setup-dev-tools"
    fi
fi

# These portals provide screen sharing to browsers and desktop applications.
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ] && command -v systemctl >/dev/null 2>&1; then
    if systemctl --user is-active --quiet xdg-desktop-portal-hyprland.service; then
        pass "Hyprland screen-sharing portal"
    else
        warn "Hyprland screen-sharing portal is inactive or failed"
    fi
fi

printf '\nSummary: %d passed, %d warnings, %d failures\n' "$passes" "$warnings" "$failures"
if ((failures > 0)); then
    exit 1
fi
