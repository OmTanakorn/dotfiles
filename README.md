# 🪐 Tanakorn's Personal Dotfiles & Hyprland Setup

My personal, minimal, and performant Linux rice configurations for **Hyprland + Wayland** on CachyOS / Arch Linux.

---

## 📂 Repository Structure

```
~/dotfiles/
├── .config/
│   ├── hypr/            # Hyprland (hyprland.lua, hyprlock, hypridle, waybar-fix, hosts -> ../../hosts)
│   ├── waybar/          # Status bar config (config.jsonc, style.css, dark/light themes)
│   ├── quickshell/      # Quickshell Hotkeys Cheat Sheet + Quick Settings Dashboard (QML)
│   ├── kitty/           # Terminal emulator config & theme
│   ├── fuzzel/          # Wayland lightweight app launcher & menus
│   ├── rofi/            # App launcher fallback (config.rasi)
│   ├── mako/            # Notification daemon styling
│   ├── btop/            # Resource monitor theme & config
│   ├── waypaper/        # GUI Wallpaper picker
│   ├── nwg-drawer/      # Application drawer menu
│   ├── gtk-3.0/         # GTK-3.0 theme & font settings
│   ├── gtk-4.0/         # GTK-4.0 theme & font settings
│   ├── fish/            # Fish shell config
│   ├── zed/             # Editor settings and global tasks
│   ├── atuin/           # Local-first searchable shell history
│   ├── easyeffects/     # Audio effects, microphone noise reduction & EQ
│   ├── fontconfig/      # Subpixel antialiasing + light hinting for 1080p text
│   └── starship.toml    # Shell prompt theme
├── hosts/               # Per-machine layer -- one directory per laptop (see hosts/README.md)
│   ├── _template/       # Skeleton to copy when adding a machine
│   ├── home-hp-victus/  # HP Victus 15-fb2xxx: monitors, sensors, kanshi profiles
│   ├── micro-star-international-co-ltd-gf63-thin-10sc/ # MSI GF63 (work)
│   ├── victus-by-hp-gaming-laptop-15-fb2xxx/ # DMI alias -> home-hp-victus
│   └── office/          # Legacy placeholder; not the active work profile
├── packages/
│   ├── core.txt         # Shell and command-line foundation packages
│   ├── desktop.txt      # Hyprland desktop, waybar, portals, audio, fonts
│   └── dev.txt          # Developer tools (mise, delta, linters, docker)
├── shell/
│   ├── .zshrc           # Zsh interactive configuration
│   └── .bashrc          # Bash configuration
├── scripts/
│   ├── audio-switch     # Interactive audio output & input selector (Fuzzel / PipeWire)
│   ├── battery-saver    # Battery saver policy, toggle and Waybar module
│   ├── dashboard        # Launch Quickshell quick settings dashboard
│   ├── doctor.sh        # System diagnostics & config verification
│   ├── host-id          # Resolve which hosts/<id> layer this machine uses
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
│   └── waybar-fan       # Power profile & fan controller (HP Victus / MSI / ASUS / Linux)
├── templates/           # Starter project configuration
├── install.sh           # Automated installer, package sync & symlink manager
└── README.md
```

* 🛠️ **คู่มือเครื่องมือและสถาปัตยกรรม (Tooling & Architecture Guide)**: [`TOOLS.md`](TOOLS.md)
* 🎙️ **บันทึกการแก้ปัญหาไมค์หูฟังเสียงสะท้อน (Audio & Mic Setup Guide)**: [`AUDIO.md`](AUDIO.md)
* 🖥️ **คู่มือระบบแยกคอนฟิกรายเครื่อง (Multi-Machine Host Layers)**: [`hosts/README.md`](hosts/README.md)
* 🎨 **ชุดสีและธีม (Rumda Dark ⇄ Light Themes)**: [`THEME.md`](THEME.md) / [`THEME_LIGHT.md`](THEME_LIGHT.md)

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
| `./install.sh --host ID [OPTION]` | ปักหมุด Host Layer ของเครื่องนี้ (`hosts/ID`) ก่อนทำงานต่อ |
| `./install.sh -h`, `--help` | แสดงคู่มือการใช้งาน |

---

## 🖥️ Multi-Machine Setup (Host Layers)

เครื่องที่บ้านกับที่ออฟฟิศเป็นคนละยี่ห้อ คนละรุ่น แต่ใช้ **branch `main` ร่วมกัน** ไม่ต้องแตก branch ต่อเครื่อง

