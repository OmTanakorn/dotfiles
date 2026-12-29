# 🪐 Tanakorn's Personal Dotfiles & Hyprland Setup

My personal, minimal, and performant Linux rice configurations for **Hyprland + Wayland** on CachyOS / Arch Linux.

---

## 📂 Repository Structure

```
~/dotfiles/
├── .config/
│   ├── hypr/            # Hyprland (hyprland.lua, hyprlock, hypridle, hosts -> ../../hosts)
│   ├── quickshell/      # Desktop status bar (desktop/) and Spotify panel (spotify/)
│   ├── kitty/           # Terminal emulator config & theme
│   ├── fuzzel/          # Wayland lightweight app launcher & menus
│   ├── mako/            # Notification daemon styling
│   ├── btop/            # Resource monitor theme & config
│   ├── waypaper/        # GUI Wallpaper picker
│   ├── gtk-3.0/         # GTK-3.0 theme & font settings
│   ├── zed/             # Editor settings and global tasks
│   ├── atuin/           # Local-first searchable shell history
│   ├── easyeffects/     # Audio effects, microphone noise reduction & EQ
│   ├── fontconfig/      # Subpixel antialiasing + light hinting for 1080p text
│   └── starship-themes/ # Shell prompt theme sources
├── hosts/               # Per-machine layer -- one directory per laptop (see hosts/README.md)
│   ├── _template/       # Skeleton to copy when adding a machine
│   ├── home-hp-victus/  # HP Victus 15-fb2xxx: monitors, sensors, kanshi profiles
│   ├── micro-star-international-co-ltd-gf63-thin-10sc/ # MSI GF63 (work)
│   └── victus-by-hp-gaming-laptop-15-fb2xxx/ # DMI alias -> home-hp-victus
├── packages/
│   ├── core.txt         # Shell and command-line foundation packages
│   ├── desktop.txt      # Hyprland desktop, Quickshell, portals, audio, fonts
│   ├── dev.txt          # Developer tools (mise, delta, linters, docker)
│   └── aur.txt          # Additional apps (Nautilus terminal extension, Orca, Open Design, ArtCraft)
├── shell/
│   ├── .zshrc           # Zsh interactive configuration
│   └── .bashrc          # Bash configuration
├── scripts/
│   ├── audio-switch     # Interactive audio output & input selector (Fuzzel / PipeWire)
│   ├── battery-saver    # Battery saver policy and power profile controller
│   ├── desktop-shell    # Quickshell bar launcher (all monitors, automatic QML reload)
│   ├── doctor.sh        # System diagnostics & config verification
│   ├── host-id          # Resolve which hosts/<id> layer this machine uses
│   ├── install-packages.sh # Pacman package installer helper
│   ├── install-tui      # Interactive installer front-end for install.sh (gum / plain prompts)
│   ├── lint.sh          # Code & config quality gate (shellcheck, shfmt, luac, stylua)
│   ├── network-menu     # Interactive Wi-Fi & VPN manager (Fuzzel + nmcli)
│   ├── ocr-snip         # Thai/English OCR screenshot to clipboard
│   ├── powermenu        # Wayland power session menu (Fuzzel)
│   ├── setup-dev-tools.sh # Developer tool setup & Git delta config
│   ├── smart-snip       # Screenshot helper (Left-click: copy, Right-click: Swappy editor)
│   ├── theme-switcher.sh# Rumda Dark ⇄ Light instant theme toggle
│   └── waybar-fan       # Power profile & fan controller (HP Victus / MSI / ASUS / Linux)
├── templates/           # Starter project configuration
├── lib/                 # Shared link inventory, power implementation, config validation
├── tests/               # Isolated installation and power regression tests
├── links.manifest       # Shared install / doctor link inventory
├── install.sh           # Automated installer, package sync & symlink manager
└── README.md
```

* 🛠️ **คู่มือเครื่องมือและสถาปัตยกรรม (Tooling & Architecture Guide)**: [`TOOLS.md`](TOOLS.md)
* 📋 **โปรแกรม ตัวหลัก/ตัวเลือก และสถานะการจัดระเบียบเครื่อง**: [`PROGRAMS.md`](PROGRAMS.md)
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

