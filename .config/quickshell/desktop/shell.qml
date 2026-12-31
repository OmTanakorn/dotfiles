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
    function duration(minutes) {
        if (minutes == null) return "";
        const h = Math.floor(minutes / 60), m = minutes % 60;
        return h ? h + " h " + m + " min" : m + " min";
    }
    // Single owner for every bar popup so only one is ever open.
    function openPopup(panel, name) {
        const open = !panel[name];
        root.overviewOpen = false;
        for (const instance of bars.instances) {
            instance.controlOpen = false;
            instance.calendarOpen = false;
            instance.systemOpen = false;
            instance.powerOpen = false;
        }
        panel[name] = open;
    }
    function togglePower(screenName) {
        const name = screenName || root.focusedScreenName || Quickshell.screens[0]?.name;
        const panel = bars.instances.find(b => b.screen.name === name);
        if (panel) root.openPopup(panel, "powerOpen");
    }

    property string powerError: ""
    property string powerPending: ""
    readonly property bool powerBusy: powerAction.running
    function setPower(mode) {
        if (powerAction.running) return;
        root.powerError = "";
        root.powerPending = mode;
        powerAction.command = ["python3", decodeURIComponent(Qt.resolvedUrl("actions.py").toString().replace("file://", "")), "power-profile", mode];
        powerAction.running = true;
    }
    Process {
        id: powerAction
        property bool answered: false
        onRunningChanged: if (running) answered = false
        stdout: SplitParser {
            onRead: data => {
                powerAction.answered = true;
                try { const result = JSON.parse(data); if (!result.ok) root.powerError = result.message; }
                catch (error) { root.powerError = "Could not read the result. Try again."; }
            }
        }
        onExited: exitCode => {
            if (exitCode !== 0 && !root.powerError) root.powerError = "The power mode could not be changed. Try again.";
            else if (!powerAction.answered && !root.powerError) root.powerError = "No response from the power control. Try again.";
            root.powerPending = "";
            if (statusProcess.running) statusProcess.signal(10);
        }
    }

    function toggleCalendar(screenName) {
        const panel = bars.instances.find(b => b.screen.name === screenName);
        if (panel) root.openPopup(panel, "calendarOpen");
    }
    function toggleControl(screenName) {
        const name = screenName || root.focusedScreenName || Quickshell.screens[0]?.name;
        const panel = bars.instances.find(b => b.screen.name === name);
        if (panel) root.openPopup(panel, "controlOpen");
    }
    function toggleOverview() {
        root.overviewOpen = !root.overviewOpen;
        if (root.overviewOpen) {
            for (const panel of bars.instances) {
                panel.controlOpen = false;
                panel.calendarOpen = false;
                panel.systemOpen = false;
                panel.powerOpen = false;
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
            if (panel) root.openPopup(panel, "systemOpen");
        }
        function power(screenName: string): void { root.togglePower(screenName); }
        function powerMode(mode: string): void { root.setPower(mode); }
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
            property bool powerOpen: false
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
                    onActivated: root.toggleCalendar(bar.screen.name)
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
                            onActivated: root.openPopup(bar, "systemOpen")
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
                                + (root.status.battery?.status === "Discharging" && root.status.battery?.watts != null
                                    ? " · " + Math.round(root.status.battery.watts) + " W" : "")
                            ink: (root.status.battery?.percent ?? 100) <= 15 ? barTheme.danger : barTheme.fg
                            selected: bar.powerOpen
                            hint: (root.status.battery?.status ?? "") + "\nClick: power panel · Right: saver toggle"
                            onActivated: root.openPopup(bar, "powerOpen")
                            rightAction: ["battery-saver", "toggle"]
                        }
                        Chip {
                            id: powerChip
                            theme: barTheme
                            label: root.plain(root.status.saver?.text) || "󰾅"
                            selected: bar.powerOpen
                            hint: "Power mode · " + (root.status.powerProfile ?? "unknown") + (root.status.powerMode === "auto" ? " (auto)" : "")
                                + "\nClick: power panel · Right: saver toggle · Middle: auto"
                            onActivated: root.openPopup(bar, "powerOpen")
                            rightAction: ["battery-saver", "toggle"]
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
                id: powerPopup
                visible: bar.powerOpen
                anchor.item: powerChip
                anchor.rect.x: powerChip.width - implicitWidth
                anchor.rect.y: powerChip.height + 14
                implicitWidth: 320
                implicitHeight: powerColumn.implicitHeight + 32
                color: "transparent"
                readonly property var battery: root.status.battery
                readonly property var profileNames: ({ "power-saver": "Saver", "balanced": "Balanced", "performance": "Performance" })
                readonly property var modes: [
                    { key: "auto", name: "Auto", detail: "Saver on battery, balanced when plugged in" },
                    { key: "power-saver", name: "Saver", detail: "Lower CPU power and 60 Hz panel" },
                    { key: "balanced", name: "Balanced", detail: "Normal speed and power use" },
                    { key: "performance", name: "Performance", detail: "Full speed, drains battery faster" }
                ]
                function isActive(key) {
                    const mode = root.status.powerMode ?? "auto";
                    return key === "auto" ? mode === "auto" : mode !== "auto" && root.status.powerProfile === key;
                }
                function available(key) {
                    return key === "auto" ? root.status.powerProfile != null : (root.status.powerProfiles ?? []).includes(key);
                }
                onVisibleChanged: if (visible) root.powerError = ""

                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: root.bg
                    border.color: root.border
                    ColumnLayout {
                        id: powerColumn
                        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
                        spacing: 8
                        RowLayout {
                            Text { text: "Power"; color: root.fg; font { family: "Noto Sans"; pixelSize: 17; weight: Font.DemiBold } Layout.fillWidth: true }
                            Text { visible: root.powerBusy; text: "Applying…"; color: root.muted; font { family: "Noto Sans"; pixelSize: 12 } }
                            Chip { label: "×"; hint: "Close"; onActivated: bar.powerOpen = false }
                        }

                        // Battery summary
                        Rectangle {
                            id: batteryCard
                            visible: !!powerPopup.battery
                            Layout.fillWidth: true
                            implicitHeight: 78
                            radius: 8
                            color: root.surface
                            readonly property int level: powerPopup.battery?.percent ?? 0
                            readonly property string batteryState: powerPopup.battery?.status ?? ""
                            readonly property color levelInk: level <= 15 ? root.danger : level <= 30 ? root.attention : root.accent
                            RowLayout {
                                anchors { left: parent.left; right: parent.right; top: parent.top; margins: 12 }
                                spacing: 12
                                PixelIcon {
                                    name: batteryCard.batteryState === "Charging" ? "zap" : batteryCard.level <= 15 ? "battery-low" : batteryCard.level <= 60 ? "battery-medium" : "battery-full"
                                    ink: batteryCard.levelInk
                                }
                                Text {
                                    text: batteryCard.level + "%"
                                    color: root.fg
                                    font { family: "Noto Sans"; pixelSize: 24; weight: Font.DemiBold }
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 0
                                    Text {
                                        Layout.fillWidth: true
                                        horizontalAlignment: Text.AlignRight
                                        text: batteryCard.batteryState + (powerPopup.battery?.watts != null ? "  ·  " + powerPopup.battery.watts + " W" : "")
                                        color: root.fg
                                        font { family: "Noto Sans"; pixelSize: 12 }
                                    }
                                    Text {
                                        Layout.fillWidth: true
                                        horizontalAlignment: Text.AlignRight
                                        readonly property int minutes: powerPopup.battery?.minutes ?? -1
                                        text: minutes < 0 ? (batteryCard.batteryState === "Full" ? "Fully charged" : "Estimating…")
                                            : batteryCard.batteryState === "Charging" ? "Full in " + root.duration(minutes)
                                            : root.duration(minutes) + " left"
                                        color: root.muted
                                        font { family: "Noto Sans"; pixelSize: 12 }
                                    }
                                }
                            }
                            Rectangle {
                                anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 }
                                height: 4
                                radius: 2
                                color: root.border
                                Rectangle {
                                    width: parent.width * Math.max(0, Math.min(100, batteryCard.level)) / 100
                                    height: parent.height
                                    radius: 2
                                    color: batteryCard.levelInk
                                    Behavior on width { NumberAnimation { duration: 200 } }
                                }
                            }
                        }

                        // What is drawing power: dGPU state and the busiest apps over the last ~10 s.
                        Text {
                            Layout.topMargin: 4
                            text: "Using power"
                            color: root.muted
                            font { family: "Noto Sans"; pixelSize: 12 }
                        }
                        Repeater {
                            model: root.status.gpus ?? []
                            RowLayout {
                                required property var modelData
                                readonly property bool asleep: modelData.state === "suspended"
                                Layout.fillWidth: true
                                Layout.leftMargin: 4
                                Layout.rightMargin: 4
                                spacing: 8
                                Rectangle {
                                    implicitWidth: 8; implicitHeight: 8; radius: 4
                                    color: parent.asleep ? root.accent : root.attention
                                }
                                Text {
                                    Layout.fillWidth: true
                                    text: parent.modelData.name + " GPU"
                                    color: root.fg
                                    font { family: "Noto Sans"; pixelSize: 12 }
                                }
                                Text {
                                    text: parent.asleep ? "Sleeping" : "Awake · ~10–15 W"
                                    color: parent.asleep ? root.muted : root.attention
                                    font { family: "Noto Sans"; pixelSize: 12; weight: parent.asleep ? Font.Normal : Font.Medium }
                                }
                            }
                        }
                        Repeater {
                            model: (root.status.topApps ?? []).slice(0, 4)
                            Item {
                                id: appRow
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.leftMargin: 4
                                Layout.rightMargin: 4
                                implicitHeight: 22
                                readonly property color ink: modelData.cpu >= 50 ? root.danger : modelData.cpu >= 20 ? root.attention : root.muted
                                Text {
                                    id: appName
                                    anchors { left: parent.left; verticalCenter: parent.verticalCenter }
                                    width: 96
                                    text: appRow.modelData.name
                                    elide: Text.ElideRight
                                    color: root.fg
                                    font { family: "Noto Sans"; pixelSize: 12 }
                                }
                                Rectangle {
                                    anchors { left: appName.right; leftMargin: 8; right: appCpu.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                    height: 4
                                    radius: 2
                                    color: root.border
                                    Rectangle {
                                        width: parent.width * Math.min(100, appRow.modelData.cpu) / 100
                                        height: parent.height
                                        radius: 2
                                        color: appRow.ink
                                        Behavior on width { NumberAnimation { duration: 200 } }
                                    }
                                }
                                Text {
                                    id: appCpu
                                    anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                                    width: 40
                                    horizontalAlignment: Text.AlignRight
                                    text: appRow.modelData.cpu + "%"
                                    color: appRow.ink
                                    font { family: "Noto Sans"; pixelSize: 12 }
                                }
                            }
                        }
                        Text {
                            visible: (root.status.topApps ?? []).length === 0
                            Layout.leftMargin: 4
                            text: "Measuring…"
                            color: root.muted
                            font { family: "Noto Sans"; pixelSize: 11 }
                        }
                        Text {
                            Layout.leftMargin: 4
                            visible: (root.status.topApps ?? []).length > 0
                            text: "CPU per app, % of one core · updates every 10 s"
                            color: root.muted
                            opacity: 0.7
                            font { family: "Noto Sans"; pixelSize: 10 }
                        }

                        Text {
                            Layout.topMargin: 4
                            text: "Mode" + (root.status.powerMode === "auto" && root.status.powerProfile
                                ? "  ·  now " + (powerPopup.profileNames[root.status.powerProfile] ?? root.status.powerProfile) : "")
                            color: root.muted
                            font { family: "Noto Sans"; pixelSize: 12 }
                        }
                        Repeater {
                            model: powerPopup.modes
                            Rectangle {
                                id: modeRow
                                required property var modelData
                                readonly property bool active: powerPopup.isActive(modelData.key)
                                readonly property bool usable: powerPopup.available(modelData.key) && !root.powerBusy
                                Layout.fillWidth: true
                                implicitHeight: 48
                                radius: 6
                                opacity: powerPopup.available(modelData.key) ? 1 : 0.4
                                color: active ? Qt.alpha(root.accent, 0.18) : modeMouse.containsMouse && usable ? root.surface : "transparent"
                                border.width: active ? 1 : 0
                                border.color: root.accent
                                Behavior on color { ColorAnimation { duration: 100 } }
                                Accessible.role: Accessible.RadioButton
                                Accessible.name: modelData.name + " power mode"
                                Accessible.checked: active
                                RowLayout {
                                    anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                                    spacing: 12
                                    Rectangle {
                                        implicitWidth: 16; implicitHeight: 16; radius: 8
                                        color: "transparent"
                                        border.width: 2
                                        border.color: modeRow.active ? root.accent : root.muted
                                        Rectangle { anchors.centerIn: parent; width: 8; height: 8; radius: 4; color: root.accent; visible: modeRow.active }
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 1
                                        Text { text: modeRow.modelData.name; color: root.fg; font { family: "Noto Sans"; pixelSize: 13; weight: Font.Medium } }
                                        Text { text: modeRow.modelData.detail; color: root.muted; elide: Text.ElideRight; Layout.fillWidth: true; font { family: "Noto Sans"; pixelSize: 11 } }
                                    }
                                    Text {
                                        visible: root.powerPending === modeRow.modelData.key
                                        text: "…"
                                        color: root.muted
                                        font { family: "Noto Sans"; pixelSize: 14 }
                                    }
                                }
                                MouseArea {
                                    id: modeMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: modeRow.usable
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: { if (!modeRow.active) root.setPower(modeRow.modelData.key); }
                                }
                            }
                        }
                        Text {
                            visible: root.powerError.length > 0
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            text: root.powerError
                            color: root.danger
                            font { family: "Noto Sans"; pixelSize: 12 }
                        }
                        Rectangle { Layout.fillWidth: true; Layout.topMargin: 4; Layout.bottomMargin: 2; implicitHeight: 1; color: root.border }
                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 4
                            Chip {
                                iconName: root.keepAwake ? "sun" : "moon"
                                label: "Keep awake"
                                selected: root.keepAwake
                                hint: root.keepAwake ? "Screen stays on · Click to allow sleep" : "Click to keep the screen on"
                                onActivated: root.keepAwake = !root.keepAwake
                            }
                            Item { Layout.fillWidth: true }
                            Chip {
                                iconName: "power"
                                label: "Power menu"
                                hint: "Lock, suspend, reboot, shut down"
                                onActivated: { bar.powerOpen = false; root.exec(["powermenu"]); }
                            }
                        }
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
