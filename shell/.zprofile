# ~/.zprofile: sourced by zsh login shells (e.g. display managers like SDDM)

# Ensure user binaries are in PATH for graphical session
if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
    export PATH="$HOME/.local/bin:$PATH"
fi
if [[ -d "$HOME/Workspace/bin" && ":$PATH:" != *":$HOME/Workspace/bin:"* ]]; then
    export PATH="$HOME/Workspace/bin:$PATH"
fi