หรือใช้ตัวติดตั้งแบบ TUI เลือก Host Layer, ขั้นตอน และหมวด Packages เอง แล้วแสดงคำสั่งทั้งหมดให้ยืนยันก่อนรัน (ใช้ `gum` ถ้ามี / ถามว่าจะติดตั้งให้ไหม / ไม่มีก็ใช้ prompt ตัวเลขธรรมดา):
```bash
./install.sh --tui            # หรือ ./scripts/install-tui
./install.sh --tui --dry-run  # ดูแผนอย่างเดียว ไม่รันจริง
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

โปรแกรมเสริมจาก AUR อยู่ใน `packages/aur.txt`: `nautilus-open-any-terminal`,
`orca-ide-bin`, `open-design-desktop` และ `artcraft-launcher` ติดตั้งด้วยคำสั่งต่อไปนี้เมื่อมี `yay` หรือ `paru` แล้ว:

```bash
./install.sh --packages aur
# หรือติดตั้ง Desktop และโปรแกรม AUR พร้อมกัน
./install.sh --packages desktop aur
```

`--all` และ `--packages all` ติดตั้ง `core`, `desktop`, `dev`; หมวด `aur` ต้องเลือกเพิ่มเอง
ตัวติดตั้งใช้ `sudo pacman` สำหรับแพ็กเกจปกติ และเรียก `yay` หรือ `paru` ด้วยผู้ใช้ปัจจุบันสำหรับ AUR

Desktop ใช้ **Nautilus** เป็น File Manager และ **Sushi** ดูตัวอย่างไฟล์ด้วยปุ่ม Space
ส่วนขยาย `nautilus-open-any-terminal` เพิ่มเมนูเปิด Terminal ในโฟลเดอร์
ตั้งค่าเครื่องใหม่ให้เปิด Nautilus และ Kitty เหมือนเครื่องปัจจุบันด้วย:

```bash
xdg-mime default org.gnome.Nautilus.desktop inode/directory
xdg-mime default org.gnome.Papers.desktop application/pdf
gsettings set com.github.stunkymonkey.nautilus-open-any-terminal terminal kitty
```

หลังติดตั้งส่วนขยายให้ปิด Nautilus ทุกหน้าต่างด้วย `nautilus -q` แล้วเปิดใหม่

`./install.sh --link` ตั้ง Nautilus เป็นตัวเปิดโฟลเดอร์ และ Papers เป็นตัวเปิด PDF
เมื่อมีโปรแกรมนั้นติดตั้งแล้ว ค่าเริ่มต้นของเครื่องนี้คือ Kitty, Nautilus, Firefox, Zed,
Mako และ Yay ส่วน Orca เป็น workspace หลักสำหรับ coding agents
Em Dash และ Multica เป็นตัวเลือกทดลอง ติดตั้งแยกได้ด้วย `yay -S --needed emdash-bin multica-desktop-bin`
Ghostty และ Yazi เป็นตัวเลือกสำหรับ Terminal และการจัดการไฟล์ใน Terminal
Open Design ใช้แพ็กเกจ `open-design-desktop`; launcher ที่ชี้ไป source checkout เก่าต้องตรวจว่า path ยังมีอยู่

### Step 4: Login และ Host Layer
- `install.sh --all` เปิด SDDM ให้เมื่อยังไม่มี display manager อื่น และตั้ง zsh เป็น login shell จากนั้น reboot แล้วเลือก session `Hyprland`
- ถ้า DMI ของเครื่องใหม่ไม่ตรงกับโฟลเดอร์ใน `hosts/` ตัวติดตั้งจะ copy จาก `hosts/_template` ให้
  ต้องแก้ `hypr.lua` และ `kanshi` ตาม `hyprctl monitors` (ดู `hosts/README.md`)
- ภาพคู่ Rumda Railway อยู่ใน `.config/hypr/wallpapers/` และใช้เป็นฉากล็อกหน้าจอด้วย เลือกวอลเปเปอร์อื่นได้ด้วย `waypaper` (`Ctrl+Super+T`)
- ไฟล์ความลับ (เช่น `JIRA_API_TOKEN`) เก็บใน `~/.config/secrets.env` ซึ่งไม่ถูก track

### Step 5: ตรวจสอบความสมบูรณ์ของระบบ
```bash
dotfiles-doctor
```

---

## ⚙️ `install.sh` CLI Options

| Argument | Description |
| :--- | :--- |
| `./install.sh -a`, `--all` | ติดตั้งทุกอย่างแบบอัตโนมัติ (Packages + Services + Zsh + Links + Dev) |
| `./install.sh -l`, `--link` | เชื่อมโยง Symlink Configs และ Scripts (Default) |
| `./install.sh -p`, `--packages [CAT...]` | ติดตั้ง Packages (`core`, `desktop`, `dev` ผ่าน Pacman; `aur` ผ่าน yay/paru) |
| `./install.sh -z`, `--zsh` | ติดตั้ง Oh-My-Zsh และ Auto-suggestions / Syntax-highlighting แล้วตั้ง zsh เป็น login shell |
| `./install.sh -d`, `--dev` | ตั้งค่า Developer Git diff/merge, Delta, Pre-commit |
| `./install.sh -s`, `--services` | เปิดบริการระบบ (NetworkManager, Bluetooth, power-profiles-daemon, Docker + เพิ่ม user เข้ากลุ่ม `docker`, SDDM ถ้ายังไม่มี display manager) ข้ามหน่วยที่ยังไม่ได้ติดตั้ง |
| `./install.sh -t`, `--tui [--plain] [--dry-run]` | ตัวติดตั้งแบบ Interactive (เลือก Host, ขั้นตอน, Packages แล้วยืนยันก่อนรัน) |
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
| `kanshi` | kanshi | symlink ไป `~/.config/kanshi/config` |

`hypr.lua` เป็นคนตั้ง global `WORKSPACE_COUNT` ซึ่ง config กลางเอาไปสร้าง workspace rule และ bind ปุ่มตัวเลข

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
- `hosts/new-laptop/` ในตัวอย่างด้านล่างคือชื่อสมมติสำหรับเครื่องใหม่

### เพิ่มเครื่องใหม่

```bash
git clone <repo> ~/dotfiles && cd ~/dotfiles
cp -r hosts/_template hosts/new-laptop        # ข้ามได้ ถ้ามี hosts/new-laptop อยู่แล้ว
./install.sh --host new-laptop                # ปักหมุด id แล้ว symlink ทุกอย่าง
$EDITOR hosts/new-laptop/hypr.lua             # เติมจาก `hyprctl monitors`
$EDITOR hosts/new-laptop/kanshi
hyprctl reload && desktop-shell reload
```

ถ้ายังไม่มี `hosts/<id>/` ตัว `install.sh` จะ copy จาก `_template` ให้เอง และถ้า Hyprland หา host layer ไม่เจอ
มันจะ fallback เป็น monitor rule แบบ `preferred/auto` ตัวเดียว — เข้าหน้าจอได้เสมอ ไม่ค้าง

ไฟล์ที่เป็นของเครื่องล้วน ๆ (`~/.config/dotfiles-host`, symlink `host.jsonc` และ `kanshi/config`) ถูก gitignore ไว้

รายละเอียดเต็มอยู่ใน [`hosts/README.md`](hosts/README.md)

---

## ⌨️ Keybindings & Shortcuts

คีย์ลัดหลักสำหรับทำงาน:

| ปุ่ม | งาน |
| :--- | :--- |
| `SUPER + Return` หรือ `SUPER + T` | Kitty / AI Terminal |
| `SUPER + C` / `SUPER + W` / `SUPER + E` | Zed / Browser / Nautilus |
| `SUPER + A` | ค้นหาและเปิดแอปด้วย Fuzzel |
| `SUPER + M` | ซ่อน/แสดงแถบ Spotify ด้านล่าง (Quickshell) |
| `SUPER + 1..9, 0` | Workspace 1..10 ใช้ได้ทั้งคีย์บอร์ดภาษาไทยและอังกฤษ |
| `SUPER + ALT + 1..9, 0` | ส่งหน้าต่างไป workspace |
| `SUPER + ลูกศร` / `SUPER + SHIFT + ลูกศร` | Focus / ย้ายหน้าต่าง |
| `SUPER + คลิกซ้ายลาก` / `SUPER + คลิกขวาลาก` | ลาก / resize หน้าต่าง |
| `SUPER + Q` หรือ `ALT + F4` | ปิดหน้าต่าง |
| `SUPER + D` / `SUPER + F` / `SUPER + ALT + Space` | Maximize / Fullscreen / Float |
| `SUPER + SHIFT + S` / `SUPER + V` | Screenshot / Clipboard history |
| `SUPER + L` / `SUPER + Escape` | Lock / Power menu |
| `SUPER + S` / `SUPER + ALT + S` | เปิด scratchpad / ส่งหน้าต่างเข้า scratchpad |
| `SUPER + Grave` (ปุ่ม backtick) | Dropdown terminal |

**โหมดถนอมสายตา (Night Light)** ใช้ `hyprsunset` ปรับสีจอเป็น 4500 K ตั้งแต่ 19:00 น.
และคืนสีปกติเวลา 07:00 น. ตามเวลาของเครื่อง โดยคงความสว่างเดิม
แก้เวลาและอุณหภูมิสีได้ใน [hyprsunset.conf](.config/hypr/hyprsunset.conf)
กด `Super + Shift + N` (หรือรัน `night-light toggle`) เพื่อปิดหรือเปิดสีส้มทันที
โดยไม่แตะความสว่าง ค่านี้ใช้ถึงรอบเวลาถัดไป (07:00 หรือ 19:00) แล้วสีจอจะกลับไปตามตาราง
กด `Ctrl + Super + N` เพื่อเปิดหรือปิด Bedtime Mode ซึ่งลดความสว่างลงด้วย
เมื่อปิด Bedtime Mode สีจอจะกลับไปตามตาราง และเมื่อถึงเวลาสลับตามตาราง สีจอจะเปลี่ยนตามโปรไฟล์ใหม่

คีย์ลัดอยู่ใน `.config/hypr/hyprland.lua` พร้อม description ของแต่ละคำสั่ง
ดูรายการที่ Hyprland โหลดอยู่จริงได้ด้วย:

```bash
hyprctl -j binds | jq '.[] | select(.description != "") | {modmask, key, description}'
```

เมนู session ใช้ `powermenu` ส่วน emoji, search snip และ AI query
ที่อ้างถึง scripts นอก repo ถูกถอดออก Screen recording ใช้ `screen-record` ของ repo นี้
กดคีย์ recording ซ้ำเพื่อหยุดและบันทึกไฟล์ในโฟลเดอร์ Videos/Recordings
คีย์ brightness, color picker และ recording เปิดเมื่อมี `brightnessctl`, `hyprpicker` และ
`wf-recorder` ตามลำดับ doctor จะเตือนเมื่อยังไม่มีเครื่องมือเหล่านี้
ติดตั้งเพิ่มด้วย `sudo pacman -S --needed brightnessctl hyprpicker wf-recorder` แล้ว reload Hyprland

GloView เป็น optional: โหลดเมื่อมี `/usr/lib/gloview.so` เท่านั้น

---

## 🌀 Fan Speed

คลิก Power & fan ในแผง System ของ Quickshell (หรือเรียก `waybar-fan menu`) เพื่อเลือก **Auto / 0% / 25% / 50% / 100%** หรือเลือก power profile เดิม

```bash
waybar-fan fan 25
waybar-fan fan auto
```

การตั้งเปอร์เซ็นต์ใช้ **NBFC-Linux** และต้องตั้ง config ที่รองรับเครื่องรุ่นนั้น พร้อมเปิด service ใน write mode ก่อน
ดู [คู่มือ NBFC-Linux](https://github.com/nbfc-linux/nbfc-linux#getting-started-without-the-gui) เพื่อเตรียม backend
ถ้าไม่มี backend หรือคำสั่งล้มเหลว เมนูจะแจ้ง error ไม่แสดงว่าเปลี่ยนสำเร็จ
เปอร์เซ็นต์เป็นค่าเป้าหมาย ไม่ใช่ RPM ที่รับประกัน; 0% ขอหยุดพัดลม แต่ firmware/thermal protection อาจจำกัดไว้
Auto กลับไปใช้ fan curve ของ NBFC ส่วนค่าบน bar ยังเป็นค่าที่อ่านจากเซนเซอร์
การเปลี่ยน power profile ใช้ power-profiles-daemon หรือ platform_profile เพียงตัวเดียว
ส่วนเปอร์เซ็นต์พัดลมใช้ NBFC แยกต่างหาก ไม่มีการเขียนโหมด MSI EC หรือ ASUS เพิ่มซ้ำ

**MSI GF63 Thin 10SC:** ไดรเวอร์ `msi-ec` ที่ตรวจพบอ่านความเร็วได้ แต่ไม่มี interface เขียนเปอร์เซ็นต์
จึงยังใช้ตัวเลือกเปอร์เซ็นต์ไม่ได้จนกว่าจะมี NBFC config ที่ตรวจสอบว่าตรงรุ่นแล้ว
การติดตั้ง dotfiles ไม่ติดตั้งหรือเปิด NBFC อัตโนมัติ และไม่เขียน EC register โดยเดาที่อยู่

---

## 🔋 Battery & Power

Quickshell แสดงสถานะแบตเตอรี่บนแถบบน (เมื่อมีอุปกรณ์) และสลับ power profile / battery saver ได้จาก Control Center (`CTRL + SUPER + A`)

`scripts/battery-saver` มี 3 โหมดควบคุม เก็บ state ไว้ที่ `$XDG_RUNTIME_DIR` (รีเซ็ตทุก login)

```bash
battery-saver auto      # ปล่อยให้ policy ตัดสิน (ค่าเริ่มต้น)
battery-saver on        # บังคับเปิด ไม่สนว่าเสียบไฟอยู่ไหม
battery-saver off       # บังคับปิด
battery-saver toggle    # สลับระหว่าง on ⇄ auto  (คือปุ่ม CTRL + SUPER + B)
battery-saver status    # สถานะ JSON สำหรับ status bar
```

**Policy ของโหมด `auto`** — daemon (`battery-saver daemon`, Hyprland autostart, ล็อกด้วย flock) เช็คทุก 20 วินาที

* เสียบไฟอยู่ → profile `balanced`
* ถอดปลั๊ก → profile `power-saver`
* ถอดปลั๊กและแบตเหลือ ≤ 20% → แจ้งเตือน 1 ครั้ง

ปรับ threshold และรอบเช็คได้ด้วย `BATTERY_SAVER_LOW` และ `BATTERY_SAVER_POLL`

`battery-saver` เป็นเจ้าของทั้ง automatic policy และ manual profile:

```bash
powerctl status         # อ่าน profile จริงจาก backend
powerctl performance    # ปักหมุด performance จนเลือก auto
powerctl balanced
powerctl power-saver
powerctl auto           # กลับไปตามการเสียบปลั๊ก
```

Quickshell และ CLI เรียก interface เดียวกัน สถานะอ่านจาก backend ทุกครั้ง ไม่มี applied cache
ที่อาจรายงานสำเร็จทั้งที่เปลี่ยนไม่ได้ ถ้าคำสั่งล้มเหลวหรืออ่านค่ากลับมาไม่ตรง
จะคืน error และกลับไปใช้ policy ก่อนหน้า daemon จะลองใหม่ในรอบถัดไป
เครื่องใหม่ต้องเปิด `power-profiles-daemon` ด้วย `sudo systemctl enable --now power-profiles-daemon`
หากไม่มี backend นี้จะใช้ writable platform_profile แทน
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

ไฟล์ต้นฉบับของธีมอยู่ใน Git ส่วนไฟล์ active และสถานะอยู่ที่
`${XDG_STATE_HOME:-~/.local/state}/dotfiles/theme/` การสลับธีมไม่เขียน tracked files
`theme-switcher restore` ใช้ค่าที่เลือกไว้ และ `--no-reload` ใช้สำหรับ installer / tests
Btop เก็บ preferences ที่เขียนเองไว้ใน state directory ด้วย

`./install.sh --link` ย้าย symlink แบบทั้ง directory รุ่นเดิมเป็น directory จริงและ link รายไฟล์
ของเดิมถูกสำรองไว้ใน `~/.config_backup_<timestamp>/` ตาม path เดิม
ใช้ `${XDG_CONFIG_HOME:-~/.config}` สำหรับ config และ `links.manifest` เป็นรายการร่วมกับ doctor

---

## 💻 Developer Workflow

Kitty ใช้ Zsh เป็น shell หลัก ส่วนการเปิด Bash โดยตรงจะอยู่ใน Bash ตามที่สั่ง
Zsh และ Bash ใช้ mise เลือก runtime ตามโปรเจกต์ และมี shortcut `ws`, `wsw`, `wsp`, `wsl`, `wsd`, `wsn`, `wss`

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

เก็บค่ารายเครื่องใน `~/.zshrc.local` หรือ `~/.bashrc.local`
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
  mise run lint     # ตรวจสอบ syntax, shellcheck, stylua, JSONC/TOML/YAML
  mise run test     # lint + installation/power regression tests ในพื้นที่ชั่วคราว
  mise run format   # จัด format โค้ด shell และ lua
  ```

