pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: overview
    required property var theme
    required property var status
    required property var workspaceIds
    property var groups: []
    property var clients: []
    signal dismissed

    readonly property int columns: Math.max(2, Math.min(5, Math.floor((width - 96) / 164)))
    readonly property int tileWidth: Math.max(1, Math.floor((scroll.availableWidth - (columns - 1) * 10) / columns))
    function snapshotGroups() {
        const monitors = [...(status.monitors ?? [])].sort((a, b) => a.x - b.x || a.y - b.y);
        const groups = monitors.map(monitor => ({ monitor, ids: [] }));
        const fallback = groups.find(group => group.monitor.focused) ?? groups[0];
        for (const id of workspaceIds) {
            const workspace = (status.workspaces ?? []).find(entry => entry.id === id);
            const monitorName = workspace?.monitor ?? status.workspaceMonitorNames?.[id];
            const group = groups.find(entry => entry.monitor.name === monitorName) ?? fallback;
            group?.ids.push(id);
        }
        return groups.filter(group => group.ids.length > 0);
    }
    readonly property var clientsByWorkspace: {
        const byWorkspace = {};
        for (const client of clients) {
            if (!client.mapped || client.hidden || !(client.workspace?.id > 0) || !client.at || !client.size)
                continue;
            const id = client.workspace.id;
            const windows = byWorkspace[id] ?? [];
            windows.push(client);
            byWorkspace[id] = windows;
        }
        return byWorkspace;
    }
    readonly property var handlesByAddress: {
        const handles = {};
        if (visible) {
            for (const window of Hyprland.toplevels.values) {
                if (window.address && window.wayland)
                    handles[window.address.replace(/^0x/, "")] = window.wayland;
            }
        }
        return handles;
    }

    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell-workspace-overview"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "transparent"

    onVisibleChanged: {
        if (visible) {
            // Replacing the group model recreates every screencopy view. Screencopy
            // emits compositor events that also refresh the desktop status.
            groups = snapshotGroups();
            Hyprland.refreshToplevels();
            clientQuery.running = true;
            keyboard.forceActiveFocus();
        } else {
            groups = [];
            clients = [];
        }
    }

    function switchTo(id) {
        if (!workspaceIds.includes(id))
            return;
        dismissed();
        Hyprland.dispatch("hl.dsp.focus({workspace = " + JSON.stringify(String(id)) + "})");
    }

    Process {
        id: clientQuery
        command: ["hyprctl", "-j", "clients"]
        stdout: StdioCollector { id: clientResult }
        onExited: exitCode => {
            if (exitCode !== 0 || !overview.visible)
                return;
            try {
                const snapshot = JSON.parse(clientResult.text);
                if (Array.isArray(snapshot))
                    overview.clients = snapshot;
            } catch (error) {
                console.warn("Workspace overview could not read clients:", error);
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: overview.dismissed()
    }

    component Copy: Text {
        color: overview.theme.fg
        font { family: "Noto Sans"; pixelSize: 13 }
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }

    component WorkspaceTile: Button {
        id: tile
        required property int workspaceId
        required property var monitor
        readonly property var windows: overview.clientsByWorkspace[workspaceId] ?? []
        readonly property bool activeWorkspace: monitor.activeWorkspace?.id === workspaceId
        readonly property var output: Quickshell.screens.find(screen => screen.name === monitor.name)
        readonly property real outputWidth: output?.width || monitor.width / (monitor.scale || 1)
        readonly property real outputHeight: output?.height || monitor.height / (monitor.scale || 1)
        padding: 1
        implicitHeight: 27 + Math.round(overview.tileWidth * 9 / 16)
        focusPolicy: Qt.StrongFocus
        Accessible.name: "Workspace " + workspaceId + ", " + monitor.name + ", "
            + windows.length + (windows.length === 1 ? " window" : " windows")
        onClicked: overview.switchTo(workspaceId)

        background: Rectangle {
            radius: 5
            color: tile.hovered || tile.activeWorkspace ? overview.theme.surface : overview.theme.bg
            border.width: tile.visualFocus ? 2 : 1
            border.color: tile.activeWorkspace || tile.visualFocus ? overview.theme.accent : overview.theme.border
        }
        contentItem: ColumnLayout {
            spacing: 0
            Copy {
                Layout.fillWidth: true
                Layout.preferredHeight: 26
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: tile.workspaceId
                color: tile.activeWorkspace ? overview.theme.accent : overview.theme.muted
                font.weight: Font.DemiBold
            }
            Item {
                id: preview
                Layout.fillWidth: true
                Layout.fillHeight: true
                readonly property real scaleFactor: Math.min(width / Math.max(1, tile.outputWidth), height / Math.max(1, tile.outputHeight))

                Item {
                    id: canvas
                    anchors.centerIn: parent
                    width: Math.round(tile.outputWidth * preview.scaleFactor)
                    height: Math.round(tile.outputHeight * preview.scaleFactor)
                    clip: true
                    Repeater {
                        model: tile.windows
                        Rectangle {
                            id: windowPreview
                            required property var modelData
                            x: Math.round((modelData.at[0] - tile.monitor.x) * preview.scaleFactor)
                            y: Math.round((modelData.at[1] - tile.monitor.y) * preview.scaleFactor)
                            width: Math.max(1, Math.round(modelData.size[0] * preview.scaleFactor))
                            height: Math.max(1, Math.round(modelData.size[1] * preview.scaleFactor))
                            z: modelData.floating ? 1 : 0
                            clip: true
                            color: overview.theme.surface
                            border.color: overview.theme.border
                            Copy {
                                anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 5 }
                                visible: !thumbnail.hasContent
                                horizontalAlignment: Text.AlignHCenter
                                text: windowPreview.modelData.class || "Window"
                                color: overview.theme.muted
                                font.pixelSize: 10
                            }
                            ScreencopyView {
                                id: thumbnail
                                anchors.fill: parent
                                visible: hasContent
                                captureSource: overview.handlesByAddress[String(windowPreview.modelData.address ?? "").replace(/^0x/, "")] ?? null
                                live: false
                            }
                        }
                    }
                }
            }
        }
    }

    FocusScope {
        id: keyboard
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: overview.dismissed()
        Keys.onPressed: event => {
            if (event.modifiers === Qt.NoModifier && event.key >= Qt.Key_0 && event.key <= Qt.Key_9) {
                overview.switchTo(event.key === Qt.Key_0 ? 10 : event.key - Qt.Key_0);
                event.accepted = true;
            }
        }

        Rectangle {
            id: panel
            anchors.centerIn: parent
            width: Math.min(1160, overview.width - 48)
            height: Math.min(content.implicitHeight + 36, overview.height - 48)
            radius: 8
            color: overview.theme.bg
            border.color: overview.theme.border
            MouseArea { anchors.fill: parent }

            ScrollView {
                id: scroll
                anchors { fill: parent; margins: 18 }
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                ColumnLayout {
                    id: content
                    width: scroll.availableWidth
                    spacing: 14

                    RowLayout {
                        Layout.fillWidth: true
                        Copy {
                            Layout.fillWidth: true
                            text: "Workspaces"
                            font { pixelSize: 22; weight: Font.DemiBold }
                        }
                        Copy {
                            text: "1–9 / 0 to switch  ·  Esc to close"
                            color: overview.theme.muted
                            font.pixelSize: 12
                        }
                    }

                    Repeater {
                        model: overview.visible ? overview.groups : []
                        ColumnLayout {
                            id: monitorGroup
                            required property var modelData
                            Layout.fillWidth: true
                            spacing: 7
                            Copy {
                                text: monitorGroup.modelData.monitor.name
                                color: overview.theme.muted
                                font.weight: Font.Medium
                            }
                            GridLayout {
                                id: grid
                                Layout.fillWidth: true
                                columns: overview.columns
                                columnSpacing: 10
                                rowSpacing: 10
                                Repeater {
                                    model: monitorGroup.modelData.ids
                                    WorkspaceTile {
                                        required property int modelData
                                        workspaceId: modelData
                                        monitor: monitorGroup.modelData.monitor
                                        Layout.preferredWidth: overview.tileWidth
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
