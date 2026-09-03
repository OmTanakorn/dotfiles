import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower

ShellRoot {
    id: root

    Theme {
        id: theme
    }

    readonly property var activePlayer: Mpris.players.values.length > 0 ? Mpris.players.values[0] : null
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var battery: UPower.displayDevice

    PwObjectTracker {
        objects: root.sink ? [root.sink] : []
    }

    function formatTime(seconds) {
        if (!seconds || seconds <= 0 || isNaN(seconds)) return "--:--";
        var m = Math.floor(seconds / 60);
        var s = Math.floor(seconds % 60);
        return m + ":" + (s < 10 ? "0" : "") + s;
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

            Shortcut {
                sequence: "Escape"
                onActivated: Qt.quit()
            }

            // Scrim / Backdrop Overlay (click to dismiss)
            Rectangle {
                anchors.fill: parent
                color: theme.scrimColor

                MouseArea {
                    anchors.fill: parent
                    onClicked: Qt.quit()
                }
            }

            Rectangle {
                id: dashboardCard
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 12
                width: 340
                height: Math.min(implicitHeight, parent.height - 24)
                implicitHeight: content.implicitHeight + 32
                radius: 16
                color: theme.bgSurface
                border.width: 1.5
                border.color: theme.borderActive

                // Prevent clicks inside the card from closing it
                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    id: content
                    anchors.fill: parent
                    anchors.margins: 16
                    spacing: 12

                    // Header: clock + close
                    RowLayout {
                        Layout.fillWidth: true

                        ColumnLayout {
                            spacing: 0

                            Text {
                                id: clockText
                                font.family: "Sans-Serif, Inter, sans-serif"
                                font.pixelSize: 20
                                font.bold: true
                                color: theme.fgPrimary
                            }

                            Text {
                                id: dateText
                                font.family: "Sans-Serif, Inter, sans-serif"
                                font.pixelSize: 11
                                color: theme.fgMuted
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Rectangle {
                            implicitWidth: 28
                            implicitHeight: 28
                            radius: 14
                            color: closeMouse.containsMouse ? (theme.isLight ? "#D8CBC0" : "#4A3C32") : "transparent"

                            Text {
                                anchors.centerIn: parent
                                text: "✕"
                                font.pixelSize: 13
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

                    Timer {
                        interval: 1000
                        running: true
                        repeat: true
                        triggeredOnStart: true
                        onTriggered: {
                            var now = new Date();
                            clockText.text = Qt.formatTime(now, "HH:mm");
                            dateText.text = Qt.formatDate(now, "dddd, d MMMM yyyy");
                        }
                    }

                    // Media card
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: mediaContent.implicitHeight + 24
                        radius: 12
                        color: theme.bgCard
                        border.width: 1
                        border.color: theme.borderCard

                        ColumnLayout {
                            id: mediaContent
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            Text {
                                Layout.fillWidth: true
                                text: root.activePlayer ? (root.activePlayer.trackTitle || "Unknown title") : "No media playing"
                                font.family: "Sans-Serif, Inter, sans-serif"
                                font.pixelSize: 13
                                font.bold: true
                                color: theme.fgPrimary
                                elide: Text.ElideRight
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: !!root.activePlayer
                                text: root.activePlayer ? (root.activePlayer.trackArtist || "") : ""
                                font.family: "Sans-Serif, Inter, sans-serif"
                                font.pixelSize: 11
                                color: theme.fgMuted
                                elide: Text.ElideRight
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                Layout.topMargin: 4
                                spacing: 10
                                visible: !!root.activePlayer
                                enabled: !!root.activePlayer

                                Item { Layout.fillWidth: true }

                                Text {
                                    text: "⏮"
                                    font.pixelSize: 16
                                    color: (root.activePlayer && root.activePlayer.canGoPrevious) ? theme.fgPrimary : theme.fgMuted
                                    MouseArea {
                                        anchors.fill: parent
                                        anchors.margins: -6
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.activePlayer && root.activePlayer.previous()
                                    }
                                }

                                Text {
                                    text: root.activePlayer && root.activePlayer.isPlaying ? "⏸" : "▶"
                                    font.pixelSize: 18
                                    color: theme.accentPurple
                                    MouseArea {
                                        anchors.fill: parent
                                        anchors.margins: -6
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.activePlayer && root.activePlayer.togglePlaying()
                                    }
                                }

                                Text {
                                    text: "⏭"
                                    font.pixelSize: 16
                                    color: (root.activePlayer && root.activePlayer.canGoNext) ? theme.fgPrimary : theme.fgMuted
                                    MouseArea {
                                        anchors.fill: parent
                                        anchors.margins: -6
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: root.activePlayer && root.activePlayer.next()
                                    }
                                }

                                Item { Layout.fillWidth: true }
                            }
                        }
                    }

                    // Volume card
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 56
                        radius: 12
                        color: theme.bgCard
                        border.width: 1
                        border.color: theme.borderCard
                        visible: !!root.sink

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10

                            Text {
                                text: (root.sink && root.sink.audio && root.sink.audio.muted) ? "🔇" : "🔊"
                                font.pixelSize: 16
                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -6
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: root.sink && root.sink.audio && (root.sink.audio.muted = !root.sink.audio.muted)
                                }
                            }

                            Slider {
                                Layout.fillWidth: true
                                from: 0
                                to: 1
                                value: (root.sink && root.sink.audio) ? root.sink.audio.volume : 0
                                onMoved: {
                                    if (root.sink && root.sink.audio) root.sink.audio.volume = value;
                                }
                            }

                            Text {
                                Layout.preferredWidth: 34
                                horizontalAlignment: Text.AlignRight
                                text: (root.sink && root.sink.audio) ? Math.round(root.sink.audio.volume * 100) + "%" : "--"
                                font.family: "Sans-Serif"
                                font.pixelSize: 11
                                color: theme.fgMuted
                            }
                        }
                    }

                    // Battery card
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 40
                        radius: 12
                        color: theme.bgCard
                        border.width: 1
                        border.color: theme.borderCard
                        visible: !!root.battery && root.battery.isPresent

                        RowLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 10

                            Text {
                                text: root.battery && root.battery.state === UPowerDeviceState.Charging ? "⚡" : "🔋"
                                font.pixelSize: 14
                            }

                            Text {
                                Layout.fillWidth: true
                                text: root.battery ? "Battery " + Math.round(root.battery.percentage * 100) + "%" : ""
                                font.family: "Sans-Serif, Inter, sans-serif"
                                font.pixelSize: 12
                                color: theme.fgPrimary
                            }
                        }
                    }

                    // Quick actions
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 8

                        Repeater {
                            model: [
                                { "icon": "🌓", "label": "Toggle Theme", "cmd": ["theme-switcher", "toggle"] },
                                { "icon": "📶", "label": "Network", "cmd": ["network-menu"] },
                                { "icon": "🔒", "label": "Lock", "cmd": ["loginctl", "lock-session"] },
                                { "icon": "⏻", "label": "Power Menu", "cmd": ["powermenu"] }
                            ]

                            Rectangle {
                                id: actionBtn
                                Layout.fillWidth: true
                                implicitHeight: 40
                                radius: 10
                                color: actionMouse.containsMouse ? theme.bgHover : theme.bgCard
                                border.width: 1
                                border.color: theme.borderCard

                                Behavior on color { ColorAnimation { duration: 120 } }

                                RowLayout {
                                    anchors.centerIn: parent
                                    spacing: 6

                                    Text {
                                        text: modelData.icon
                                        font.pixelSize: 13
                                    }

                                    Text {
                                        text: modelData.label
                                        font.family: "Sans-Serif, Inter, sans-serif"
                                        font.pixelSize: 11
                                        color: theme.fgPrimary
                                    }
                                }

                                MouseArea {
                                    id: actionMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        Quickshell.execDetached(modelData.cmd);
                                        Qt.quit();
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        Layout.topMargin: 2
                        text: "ESC or click outside to close"
                        font.family: "Sans-Serif"
                        font.pixelSize: 10
                        color: theme.fgMuted
                        opacity: 0.7
                    }
                }
            }
        }
    }
}