---

## 🛠️ การแก้ไขและ Customize

เนื่องจาก config ต้นฉบับเชื่อมโยงรายไฟล์ไปยัง `~/.config/` จึงสามารถแก้ไขไฟล์ในโฟลเดอร์ `~/dotfiles` ได้โดยตรง และการตั้งค่าจะทำงานทันที:

* **Hyprland**: `~/dotfiles/.config/hypr/hyprland.lua`
* **Quickshell**: `~/dotfiles/.config/quickshell/desktop/shell.qml` (แถบบน) และ `status.py` (ข้อมูลเครื่อง); แก้ QML แล้ว reload อัตโนมัติ หรือใช้ `desktop-shell reload` สี Dark/Light ตาม `theme-switcher` ส่วนแถบเพลงอยู่ใน `quickshell/spotify/`
* **Workspace Overview**: `Super+Tab` เปิดภาพย่อแยกตามจอ คลิกหรือกด `1`–`9` / `0` เพื่อสลับ workspace และกด `Esc` เพื่อปิด
* **Kitty**: `~/dotfiles/.config/kitty/kitty.conf`
* **Zsh & Aliases**: `~/dotfiles/shell/.zshrc`
* **Private Secrets / Environment**: บันทึกใน `~/.zshrc.local` (ไฟล์นี้จะถูกเรียกใช้อัตโนมัติและไม่เข้า Git)

## กติกาการเพิ่มเครื่องมือ

- ระบุว่าเพิ่มความสามารถอะไรหรือแทนเครื่องมือเดิมตัวไหน
- เพิ่ม dependency ใน `packages/` และ link ใน `links.manifest` เมื่อจำเป็น
- ให้สถานะตอนใช้งานอยู่ใน XDG state/runtime directory; ให้ hardware-specific settings อยู่ใน `hosts/`
- ให้ UI และ doctor อ่านผ่าน interface เดียวกับผู้เรียกอื่น

ใช้ Zsh เป็น shell หลัก Fuzzel เป็น launcher และ Nautilus เป็น file manager GUI
กำหนด `FILEMANAGER` เพื่อเลือก File Manager อื่นได้
การเพิ่มเครื่องมือไม่จำเป็นต้องเพิ่ม abstraction หรือ module ใหม่ทุกครั้ง
