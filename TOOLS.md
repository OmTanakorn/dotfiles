# 🛠️ Dotfiles Tooling & Architecture Guide

คู่มือสรุปรายการเครื่องมือ (Tools), สถาปัตยกรรม (Architecture), และเหตุผลในการเลือกใช้แต่ละส่วนประกอบใน **Tanakorn's Personal Dotfiles & Hyprland Setup**

---

## 🧭 ปรัชญาการออกแบบ (Design Philosophy)

* **Performance & Low Latency:** เลือกใช้เครื่องมือที่คอมไพล์ด้วย Rust/C/C++ ทำงานเร็ว ไม่หน่วง กินแรมน้อย
* **Wayland-Native:** ทุกแอปพลิเคชันและยูทิลิตีทำงานบน Wayland โดยตรง (ไม่พึ่งพา XWayland โดยไม่จำเป็น)
* **Reproducible & Self-Healing:** มีระบบตรวจเช็คตัวเอง (`dotfiles-doctor`), ลินท์โค้ดอัตโนมัติ (`lint.sh`), และตัวติดตั้งคำสั่งเดียว (`install.sh --all`)
* **Multi-Machine Single Branch:** รองรับหลายเครื่อง (บ้าน/ออฟฟิศ) บน Git branch `main` เดียวกันผ่าน Host Layers

---

## 📑 สรุปเครื่องมือแยกตามหมวดหมู่

### 1. 🖥️ Window Management & Display

| เครื่องมือ | หน้าที่ (Role) | ทำไมถึงเลือกใช้ / เหตุผล (Why & Rationale) |
| :--- | :--- | :--- |
| **Hyprland** (`hyprland.lua`) | Wayland Tiling Compositor | ตัวจัดการหน้าต่างหลัก มีความลื่นไหลสูง แอนิเมชันสวยงาม ปรับแต่งได้ละเอียด และใช้ Lua config แทนไฟล์ config ธรรมดา ช่วยให้เขียน logic, loop, และเงื่อนไขต่าง ๆ ได้ยืดหยุ่น |
| **Kanshi** | Monitor Profile Autodetect | ตรวจจับและสลับ Layout จอแสดงผลอัตโนมัติ (เช่น จอโน้ตบุ๊กเดี่ยว ⇄ จอต่อพ่วงในห้องทำงาน) โดยไม่ต้องกดตั้งค่าใหม่ทุกครั้งที่เสียบ Dock |
| **GloView** | Overview / Window Exposé | Plugin เสริมของ Hyprland เพื่อดูภาพรวมของหน้าต่างทั้งหมดใน Workspace เหมือนใน macOS Mission Control |
| **Waypaper + Awww** | Wallpaper Manager | Waypaper เป็น GUI เลือกภาพพื้นหลังที่ใช้งานง่าย และ Awww (swww backend) มี Transition สลับภาพที่นุ่มนวลและไม่กระตุก |

---

### 2. 📊 Status Bar & Menus

| เครื่องมือ | หน้าที่ (Role) | ทำไมถึงเลือกใช้ / เหตุผล (Why & Rationale) |
| :--- | :--- | :--- |
| **Quickshell** (`scripts/desktop-shell`) | Status Bar บนทุกจอ | QML พร้อม workspace, window title, media, CPU/RAM/อุณหภูมิ/พัดลม/disk/updates, ปฏิทิน, keep awake, ภาษา, เสียง/ไมค์, network, Bluetooth, battery saver, tray และ power menu; ใช้สี Rumda Dark/Light เดิม |
| **Waybar (สำรอง)** (`scripts/waybar`) | แถบเดิม | เก็บ config และ launcher เดิมไว้สำหรับย้อนกลับ แต่ไม่เริ่มอัตโนมัติและไม่ใช่ dependency ของ desktop แล้ว |
| **Fuzzel** | Application Launcher & Menu | เมนูคำสั่งแบบ dmenu สำหรับ Wayland โดยเฉพาะ เร็วมาก สตาร์ตทันที ใช้เป็นแกนกลางสร้างเมนูเลือกเน็ตเวิร์ก, เสียง, และ Power menu |