ทุกอย่างที่ผูกกับฮาร์ดแวร์ตัวใดตัวหนึ่ง (โหมดจอ, ตำแหน่งจอ, path ของ sensor, ชื่อ keyboard, จำนวน workspace)
อยู่ใน `hosts/<id>/` เท่านั้น ส่วน config ใน `.config/` ต้องไม่มีชื่อจอหรือ path `/sys` โผล่มาเลย

| ไฟล์ใน `hosts/<id>/` | ใครอ่าน | อ่านยังไง |
| :--- | :--- | :--- |
| `hypr.lua` | `.config/hypr/hyprland.lua` | `require("hosts.<id>.hypr")` ผ่าน symlink `.config/hypr/hosts` |
| `waybar.jsonc` | `.config/waybar/config.jsonc` | `"include"` ของ `~/.config/waybar/host.jsonc` (install.sh สร้าง symlink ให้) |
| `kanshi` | kanshi | symlink ไป `~/.config/kanshi/config` |

`hypr.lua` เป็นคนตั้ง global `WORKSPACE_COUNT` ซึ่ง config กลางเอาไปสร้าง workspace rule และ bind ปุ่มตัวเลข
ต้องตรงกับ `persistent-workspaces` ใน `waybar.jsonc` ของ host เดียวกัน

### Host ID มาจากไหน

`scripts/host-id` ตัดสินใจตามลำดับ เจอตัวแรกใช้เลย

1. `$DOTFILES_HOST` — override ชั่วคราว ใช้ตอนทดสอบ layer เครื่องอื่น
2. `~/.config/dotfiles-host` — alias ที่ปักหมุดไว้ (เขียนโดย `install.sh --host`)
3. slug จาก DMI vendor + model — เพื่อให้ clone ใหม่ทำงานได้ก่อนตั้งค่าอะไร
4. hostname — ทางหนีสุดท้ายถ้าอ่าน DMI ไม่ได้

```bash
./scripts/host-id            # ตัวที่จะถูกใช้จริง
./scripts/host-id --detect   # slug จาก DMI อย่างเดียว ไม่สนใจ alias
```

### เครื่องที่ใช้อยู่

- **HP ส่วนตัว:** `hosts/home-hp-victus/` — มี DMI alias ให้ตรวจพบอัตโนมัติ
- **MSI เครื่องทำงาน:** `hosts/micro-star-international-co-ltd-gf63-thin-10sc/` — ตรวจพบจาก DMI โดยตรง
- `hosts/new-laptop/` ในตัวอย่างด้านล่างคือเครื่องใหม่ ส่วน `hosts/office/` เป็น placeholder เก่า ไม่ใช่ MSI

หากเคยปักหมุด MSI เป็น `office` ให้เปลี่ยนด้วย:

```bash
./install.sh --host micro-star-international-co-ltd-gf63-thin-10sc --link
```

### เพิ่มเครื่องใหม่

```bash
git clone <repo> ~/dotfiles && cd ~/dotfiles
cp -r hosts/_template hosts/new-laptop        # ข้ามได้ ถ้ามี hosts/new-laptop อยู่แล้ว
./install.sh --host new-laptop                # ปักหมุด id แล้ว symlink ทุกอย่าง
$EDITOR hosts/new-laptop/hypr.lua             # เติมจาก `hyprctl monitors`
$EDITOR hosts/new-laptop/waybar.jsonc         # เติม sensor path และชื่อ keyboard
$EDITOR hosts/new-laptop/kanshi
hyprctl reload && pkill -x waybar
```

ถ้ายังไม่มี `hosts/<id>/` ตัว `install.sh` จะ copy จาก `_template` ให้เอง และถ้า Hyprland หา host layer ไม่เจอ
มันจะ fallback เป็น monitor rule แบบ `preferred/auto` ตัวเดียว — เข้าหน้าจอได้เสมอ ไม่ค้าง

ไฟล์ที่เป็นของเครื่องล้วน ๆ (`~/.config/dotfiles-host`, symlink `host.jsonc` และ `kanshi/config`) ถูก gitignore ไว้

รายละเอียดเต็มอยู่ใน [`hosts/README.md`](hosts/README.md)

---

## ⌨️ Keybindings & Shortcuts

