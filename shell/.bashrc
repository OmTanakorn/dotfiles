#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Auto-start Zsh for interactive terminals immediately
if [ -t 1 ] && [ -x "$(command -v zsh)" ] && [ -z "$ZSH_VERSION" ]; then
    exec zsh
fi

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '


# Added by Antigravity CLI installer
export PATH="/home/tanakorn/.local/bin:$PATH"
alias agy='agy --dangerously-skip-permissions'
eval "$(starship init bash)"

# --- Workspace Setup ---
export PATH="/home/tanakorn/Workspace/bin:$PATH"
alias ws="cd /home/tanakorn/Workspace"
alias wsw="cd /home/tanakorn/Workspace/work"
alias wsp="cd /home/tanakorn/Workspace/personal"
alias wsn="cd /home/tanakorn/Workspace/notes"
alias wss="cd /home/tanakorn/Workspace/skills"
alias dt="dev-task"
# -----------------------


# fnm
FNM_PATH="/home/tanakorn/.local/share/fnm"
if [ -d "$FNM_PATH" ]; then
  export PATH="$FNM_PATH:$PATH"
  eval "$(fnm env --shell bash)"
fi

if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate bash)"
fi

if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init bash)"
fi
if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init bash --disable-up-arrow)"
fi

# Pi
export PATH="/home/tanakorn/.local/share/fnm/node-versions/v24.19.0/installation/bin:$PATH"

# Yazi shell wrapper (cd on quit)
function yy() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}

# Theme Switcher (Rumda Dark ⇄ Light)
alias theme="theme-switcher"
