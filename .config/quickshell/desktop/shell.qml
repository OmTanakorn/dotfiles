//@ pragma UseQApplication
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.SystemTray
import "scope.js" as Scope

ShellRoot {
    id: root
    property var status: ({})
    property var workspaceIds: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]
    property bool keepAwake: false
    property bool overviewOpen: false
    readonly property bool light: status.light ?? false
    readonly property color bg: light ? "#f4efea" : "#1c1612"
    readonly property color fg: light ? "#2b2538" : "#e9f3fb"
    readonly property color muted: light ? "#706476" : "#b7aca4"
    readonly property color surface: light ? "#e8dfd7" : "#28201a"
    readonly property color border: light ? "#d5c9bf" : "#3b3029"
    readonly property color accent: light ? "#6e64a6" : "#9890d0"
    readonly property color danger: light ? "#b5483b" : "#db6657"
    readonly property color attention: light ? "#995214" : "#e5a15c"
    readonly property string focusedScreenName: (status.monitors ?? []).find(m => m.focused)?.name ?? ""
    readonly property var player: Mpris.players.values.find(p => p.dbusName.startsWith("org.mpris.MediaPlayer2.spotify"))
        ?? Mpris.players.values.find(p => p.isPlaying)
        ?? Mpris.players.values[0] ?? null

    function exec(command) {
        if (command.length) Quickshell.execDetached(command);
    }
    function plain(value) {
        return (value ?? "").replace(/<[^>]*>/g, "").replace(/&amp;/g, "&");
    }
    function percent(value) { return value === undefined || value === null ? "—" : value + "%"; }
    function toggleCalendar(screenName) {
        const panel = bars.instances.find(b => b.screen.name === screenName);
        if (panel) { panel.controlOpen = false; panel.calendarOpen = !panel.calendarOpen; }
    }
    function toggleControl(screenName) {
        const name = screenName || root.focusedScreenName || Quickshell.screens[0]?.name;
        const panel = bars.instances.find(b => b.screen.name === name);
        if (!panel) return;
        const open = !panel.controlOpen;
        root.overviewOpen = false;
        for (const instance of bars.instances) {
            instance.controlOpen = instance === panel && open;
            instance.calendarOpen = false;
            instance.systemOpen = false;
        }
    }
    function toggleOverview() {
        root.overviewOpen = !root.overviewOpen;
        if (root.overviewOpen) {
            for (const panel of bars.instances) {
                panel.controlOpen = false;
                panel.calendarOpen = false;
                panel.systemOpen = false;
            }
        }
    }

    IpcHandler {
        target: "desktop"
        function reload(): void { Quickshell.reload(false); }
        function awake(): bool { return root.keepAwake; }
        function toggleAwake(): void { root.keepAwake = !root.keepAwake; }
        function snapshot(): string { return JSON.stringify(root.status); }
        function control(screenName: string): void { root.toggleControl(screenName); }
        function osd(kind: string): void { levelOsd.request(kind); }
        function overview(): void { root.toggleOverview(); }
        function calendar(screenName: string): void { root.toggleCalendar(screenName); }
        function system(screenName: string): void {
            const panel = bars.instances.find(b => b.screen.name === screenName);
            if (panel) { panel.controlOpen = false; panel.systemOpen = !panel.systemOpen; }
        }
    }
    Process {
        id: statusProcess
        command: ["python3", decodeURIComponent(Qt.resolvedUrl("status.py").toString().replace("file://", ""))]
        running: true
        stdout: SplitParser {
            onRead: data => {
                try {
                    const next = JSON.parse(data);
                    // Reassigning an equal array would make the Repeater rebuild every chip.
                    if (next.workspaceIds && JSON.stringify(next.workspaceIds) !== JSON.stringify(root.workspaceIds))
                        root.workspaceIds = next.workspaceIds;
                    root.status = next;
                }
                catch (error) { console.warn("Invalid desktop status:", error); }
            }
        }
    }
    Timer {
        interval: 3000
        repeat: true
        running: true
        onTriggered: { if (!statusProcess.running) statusProcess.running = true; }
    }
    SystemClock { id: clock; precision: SystemClock.Seconds }

    AlbumCover {
        id: musicCover
        parent: bars.instances[0]?.contentItem ?? null
        visible: false
        width: 32
        height: 32
    }

    QtObject {
        id: barTheme
        readonly property var album: musicCover.theme
        readonly property color bg: album.available ? album.background : root.bg
        readonly property color fg: album.available ? "#e9f3fb" : root.fg
        readonly property color muted: album.available ? album.muted : root.muted
        readonly property color surface: album.available ? album.hover : root.surface
        readonly property color border: album.available ? album.border : root.border
        readonly property color accent: album.available ? "#9890d0" : root.accent
        readonly property color danger: album.available ? "#ff9183" : root.danger
        readonly property color attention: album.available ? "#e5a15c" : root.attention
    }

    LevelOsd {
        id: levelOsd
        theme: root
        screen: Quickshell.screens.find(s => s.name === root.focusedScreenName) ?? Quickshell.screens[0] ?? null
    }

    WorkspaceOverview {
        visible: root.overviewOpen
        screen: Quickshell.screens.find(screen => screen.name === root.focusedScreenName) ?? Quickshell.screens[0] ?? null
        theme: root
        status: root.status
        workspaceIds: root.workspaceIds
        onDismissed: root.overviewOpen = false
    }

    component Chip: Rectangle {
        id: chip
        property var theme: root
        property string label: ""
        property string iconName: ""
        property string hint: ""
        property bool selected: false
        property bool urgent: false
        property int textSize: 13
        property int textWeight: Font.Normal
        property color ink: theme.fg
        property var action: []
        property var rightAction: []
        property var middleAction: []
        property var wheelUp: []
        property var wheelDown: []
        signal activated()
        implicitWidth: Math.ceil(content.preferredWidth) + (iconName ? 12 : 20)
        implicitHeight: 32
        radius: 4
        color: urgent ? theme.attention : (selected ? theme.accent : (mouse.containsMouse ? theme.surface : "transparent"))
        Behavior on color { ColorAnimation { duration: 100 } }
        Accessible.role: Accessible.Button
        Accessible.name: hint || label
        Row {
            id: content
            anchors.centerIn: parent
            width: Math.min(preferredWidth, Math.max(0, chip.width - 8))
            spacing: 4
            readonly property real iconWidth: chip.iconName ? icon.width : 0
            readonly property real labelOffset: iconWidth && chip.label ? iconWidth + spacing : iconWidth
            readonly property real preferredWidth: labelOffset + caption.implicitWidth
            readonly property color ink: chip.urgent || chip.selected ? chip.theme.bg : chip.ink

            PixelIcon {
                id: icon
                anchors.verticalCenter: parent.verticalCenter
                visible: chip.iconName !== ""
                name: chip.iconName
                ink: content.ink
            }
            Text {
                id: caption
                anchors.verticalCenter: parent.verticalCenter
                visible: text !== ""
                width: Math.min(implicitWidth, Math.max(0, content.width - content.labelOffset))
                text: chip.label
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: content.ink
                font.family: "Noto Sans"
                font.pixelSize: chip.textSize
                font.weight: chip.textWeight
            }
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: event => {
                if (event.button === Qt.RightButton) root.exec(chip.rightAction);
                else if (event.button === Qt.MiddleButton) root.exec(chip.middleAction);
                else { root.exec(chip.action); chip.activated(); }
            }
            onWheel: event => {
                const command = event.angleDelta.y > 0 ? chip.wheelUp : chip.wheelDown;
                if (command.length) root.exec(command);
                else event.accepted = false;
            }
        }
    }

    component Divider: Rectangle {
        implicitWidth: 1
        implicitHeight: 18
        color: barTheme.border
    }

    component SystemRow: Chip {
        property string name
        property string value
        property color valueColor: root.fg
        Layout.fillWidth: true
        implicitHeight: 38
        label: ""
        Text {
            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
            text: name
            color: root.muted
            font { family: "Noto Sans"; pixelSize: 13 }
        }
        Text {
            anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            text: value
            color: valueColor
            font { family: "Noto Sans"; pixelSize: 13; weight: Font.Medium }
        }
    }

    Variants {
        id: bars
        model: Quickshell.screens
        PanelWindow {
            id: bar
            required property var modelData
            screen: modelData
            anchors { top: true; left: true; right: true }
            margins { top: 0; left: 0; right: 0 }
            implicitHeight: 40
            color: "transparent"
            exclusionMode: ExclusionMode.Auto
            WlrLayershell.namespace: "quickshell-bar"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            readonly property var monitor: (root.status.monitors ?? []).find(m => m.name === screen.name)
            readonly property int workspaceId: monitor?.activeWorkspace?.id ?? 0
            readonly property string windowTitle: (root.status.workspaces ?? []).find(w => w.id === workspaceId)?.lastwindowtitle ?? "Desktop"
            property bool calendarOpen: false
            property bool systemOpen: false
            property bool controlOpen: false
            property date calendarMonth: new Date(clock.date.getFullYear(), clock.date.getMonth(), 1)
            IdleInhibitor { window: bar; enabled: root.keepAwake }

            Rectangle {
                anchors.fill: parent
                radius: 0
                bottomLeftRadius: 8
                bottomRightRadius: 8
                color: barTheme.bg
                Behavior on color { ColorAnimation { duration: 450 } }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    height: 1
                    color: barTheme.border
                    Behavior on color { ColorAnimation { duration: 450 } }
                }

                RowLayout {
                    id: leftRow
                    anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                    width: Math.max(0, clockChip.x - 32)
                    spacing: 14
                    Rectangle {
                        implicitWidth: workspaceRow.implicitWidth + 8
                        implicitHeight: 32
                        color: barTheme.surface
                        radius: 4
                        Row {
                          id: workspaceRow
                          anchors.centerIn: parent
                          spacing: 2
                          Repeater {
                            model: root.workspaceIds
                            Chip {
                                theme: barTheme
                                required property int modelData
                                label: modelData === 10 ? "0" : String(modelData)
                                implicitWidth: bar.width < 1450 ? 24 : 28
                                implicitHeight: 26
                                textSize: 12
                                textWeight: selected ? Font.DemiBold : Font.Normal
                                selected: bar.workspaceId === modelData
                                urgent: (root.status.urgentWorkspaceIds ?? []).includes(modelData)
                                ink: (root.status.workspaces ?? []).some(w => w.id === modelData && w.windows > 0) ? barTheme.fg : barTheme.muted
                                hint: "Workspace " + (modelData === 10 ? "0" : modelData) + (urgent ? " · Window needs attention" : "")
                                action: ["hyprctl", "dispatch", "hl.dsp.focus({workspace = " + JSON.stringify(String(modelData)) + "})"]
                            }
                          }
                        }
                    }
                    Divider { Layout.alignment: Qt.AlignVCenter }
                    Chip {
                        theme: barTheme
                        label: bar.windowTitle
                        hint: bar.windowTitle
                        Layout.fillWidth: true
                        Layout.minimumWidth: 28
                        Layout.maximumWidth: 330
                        ink: barTheme.muted
                        visible: bar.width >= 1250
                    }
                    Chip {
                        theme: barTheme
                        label: root.player?.isPlaying ? "󰎈" : "󰏤"
                        ink: barTheme.accent
                        hint: root.player ? root.player.trackTitle + "\n" + root.player.trackArtist + "\nClick: play/pause · Right: Spotify panel" : "No media player"
                        onActivated: { if (root.player?.canTogglePlaying) root.player.togglePlaying(); }
                        rightAction: ["spotify-widget", "toggle"]
                    }
                    Item { Layout.fillWidth: true }
                }

                Chip {
                    theme: barTheme
                    id: clockChip
                    anchors.centerIn: parent
                    label: Qt.formatDateTime(clock.date, "HH:mm  ·  ddd, dd MMM")
                    textWeight: Font.Medium
                    hint: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy") + "\nClick: calendar"
                    onActivated: { bar.systemOpen = false; root.toggleCalendar(bar.screen.name); }
                }

                Row {
                    id: rightRow
                    anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    spacing: 4
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Chip {
                            theme: barTheme
                            id: systemChip
                            label: "󰻠 " + root.percent(root.status.cpu) + (bar.width >= 1700 && root.status.temperature != null ? "  ·  " + root.status.temperature + "°" : "")
                            ink: barTheme.muted
                            hint: "System · CPU, memory, temperature, fan, disk & updates\nRight-click: btop"
                            rightAction: Scope.app(["kitty", "-e", "btop"])
                            onActivated: { bar.controlOpen = false; bar.calendarOpen = false; bar.systemOpen = !bar.systemOpen; }
                        }
                        Chip {
                            theme: barTheme
                            visible: (root.status.privacy ?? "").length > 0
                            iconName: "mic"
                            label: root.status.privacy ?? ""
                            ink: barTheme.danger
                            hint: "Active audio/video capture"
                            action: Scope.app(["pavucontrol", "-t", "2"])
                        }
                        Chip {
                            theme: barTheme
                            iconName: root.keepAwake ? "sun" : "moon"
                            selected: root.keepAwake
                            hint: root.keepAwake ? "Keep awake enabled · Click to disable" : "Keep awake disabled · Click to enable"
                            onActivated: root.keepAwake = !root.keepAwake
                        }
                    }
                    Divider { anchors.verticalCenter: parent.verticalCenter }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Chip {
                            theme: barTheme
                            label: root.status.layout ?? "EN"
                            textSize: 12
                            ink: barTheme.muted
                            hint: "Switch keyboard layout"
                            onActivated: { if (root.status.keyboard) root.exec(["hyprctl", "switchxkblayout", root.status.keyboard, "next"]); }
                        }
                        Chip {
                            theme: barTheme
                            iconName: root.status.audio?.muted ? "volume-x" : "volume-3"
                            label: root.status.audio?.muted ? "Muted" : root.percent(root.status.audio?.percent)
                            hint: "Output · Click: mixer · Right: select device · Middle: mute · Scroll: volume"
                            action: Scope.app(["pavucontrol"])
                            rightAction: ["audio-switch"]
                            middleAction: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SINK@", "toggle"]
                            wheelUp: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "2%+", "-l", "1.5"]
                            wheelDown: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SINK@", "2%-"]
                        }
                        Chip {
                            theme: barTheme
                            iconName: root.status.mic?.muted ? "mic-off" : "mic"
                            ink: root.status.mic?.muted ? barTheme.danger : barTheme.muted
                            hint: "Microphone " + root.percent(root.status.mic?.percent) + " · Click: select device · Right: mixer · Middle: mute · Scroll: volume"
                            action: ["audio-switch", "--mic"]
                            rightAction: Scope.app(["pavucontrol", "-t", "4"])
                            middleAction: ["wpctl", "set-mute", "@DEFAULT_AUDIO_SOURCE@", "toggle"]
                            wheelUp: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", "2%+"]
                            wheelDown: ["wpctl", "set-volume", "@DEFAULT_AUDIO_SOURCE@", "2%-"]
                        }
                        Chip {
                            theme: barTheme
                            iconName: "wifi"
                            label: root.status.network ?? "—"
                            width: Math.min(implicitWidth, bar.width < 1600 ? 70 : 140)
                            hint: (root.status.network ?? "Network") + "\nClick: network menu · Right: connection editor"
                            action: ["network-menu"]
                            rightAction: Scope.app(["nm-connection-editor"])
                        }
                        Chip {
                            theme: barTheme
                            label: root.status.bluetooth ? "󰂯" : "󰂲"
                            hint: (root.status.bluetoothDevices || "Bluetooth · No connected devices") + "\nClick: Bluetooth manager"
                            action: Scope.app(["blueman-manager"])
                        }
                        Chip {
                            theme: barTheme
                            visible: !!root.status.battery
                            iconName: {
                                const battery = root.status.battery;
                                if (battery?.status === "Charging") return "zap";
                                const level = battery?.percent ?? 100;
                                if (level <= 15) return "battery-low";
                                return level <= 60 ? "battery-medium" : "battery-full";
                            }
                            label: root.percent(root.status.battery?.percent)
                            ink: (root.status.battery?.percent ?? 100) <= 15 ? barTheme.danger : barTheme.fg
                            hint: (root.status.battery?.status ?? "") + "\nClick: battery saver · Right: saver off"
                            action: ["battery-saver", "toggle"]
                            rightAction: ["battery-saver", "off"]
                        }
                        Chip {
                            theme: barTheme
                            label: root.plain(root.status.saver?.text) || "󰾅"
                            hint: root.plain(root.status.saver?.tooltip)
                            action: ["battery-saver", "toggle"]
                            rightAction: ["battery-saver", "off"]
                            middleAction: ["battery-saver", "auto"]
                        }
                    }
                    Divider { anchors.verticalCenter: parent.verticalCenter }
                    Row {
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2
                        Row {
                            spacing: 12
                            height: 32
                            Repeater {
                                model: SystemTray.items
                                Item {
                                    id: trayIcon
                                    required property var modelData
                                    width: 20
                                    height: 32
                                    visible: modelData.status !== Status.Passive
                                    Image {
                                        anchors.centerIn: parent
                                        width: 18; height: 18
                                        source: trayIcon.modelData.icon
                                    }
                                    MouseArea {
                                        id: trayMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                                        onClicked: event => {
                                            if (event.button === Qt.RightButton || trayIcon.modelData.onlyMenu) {
                                                const point = trayIcon.mapToItem(bar.contentItem, 0, trayIcon.height);
                                                trayIcon.modelData.display(bar, point.x, point.y);
                                            } else if (event.button === Qt.MiddleButton) trayIcon.modelData.secondaryActivate();
                                            else trayIcon.modelData.activate();
                                        }
                                        onWheel: event => trayIcon.modelData.scroll(event.angleDelta.y, false)
                                    }
                                }
                            }
                        }
                        Chip {
                            theme: barTheme
                            iconName: "settings-cog-2"
                            ink: bar.controlOpen ? barTheme.accent : barTheme.muted
                            hint: "Control Center · Ctrl + Super + A\nRight-click: power menu"
                            onActivated: root.toggleControl(bar.screen.name)
                            rightAction: ["powermenu"]
                        }
                    }
                }
            }

            ControlCenter {
                screen: bar.screen
                visible: bar.controlOpen
                theme: root
                status: root.status
                keepAwake: root.keepAwake
                onDismissed: bar.controlOpen = false
                onAwakeToggled: root.keepAwake = !root.keepAwake
                onRefreshRequested: { if (statusProcess.running) statusProcess.signal(10); }
            }

            PopupWindow {
                visible: bar.systemOpen
                anchor.item: systemChip
                anchor.rect.y: systemChip.height + 14
                implicitWidth: 336
                implicitHeight: 350
                color: "transparent"
                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: root.bg
                    border.color: root.border
                    ColumnLayout {
                        anchors { fill: parent; margins: 16 }
                        spacing: 2
                        RowLayout {
                            Layout.bottomMargin: 10
                            Text { text: "System"; color: root.fg; font { family: "Noto Sans"; pixelSize: 17; weight: Font.DemiBold } Layout.fillWidth: true }
                            Chip { label: "×"; hint: "Close"; onActivated: bar.systemOpen = false }
                        }
                        SystemRow { name: "CPU"; value: root.percent(root.status.cpu); hint: "Open system monitor"; action: Scope.app(["kitty", "-e", "btop"]) }
                        SystemRow { name: "Memory"; value: root.percent(root.status.memory); hint: "Open system monitor"; action: Scope.app(["kitty", "-e", "btop"]) }
                        SystemRow { name: "Temperature"; value: root.status.temperature != null ? root.status.temperature + "°C" : "Unavailable"; valueColor: (root.status.temperature ?? 0) >= 80 ? root.danger : root.fg }
                        SystemRow { name: "Power & fan"; value: root.plain(root.status.fan?.text) || "Unavailable"; hint: root.plain(root.status.fan?.tooltip); action: ["waybar-fan", "menu"]; rightAction: action }
                        SystemRow { name: "Disk"; value: root.percent(root.status.disk) + " used" }
                        Rectangle { Layout.fillWidth: true; Layout.topMargin: 6; Layout.bottomMargin: 6; implicitHeight: 1; color: root.border }
                        SystemRow { name: "Package updates"; value: root.status.updates != null ? String(root.status.updates) + " available  ↗" : "Checking / unavailable"; hint: "Update packages in terminal"; action: Scope.app(["kitty", "-e", "sudo", "pacman", "-Syu"]) }
                    }
                }
            }

            PopupWindow {
                id: calendar
                visible: bar.calendarOpen
                anchor.item: clockChip
                anchor.rect.x: (clockChip.width - implicitWidth) / 2
                anchor.rect.y: clockChip.height + 10
                implicitWidth: 294
                implicitHeight: 302
                color: "transparent"
                Rectangle {
                    anchors.fill: parent
                    radius: 10
                    color: root.bg
                    border.color: root.accent
                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 12
                        spacing: 8
                        RowLayout {
                            Chip { label: "‹"; hint: "Previous month"; onActivated: bar.calendarMonth = new Date(bar.calendarMonth.getFullYear(), bar.calendarMonth.getMonth() - 1, 1) }
                            Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDateTime(bar.calendarMonth, "MMMM yyyy"); color: root.fg; font.pixelSize: 14 }
                            Chip { label: "›"; hint: "Next month"; onActivated: bar.calendarMonth = new Date(bar.calendarMonth.getFullYear(), bar.calendarMonth.getMonth() + 1, 1) }
                        }
                        GridLayout {
                            columns: 7
                            columnSpacing: 4
                            rowSpacing: 4
                            Repeater {
                                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                                Text { required property string modelData; text: modelData; color: root.muted; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; Layout.preferredWidth: 34 }
                            }
                            Repeater {
                                model: 42
                                Rectangle {
                                    required property int index
                                    readonly property date day: new Date(bar.calendarMonth.getFullYear(), bar.calendarMonth.getMonth(), index - (bar.calendarMonth.getDay() + 6) % 7 + 1)
                                    readonly property bool today: day.toDateString() === clock.date.toDateString()
                                    Layout.preferredWidth: 34
                                    Layout.preferredHeight: 27
                                    radius: 4
                                    color: today ? root.accent : "transparent"
                                    Text { anchors.centerIn: parent; text: parent.day.getDate(); font.pixelSize: 12; color: parent.today ? root.bg : (parent.day.getMonth() === bar.calendarMonth.getMonth() ? root.fg : root.muted); opacity: parent.day.getMonth() === bar.calendarMonth.getMonth() ? 1 : 0.4 }
                                }
                            }
                        }
                        RowLayout {
                            Chip { label: "Today"; onActivated: bar.calendarMonth = new Date(clock.date.getFullYear(), clock.date.getMonth(), 1) }
                            Item { Layout.fillWidth: true }
                            Chip { label: "Close"; onActivated: bar.calendarOpen = false }
                        }
                    }
                }
            }
        }
    }
}
