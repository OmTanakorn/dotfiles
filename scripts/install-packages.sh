#!/usr/bin/env bash

set -euo pipefail

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
readonly SCRIPT_PATH
REPO_DIR="$(cd "$(dirname "$SCRIPT_PATH")/.." && pwd)"
readonly REPO_DIR

if (($# == 0)); then
    categories=(core dev desktop)
elif [ "$#" -eq 1 ] && [ "$1" = all ]; then
    categories=(core dev desktop)
else
    categories=("$@")
fi
packages=()
aur_packages=()

for category in "${categories[@]}"; do
    package_file="$REPO_DIR/packages/$category.txt"
    if [ ! -f "$package_file" ]; then
        printf 'Unknown package category: %s\n' "$category" >&2
        printf 'Available categories: core dev desktop aur\n' >&2
        exit 2
    fi

    while IFS= read -r package_name; do
        case "$package_name" in
            "" | \#*) continue ;;
        esac
        if [ "$category" = aur ]; then
            aur_packages+=("$package_name")
        else
            packages+=("$package_name")
        fi
    done <"$package_file"
done

if ((${#packages[@]} == 0 && ${#aur_packages[@]} == 0)); then
    printf 'No packages selected.\n' >&2
    exit 2
fi

if ((${#aur_packages[@]} > 0)); then
    if command -v yay >/dev/null 2>&1; then
        aur_helper=yay
    elif command -v paru >/dev/null 2>&1; then
        aur_helper=paru
    else
        printf 'The aur category requires yay or paru. Install an AUR helper first.\n' >&2
        exit 127
    fi
fi

if ((${#packages[@]} > 0)); then
    printf 'Installing %d repository packages from: %s\n' "${#packages[@]}" "${categories[*]}"
    sudo pacman -S --needed "${packages[@]}"
fi

if ((${#aur_packages[@]} > 0)); then
    printf 'Installing %d AUR packages with %s\n' "${#aur_packages[@]}" "$aur_helper"
    "$aur_helper" -S --needed "${aur_packages[@]}"
fi
