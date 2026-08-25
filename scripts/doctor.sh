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

printf 'Dotfiles doctor: %s\n\n' "$REPO_DIR"

for command_name in git jq zsh fish starship hyprctl waybar kitty; do
    check_command "$command_name"
done

for command_name in atuin delta lazygit luac mise pre-commit shellcheck shfmt stylua watchexec yq; do
    check_command "$command_name" optional
done

printf '\nSymlinks\n'
check_link "$HOME/.config/hypr" "$REPO_DIR/.config/hypr"
check_link "$HOME/.config/waybar" "$REPO_DIR/.config/waybar"
check_link "$HOME/.config/zed" "$REPO_DIR/.config/zed"
check_link "$HOME/.config/atuin" "$REPO_DIR/.config/atuin"
check_link "$HOME/.zshrc" "$REPO_DIR/shell/.zshrc"

printf '\nConfiguration\n'
if bash -n "$REPO_DIR/install.sh" "$REPO_DIR"/scripts/*.sh "$REPO_DIR/scripts/ocr-snip"; then
    pass "Bash syntax"
else
    fail "Bash syntax"
fi

if zsh -n "$REPO_DIR/shell/.zshrc"; then
    pass "Zsh syntax"
else
    fail "Zsh syntax"
fi

if fish -n "$REPO_DIR/.config/fish/config.fish"; then
    pass "Fish syntax"
else
    fail "Fish syntax"
fi

if jq empty "$REPO_DIR/.config/waybar/config.jsonc" "$REPO_DIR/.config/zed/settings.json" "$REPO_DIR/.config/zed/tasks.json"; then
    pass "JSON configuration"
else
    fail "JSON configuration"
fi

if command -v hyprctl >/dev/null 2>&1; then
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

printf '\nSummary: %d passed, %d warnings, %d failures\n' "$passes" "$warnings" "$failures"
if ((failures > 0)); then
    exit 1
fi