แก้แถบบนที่ `.config/quickshell/desktop/shell.qml` แล้ว Quickshell reload ให้อัตโนมัติ
ข้อมูลเครื่องมาจาก `status.py` เพียง process เดียวร่วมกันทุกจอ รองรับ IPC ของ Hyprland Lua
เรียก `desktop-shell` เพื่อเปิด หรือ `desktop-shell reload` เพื่อโหลดใหม่
`CTRL + SUPER + R` reload เดสก์ท็อปพร้อมแถบใหม่ ส่วน `SUPER + SHIFT + T` สลับธีมตามเดิม
คลิกนาฬิกาเพื่อเปิด/ปิดปฏิทิน คลิกกลางที่เสียง/ไมค์เพื่อ mute และเลื่อน wheel เพื่อปรับเสียง
คลิกสถานะ CPU ทางขวาเพื่อเปิดแผง System: RAM, อุณหภูมิ, พัดลม, disk และ updates
คลิก Power & fan เพื่อเปิดเมนูพัดลม และ Package updates เพื่ออัปเดตผ่าน terminal
แถบบนสูง 40px ชิดขอบจอ มุมล่างโค้ง 8px ใช้ Noto Sans และสีม่วงเฉพาะสถานะสำคัญ รายละเอียดเครื่องอยู่ในแผงแทนกรอบย่อยบนแถบ
แบตเตอรี่แสดงเมื่อ kernel รายงานอุปกรณ์เท่านั้น

Control Center เปิดจากไอคอน settings มุมขวาสุด หรือ `CTRL + SUPER + A`
รวม Wi-Fi/Bluetooth toggle, เสียง/ไมค์พร้อม mute และเลือกอุปกรณ์, ความสว่างหน้าจอโน้ตบุ๊ก,
power profile (ผ่าน battery-saver), โหมด Auto, keep awake, Do Not Disturb และทางลัด Lock/Power
ปิดด้วย Escape, คลิกนอกแผง หรือปุ่ม ×; เปิดได้ทีละจอและตามจอที่ใช้งานเมื่อกดคีย์ลัด
`desktop-shell control [ชื่อจอ]` เปิด/ปิดจาก terminal ได้เช่นกัน
หน้าตาอยู่ใน `.config/quickshell/desktop/ControlCenter.qml` คำสั่งที่ตรวจผลสำเร็จอยู่ใน `actions.py`
อุปกรณ์ที่ไม่มีจะแสดง unavailable และปิดปุ่มควบคุม; ความสว่างจอภายนอกไม่ได้ใช้ backlight ของโน้ตบุ๊ก

---

### 3. 🎙️ Audio & Voice Processing

| เครื่องมือ | หน้าที่ (Role) | ทำไมถึงเลือกใช้ / เหตุผล (Why & Rationale) |
| :--- | :--- | :--- |
| **PipeWire + WirePlumber** | Modern Audio Server | Low-latency audio server ทดแทน PulseAudio/JACK รองรับการ Route ช่องสัญญาณเสียงอย่างอิสระ |
| **EasyEffects** (v8) | Realtime DSP Audio Pipeline | จัดการตัดเสียงรบกวนและแก้ปัญหาเสียงสะท้อนไมค์หูฟัง 3.5mm ด้วย Noise Gate (`-38dB`), RNNoise AI, EQ และ Compressor (ดูรายละเอียดใน [`AUDIO.md`](AUDIO.md)) |
| **ALSA Mic Boost Guard** | Script ล็อกเกน Mic Boost = 1 | ล็อกเกนผ่าน `amixer` ใน `hyprland.lua` เพื่อป้องกันไม่ให้ไมค์ไวเกินไปจนดูดเสียงจากฟองน้ำหูฟังกลับเข้าไป |
| **`audio-switch`** | Quick Audio Switcher (`SUPER + F10`) | สลับ Output/Input (หูฟัง/ลำโพง/ไมค์) ผ่าน Fuzzel พร้อมบอกระดับเสียงและสถานะ Mute ในคลิกเดียว |
| **`spotify-widget`** | แถบ Spotify เต็มความกว้างขอบล่าง | ใช้ Quickshell/QML แสดงปก ชื่อเพลง ศิลปินและอัลบั้มทางซ้าย ปุ่มควบคุมและเวลาเล่นตรงกลาง ชื่ออุปกรณ์เสียงกับระดับเสียง Spotify ทางขวา โดยเปิดอัตโนมัติจาก Hyprland และใช้ `flock` ป้องกันเปิดซ้อน |

