# ⚔️ Tech Stack Comparison: Rumda vs Tanakorn

อัปเดตจาก config และสถานะเครื่องจริงเมื่อ **25 สิงหาคม 2026** เอกสารนี้ใช้เป็นรายการทดลอง ไม่ได้หมายความว่าเครื่องมือฝั่ง Rumda ดีกว่าในทุกกรณี

---

## 📊 ภาพรวม

| หมวดหมู่ | 🐱 Rumda (Reference) | ⚡ Tanakorn (Current) | สถานะ / สิ่งที่ควรทำต่อ |
| :--- | :--- | :--- | :--- |
| **OS / Base Distro** | Fedora Linux | **CachyOS (Arch Linux)** | ใช้ต่อได้ ประสิทธิภาพควรวัดกับ workload จริง ไม่ควรสรุปจากชื่อ distro/kernel อย่างเดียว |
| **Compositor / WM** | Hyprland | **Hyprland 0.56 + Lua config** | Lua เป็นรูปแบบ config หลักของ Hyprland รุ่นใหม่แล้ว |
| **Hyprland Plugins** | `borders-plus-plus` | **GloView ทำงานอยู่**; `borders-plus-plus` ถูก enable ใน hyprpm แต่ยังไม่ถูก load | รอ/ตรวจ plugin build ที่ตรงกับ Hyprland 0.56 ก่อนใช้งานจริง |
| **App Launcher** | Rofi | **Fuzzel** | ใช้ launcher เดียวสำหรับแอปและเมนู |
| **Terminal** | Alacritty / Ghostty | **Kitty** | ใช้ต่อได้ รองรับ image protocol และ integration ครบ |
| **Shell & Prompt** | Zsh | **Zsh + Starship** | ใช้ Starship เป็น prompt กลางได้ดี |
| **Code Editor** | Neovim / NvChad | **Zed (`zeditor`)** | แก้ `SUPER+C` ให้เรียกคำสั่งที่ติดตั้งจริงแล้ว |
| **File Manager** | Yazi + GUI file manager | **Thunar + Yazi** | `SUPER+E` เปิด Thunar; ใช้ `yy` เมื่อต้องการ Yazi |
| **Notification** | Mako | **Mako** | ใช้ตัวเดียวกัน |
| **System Monitor** | Btop + Bpytop | **Btop** | เพียงพอแล้ว |
| **Display / Monitor Management** | Hyprland output config | **Hyprland + Kanshi + Nwg-displays** | รองรับหลายจออยู่แล้ว; หมวดนี้ไม่ใช่ Display Manager/Login Manager |
| **Wallpaper** | AWWW / SWWW | **Waypaper + AWWW backend** | Waypaper เป็น GUI และ AWWW เป็น backend ที่ config ใช้อยู่จริง |
| **Lock & Idle** | Hyprlock | **Hyprlock + Hypridle** | ใช้ตัวเดียวกัน |
| **Screenshot & OCR** | Grim + Slurp + Swappy + Tesseract | **Grim + Slurp + Swappy + `ocr-snip` + Tesseract (`tha+eng`)** | ติดตั้งและทดสอบใช้งานผ่าน `SUPER+SHIFT+X` แล้ว |
| **Theming System** | Dynamic scripts | **Dark/Light theme switcher** | มีอยู่แล้ว; Waybar ใช้สีจาก CSS palette และ theme switcher ไม่แก้ `hyprland.lua` อีกต่อไป |
| **Dev Environment** | Project-specific scripts | **mise + fnm fallback + uv** | เตรียม config และ tasks แล้ว; ติดตั้งชุด dev ด้วย `install-dotfiles-packages dev` |
| **Editor Workflow** | NvChad commands | **Zed global tasks + project trust** | สั่ง dev/test/lint/watch ผ่าน `mise` และตรวจ repo ใหม่ก่อนอนุญาต project config |
| **Quality Gate** | ไม่ระบุ | **ShellCheck + Shfmt + Lua checks + pre-commit + CI** | lint script ผ่านใน Arch container แล้ว |
| **Shell History / Git UX** | Zsh history | **Atuin local-only + Git Delta + LazyGit** | config พร้อม secret filters; package และ Git defaults ใช้ `setup-dev-tools` |
| **Fonts** | Dogica / Terminess | **Silkscreen + MesloLGS Nerd Font + JetBrains Mono** | ฟอนต์ retro เพิ่มได้ตามรสนิยม ไม่ใช่งานจำเป็น |

