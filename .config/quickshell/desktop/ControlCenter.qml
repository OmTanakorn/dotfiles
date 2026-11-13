import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "scope.js" as Scope

PanelWindow {
    id: center
    required property var theme
    required property var status
    property bool keepAwake: false
    property string actionError: ""
    property bool receivedResult: false
    readonly property bool busy: actionProcess.running
    signal dismissed
    signal awakeToggled
    signal refreshRequested

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell-control-center"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#18000000"
    onVisibleChanged: {
        if (visible) {
            actionError = "";
            refreshRequested();
            keyboard.forceActiveFocus();
        }
    }

    function apply(action, value) {
        if (busy)
            return;
        actionError = "";
        receivedResult = false;
        actionProcess.command = ["python3", decodeURIComponent(Qt.resolvedUrl("actions.py").toString().replace("file://", "")), action, String(value)];
        actionProcess.running = true;
    }
    function openTool(command) {
        center.dismissed();
        Quickshell.execDetached(command);
    }
    function percent(value) {
        return value == null ? "Unavailable" : Math.round(value) + "%";
    }
    function bluetoothLabel() {
        if (!status.bluetoothAvailable)
            return "No adapter";
        if (!status.bluetooth)
            return "Off";
        const devices = (status.bluetoothDevices ?? "").split("\n").filter(s => s.length > 0);
        return devices.length ? devices.map(s => s.replace(/^Device \S+ /, "")).join(", ") : "No connected devices";
    }

    Process {
        id: actionProcess
        stdout: SplitParser {
            onRead: data => {
                try {
                    const result = JSON.parse(data);
                    center.receivedResult = true;
                    if (!result.ok)
                        center.actionError = result.message;
                } catch (error) {
                    center.actionError = "Could not read the result. Try again.";
                }
            }
        }
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0 && !center.actionError)
                center.actionError = "The change could not be applied. Try again.";
            else if (!center.receivedResult)
                center.actionError = "No response from the control. Try again.";
            center.refreshRequested();
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: center.dismissed()
    }

    component Label: Text {
        color: center.theme.fg
        font {
            family: "Noto Sans"
            pixelSize: 13
        }
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    component Section: Label {
        font.pixelSize: 14
        font.weight: Font.DemiBold
        Layout.topMargin: 4
    }
    component Rule: Rectangle {
        Layout.fillWidth: true
        Layout.topMargin: 6
        Layout.bottomMargin: 6
        implicitHeight: 1
        color: center.theme.border
    }
    component MiniButton: Button {
        id: button
        property bool active: false
        property bool framed: false
        property string iconName: ""
        implicitHeight: 32
        implicitWidth: Math.max(32, contentItem.implicitWidth + 16)
        leftPadding: 8
        rightPadding: 8
        focusPolicy: Qt.StrongFocus
        opacity: enabled ? 1 : 0.4
        font {
            family: "Noto Sans"
            pixelSize: 12
        }
        background: Rectangle {
            radius: 4
            color: button.active ? center.theme.accent : button.hovered || button.down ? center.theme.surface : "transparent"
            border.width: button.visualFocus || button.framed ? 1 : 0
            border.color: button.visualFocus ? center.theme.accent : center.theme.border
            Behavior on color {
                ColorAnimation {
                    duration: 100
                }
            }
        }
        contentItem: RowLayout {
            spacing: 4
            readonly property color ink: button.active ? center.theme.bg : center.theme.fg
            PixelIcon {
                visible: button.iconName !== ""
                name: button.iconName
                ink: parent.ink
            }
            Text {
                visible: text !== ""
                Layout.fillWidth: true
                text: button.text
                font: button.font
                color: parent.ink
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }
        Accessible.name: text
    }
    component Toggle: AbstractButton {
        id: toggle
        property bool active: false
        implicitWidth: 38
        implicitHeight: 24
        focusPolicy: Qt.StrongFocus
        opacity: enabled ? 1 : 0.4
        Accessible.role: Accessible.CheckBox
        Accessible.checked: active
        background: Rectangle {
            radius: 4
            color: toggle.active ? center.theme.accent : center.theme.border
            border.width: toggle.visualFocus ? 2 : 0
            border.color: center.theme.fg
        }
        contentItem: Item {
            Rectangle {
                width: 16
                height: 16
                radius: 2
                x: toggle.active ? parent.width - width - 4 : 4
                anchors.verticalCenter: parent.verticalCenter
                color: toggle.active ? center.theme.bg : center.theme.fg
                Behavior on x {
                    NumberAnimation {
                        duration: 100
                    }
                }
            }
        }
    }
    component Connection: RowLayout {
        id: connection
        property string title
        property string detail
        property string iconName
        property bool active: false
        property bool available: true
        signal requested
        signal settings
        Layout.fillWidth: true
        implicitHeight: 54
        spacing: 12
        PixelIcon {
            name: connection.iconName
            ink: connection.active ? center.theme.accent : center.theme.muted
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            Label {
                text: connection.title
                font.weight: Font.Medium
            }
            Label {
                text: connection.detail
                color: center.theme.muted
                font.pixelSize: 11
                Layout.fillWidth: true
            }
        }
        Toggle {
            active: connection.active
            enabled: connection.available && !center.busy
            Accessible.name: connection.title + (active ? ": on" : ": off")
            onClicked: connection.requested()
        }
        MiniButton {
            text: "›"
            font.pixelSize: 20
            Accessible.name: connection.title + " settings"
            onClicked: connection.settings()
        }
    }
    component Level: ColumnLayout {
        id: level
        property string title
        property string iconName
        property string control
        property var current
        property int maximum: 100
        property int minimum: 0
        property bool muted: false
        property bool muteable: false
        property string muteControl
        property bool dirty: false
        Layout.fillWidth: true
        spacing: 2
        RowLayout {
            Layout.fillWidth: true
            Label {
                text: level.title
                color: center.theme.muted
                Layout.fillWidth: true
            }
            Label {
                text: center.percent(slider.pressed ? slider.value : level.current)
                color: center.theme.muted
                font.pixelSize: 12
            }
        }
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            MiniButton {
                visible: level.muteable
                iconName: level.iconName
                framed: true
                active: level.muted
                enabled: level.muteable && level.current != null && !center.busy
                Accessible.name: level.muted ? "Unmute " + level.title : "Mute " + level.title
                onClicked: center.apply(level.muteControl, "toggle")
            }
            Item {
                visible: !level.muteable
                Layout.preferredWidth: 40
                Layout.preferredHeight: 32
                PixelIcon {
                    anchors.centerIn: parent
                    name: level.iconName
                    ink: center.theme.muted
                }
            }
            Slider {
                id: slider
                Layout.fillWidth: true
                implicitHeight: 32
                from: level.minimum
                to: level.maximum
                stepSize: 1
                value: level.current ?? from
                enabled: level.current != null && !center.busy
                focusPolicy: Qt.StrongFocus
                Accessible.name: level.title
                function commit() {
                    if (level.dirty) {
                        level.dirty = false;
                        center.apply(level.control, Math.round(value));
                    }
                }
                onMoved: {
                    level.dirty = true;
                    if (!pressed)
                        commit();
                }
                onPressedChanged: {
                    if (!pressed)
                        commit();
                }
                background: Rectangle {
                    x: slider.leftPadding
                    y: slider.topPadding + slider.availableHeight / 2 - height / 2
                    width: slider.availableWidth
                    height: 5
                    radius: 3
                    color: center.theme.border
                    Rectangle {
                        width: slider.visualPosition * parent.width
                        height: parent.height
                        radius: 3
                        color: center.theme.accent
                    }
                }
                handle: Rectangle {
                    x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                    y: slider.topPadding + slider.availableHeight / 2 - height / 2
                    width: 14
                    height: 14
                    radius: 2
                    color: center.theme.fg
                    border.width: slider.visualFocus ? 2 : 0
                    border.color: center.theme.accent
                }
            }
        }
    }

    Item {
        id: keyboard
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: center.dismissed()
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Escape || (event.key === Qt.Key_A && (event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.MetaModifier))) {
                center.dismissed();
                event.accepted = true;
            }
        }

        Rectangle {
            id: panel
            anchors {
                right: parent.right
                top: parent.top
                rightMargin: 12
                topMargin: 52
            }
            width: Math.min(400, center.width - 24)
            height: Math.min(content.implicitHeight + 40, center.height - 68)
            radius: 8
            color: center.theme.bg
            border.color: center.theme.border
            // Consume blank-panel clicks so only the outside surface dismisses.
            MouseArea {
                anchors.fill: parent
            }
            ScrollView {
                id: scroll
                anchors {
                    fill: parent
                    margins: 20
                }
                contentWidth: availableWidth
                clip: true
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
                ColumnLayout {
                    id: content
                    width: scroll.availableWidth
                    spacing: 8
                    Item {
                        Layout.fillWidth: true
                        implicitHeight: closeButton.height
                        RowLayout {
                            anchors {
                                left: parent.left
                                right: closeButton.left
                                rightMargin: 8
                                verticalCenter: parent.verticalCenter
                            }
                            Label {
                                text: "Control Center"
                                font.pixelSize: 20
                                font.weight: Font.DemiBold
                                Layout.fillWidth: true
                            }
                            Label {
                                visible: center.busy
                                text: "Applying change…"
                                color: center.theme.muted
                                font.pixelSize: 12
                            }
                        }
                        MiniButton {
                            id: closeButton
                            anchors {
                                right: parent.right
                                top: parent.top
                            }
                            text: "×"
                            font.pixelSize: 20
                            Accessible.name: "Close Control Center"
                            onClicked: center.dismissed()
                        }
                    }
                    Item {
                        implicitHeight: 4
                    }
                    Connection {
                        title: "Wi-Fi"
                        iconName: "wifi"
                        active: center.status.wifiEnabled === true
                        available: center.status.wifiEnabled != null
                        detail: !available ? "Unavailable" : active ? (center.status.wifiNetwork ?? "Not connected") : "Off"
                        onRequested: center.apply("wifi", active ? "off" : "on")
                        onSettings: center.openTool(["network-menu"])
                    }
                    Connection {
                        title: "Bluetooth"
                        iconName: "bluetooth"
                        active: center.status.bluetooth ?? false
                        available: center.status.bluetoothAvailable ?? false
                        detail: center.bluetoothLabel()
                        onRequested: center.apply("bluetooth", active ? "off" : "on")
                        onSettings: center.openTool(Scope.app(["blueman-manager"]))
                    }
                    Rule {}
                    Section {
                        text: "Sound"
                    }
                    Level {
                        title: "Output volume"
                        iconName: muted ? "volume-x" : "volume-3"
                        control: "volume"
                        current: center.status.audio?.percent
                        muteable: true
                        muted: center.status.audio?.muted ?? false
                        muteControl: "mute-output"
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Label {
                            text: "Output device"
                            color: center.theme.muted
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                        MiniButton {
                            Layout.maximumWidth: 230
                            text: (center.status.outputName ?? "Default") + "  ›"
                            Accessible.name: "Select output device, " + (center.status.outputName ?? "default")
                            onClicked: center.openTool(["audio-switch"])
                        }
                    }
                    Level {
                        title: "Microphone"
                        iconName: muted ? "mic-off" : "mic"
                        control: "microphone"
                        current: center.status.mic?.percent
                        muteable: true
                        muted: center.status.mic?.muted ?? false
                        muteControl: "mute-input"
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Label {
                            text: "Input device"
                            color: center.theme.muted
                            font.pixelSize: 12
                            Layout.fillWidth: true
                        }
                        MiniButton {
                            Layout.maximumWidth: 230
                            text: (center.status.inputName ?? "Default") + "  ›"
                            Accessible.name: "Select microphone"
                            onClicked: center.openTool(["audio-switch", "--mic"])
                        }
                    }
                    Rule {}
                    Section {
                        text: "Display"
                    }
                    Level {
                        title: "Built-in display brightness"
                        iconName: "sun"
                        control: "brightness"
                        current: center.status.brightness
                        minimum: 1
                    }
                    Label {
                        visible: center.status.brightness == null
                        text: "No backlight control available"
                        color: center.theme.muted
                        font.pixelSize: 11
                    }
                    Rule {}
                    RowLayout {
                        Layout.fillWidth: true
                        Section {
                            text: "Power mode"
                            Layout.fillWidth: true
                        }
                        MiniButton {
                            text: "Auto"
                            active: center.status.powerMode === "auto"
                            enabled: !center.busy && center.status.powerProfile != null
                            Accessible.name: "Use automatic power policy"
                            onClicked: center.apply("power-profile", "auto")
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Repeater {
                            model: [
                                {
                                    name: "Saver",
                                    key: "power-saver"
                                },
                                {
                                    name: "Balanced",
                                    key: "balanced"
                                },
                                {
                                    name: "Performance",
                                    key: "performance"
                                }
                            ]
                            MiniButton {
                                required property var modelData
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                text: modelData.name
                                framed: true
                                active: center.status.powerProfile === modelData.key
                                enabled: !center.busy && (center.status.powerProfiles ?? []).includes(modelData.key)
                                onClicked: center.apply("power-profile", modelData.key)
                            }
                        }
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        spacing: 8
                        Label {
                            text: "Keep awake"
                            Layout.fillWidth: true
                            font.pixelSize: 12
                        }
                        Toggle {
                            active: center.keepAwake
                            Accessible.name: "Keep awake"
                            onClicked: center.awakeToggled()
                        }
                        Rectangle {
                            implicitWidth: 1
                            implicitHeight: 20
                            color: center.theme.border
                            Layout.leftMargin: 4
                            Layout.rightMargin: 4
                        }
                        Label {
                            text: "Do not disturb"
                            Layout.fillWidth: true
                            font.pixelSize: 12
                        }
                        Toggle {
                            active: center.status.dnd ?? false
                            enabled: !center.busy && (center.status.dndAvailable ?? false)
                            Accessible.name: "Do not disturb"
                            onClicked: center.apply("dnd", active ? "off" : "on")
                        }
                    }
                    Label {
                        visible: center.actionError.length > 0
                        Layout.fillWidth: true
                        wrapMode: Text.Wrap
                        elide: Text.ElideNone
                        text: center.actionError
                        color: center.theme.danger
                        font.pixelSize: 12
                        Accessible.role: Accessible.AlertMessage
                    }
                    Rule {}
                    RowLayout {
                        Layout.fillWidth: true
                        MiniButton {
                            iconName: "lock"
                            text: "Lock"
                            onClicked: center.openTool(["loginctl", "lock-session"])
                        }
                        Item {
                            Layout.fillWidth: true
                        }
                        MiniButton {
                            iconName: "power"
                            text: "Power"
                            onClicked: center.openTool(["powermenu"])
                        }
                    }
                }
            }
        }
    }
}