แถบ Spotify อยู่เต็มขอบล่างบนจอที่วางซ้ายสุดและย้ายตามเมื่อเสียบ/ถอดจอ
สูง 36px แนบขอบจอ ไม่มีช่องว่างหรือมุมโค้ง
คลิกปกเพื่อเปิดเครื่องเล่นแบบขยาย: ปกใหญ่ รายละเอียดเพลง/อัลบั้ม seek, shuffle/repeat, ปรับเสียง และปุ่ม Open Spotify
คลิกขวาที่ปกเปิด Spotify โดยตรง ปิดเครื่องเล่นแบบขยายด้วย Escape, × หรือคลิกนอกแผง
ชื่ออุปกรณ์เสียงอัปเดตผ่าน PipeWire กดเพื่อเปลี่ยนอุปกรณ์ผ่าน audio-switch; ตัวเลื่อนเสียงยังควบคุม Spotify เท่านั้น
แถบจองพื้นที่ด้านล่างเพื่อไม่ให้ทับหน้าต่าง และคืนพื้นที่เมื่อซ่อน
ใช้แพ็กเกจ `quickshell` หรือรุ่นที่ติดตั้งเฉพาะผู้ใช้ใน `~/.local/share/quickshell/usr`
หน้าตาและตำแหน่งปรับได้ที่ `.config/quickshell/spotify/shell.qml` เปิดด้วยคำสั่ง `spotify-widget`
กด `SUPER + M` หรือเรียก `spotify-widget toggle` เพื่อซ่อน/แสดงแถบ โดยเพลงยังเล่นต่อ
เรียก `spotify-widget expand` เพื่อเปิด/ปิดเครื่องเล่นแบบขยายจาก terminal
คอมโพเนนต์ Transport, SeekBar และ MusicSlider ใช้ร่วมกันทั้งแถบและเครื่องเล่นแบบขยาย
ทดสอบการลาก seek และกรณีเปลี่ยนเพลง/ไม่มี player ด้วย `/usr/lib/qt6/bin/qmltestrunner -input tests/qml -platform offscreen`

---

### 4. ⚡ Power, Battery & Hardware

| เครื่องมือ | หน้าที่ (Role) | ทำไมถึงเลือกใช้ / เหตุผล (Why & Rationale) |
| :--- | :--- | :--- |
| **`battery-saver`** | Battery Policy Daemon | ตรวจจับการเสียบปลั๊กไฟอัตโนมัติ: เสียบปลั๊กใช้ Profile `balanced`, ถอดปลั๊กสลับเป็น `power-saver`, แบต ≤ 20% แจ้งเตือน และมีคีย์ลัด `CTRL + SUPER + B` |
| **`waybar-fan`** | Waybar adapter for Power & Fan | รองรับเซนเซอร์หลากหลาย (HP Victus, Generic hwmon, MSI EC) แสดงรอบ RPM/อุณหภูมิ และเรียก powerctl เพื่อเปลี่ยน profile; เปอร์เซ็นต์พัดลมใช้ NBFC |
| **power-profiles-daemon** | Kernel CPU Scaling Interface | ตัวกลางปรับ Energy Performance Preference (EPP) ให้เคอร์เนลจัดการ CPU TDP ตามโหมดที่เลือก |

---

