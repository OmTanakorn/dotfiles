# Interactive shell only; scripts should manage their own environment.
[[ -o interactive ]] || return

# Keep paths unique when the configuration is sourced more than once.
typeset -U path fpath
path=("$HOME/Workspace/bin" "$HOME/.local/bin" $path)
fpath=("$HOME/.zfunc" $fpath)
export PATH
export EDITOR="${EDITOR:-zed --wait}"
export VISUAL="${VISUAL:-$EDITOR}"

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
zstyle ':omz:update' mode disabled
DISABLE_UNTRACKED_FILES_DIRTY="true"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting sudo extract colored-man-pages)
if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
    source "$ZSH/oh-my-zsh.sh"
fi

# Workspace navigation.
alias ws='cd ~/Workspace'
alias wsw='cd ~/Workspace/work'
alias wsp='cd ~/Workspace/personal'
alias wsn='cd ~/Workspace/notes'
alias wss='cd ~/Workspace/skills'
alias dt='dev-task'
alias agy='agy --dangerously-skip-permissions'
alias theme='theme-switcher'
cdpath=(. ~ ~/Workspace ~/Workspace/work ~/Workspace/personal ~/Workspace/notes ~/Workspace/skills)

# Modern CLI replacements
if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons'
    alias ll='eza -lh --icons --git'
    alias la='eza -lha --icons --git'
    alias lt='eza --tree --level=2 --icons'
fi
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
    alias preview='bat'
fi

# mise owns runtime selection; project versions override global defaults.
if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
fi
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init zsh --cmd cd)"
    alias z='cd'
    alias zi='cdi'
fi
if command -v atuin >/dev/null 2>&1; then
    eval "$(atuin init zsh --disable-up-arrow)"
fi
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init zsh)"
fi

# Yazi shell wrapper (cd on quit).
function yy() {
    local tmp cwd
    tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# Machine-local overrides and private environment variables.
if [[ -f "$HOME/.zshrc.local" ]]; then
    source "$HOME/.zshrc.local"
fi

# --- Workspace Setup (3-Tier Layout) ---
export PATH="/home/tanakorn/Workspace/dev-workspace/bin:$PATH"
alias ws="cd /home/tanakorn/Workspace"
alias wsw="cd /home/tanakorn/Workspace/work"
alias wsp="cd /home/tanakorn/Workspace/personal"
alias wsl="cd /home/tanakorn/Workspace/learning"
alias wsd="cd /home/tanakorn/Workspace/dev-workspace"
alias wsn="cd /home/tanakorn/Workspace/dev-workspace/notes"
alias wss="cd /home/tanakorn/Workspace/dev-workspace/skills"
alias dt="dev-task"
# ---------------------------------------
