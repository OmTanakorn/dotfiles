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

for category in "${categories[@]}"; do
    package_file="$REPO_DIR/packages/$category.txt"
    if [ ! -f "$package_file" ]; then
        printf 'Unknown package category: %s\n' "$category" >&2
        printf 'Available categories: core dev desktop\n' >&2
        exit 2
    fi

    while IFS= read -r package_name; do
        case "$package_name" in
            "" | \#*) continue ;;
        esac
        packages+=("$package_name")
    done <"$package_file"
done

if ((${#packages[@]} == 0)); then
    printf 'No packages selected.\n' >&2
    exit 2
fi

printf 'Installing %d packages from: %s\n' "${#packages[@]}" "${categories[*]}"
sudo pacman -S --needed "${packages[@]}"
