# 🪐 Tanakorn's Personal Dotfiles & Hyprland Setup

My personal, minimal, and performant Linux rice configurations for **Hyprland + Wayland** on CachyOS / Arch Linux.

---

## 📂 Repository Structure

```
~/dotfiles/
├── .config/
│   ├── hypr/            # Hyprland (hyprland.lua, monitors, workspaces, hyprlock, hypridle, waybar-fix)
│   ├── waybar/          # Status bar config (config.jsonc, style.css, dark/light themes)
│   ├── quickshell/      # Quickshell Hotkeys Cheat Sheet overlay (QML)
│   ├── kitty/           # Terminal emulator config & theme
│   ├── fuzzel/          # Wayland lightweight app launcher & menus
│   ├── rofi/            # App launcher fallback (config.rasi)
│   ├── mako/            # Notification daemon styling
│   ├── btop/            # Resource monitor theme & config
│   ├── kanshi/          # Dynamic display configuration
│   ├── waypaper/        # GUI Wallpaper picker
│   ├── nwg-drawer/      # Application drawer menu
│   ├── gtk-3.0/         # GTK-3.0 theme & font settings
│   ├── gtk-4.0/         # GTK-4.0 theme & font settings
│   ├── fish/            # Fish shell config
│   ├── zed/             # Editor settings and global tasks
│   ├── atuin/           # Local-first searchable shell history
│   └── starship.toml    # Shell prompt theme
├── packages/
│   ├── core.txt         # Shell and command-line foundation packages
│   ├── desktop.txt      # Hyprland desktop, waybar, portals, audio, fonts
│   └── dev.txt          # Developer tools (mise, delta, linters, docker)
├── shell/
│   ├── .zshrc           # Zsh interactive configuration
│   └── .bashrc          # Bash configuration
├── scripts/
│   ├── audio-switch     # Toggle PipeWire / PulseAudio output sink
│   ├── doctor.sh        # System diagnostics & config verification
│   ├── hotkey-cheatsheet# Launch Quickshell hotkey overlay
│   ├── install-packages.sh # Pacman package installer helper
│   ├── lint.sh          # Code & config quality gate (shellcheck, shfmt, luac, stylua)
│   ├── network-menu     # Interactive Wi-Fi & VPN manager (Fuzzel + nmcli)
│   ├── ocr-snip         # Thai/English OCR screenshot to clipboard
│   ├── powermenu        # Wayland power session menu (Fuzzel)
│   ├── setup-dev-tools.sh # Developer tool setup & Git delta config
│   ├── smart-snip       # Screenshot helper (Left-click: copy, Right-click: Swappy editor)
│   ├── theme-switcher.sh# Rumda Dark ⇄ Light instant theme toggle
│   ├── waybar           # Waybar watchdog launcher with LD_PRELOAD IPC fix
│   └── waybar-fan       # MSI GF63 power profile & fan controller
├── templates/           # Starter project configuration
├── install.sh           # Automated installer, package sync & symlink manager
└── README.md
```

---

## 🚀 Fresh Machine Setup Guide (ขั้นตอนการลงเครื่องใหม่)

### Step 1: ติดตั้ง Arch Linux / CachyOS Base System
1. ติดตั้ง Base system พร้อม NetworkManager, PipeWire และ GPU Drivers (NVIDIA/Intel/AMD)
2. เข้าสู่ระบบด้วย User ปกติ (พร้อมสิทธิ์ sudo)

### Step 2: Clone Dotfiles Repository
```bash
sudo pacman -S --needed git base-devel
git clone https://github.com/OmTanakorn/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

### Step 3: Run Full Automated Setup
รันคำสั่งเดียวเพื่อติดตั้ง Packages ทั้งหมด, ตั้งค่า Oh-My-Zsh & Plugins, Symlink Configs, Build Helpers และ Config Dev Tools:
```bash
./install.sh --all
```

หรือเลือกติดตั้งทีละขั้นตอนได้ตามต้องการ:
```bash
# 1. ติดตั้ง Packages (Core, Desktop/Hyprland, Dev tools, Fonts)
./install.sh --packages

# 2. ติดตั้ง Oh-My-Zsh และ Plugins (zsh-autosuggestions, zsh-syntax-highlighting)
./install.sh --zsh

# 3. สร้าง Symlinks ไปยัง ~/.config, ~/.zshrc, ~/.local/bin
./install.sh --link

