# โปรแกรมและค่าเริ่มต้นของเครื่อง

ตรวจและปรับเมื่อ **13 ตุลาคม 2026** จากแพ็กเกจที่ติดตั้ง, Desktop launchers,
AppImages, คำสั่งใน `~/.local/bin` และ config ของ dotfiles
รายการนี้สรุปแอปและเครื่องมือที่ใช้งาน ไม่รวม dependency และแพ็กเกจระบบทุกตัว

## ตัวหลักและตัวเลือก

| หน้าที่ | ตัวหลัก | ตัวเลือก / การใช้งานร่วมกัน |
| --- | --- | --- |
| Terminal | Kitty | Ghostty เป็นตัวเลือก; Alacritty รอถอน |
| File Manager | Nautilus + Sushi | Yazi ใช้ใน Terminal; Thunar รอถอน |
| Browser | Firefox | Chrome สำหรับเว็บงานและ automation ที่ตั้งไว้ |
| Code Editor | Zed | Antigravity เป็นตัวเลือกสำหรับ workflow ของมัน |
| Coding Agent Workspace | Orca IDE | Em Dash และ Multica ยังติดตั้งไว้สำหรับทดลอง |
| AI / Agent | เลือกตามงาน | Claude Desktop, Claude CLI, Codex CLI และ Hermes |
| Editor ใน Terminal | Micro สำหรับการแก้ไฟล์ทั่วไป | Vim / Nano ตามความถนัด |
| Terminal Multiplexer | เลือก Tmux หรือ Zellij ตาม workflow | ทั้งสองตัวยังติดตั้ง; Kitty มี tabs และ splits อยู่แล้ว |
| Notifications | Mako | SwayNC รอถอน; autostart และ Do Not Disturb ใช้ Mako |
| Display Profiles | Kanshi + `hosts/` | nwg-displays ช่วยจัดจอ; บันทึกค่าถาวรใน host layer |
| System Monitor | Btop | Glances สำหรับการติดตามเพิ่มเติม |
| AUR Helper | Yay | Paru รอถอน; installer รองรับ Paru บนเครื่องอื่น |
| GUI Package Manager | เลือกตามความถนัด | Shelly / CachyOS Package Installer ยังติดตั้ง |
| PDF Viewer | Papers | PdfCraft สำหรับทดลอง; Chrome ยังเปิด PDF ได้ |
| Image Viewer | imv (`imv-dir`) | รองรับ Wayland แท้, เปิดรูปเดี่ยวหรือทั้งโฟลเดอร์แบบ Floating |
| Word Processing | LibreOffice Writer | WordCraft แบบ AppImage สำหรับทดลองกับไฟล์งานจริง |
| Spreadsheet | LibreOffice Calc | GridCraft แบบ AppImage สำหรับทดลองกับสูตรและไฟล์งานจริง |
| Design | Open Design Native Desktop | ใช้แพ็กเกจ `open-design-desktop` |
| Image Upscaling | Upscayl | ทำงานคนละหน้าที่กับ Open Design |
| Audio | PipeWire + WirePlumber | EasyEffects ปรับเสียง; Pavucontrol จัดการ volume และ routing |
| Screenshot | `smart-snip` | Grim, Slurp, Swappy และ wl-clipboard ทำงานร่วมกัน; มี Hyprshot ด้วย |
| Screen Recording | `screen-record` + wf-recorder | ใช้ script ของ repo |
| Runtime / Python Tools | Mise + UV | Mise จัดการ runtime; UV จัดการงาน Python |
| API / Notes / Work Chat | Bruno, Obsidian, Discord, Teams | ใช้ตามงาน |
| Office App Launcher | ArtCraft Launcher | จัดการ WordCraft, GridCraft และ PdfCraft |
| Music | Spotify / YouTube Music CLI | เลือกตามบริการที่ใช้ |
| Gaming | Steam, Heroic, Lutris, Faugus | Moonlight ใช้สตรีมเกม |
| VPN | Tailscale, Wireguird, OpenFortiVPN | NetworkManager มี VPN plugins; เลือกตามเครือข่ายที่ต้องเชื่อมต่อ |

## สิ่งที่ปรับแล้ว

