import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: root
    readonly property var guideTheme: theme

    Theme {
        id: theme
    }

    // Comprehensive Hotkeys Data Catalog
    readonly property var allHotkeys: [
        // 🚀 Applications & Launchers
        { "category": "apps", "title": "Application Launcher", "desc": "เปิดเมนูค้นหาและรันโปรแกรม (Fuzzel)", "keys": ["SUPER", "A"], "action": "fuzzel" },
        { "category": "apps", "title": "Toggle Launcher", "desc": "กดปุ่ม Super เดี่ยวๆ เพื่อเปิด/ปิด Launcher", "keys": ["SUPER"], "action": "fuzzel" },
        { "category": "apps", "title": "Terminal Emulator", "desc": "เปิดหน้าต่างเทอร์มินัล Kitty", "keys": ["SUPER", "Return"], "action": "kitty" },
        { "category": "apps", "title": "Terminal (Alternative)", "desc": "เปิดหน้าต่างเทอร์มินัล Kitty", "keys": ["SUPER", "T"], "action": "kitty" },
        { "category": "apps", "title": "File Manager (GUI)", "desc": "เปิดโปรแกรมจัดการไฟล์ Thunar", "keys": ["SUPER", "E"], "action": "thunar" },
        { "category": "apps", "title": "File Manager (Terminal)", "desc": "เปิด Yazi terminal file manager", "keys": ["SUPER", "SHIFT", "E"], "action": "kitty -e yazi" },
        { "category": "apps", "title": "Web Browser", "desc": "เปิดเว็บบราวเซอร์ Firefox", "keys": ["SUPER", "W"], "action": "firefox" },
        { "category": "apps", "title": "Code Editor", "desc": "เปิด Zed Code Editor", "keys": ["SUPER", "C"], "action": "zeditor" },
        { "category": "apps", "title": "Text Editor", "desc": "เปิด Micro Text Editor ในเทอร์มินัล", "keys": ["SUPER", "X"], "action": "micro" },
        { "category": "apps", "title": "Settings App", "desc": "เปิดการตั้งค่าระบบ (System Settings)", "keys": ["SUPER", "I"], "action": "systemsettings" },
        { "category": "apps", "title": "Volume Mixer", "desc": "เปิดหน้าต่างปรับเสียง Pavucontrol", "keys": ["CTRL", "SUPER", "V"], "action": "pavucontrol" },
        { "category": "apps", "title": "Task Manager", "desc": "เปิดหน้าต่างตรวจสอบทรัพยากร Btop", "keys": ["CTRL", "SHIFT", "Escape"], "action": "btop" },
        { "category": "apps", "title": "Office Software", "desc": "เปิดชุดโปรแกรม LibreOffice", "keys": ["CTRL", "SUPER", "SHIFT", "ALT", "W"], "action": "libreoffice" },

        // 🪟 Window Management
        { "category": "windows", "title": "Close Window", "desc": "ปิดหน้าต่างโปรแกรมที่กำลังใช้งานอยู่", "keys": ["SUPER", "Q"], "action": "" },
        { "category": "windows", "title": "Force Kill Window", "desc": "บังคับปิดหน้าต่างทันที (hyprctl kill)", "keys": ["SUPER", "SHIFT", "ALT", "Q"], "action": "" },
        { "category": "windows", "title": "Toggle Fullscreen", "desc": "สลับโหมดเต็มหน้าจอ (Fullscreen)", "keys": ["SUPER", "F"], "action": "" },
        { "category": "windows", "title": "Toggle Maximize", "desc": "สลับโหมดขยายหน้าต่างใหญ่สุด (Maximize)", "keys": ["SUPER", "D"], "action": "" },
        { "category": "windows", "title": "Toggle Float / Tile", "desc": "สลับหน้าต่างระหว่างลอย (Float) กับจัดเรียง (Tile)", "keys": ["SUPER", "ALT", "Space"], "action": "" },
        { "category": "windows", "title": "Pin Window", "desc": "ตรึงหน้าต่างให้อยู่บนสุดตลอดเวลา (Pin)", "keys": ["SUPER", "P"], "action": "" },
        { "category": "windows", "title": "Focus Window", "desc": "เลื่อน Focus ไปหน้าต่างทิศ ซ้าย/ขวา/บน/ล่าง", "keys": ["SUPER", "Arrow Keys"], "action": "" },
        { "category": "windows", "title": "Move Window Position", "desc": "ย้ายตำแหน่งหน้าต่างไปทิศ ซ้าย/ขวา/บน/ล่าง", "keys": ["SUPER", "SHIFT", "Arrow Keys"], "action": "" },
        { "category": "windows", "title": "Move Window (Mouse Drag)", "desc": "คลิกซ้ายค้างแล้วลากเพื่อย้ายหน้าต่าง", "keys": ["SUPER", "Left Drag"], "action": "" },
        { "category": "windows", "title": "Resize Window (Mouse Drag)", "desc": "คลิกขวาค้างแล้วลากเพื่อปรับขนาดหน้าต่าง", "keys": ["SUPER", "Right Drag"], "action": "" },
        { "category": "windows", "title": "Resize Mode (Vim Keys)", "desc": "เข้าโหมดปรับขนาด (ใช้ H/J/K/L หรือลูกศร, ESC เพื่อออก)", "keys": ["SUPER", "R"], "action": "" },
        { "category": "windows", "title": "Screen Zoom In / Out", "desc": "ขยายหรือย่อภาพหน้าจอทั้งระบบ (Zoom Factor)", "keys": ["SUPER", "+ / -"], "action": "" },

        // 🎯 Workspaces & Navigation
        { "category": "workspaces", "title": "Hotkeys Cheat Sheet", "desc": "เปิด/ปิดหน้าต่างดูคีย์ลัดระบบทั้งหมด (Quickshell)", "keys": ["SUPER", "/"], "action": "" },
        { "category": "workspaces", "title": "Workspace Overview", "desc": "เปิด/ปิดหน้าภาพรวมพื้นที่ทำงาน (GloView Overview)", "keys": ["SUPER", "Tab"], "action": "" },
        { "category": "workspaces", "title": "Focus Workspace 1-10", "desc": "สลับไปยัง Workspace หมายเลข 1 ถึง 10", "keys": ["SUPER", "1 .. 9, 0"], "action": "" },
        { "category": "workspaces", "title": "Send Window to WS 1-10", "desc": "ส่งหน้าต่างปัจจุบันไปยัง Workspace 1 ถึง 10", "keys": ["SUPER", "ALT", "1 .. 9, 0"], "action": "" },
        { "category": "workspaces", "title": "Switch Workspace Next/Prev", "desc": "เลื่อนสลับ Workspace ไปทางซ้าย / ขวา", "keys": ["CTRL", "SUPER", "Left / Right"], "action": "" },
        { "category": "workspaces", "title": "Move Window Next/Prev WS", "desc": "ส่งหน้าต่างไปยัง Workspace ซ้าย / ขวา", "keys": ["SUPER", "SHIFT", "PageUp / Dn"], "action": "" },
        { "category": "workspaces", "title": "Toggle Dropdown Terminal", "desc": "เปิด/ปิดหน้าต่าง Dropdown Scratchpad Terminal", "keys": ["SUPER", "` (Grave)"], "action": "" },
        { "category": "workspaces", "title": "Toggle Scratchpad", "desc": "เปิด/ปิดพื้นที่พักหน้าต่างพิเศษ (Special Workspace)", "keys": ["SUPER", "S"], "action": "" },
        { "category": "workspaces", "title": "Send to Scratchpad", "desc": "ส่งหน้าต่างปัจจุบันเข้าพื้นที่พักพิเศษ", "keys": ["SUPER", "ALT", "S"], "action": "" },

        // 📸 Screenshots & Utilities
        { "category": "tools", "title": "Smart Screenshot Snip", "desc": "เลือกพื้นที่จับภาพ: คลิกซ้าย = Copy, คลิกขวา = แต่งใน Swappy", "keys": ["SUPER", "SHIFT", "S"], "action": "" },
        { "category": "tools", "title": "Quick Region Snip", "desc": "เลือกพื้นที่จับภาพแล้ว Copy ลง Clipboard ทันที", "keys": ["SUPER", "ALT", "S"], "action": "" },
        { "category": "tools", "title": "Active Window Screenshot", "desc": "จับภาพเฉพาะหน้าต่างที่กำลังใช้งานลง Clipboard", "keys": ["ALT", "Print"], "action": "" },
        { "category": "tools", "title": "Full Screen Screenshot", "desc": "จับภาพทั้งหน้าจอ (กด Ctrl เพิ่มเพื่อเซฟเป็นไฟล์)", "keys": ["Print", "CTRL + Print"], "action": "" },
        { "category": "tools", "title": "OCR Text Snip", "desc": "แคปภาพเพื่อถอดข้อความไทย/อังกฤษ ลง Clipboard ทันที", "keys": ["SUPER", "SHIFT", "X"], "action": "ocr-snip" },
        { "category": "tools", "title": "Clipboard History", "desc": "เปิดประวัติคลิปบอร์ด ค้นหาและคัดลอกย้อนหลัง", "keys": ["SUPER", "V"], "action": "" },
        { "category": "tools", "title": "Emoji Picker", "desc": "เปิดเมนูค้นหาและเลือกอีโมจิ (Fuzzel Emoji)", "keys": ["SUPER", "."], "action": "" },
        { "category": "tools", "title": "Color Picker", "desc": "เครื่องมือดูดสีจากหน้าจอ #HEX (Hyprpicker)", "keys": ["SUPER", "SHIFT", "C"], "action": "hyprpicker -a" },
        { "category": "tools", "title": "Google Lens / Search Snip", "desc": "เลือกพื้นที่ภาพเพื่อค้นหาผ่าน Google Search", "keys": ["SUPER", "SHIFT", "A"], "action": "" },
        { "category": "tools", "title": "Screen Recording", "desc": "บันทึกวิดีโอหน้าจอ (Super+Shift+Alt+R สำหรับมีเสียง)", "keys": ["SUPER", "SHIFT", "R"], "action": "" },

        // 🔊 Media, Audio & System
        { "category": "system", "title": "Toggle Dark / Light Theme", "desc": "สลับธีมระบบ Rumda Dark ⇄ Rumda Light ทันที", "keys": ["SUPER", "SHIFT", "T"], "action": "theme-switcher toggle" },
        { "category": "system", "title": "Wallpaper Picker", "desc": "เปิดโปรแกรมเลือกภาพพื้นหลัง Waypaper", "keys": ["CTRL", "SUPER", "T"], "action": "waypaper" },
        { "category": "system", "title": "Reload Hyprland & Bar", "desc": "รีโหลดการตั้งค่า Hyprland และ Waybar", "keys": ["CTRL", "SUPER", "R"], "action": "" },
        { "category": "system", "title": "Lock Screen", "desc": "ล็อกหน้าจอ (Hyprlock / Loginctl)", "keys": ["SUPER", "L"], "action": "loginctl lock-session" },
        { "category": "system", "title": "Suspend / Sleep", "desc": "พักหน้าจอและเข้าสู่ Sleep Mode", "keys": ["SUPER", "SHIFT", "L"], "action": "systemctl suspend" },
        { "category": "system", "title": "Power & Session Menu", "desc": "เปิดเมนูปิดเครื่อง / รีสตาร์ต / ล็อกเอาท์ (Wlogout)", "keys": ["SUPER", "Escape"], "action": "wlogout" },
        { "category": "system", "title": "Audio Switch Output", "desc": "สลับอุปกรณ์ขับเสียง (หูฟัง / ลำโพง / จอภาพ)", "keys": ["SUPER", "F10"], "action": "audio-switch" },
        { "category": "system", "title": "Volume Up / Down", "desc": "เพิ่มหรือลดระดับเสียงลำโพง 2%", "keys": ["Volume Up / Dn"], "action": "" },
        { "category": "system", "title": "Toggle Mute Volume", "desc": "เปิด/ปิดเสียงลำโพงชั่วคราว", "keys": ["SUPER", "SHIFT", "M"], "action": "" },
        { "category": "system", "title": "Toggle Mic Mute", "desc": "เปิด/ปิดไมโครโฟนชั่วคราว", "keys": ["SUPER", "ALT", "M"], "action": "" },
        { "category": "system", "title": "Play / Pause Media", "desc": "เล่นหรือหยุดเพลง/วิดีโอชั่วคราว", "keys": ["SUPER", "SHIFT", "P"], "action": "" },
        { "category": "system", "title": "Next / Prev Track", "desc": "เปลี่ยนเพลงถัดไป (Shift+N) หรือเพลงก่อนหน้า (Shift+B)", "keys": ["SUPER", "SHIFT", "N / B"], "action": "" },
        { "category": "system", "title": "Brightness Up / Down", "desc": "เพิ่มหรือลดความสว่างหน้าจอ 5%", "keys": ["Brightness Up/Dn"], "action": "" }
    ]

    property string selectedCategory: "all"
    property bool devPage: false
    property string searchQuery: ""

    // Filtered model calculation
    function getFilteredHotkeys() {
        var query = root.searchQuery.toLowerCase().trim();
        var cat = root.selectedCategory;

        return root.allHotkeys.filter(function(item) {
            // Check category match
            if (cat !== "all" && item.category !== cat) {
                return false;
            }

            // Check query match
            if (query.length === 0) {
                return true;
            }

            var titleMatch = item.title.toLowerCase().indexOf(query) !== -1;
            var descMatch = item.desc.toLowerCase().indexOf(query) !== -1;
            var keysMatch = item.keys.some(function(k) {
                return k.toLowerCase().indexOf(query) !== -1;
            });

            return titleMatch || descMatch || keysMatch;
        });
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: window
            required property var modelData
            screen: modelData

            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }

            color: "transparent"

            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            // Scrim / Backdrop Overlay (Click to Dismiss)
            Rectangle {
                anchors.fill: parent
                color: theme.scrimColor

                MouseArea {
                    anchors.fill: parent
                    onClicked: Qt.quit()
                }
            }

            // Central Cheat Sheet Dialog Card
            Rectangle {
                id: dialogCard
                anchors.centerIn: parent
                width: Math.min(parent.width * 0.90, 1080)
                height: Math.min(parent.height * 0.88, 760)
                radius: 16
                color: theme.bgSurface
                border.width: 1.5
                border.color: theme.borderActive

                Keys.onEscapePressed: {
                    if (root.searchQuery.length > 0) {
                        searchInput.text = "";
                        searchInput.forceActiveFocus();
                    } else {
                        Qt.quit();
                    }
                }

                // Prevent backdrop clicks from closing inside dialog
                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 14

                    // 1. Header Bar
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        // Icon and Title
                        RowLayout {
                            spacing: 10

                            Text {
                                text: "⌨️"
                                font.pixelSize: 24
                            }

                            ColumnLayout {
                                spacing: 2

                                RowLayout {
                                    spacing: 8

                                    Text {
                                        text: "Shortcuts & DEV Guide"
                                        font.family: "Sans-Serif, Inter, sans-serif"
                                        font.pixelSize: 18
                                        font.bold: true
                                        color: theme.fgPrimary
                                    }

                                    KeyBadge {
                                        keyText: "SUPER + /"
                                        theme: theme
                                    }
                                }

                                Text {
                                    text: root.devPage ? "วิธีใช้เครื่องมือ DEV • เลือกข้อความคำสั่งแล้วกด Ctrl+C เพื่อคัดลอก" : "Quick reference cheat sheet for system hotkeys & shortcuts"
                                    font.family: "Sans-Serif, Inter, sans-serif"
                                    font.pixelSize: 11
                                    color: theme.fgMuted
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }

                        // Close Button (×)
                        Rectangle {
                            implicitWidth: 32
                            implicitHeight: 32
                            radius: 16
                            color: closeMouse.containsMouse ? (theme.isLight ? "#D8CBC0" : "#4A3C32") : "transparent"
                            border.width: 1
                            border.color: closeMouse.containsMouse ? theme.borderActive : "transparent"

                            Behavior on color { ColorAnimation { duration: 120 } }

                            Text {
                                anchors.centerIn: parent
                                text: "✕"
                                font.pixelSize: 14
                                font.bold: true
                                color: closeMouse.containsMouse ? theme.statusRed : theme.fgMuted
                            }

                            MouseArea {
                                id: closeMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: Qt.quit()
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            implicitWidth: pageTabs.implicitWidth + 10
                            implicitHeight: pageTabs.implicitHeight + 10
                            radius: 13
                            color: theme.bgInput
                            border.color: theme.borderSubtle

                            RowLayout {
                                id: pageTabs
                                anchors.centerIn: parent
                                spacing: 5

                                Repeater {
                                    model: ["คีย์ลัดระบบ", "DEV · วิธีใช้งาน"]

                                    Button {
                                        id: pageButton
                                        required property int index
                                        required property string modelData
                                        readonly property bool selected: root.devPage === (index === 1)
                                        text: modelData
                                        hoverEnabled: true
                                        implicitWidth: 164
                                        implicitHeight: 40
                                        padding: 12
                                        scale: down ? 0.97 : 1
                                        Accessible.name: text
                                        Accessible.description: selected ? "หน้าที่เลือกอยู่" : "สลับไปหน้า " + text

                                        Behavior on scale { NumberAnimation { duration: 100 } }

                                        background: Rectangle {
                                            radius: 9
                                            color: pageButton.selected
                                                ? (pageButton.down ? theme.accentPurpleLight : theme.accentPurple)
                                                : (pageButton.hovered || pageButton.down ? theme.bgHover : "transparent")
                                            border.width: 1
                                            border.color: pageButton.visualFocus || pageButton.selected
                                                ? theme.accentPurpleLight : "transparent"
                                            Behavior on color { ColorAnimation { duration: 140 } }
                                            Behavior on border.color { ColorAnimation { duration: 140 } }
                                        }

                                        contentItem: Text {
                                            text: pageButton.text
                                            font.pixelSize: 13
                                            font.bold: pageButton.selected
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                            color: pageButton.selected ? "#FFFFFF" : theme.fgSecondary
                                            Behavior on color { ColorAnimation { duration: 140 } }
                                        }

                                        onClicked: {
                                            root.devPage = index === 1;
                                            searchInput.text = "";
                                            searchInput.forceActiveFocus();
                                        }
                                    }
                                }
                            }
                        }
                        Item { Layout.fillWidth: true }
                    }

                    // 2. Search Box
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 42
                        radius: 10
                        color: theme.bgInput
                        border.width: 1
                        border.color: searchInput.activeFocus ? theme.borderActive : theme.borderSubtle

                        Behavior on border.color { ColorAnimation { duration: 120 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 8

                            Text {
                                text: "🔍"
                                font.pixelSize: 14
                                opacity: 0.7
                            }

                            TextInput {
                                id: searchInput
                                Layout.fillWidth: true
                                focus: true
                                text: root.searchQuery
                                font.family: "Sans-Serif, Inter, sans-serif"
                                font.pixelSize: 13
                                color: theme.fgPrimary
                                selectByMouse: true

                                onTextChanged: {
                                    root.searchQuery = text;
                                }

                                Keys.onPressed: (event) => {
                                    if (event.key === Qt.Key_Escape) {
                                        if (text.length > 0) {
                                            text = "";
                                            event.accepted = true;
                                        } else {
                                            Qt.quit();
                                        }
                                    }
                                }

                                Text {
                                    anchors.fill: parent
                                    visible: !searchInput.text && !searchInput.inputMethodComposing
                                    text: root.devPage ? "ค้นหาวิธีใช้ เช่น เริ่มต้น, mise, Node, Python, test, history..." : "Search shortcuts by name, action, or key (e.g. terminal, screenshot, workspace, ocr, audio)..."
                                    font.family: "Sans-Serif, Inter, sans-serif"
                                    font.pixelSize: 13
                                    color: theme.fgMuted
                                    opacity: 0.7
                                }
                            }

                            // Clear Search (×) Button
                            Rectangle {
                                visible: searchInput.text.length > 0
                                implicitWidth: 20
                                implicitHeight: 20
                                radius: 10
                                color: clearMouse.containsMouse ? (theme.isLight ? "#C8B9AC" : "#4A3C32") : "transparent"

                                Text {
                                    anchors.centerIn: parent
                                    text: "✕"
                                    font.pixelSize: 10
                                    color: theme.fgPrimary
                                }

                                MouseArea {
                                    id: clearMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        searchInput.text = "";
                                        searchInput.forceActiveFocus();
                                    }
                                }
                            }
                        }
                    }

                    // 3. Category Filter Chips
                    RowLayout {
                        visible: !root.devPage
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: [
                                { "id": "all", "label": "All (ทั้งหมด)" },
                                { "id": "apps", "label": "🚀 Apps" },
                                { "id": "windows", "label": "🪟 Windows" },
                                { "id": "workspaces", "label": "🎯 Workspaces" },
                                { "id": "tools", "label": "📸 Screenshots & Tools" },
                                { "id": "system", "label": "🔊 Media & System" }
                            ]

                            Rectangle {
                                id: chip
                                property bool isSelected: root.selectedCategory === modelData.id
                                implicitWidth: chipLabel.implicitWidth + 20
                                implicitHeight: 30
                                radius: 15
                                color: isSelected ? theme.accentPurple : (chipMouse.containsMouse ? theme.bgHover : theme.bgCard)
                                border.width: 1
                                border.color: isSelected ? theme.accentPurpleLight : theme.borderSubtle

                                Behavior on color { ColorAnimation { duration: 120 } }
                                Behavior on border.color { ColorAnimation { duration: 120 } }

                                Text {
                                    id: chipLabel
                                    anchors.centerIn: parent
                                    text: modelData.label
                                    font.family: "Sans-Serif, Inter, sans-serif"
                                    font.pixelSize: 11
                                    font.bold: chip.isSelected
                                    color: chip.isSelected ? (theme.isLight ? "#FFFFFF" : "#E9F3FB") : theme.fgPrimary
                                }

                                MouseArea {
                                    id: chipMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.selectedCategory = modelData.id;
                                    }
                                }
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }

                    // 4. Hotkeys List Area
                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        DevGuide {
                            anchors.fill: parent
                            visible: root.devPage
                            theme: root.guideTheme
                            searchQuery: root.searchQuery
                        }

                        ListView {
                            id: listView
                            visible: !root.devPage
                            anchors.fill: parent
                            clip: true
                            spacing: 6
                            model: root.getFilteredHotkeys()

                            delegate: HotkeyCard {
                                width: listView.width - (scrollBar.visible ? 12 : 0)
                                itemData: modelData
                                theme: theme
                            }

                            ScrollBar.vertical: ScrollBar {
                                id: scrollBar
                                policy: listView.contentHeight > listView.height ? ScrollBar.AlwaysOn : ScrollBar.AsNeeded
                                contentItem: Rectangle {
                                    implicitWidth: 6
                                    radius: 3
                                    color: theme.accentPurple
                                    opacity: 0.6
                                }
                            }
                        }

                        // Empty Search State
                        ColumnLayout {
                            anchors.centerIn: parent
                            visible: !root.devPage && listView.count === 0
                            spacing: 12

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "🔍"
                                font.pixelSize: 36
                                opacity: 0.6
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "No shortcuts found matching '" + root.searchQuery + "'"
                                font.family: "Sans-Serif, Inter, sans-serif"
                                font.pixelSize: 14
                                font.bold: true
                                color: theme.fgPrimary
                            }

                            Text {
                                Layout.alignment: Qt.AlignHCenter
                                text: "Press ESC or click the button below to clear your search"
                                font.family: "Sans-Serif"
                                font.pixelSize: 12
                                color: theme.fgMuted
                            }

                            Rectangle {
                                Layout.alignment: Qt.AlignHCenter
                                implicitWidth: clearBtnText.implicitWidth + 24
                                implicitHeight: 32
                                radius: 8
                                color: theme.accentPurple
                                border.width: 1
                                border.color: theme.accentPurpleLight

                                Text {
                                    id: clearBtnText
                                    anchors.centerIn: parent
                                    text: "Clear Search"
                                    font.family: "Sans-Serif"
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: "#FFFFFF"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        root.searchQuery = "";
                                        searchInput.text = "";
                                        searchInput.forceActiveFocus();
                                    }
                                }
                            }
                        }
                    }

                    // 5. Footer Bar
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: 8
                        color: theme.bgInput

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12

                            RowLayout {
                                spacing: 8

                                KeyBadge {
                                    keyText: "ESC"
                                    theme: theme
                                    implicitHeight: 20
                                }

                                Text {
                                    text: "to close"
                                    font.family: "Sans-Serif"
                                    font.pixelSize: 11
                                    color: theme.fgMuted
                                }

                                Text {
                                    text: "•"
                                    color: theme.borderSubtle
                                }

                                KeyBadge {
                                    keyText: "Super + /"
                                    theme: theme
                                    implicitHeight: 20
                                }

                                Text {
                                    text: "to toggle"
                                    font.family: "Sans-Serif"
                                    font.pixelSize: 11
                                    color: theme.fgMuted
                                }
                            }

                            Item { Layout.fillWidth: true }

                            Text {
                                text: root.devPage ? "รันคำสั่งใน terminal ของโปรเจกต์ • Ctrl+C หยุด dev server" : "Showing " + listView.count + " of " + root.allHotkeys.length + " shortcuts"
                                font.family: "Sans-Serif"
                                font.pixelSize: 11
                                color: theme.fgMuted
                            }
                        }
                    }
                }
            }
        }
    }
}