---

## ✅ สิ่งที่ทำแล้วใน Dotfiles ชุดนี้

### 1. Zed และ File Manager

- `SUPER + C` เปิด Zed ด้วยคำสั่ง `zeditor`
- `SUPER + E` เปิด GUI file manager
- `SUPER + E` เปิด Thunar; `yy` เปิด Yazi จาก shell เมื่อต้องการ

### 2. OCR ภาษาไทยและอังกฤษ

คีย์ลัด `SUPER + SHIFT + X` เรียก `ocr-snip` ซึ่งจับพื้นที่หน้าจอ อ่านภาษา `tha+eng` และคัดลอกผลลัพธ์เข้า clipboard ทดสอบใช้งานจริงแล้ว

แพ็กเกจที่ติดตั้งอยู่:

- `tesseract 5.5.3`
- `tesseract-data-eng 4.1.0`
- `tesseract-data-tha 4.1.0`

คำสั่งสำหรับติดตั้งเครื่องใหม่หรือกู้ dependency:

```bash
sudo pacman -S --needed tesseract tesseract-data-eng tesseract-data-tha
```

สามารถเปลี่ยนภาษาเฉพาะครั้งได้ เช่น:

```bash
OCR_LANGUAGES=eng ocr-snip
```

### 3. Theme switching

- Waybar format ไม่ฝังสีเฉพาะ dark theme ไว้ใน JSON แล้ว
- สีปกติ, warning และ danger มาจาก CSS palette ของแต่ละ theme
- Hyprland border เปลี่ยนแบบ live ผ่าน `hyprctl`; script ไม่ใช้ `sed` แก้ config หลัก
- รันผ่าน `theme dark`, `theme light`, `theme toggle` หรือ `theme-switcher toggle`

### 4. Developer productivity

- `mise.toml` รวมคำสั่ง `dev`, `lint`, `test` และ `format` ของ dotfiles
- Zed มี global tasks สำหรับ workflow ที่ใช้ `mise` และปิด `trust_all_worktrees`
- Atuin ตั้งเป็น local-only, ปิด network update/sync และกรองรูปแบบ secret เพิ่มเติม
- `.pre-commit-config.yaml` และ GitHub Actions เรียก quality gate ตัวเดียวกัน
- `packages/*.txt` แยก core/dev/desktop packages สำหรับสร้างเครื่องใหม่
- `dotfiles-doctor` ตรวจ command, symlink, config, Hyprland และ Docker
- Hyprland autostart เหลือเส้นทางเดียวและป้องกัน background process ซ้ำเมื่อ reload

ติดตั้งและเปิดใช้เครื่องมือ dev:

```bash
install-dotfiles-packages dev
setup-dev-tools
exec zsh
```

---

## 🧪 สิ่งที่ยังเป็นงานทดลอง

### borders-plus-plus

Repository ถูกเพิ่มและ plugin ถูก mark ว่า enabled แล้ว แต่ `hyprctl plugins list` ยังพบเฉพาะ GloView จึงยังไม่ควรใส่ plugin options จนกว่า binary จะถูก build/load ให้ตรงกับ Hyprland รุ่นปัจจุบัน

ตรวจสถานะด้วย:

```bash
hyprpm list
hyprctl plugins list
```

### Retro Fonts / NvChad

เป็นการเปลี่ยนด้านหน้าตาและ workflow ไม่ได้แก้ข้อจำกัดของระบบปัจจุบัน ควรทำเมื่ออยากใช้จริงมากกว่าติดตั้งเพียงเพื่อให้เหมือน reference