- Hyprland ใช้ Nautilus เป็น File Manager เริ่มต้น และยังรองรับ `FILEMANAGER` override
- `packages/desktop.txt` ใช้ Nautilus, Sushi, Papers และ imv
- ค่าเปิดรูปภาพของเครื่องนี้เปลี่ยนเป็น `imv-dir.desktop` รองรับทั้ง PNG, JPEG, WebP, GIF, SVG และฟอร์แมตภาพทั่วไป
- `install.sh --link` ตั้ง Nautilus สำหรับโฟลเดอร์, Papers สำหรับ PDF และ imv สำหรับรูปภาพเมื่อมีโปรแกรมติดตั้งแล้ว
- Hyprland มี window rule ให้ imv แสดงแบบ Floating กึ่งกลางจอขนาด 80% และมี config ประจำ repo ที่ `.config/imv/config`
- `packages/aur.txt` มี `nautilus-open-any-terminal`, `orca-ide-bin`,
  `open-design-desktop` และ `artcraft-launcher`
- หมวด AUR ใช้ Yay ก่อน และใช้ Paru เป็น fallback; เรียก helper ด้วยผู้ใช้ปัจจุบัน
- Doctor ตรวจ Nautilus, Sushi และ Papers
- Open Design ชุดเก่าใช้ไม่ได้: wrapper ชี้ไป source checkout ที่ไม่มีอยู่
  และไฟล์ AppImage มีเพียงข้อความ `Not Found`
- สำรอง wrapper, AppImage และ launcher เก่าไว้ใต้
  `~/.local/state/dotfiles/program-cleanup/20261013-095712/`
  แล้วเปลี่ยน `~/.local/bin/open-design` ให้ชี้ไป `/usr/bin/open-design-desktop`
  เมนูแอปใช้ launcher ของแพ็กเกจแทนชุดเก่า

## ขั้นตอนที่ยังค้างบนเครื่องนี้

**Alacritty, Thunar, SwayNC และ Paru ยังติดตั้งอยู่** ณ เวลาที่บันทึก
ตรวจ dependency แล้วสามารถถอนเฉพาะสี่แพ็กเกจนี้ได้ แต่ `sudo` ต้องใช้รหัสผ่านของผู้ใช้
ยังไม่ได้ทดลองเปรียบเทียบ Em Dash / Multica กับงานจริง จึงเก็บไว้เป็นตัวเลือก

ถอนโปรแกรมซ้ำด้วยคำสั่งนี้ใน Terminal:

```bash
sudo pacman -R alacritty thunar swaync paru
```

ใช้ `-R` เพื่อถอนเฉพาะแพ็กเกจที่ระบุ โดยเก็บ dependency และ config ของผู้ใช้ไว้
หรือใช้ wizard ที่เตรียมไว้บนเครื่องนี้ ซึ่งตรวจแพ็กเกจที่เหลือและบันทึกรายการก่อนถอน:

```bash
bash ~/.local/state/dotfiles/program-cleanup/finish-cleanup.sh
```

Wizard เป็นไฟล์เฉพาะเครื่อง ไม่ได้เก็บใน Git
หากต้องการติดตั้งสี่โปรแกรมคืน:

```bash
sudo pacman -S --needed alacritty thunar swaync paru
```

## ติดตั้งบนเครื่องใหม่

```bash
./install.sh --packages desktop
./install.sh --packages aur
./install.sh --link
gsettings set com.github.stunkymonkey.nautilus-open-any-terminal terminal kitty
```

หมวด `aur` ต้องมี Yay หรือ Paru ก่อน ส่วน `--all` และ `--packages all`
ติดตั้งเฉพาะ `core`, `desktop`, `dev`
Em Dash และ Multica ติดตั้งเพิ่มแยกได้:

```bash
yay -S --needed emdash-bin multica-desktop-bin
```

การตั้ง PDF/โฟลเดอร์และการแก้ Open Design บนเครื่องนี้ทำแล้ว
การจัด GUI Package Manager, Multiplexer และแอป Office เป็นการแนะนำตัวหลัก
ยังไม่ได้ถอนตัวเลือกเหล่านั้นหรือเปลี่ยนค่าเริ่มต้นของเอกสาร Office

## การตรวจสอบ

- `./scripts/lint.sh` ผ่าน
- `python -m unittest discover -s tests -v` ผ่านทั้ง 23 tests
- `./scripts/doctor.sh` ผ่าน 108 checks, ไม่มี warnings หรือ failures
- ตรวจคำสั่งเปิด PDF และ symlink Open Design หลังเปลี่ยนแล้ว

ดูขั้นตอนติดตั้งเพิ่มเติมใน [README.md](README.md) และบทบาทเครื่องมือใน [TOOLS.md](TOOLS.md)