| Shortcut | Action | Tool / Helper |
| :--- | :--- | :--- |
| `SUPER + /` or `SUPER + ?` | **Hotkeys Cheat Sheet Overlay** | Quickshell |
| `SUPER + N` | **Quick Settings Dashboard** (media, volume, battery) | Quickshell |
| `SUPER + Return` | Open Terminal | Kitty |
| `SUPER + A` or `SUPER + Space` | Application Launcher | Fuzzel |
| `SUPER + D` | Application Drawer | Nwg-drawer |
| `SUPER + C` | Code Editor | Zed |
| `SUPER + E` | File Manager (GUI) | Thunar |
| `SUPER + SHIFT + E` | File Manager (TUI) | Yazi in Kitty |
| `SUPER + SHIFT + S` | **Smart Screenshot** (L-Click: Copy, R-Click: Swappy) | `smart-snip` |
| `SUPER + SHIFT + X` | **OCR Screenshot** (Thai + English to clipboard) | `ocr-snip` |
| `SUPER + F10` | **Audio Output Selector** (Interactive Menu / Fuzzel) | `audio-switch` |
| `SUPER + SHIFT + T` | **Toggle Theme** (Rumda Dark ⇄ Light) | `theme-switcher` |
| `SUPER + Escape` / `Ctrl+Alt+Del` | Power Menu | `powermenu` |
| `SUPER + Q` | Close active window | Hyprland |
| `SUPER + F` | Toggle Fullscreen | Hyprland |
| `SUPER + V` | Toggle Floating window | Hyprland |
| `SUPER + J` | Toggle Split (Dwindle) | Hyprland |
| `CTRL + SUPER + B` | **Toggle Battery Saver** (force on ⇄ automatic) | `battery-saver` |
| `CTRL + SUPER + R` | Reload Hyprland & Waybar | Hyprland + Waybar |

---

## 🌀 Fan Speed

คลิกโมดูลพัดลมบน Waybar เพื่อเลือก **Auto / 0% / 25% / 50% / 100%** หรือเลือก power profile เดิม

```bash
waybar-fan fan 25
waybar-fan fan auto
```

