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
│   └── starship.toml    # Shell prompt theme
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
