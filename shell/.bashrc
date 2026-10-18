# shellcheck shell=bash
[[ $- != *i* ]] && return

# Zsh is the interactive shell for this setup. This fallback also covers
# terminals and tools that still launch the account's login shell (Bash).
if [ -z "${BASH_EXECUTION_STRING:-}" ] && command -v zsh >/dev/null 2>&1 && [ -z "${ZSH_VERSION:-}" ]; then
    exec zsh
fi

for dotfiles_bin in "$HOME/.local/bin" "$HOME/Workspace/bin"; do
    case ":$PATH:" in
        *":$dotfiles_bin:"*) ;;
        *) PATH="$dotfiles_bin:$PATH" ;;
    esac
done
unset dotfiles_bin
export PATH
export EDITOR="${EDITOR:-zed --wait}"
export VISUAL="${VISUAL:-$EDITOR}"

if command -v eza >/dev/null 2>&1; then
    alias ls='eza --icons'
    alias ll='eza -lh --icons --git'
    alias la='eza -lha --icons --git'
    alias lt='eza --tree --level=2 --icons'
else
    alias ls='ls --color=auto'
fi
if command -v bat >/dev/null 2>&1; then
    alias cat='bat --paging=never'
    alias preview='bat'
fi
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '
alias ws='cd ~/Workspace'
alias wsw='cd ~/Workspace/work'
alias wsp='cd ~/Workspace/personal'
alias wsn='cd ~/Workspace/notes'
alias wss='cd ~/Workspace/skills'
alias dt='dev-task'
alias agy='agy --dangerously-skip-permissions'
alias theme='theme-switcher'

if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate bash)"
fi
if command -v zoxide >/dev/null 2>&1; then
    eval "$(zoxide init bash --cmd cd)"
    alias z='cd'
    alias zi='cdi'
fi
if command -v atuin >/dev/null 2>&1; then
    eval "$(atuin init bash --disable-up-arrow)"
fi
if command -v starship >/dev/null 2>&1; then
    eval "$(starship init bash)"
fi

yy() {
    local tmp cwd result=0
    tmp="$(mktemp -t yazi-cwd.XXXXXX)" || return
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd" || result=$?
    fi
    rm -f -- "$tmp"
    return "$result"
}

if [ -f "$HOME/.bashrc.local" ]; then
    # shellcheck source=/dev/null
    source "$HOME/.bashrc.local"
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