# 4. ตั้งค่า Git Delta, zdiff3, pre-commit
./install.sh --dev
```

### Step 4: ตรวจสอบความสมบูรณ์ของระบบ
```bash
dotfiles-doctor
```

---

## ⚙️ `install.sh` CLI Options

| Argument | Description |
| :--- | :--- |
| `./install.sh -a`, `--all` | ติดตั้งทุกอย่างแบบอัตโนมัติ (Packages + Zsh + Links + Build + Dev) |
| `./install.sh -l`, `--link` | เชื่อมโยง Symlink Configs และ Scripts (Default) |
| `./install.sh -p`, `--packages [CAT...]` | ติดตั้ง Pacman Packages (`core`, `desktop`, `dev`) |
| `./install.sh -z`, `--zsh` | ติดตั้ง Oh-My-Zsh และ Auto-suggestions / Syntax-highlighting |
| `./install.sh -d`, `--dev` | ตั้งค่า Developer Git diff/merge, Delta, Pre-commit |
| `./install.sh -b`, `--build` | คอมไพล์ `waybar-fix.so` สำหรับ Hyprland IPC |
| `./install.sh -h`, `--help` | แสดงคู่มือการใช้งาน |

---

## ⌨️ Keybindings & Shortcuts

| Shortcut | Action | Tool / Helper |
| :--- | :--- | :--- |
| `SUPER + /` or `SUPER + ?` | **Hotkeys Cheat Sheet Overlay** | Quickshell |
| `SUPER + Return` | Open Terminal | Kitty |
| `SUPER + A` or `SUPER + Space` | Application Launcher | Fuzzel |
| `SUPER + D` | Application Drawer | Nwg-drawer |
| `SUPER + C` | Code Editor | Zed |
| `SUPER + E` | File Manager (GUI) | Thunar |
| `SUPER + SHIFT + E` | File Manager (TUI) | Yazi in Kitty |
| `SUPER + SHIFT + S` | **Smart Screenshot** (L-Click: Copy, R-Click: Swappy) | `smart-snip` |
| `SUPER + SHIFT + X` | **OCR Screenshot** (Thai + English to clipboard) | `ocr-snip` |
| `SUPER + F10` | **Switch Audio Output** (Headphones / Speakers) | `audio-switch` |
| `SUPER + SHIFT + T` | **Toggle Theme** (Rumda Dark ⇄ Light) | `theme-switcher` |
| `SUPER + Escape` / `Ctrl+Alt+Del` | Power Menu | `powermenu` |
| `SUPER + Q` | Close active window | Hyprland |
| `SUPER + F` | Toggle Fullscreen | Hyprland |
| `SUPER + V` | Toggle Floating window | Hyprland |
| `SUPER + J` | Toggle Split (Dwindle) | Hyprland |
| `CTRL + SUPER + R` | Reload Hyprland & Waybar | Hyprland + Waybar |

---

## 🎨 Themes (Rumda Dark ⇄ Light)

* **Dark Theme**: [`THEME.md`](THEME.md) (Matte espresso canvas with cool lavender/cyan accents)
* **Light Theme**: [`THEME_LIGHT.md`](THEME_LIGHT.md) (Warm sand/rice paper non-glare canvas with deep violet ink)

สลับธีมได้ทันทีผ่าน Terminal:
```bash
theme light   # สลับเป็น Light Mode
theme dark    # สลับเป็น Dark Mode
theme toggle  # สลับไป-มา
```

---

## 💻 Developer Workflow

```bash
install-dotfiles-packages dev
setup-dev-tools
exec zsh
```

เครื่องมือที่พร้อมใช้งาน:
* **mise**: จัดการ runtime versions (Python, Node, Go, Rust) และ automation tasks
* **git-delta & lazygit**: Diff สวยงาม อ่านง่าย พร้อม conflict marker แบบ zdiff3
* **atuin**: ค้นหา shell history รวดเร็ว แยกตามโฟลเดอร์งาน พร้อมกรอง secret
* **shellcheck & shfmt & stylua**: ตรวจสอบและจัดระเบียบโค้ด scripts อัตโนมัติ
* **doctor & lint**:
  ```bash
  dotfiles-doctor   # ตรวจสอบ symlink, command, daemon และ syntax
  mise run lint     # ตรวจสอบ syntax, shellcheck, stylua, json/toml/yaml
  mise run format   # จัด format โค้ด shell และ lua
  ```

---

## 🛠️ การแก้ไขและ Customize

เนื่องจากไฟล์ทั้งหมดเชื่อมโยงผ่าน Symlink ไปยัง `~/.config/` จึงสามารถแก้ไขไฟล์ในโฟลเดอร์ `~/dotfiles` ได้โดยตรง และการตั้งค่าจะทำงานทันที:

* **Hyprland**: `~/dotfiles/.config/hypr/hyprland.lua`
* **Waybar**: `~/dotfiles/.config/waybar/config.jsonc` และ `style.css`
* **Kitty**: `~/dotfiles/.config/kitty/kitty.conf`
* **Zsh & Aliases**: `~/dotfiles/shell/.zshrc`
* **Private Secrets / Environment**: บันทึกใน `~/.zshrc.local` (ไฟล์นี้จะถูกเรียกใช้อัตโนมัติและไม่เข้า Git)
