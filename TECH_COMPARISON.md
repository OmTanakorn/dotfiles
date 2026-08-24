# ⚔️ Tech Stack Comparison: Rumda vs Tanakorn (Current)

ตารางเปรียบเทียบเทคโนโลยีและโปรแกรมระหว่าง **Rumda Dotfiles** กับ **Dotfiles ปัจจุบันของคุณ** เพื่อใช้อ้างอิงในการทดลองอัปเกรดหรือสลับเครื่องมือในอนาคต

---

## 📊 ตารางเปรียบเทียบหมวดหมู่หลัก (Overview)

| หมวดหมู่ (Category) | 🐱 Rumda (Reference) | ⚡ Tanakorn (Current Setup) | สิ่งที่น่าลองเปลี่ยน/ทดลอง |
| :--- | :--- | :--- | :--- |
| **OS / Base Distro** | Fedora Linux | **CachyOS (Arch Linux)** | CachyOS มี Kernel ปรับแต่งความเร็วดีกว่าอยู่แล้ว |
| **Compositor / WM** | Hyprland (Standard `.conf`) | **Hyprland (Lua bindings `hyprland.lua`)** | ของคุณใช้ Lua ทันสมัยและยืดหยุ่นกว่า |
| **Hyprland Plugins** | `borders-plus-plus` (Double borders) | `waybar-fix.so` (C shared library) | ลองเพิ่ม `borders-plus-plus` เพื่อทำขอบ 2 ชั้น |
| **Status Bar & Widgets** | **Quickshell** (QML / Qt Quick / JS) | **Waybar** (CSS + JSONc) | **ไฮไลท์สำคัญ**: Quickshell ทำ Animation / แมวขยับได้ |
| **Control Dashboard** | Quickshell Dashboard (GitHub graph, Media, Sliders) | None (ใช้ Waybar popovers / tray) | สร้าง Dashboard แบบ macOS ด้วย Quickshell |
| **App Launcher** | Rofi (Wayland) | **Rofi + Fuzzel + Nwg-drawer** | คุณมี Launcher หลากหลายกว่า |
| **Terminal** | Alacritty / Ghostty | **Kitty** | Kitty ฟีเจอร์ครบมาก (มี Ligatures, Image protocol) |
| **Shell & Prompt** | Zsh | **Zsh (Oh-My-Zsh) + Fish + Starship** | Starship คุม Prompt ได้สวยและข้าม Shell ได้ |
| **Code Editor** | **Neovim (NvChad base)** | **Zed** | ลอง NvChad ถ้าอยากได้ TUI Editor โทนเดียวกับระบบ |
| **File Manager** | **Yazi** (TUI) + Thunar/Nautilus | Thunar (GUI) | **แนะนำ**: Yazi เร็วมาก รองรับ Image Preview ใน Terminal |
| **Notification** | Mako | **Mako** | *ใช้ตัวเดียวกัน* |
| **System Monitor** | Btop + Bpytop | **Btop** | *ใช้ตัวเดียวกัน* |
| **Display Manager** | Hyprland native | **Kanshi + Nwg-displays** | คุณจัดการหลายจอได้ดีกว่า |
| **Wallpaper Engine** | AWWW / SWWW | **Waypaper** (GUI frontend ของ swww/hyprpaper) | Waypaper ใช้งานสะดวกกว่าเพราะมี GUI |
| **Lock & Idle** | Hyprlock | **Hyprlock + Hypridle** | *ใช้ตัวเดียวกัน* |
| **Screenshot & Tools**| Grim + Slurp + Swappy + Tesseract (OCR) | Grim + Slurp + Swappy | ติดตั้ง `tesseract` เพิ่มเพื่อทำ OCR ก๊อปข้อความจากภาพ |
| **Theming System** | Dynamic Bash Scripts (`hyprtheme.sh`) | Symlinked Configs + Centralized `THEME.md` | สามารถรวมทำเป็นสคริปต์สลับ Dark/Light ได้ |
| **Main Fonts** | `Dogica` (Pixel), `Terminess Nerd Font` | `MesloLGS Nerd Font`, `JetBrains Mono` | ลงฟอนต์ `Dogica` เพิ่มถ้าอยากได้ฟีล Pixel Art |

---

## 🎯 รายละเอียดเทคโนโลยีเด่นของ Rumda ที่น่าทดลอง:

### 1. **Quickshell (Qt Quick / QML Desktop Shell)**
* **คืออะไร**: Framework สร้าง Desktop UI ด้วย QML/JavaScript แทน Waybar
* **จุดเด่น**:
  * ทำแอนิเมชันลื่น 60 FPS (เช่น น้องแมววิ่ง/กระโดดแบบเฟรมต่อเฟรม)
  * ทำ Dashboard แผงควบคุมสไตล์ iOS/macOS พร้อมกราฟ GitHub Commit
  * ทำ Pop-out Slider ปรับเสียง/แสงแบบโมเดิร์น
* **คำสั่งติดตั้งบน Arch/CachyOS**:
  ```bash
  paru -S quickshell-git  # หรือ yay -S quickshell-git
  ```

### 2. **Hyprland Plugin: `borders-plus-plus`**
* **คืออะไร**: ปลั๊กอินของ Hyprland สำหรับทำ **ขอบหน้าต่างซ้อน 2 ชั้น (Double Border)**
* **จุดเด่น**: ทำขอบในสีนึง ขอบนอกอีกสีนึงแบบใน Rumda
* **คำสั่งติดตั้ง**:
  ```bash
  hyprpm update
  hyprpm add https://github.com/hyprwm/hyprland-plugins
  hyprpm enable borders-plus-plus
  ```

### 3. **Yazi (Terminal File Manager)**
* **คืออะไร**: ตัวจัดการไฟล์ใน Terminal ที่เขียนด้วยภาษา Rust (เร็วที่สุดในปัจจุบัน)
* **จุดเด่น**: มี Preview รูปภาพ วิดีโอ PDF โค้ดใน Terminal ทันที และคุมด้วยคีย์บอร์ดแบบ Vim
* **คำสั่งติดตั้ง**:
  ```bash
  sudo pacman -S yazi
  ```

### 4. **Tesseract OCR (Text Extraction from Screenshot)**
* **คืออะไร**: ดึงข้อความภาษาอังกฤษ/ไทยจากภาพหน้าจอเข้า Clipboard ทันที
* **คำสั่งลัดที่ Rumda ใช้**:
  ```bash
  grim -g "$(slurp)" - | tesseract - - | wl-copy
  ```

### 5. **Retro Fonts (Dogica & Terminess)**
* **Dogica**: ฟอนต์แนว 8-bit Pixel Art
* **Terminess Nerd Font**: ฟอนต์ Bitmap สไตล์ Terminal เรโทรยุค 90s
