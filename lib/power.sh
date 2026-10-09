#!/usr/bin/env bash
# The power module reads hardware state and verifies every profile change.
# DOTFILES_SYS_ROOT is a private seam for tests with a synthetic sysfs tree.
POWER_SYS_ROOT="${DOTFILES_SYS_ROOT:-/sys}"
power_get() {
    local profile
    if command -v powerprofilesctl >/dev/null 2>&1 && profile="$(powerprofilesctl get 2>/dev/null)"; then
        case "$profile" in performance | balanced | power-saver)
            printf '%s\n' "$profile"
            return
            ;;
        esac
    fi
    if [ -r "$POWER_SYS_ROOT/firmware/acpi/platform_profile" ]; then
        profile="$(cat "$POWER_SYS_ROOT/firmware/acpi/platform_profile")"
        case "$profile" in
            performance | balanced)
                printf '%s\n' "$profile"
                return
                ;;
            low-power | quiet)
                echo power-saver
                return
                ;;
        esac
    fi
    echo unknown
}

power_apply() {
    local target="$1" platform="$1" boost=1 epp=balance_performance
    case "$target" in
        performance) epp=performance ;;
        balanced) ;;
        power-saver)
            platform=low-power
            boost=0
            epp=power
            ;;
        *)
            echo "Invalid power profile: $target" >&2
            return 2
            ;;
    esac
    if [ "$(power_get)" != "$target" ]; then
        # Use one adapter, rather than issuing competing writes to every backend.
        if command -v powerprofilesctl >/dev/null 2>&1; then
            powerprofilesctl set "$target" || return 1
        elif [ -w "$POWER_SYS_ROOT/firmware/acpi/platform_profile" ]; then
            printf '%s\n' "$platform" >"$POWER_SYS_ROOT/firmware/acpi/platform_profile" || return 1
        else
            echo 'No writable power profile backend. Install and enable power-profiles-daemon.' >&2
            return 1
        fi
    fi
    if [ "$(power_get)" != "$target" ]; then
        echo "Power profile change was not confirmed: $target" >&2
        return 1
    fi
    # Additional CPU preferences are best effort, after the profile is confirmed.
    local file="$POWER_SYS_ROOT/devices/system/cpu/cpufreq/boost"
    [ ! -w "$file" ] || printf '%s\n' "$boost" >"$file" || true
    for file in "$POWER_SYS_ROOT"/devices/system/cpu/cpu*/cpufreq/energy_performance_preference; do
        [ ! -w "$file" ] || printf '%s\n' "$epp" >"$file" || true
    done
}