### 5. 💻 Terminal & Shell

| เครื่องมือ | หน้าที่ (Role) | ทำไมถึงเลือกใช้ / เหตุผล (Why & Rationale) |
| :--- | :--- | :--- |
| **Kitty** | GPU-Accelerated Terminal | รองรับ TrueColor, Font Ligatures, และ Kitty Graphics Protocol เปิดรูปภาพในเทอร์มินัลได้ทันที |
| **Zsh + Oh-My-Zsh** | Interactive Shells | มี Plugin ซิงค์ประวัติ, เติมคำสั่งอัตโนมัติ (Autosuggestions) และไฮไลต์ไวยากรณ์ (Syntax Highlighting) |
| **Starship** | Fast Shell Prompt (Rust) | เร็ว โหลดข้อมูล Git branch, สถานะ repo, และเวอร์ชันภาษา (Node, Python, Go, Rust) โดยไม่ทำให้เทอร์มินัลช้า |
| **Atuin** | Encrypted Shell History (SQLite) | ค้นหาคำสั่งเก่าที่เคยพิมพ์ด้วย Fuzzy search แบบเต็มหน้าจอ (กด `Ctrl + R` หรือ `Up`) |
| **Eza** | Modern Replacement for `ls` (Rust) | แสดงรายการไฟล์พร้อมไอคอน สีสัน และสถานะ Git (`git status`) แยกตามไฟล์ |
| **Bat** | Cat Clone with Syntax Highlighting (Rust) | แสดงเนื้อหาไฟล์พร้อมเลขบรรทัด ไฮไลต์สีโค้ด และ Git diff indicators |
| **Zoxide** | Smarter `cd` Command (Rust) | จดจำไดเรกทอรีที่เข้าบ่อย กระโดดข้ามโฟลเดอร์ได้อย่างรวดเร็วด้วยคำสั่ง `z` |

---

### 6. 🛠️ Development & Productivity

| เครื่องมือ | หน้าที่ (Role) | ทำไมถึงเลือกใช้ / เหตุผล (Why & Rationale) |
| :--- | :--- | :--- |
| **Zed** | Next-Gen Code Editor (Rust) | Editor ความเร็วสูง โหลดไฟล์ใหญ่ได้ทันที พร้อม Global tasks สำหรับรัน dev/test |
| **Nautilus + Sushi** | GUI File Manager และ File Preview | Nautilus เปิดด้วย `SUPER + E`; Sushi ดูตัวอย่างไฟล์ด้วย Space และส่วนขยาย `nautilus-open-any-terminal` เปิด Kitty ในโฟลเดอร์ |
| **Orca** (`orca-ide-bin`) | Coding Agent Workspace | Workspace หลักสำหรับทำงานกับ coding agents ติดตั้งจากหมวด `aur` |
| **Em Dash / Multica** | Alternative Agent Workspaces | ตัวเลือกทดลอง ติดตั้งแยกด้วย `yay -S --needed emdash-bin multica-desktop-bin` |
| **Papers** | PDF / Document Viewer | ตัวเปิด PDF เริ่มต้นของ Desktop |
| **Open Design** (`open-design-desktop`) | Design Application | ใช้ชุด Native Desktop จากหมวด `aur` |
| **ArtCraft Launcher** (`artcraft-launcher`) | ArtCraft Application Launcher | ติดตั้งและเปิดแอป ArtCraft จากหมวด `aur` |
| **Yazi** | TUI File Manager (Rust) | จัดการไฟล์ผ่านคีย์บอร์ดอย่างรวดเร็ว รองรับการ Preview รูปภาพและโค้ด |
| **Btop** | System Resource Monitor | หน้าต่างแสดงกราฟการใช้งาน CPU, GPU, RAM, Disk และ Process แบบ Realtime |
| **`smart-snip`** | Smart Screenshot | คลิกซ้ายครอปลง Clipboard ทันที / คลิกขวาเปิด Swappy เพื่อวาด ปากกา เน้นข้อความ |
| **`ocr-snip`** | Text Recognition (OCR) | ลากแคปข้อความภาษาไทยและอังกฤษ แปลงเป็นตัวอักษรลง Clipboard ทันทีผ่าน Tesseract |
| **Cliphist + wl-clipboard** | Clipboard History Manager | เก็บประวัติข้อความและรูปภาพที่เคย Copy เรียกดูและวางซ้ำได้ง่าย |
| **`theme-switcher`** | Instant Theme Switcher | สลับโทนสีระบบ Rumda Dark ⇄ Light ได้พร้อมกันทั้งเครื่องในทันที |
| **xh** | Friendly Fast HTTP Tool (Rust) | ส่ง HTTP request และทดสอบ REST API ด้วย syntax สั้น กระชับ สีสวยกว่า curl |
| **dust** | Disk Usage Analyzer (Rust) | วิเคราะห์ขนาดพื้นที่ดิสก์และโฟลเดอร์แบบกราฟต้นไม้ เพื่อหาโฟลเดอร์ที่กินพื้นที่ |
| **difftastic** (`difft`) | Structural Syntax-Aware Diff (Rust) | เปรียบเทียบโค้ดตามโครงสร้าง AST ของภาษา ไฮไลต์เฉพาะ logic ที่เปลี่ยนจริง |
| **grex** | Regex Generator (Rust) | สร้าง Regular Expression อัตโนมัติจากชุดข้อความตัวอย่างที่ป้อนเข้าไป |
| **tokei** | Code Counter & Statistics (Rust) | สรุปจำนวนบรรทัดของโค้ด (LOC), comments และช่องว่างแยกตามภาษาอย่างรวดเร็ว |
| **lazydocker** | Docker Terminal UI (Go) | TUI จัดการคอนเทนเนอร์, อิมเมจ, logs และ volumes ของ Docker แบบครบวงจร |

