#!/usr/bin/env bash
# Shared installation inventory. Callers supply DOTFILES_DIR.
CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}"
THEME_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/dotfiles/theme"

# Emit source|destination for both installation and diagnostics.
dotfiles_links() {
    local kind source destination file relative file_destination
    local -A theme_files=()
    while IFS='|' read -r kind source destination; do
        [ "$kind" != theme ] || theme_files["$destination"]=1
    done <"$DOTFILES_DIR/links.manifest"
    while IFS='|' read -r kind source destination; do
        case "$kind" in
            config)
                while IFS= read -r -d '' file; do
                    [ -e "$DOTFILES_DIR/$file" ] || continue
                    relative="${file#"$source"}"
                    if [ -d "$DOTFILES_DIR/$source" ]; then
                        relative="${relative#/}"
                        file_destination="$destination/$relative"
                    else
                        file_destination="$destination"
                    fi
                    # Active theme files have their own runtime links below.
                    if [ -n "${theme_files[$file_destination]:-}" ]; then
                        continue
                    fi
                    printf '%s|%s\n' "$DOTFILES_DIR/$file" "$CONFIG_DIR/$file_destination"
                done < <(git -C "$DOTFILES_DIR" ls-files --cached --others --exclude-standard -z -- "$source")
                ;;
            home) printf '%s|%s\n' "$DOTFILES_DIR/$source" "$HOME/$destination" ;;
            bin) printf '%s|%s\n' "$DOTFILES_DIR/$source" "$HOME/.local/bin/$destination" ;;
            theme) printf '%s|%s\n' "$THEME_DIR/$source" "$CONFIG_DIR/$destination" ;;
        esac
    done <"$DOTFILES_DIR/links.manifest"
}