การตั้งเปอร์เซ็นต์ใช้ **NBFC-Linux** และต้องตั้ง config ที่รองรับเครื่องรุ่นนั้น พร้อมเปิด service ใน write mode ก่อน
ดู [คู่มือ NBFC-Linux](https://github.com/nbfc-linux/nbfc-linux#getting-started-without-the-gui) เพื่อเตรียม backend
ถ้าไม่มี backend หรือคำสั่งล้มเหลว เมนูจะแจ้ง error ไม่แสดงว่าเปลี่ยนสำเร็จ
เปอร์เซ็นต์เป็นค่าเป้าหมาย ไม่ใช่ RPM ที่รับประกัน; 0% ขอหยุดพัดลม แต่ firmware/thermal protection อาจจำกัดไว้
Auto กลับไปใช้ fan curve ของ NBFC ส่วนค่าบน bar ยังเป็นค่าที่อ่านจากเซนเซอร์
เมื่อ NBFC ทำงาน การเปลี่ยน power profile จะไม่เขียนโหมดพัดลม MSI ซ้ำทับ

**MSI GF63 Thin 10SC:** ไดรเวอร์ `msi-ec` ที่ตรวจพบอ่านความเร็วได้ แต่ไม่มี interface เขียนเปอร์เซ็นต์
จึงยังใช้ตัวเลือกเปอร์เซ็นต์ไม่ได้จนกว่าจะมี NBFC config ที่ตรวจสอบว่าตรงรุ่นแล้ว
การติดตั้ง dotfiles ไม่ติดตั้งหรือเปิด NBFC อัตโนมัติ และไม่เขียน EC register โดยเดาที่อยู่

---

## 🔋 Battery & Power

Waybar แสดง 2 module ทางขวา ติดกัน

| Module | แสดงอะไร | คลิก |
| :--- | :--- | :--- |
| `battery` | % แบต + ไอคอนตามระดับ, ขึ้นสีเตือนที่ 30% และแดงที่ 15% | ซ้าย: toggle saver · ขวา: ปักหมุด off |
| `custom/battery-saver` | สถานะ saver (`saver` / `normal`) และโหมดควบคุม | ซ้าย: toggle · กลาง: กลับเป็น auto · ขวา: ปักหมุด off |

`scripts/battery-saver` มี 3 โหมดควบคุม เก็บ state ไว้ที่ `$XDG_RUNTIME_DIR` (รีเซ็ตทุก login)

```bash
battery-saver auto      # ปล่อยให้ policy ตัดสิน (ค่าเริ่มต้น)
battery-saver on        # บังคับเปิด ไม่สนว่าเสียบไฟอยู่ไหม
battery-saver off       # บังคับปิด
battery-saver toggle    # สลับระหว่าง on ⇄ auto  (คือปุ่ม CTRL + SUPER + B)
battery-saver status    # JSON สำหรับ Waybar
```

**Policy ของโหมด `auto`** — daemon (`battery-saver daemon`, Hyprland autostart, ล็อกด้วย flock) เช็คทุก 20 วินาที

* เสียบไฟอยู่ → profile `balanced`
* ถอดปลั๊ก → profile `power-saver`
* ถอดปลั๊กและแบตเหลือ ≤ 20% → แจ้งเตือน 1 ครั้ง

ปรับ threshold และรอบเช็คได้ด้วย `BATTERY_SAVER_LOW` และ `BATTERY_SAVER_POLL`

การสลับ profile ส่งต่อให้ `waybar-fan` เพื่อให้ module `custom/fan` แสดงค่าตรงกันเสมอ
ส่วน CPU boost (`/sys/devices/system/cpu/cpufreq/boost`) เขียนได้เฉพาะ root — script เขียนแบบ best-effort
ถ้าไม่มีสิทธิ์ก็ข้ามไปเงียบ ๆ (`power-profiles-daemon` จัดการ EPP ให้อยู่แล้ว)

---

## 🎙️ Audio & Microphone Setup (ตัดเสียงสะท้อนไมค์หูฟัง)

* **บันทึกการแก้ปัญหาไมค์หูฟังเสียงสะท้อน (Echo & Bleed Prevention)**: [`AUDIO.md`](AUDIO.md)
* **EasyEffects Pipeline**: ทำงานเบื้องหลังตัดเสียงรบกวนด้วย Noise Gate (`-38dB`), RNNoise AI, Equalizer และ Compressor
* **ALSA Mic Boost**: ถูกคุมไว้ที่ระดับ 1 เสมอ (`hosts/home-hp-victus/hypr.lua` เฉพาะ HP) เพื่อป้องกันสัญญาณเสียงในหูฟังรั่วข้ามเข้าไมค์ (Crosstalk)
* **สลับอุปกรณ์เสียง**: กด `SUPER + F10` เพื่อเปิดเมนูเลือกไมโครโฟนและลำโพงผ่าน `audio-switch`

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

กด **Super + /** แล้วเลือกแท็บ **DEV · วิธีใช้งาน** เพื่อดูขั้นตอนเริ่มโปรเจกต์, mise,
shell shortcuts และคำสั่งตรวจโค้ด ค้นหาได้ทั้งชื่อเครื่องมือและคำสั่ง
เลือกข้อความคำสั่งแล้วกด **Ctrl+C** เพื่อคัดลอกไปใช้ใน terminal

Kitty ใช้ Zsh เป็น shell หลัก ส่วนการเปิด Bash โดยตรงจะอยู่ใน Bash ตามที่สั่ง
ทั้ง Zsh, Bash และ Fish ใช้ mise เลือก runtime ตามโปรเจกต์ และมี shortcut `ws`, `wsw`, `wsp`, `wsn`, `wss`, `dt`

ตั้ง runtime เริ่มต้นบนเครื่องใหม่ แล้วเปิด terminal ใหม่:

```bash
mise use --global node@24
```

สำหรับเครื่องที่มี Node และ global CLI อยู่ใน fnm แล้ว สามารถนำ installation เดิมมาให้ mise จัดการได้
โดยใช้ `mise link node@<version> <installation-path>` แล้ว `mise use --global node@<version>`
วิธีนี้ยังต้องเก็บ installation ต้นทางไว้ เพราะ mise เชื่อมด้วย symlink

แต่ละโปรเจกต์ควรมี `mise.toml` กำหนด tools และ tasks ของตัวเอง สร้างไฟล์เริ่มต้นได้จากทุกโฟลเดอร์:

```bash
mise-project-init python .       # Python + uv + pytest + Ruff + ty
mise-project-init typescript .   # Node + TypeScript
mise-project-init fullstack .    # Python API + TypeScript frontend
mise install
mise tasks
```

คำสั่งมาตรฐานคือ `mise run dev`, `test`, `lint`, `typecheck`, `format` และ `check`
โดย `check` รัน lint, typecheck และ test เป็น quality gate เดียวกัน ปรับคำสั่งในไฟล์ให้ตรงกับ framework
และ package scripts ของโปรเจกต์ก่อน commit จากนั้น pin เวอร์ชันด้วย `mise use --pin`
เก็บ secret ใน `.env.local` ที่ ignore ไว้ อย่าใส่ secret ลง `mise.toml`
Zed มี task เรียก `dev`, `test`, `lint` และ `check` โดยใช้ runtime ชุดเดียวกับ terminal

เก็บค่ารายเครื่องใน `~/.zshrc.local`, `~/.bashrc.local` หรือ `~/.config/fish/local.fish`
ซึ่งจะโหลดท้าย config ของ shell นั้น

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
