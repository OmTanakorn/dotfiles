# 🪐 Tanakorn's Personal Dotfiles

My personal, minimal, and performant Linux rice configurations for **Hyprland + Wayland** on CachyOS / Arch Linux.

---

## 📂 Repository Structure

```
~/dotfiles/
├── .config/
│   ├── hypr/            # Hyprland (hyprland.lua, monitors, hyprlock, hypridle)
│   ├── waybar/          # Status bar config (config.jsonc, style.css)
│   ├── kitty/           # Terminal emulator config & monochrome theme
│   ├── rofi/            # App launcher & menus (config.rasi)
│   ├── fuzzel/          # Wayland lightweight app launcher
│   ├── mako/            # Notification daemon styling
│   ├── btop/            # Resource monitor theme & config
│   ├── kanshi/          # Dynamic display configuration
│   ├── waypaper/        # GUI Wallpaper picker
│   ├── nwg-drawer/      # Application drawer menu
│   ├── fish/            # Fish shell config
│   ├── zed/             # Editor settings and global tasks
│   ├── atuin/           # Local-first searchable shell history
│   └── starship.toml    # Shell prompt theme
├── .github/workflows/   # Automated quality gate
├── packages/            # Reproducible Arch package manifests
├── templates/           # Starter project configuration
├── shell/
│   ├── .zshrc           # Zsh interactive configuration
│   └── .bashrc          # Bash configuration
├── scripts/             # Custom utility & theme scripts
├── install.sh           # Automatic backup & symlink installer
└── .gitignore           # Git ignore rules for logs, secrets, and caches
```

---

## ⚡ Quick Setup & Symlink

To link these dotfiles to `~/.config` and `~`:

```bash
cd ~/dotfiles
./install.sh
```

> **Note:** The script will automatically create a timestamped backup in `~/.config_backup_*` if any existing file is not already symlinked.

---

## 💻 Developer Workflow

Install the developer tool bundle and apply Git/pre-commit defaults:

```bash
install-dotfiles-packages dev
setup-dev-tools
exec zsh
```

The bundle provides:

* `mise`: project-specific runtimes, environment variables and tasks
* `git-delta` and `lazygit`: readable diffs and interactive Git workflows
* `atuin`: local-first, workspace-aware shell history with secret filtering
* `shellcheck`, `shfmt`, `stylua`, and Lua Language Server
* `watchexec` and `hyperfine` for automatic reruns and benchmarking

Useful commands:

```bash
dotfiles-doctor          # Check commands, links, configs, Hyprland and Docker
mise tasks               # List repository or project tasks
mise run test            # Run the dotfiles quality gate
pre-commit run --all-files
atuin import auto        # Optional one-time import of existing shell history
```

For a Python + Node project, copy [`templates/mise.python-node.toml.example`](templates/mise.python-node.toml.example) to `mise.toml`, adjust the versions/tasks, and keep credentials in the ignored `.env.local` file.

Zed exposes global tasks for `mise run dev`, `test`, `lint`, watched tests and Git status. Project settings are no longer trusted automatically; review a newly cloned repository before enabling its tasks or language-server configuration.

---

## 🎨 Themes & Switching (Rumda Dark ⇄ Light)

This rice features a custom aesthetic blending **Rumda's matte warmth** with a **Rainy 75 Mechanical Keyboard** color palette:

* **Dark Theme Reference**: [`THEME.md`](THEME.md) (Matte espresso canvas with cool lavender/cyan accents)
* **Light Theme Reference**: [`THEME_LIGHT.md`](THEME_LIGHT.md) (Warm sand/rice paper non-glare canvas with deep violet ink)

### 🔄 How to switch themes:
* **Keyboard Shortcut**: Press `SUPER + SHIFT + T` anywhere in Hyprland to toggle Dark ⇄ Light.
* **Terminal Command**: Run `theme light`, `theme dark`, or `theme toggle` in any shell.

### ⌨️ Added shortcuts

* `SUPER + C`: Open Zed (`zeditor`)
* `SUPER + E`: Open the GUI file manager
* `SUPER + SHIFT + E`: Open Yazi in Kitty
* `SUPER + SHIFT + X`: Select a region and copy Thai/English OCR text

OCR is configured for Thai and English and has been tested successfully. Install its dependencies on a new machine with:

```bash
sudo pacman -S --needed tesseract tesseract-data-eng tesseract-data-tha
```

---

## 🛠️ How to Customize

Because all files are symlinked to `~/.config/`, you can edit files directly inside `~/dotfiles/` and changes will take effect immediately:

* **Hyprland Window Manager & Keybinds**: `~/dotfiles/.config/hypr/hyprland.lua`
* **Waybar Status Bar**: `~/dotfiles/.config/waybar/config.jsonc` & `style.css`
* **Kitty Terminal**: `~/dotfiles/.config/kitty/kitty.conf`
* **Zsh & Aliases**: `~/dotfiles/shell/.zshrc`
* **Private Tokens / Local Env**: Keep private secrets in `~/.zshrc.local` (automatically sourced and ignored by git).

---

## 🚀 Version Control (Git)

```bash
cd ~/dotfiles
git status
git add .
git commit -m "feat: customize waybar and keybinds"
```