---

## 🏗️ สถาปัตยกรรมระบบ Multi-Machine (`hosts/`)

```mermaid
graph TD
    MainBranch["Git Branch: main"] --> Shared[".config/ (Shared Rules, Keys, Themes)"]
    MainBranch --> Hosts["hosts/ (Per-Machine Hardware Layer)"]
    
    Hosts --> HostA["hosts/home-hp-victus/ (HP Victus: 144Hz, sensors, kanshi)"]
    Hosts --> HostB["hosts/micro-star-international-co-ltd-gf63-thin-10sc/ (Work MSI: displays, sensors)"]
    Hosts --> HostT["hosts/_template/ (Template for new machine)"]
    
    HostResolver["scripts/host-id"] --> Detection{"Auto-detect Host ID"}
    Detection --> Target["Symlink host.jsonc & kanshi/config"]
```

* **แยกส่วนที่ขึ้นกับฮาร์ดแวร์:** ชื่อจอ, ค่า Refresh rate, path ของเซนเซอร์พัดลม, และ Kanshi profiles ถูกเก็บไว้ที่ `hosts/<id>/`
* **แชร์คอนฟิกกลาง:** Logic การทำงาน, คีย์ลัด, ธีม, สคริปต์ และ Pipeline ทั้งหมดอยู่ที่ `.config/` และ `scripts/`
* **บำรุงรักษาง่าย:** เมื่อปรับปรุงฟีเจอร์ใหม่ แค่ `git push` และ `git pull` ทุกเครื่องจะได้รับอัปเดตทันทีโดยไม่มี Git conflict เรื่องชื่อจอ

---

## 🩺 การตรวจสอบและบำรุงรักษา (Self-Healing)

```bash
dotfiles-doctor    # ตรวจเช็คคำสั่ง, Symlinks และ Syntax ทั้งระบบ (อ่านรายการ links จาก links.manifest)
./scripts/lint.sh  # ตรวจสอบโค้ด Shell, Lua, JSONC, YAML, Python
./install.sh link  # ซิงค์และกู้คืน Symlinks ที่ขาดหายไปอัตโนมัติ
```
