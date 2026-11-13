import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import "scope.js" as Scope

ShellRoot {
    id: root
    property bool panelVisible: true
    property bool expandedOpen: Quickshell.env("SPOTIFY_WIDGET_EXPAND") === "1"
    readonly property var output: Pipewire.defaultAudioSink
    readonly property string outputIcon: /bluez|headset|headphone/i.test((output?.name ?? "") + " " + (output?.description ?? "")) ? "󰋋" : "󰕾"
    readonly property string outputName: output?.description || output?.nickname || "No output device"
    PwObjectTracker {
        objects: root.output ? [root.output] : []
    }
    onPanelVisibleChanged: {
        if (!panelVisible)
            expandedOpen = false;
    }

    function openOutput() {
        root.expandedOpen = false;
        Quickshell.execDetached(["audio-switch"]);
    }
    function openSpotify() {
        root.expandedOpen = false;
        if (root.player?.canRaise)
            root.player.raise();
        else
            Quickshell.execDetached(Scope.app(["spotify"]));
    }

    IpcHandler {
        target: "spotify"
        function expand(): void {
            root.panelVisible = true;
            root.expandedOpen = !root.expandedOpen;
        }
        function state(): string {
            return JSON.stringify({
                visible: root.panelVisible,
                expanded: root.expandedOpen,
                title: root.player?.trackTitle ?? "",
                artist: root.player?.trackArtist ?? "",
                album: root.player?.trackAlbum ?? "",
                output: root.outputName,
                themeBackground: String(albumTheme.background),
                    themeColors: albumTheme.colors.map(color => String(color))
            });
        }
        function toggle(): void {
            root.panelVisible = !root.panelVisible;
        }
    }

    readonly property var player: cover.player
    readonly property bool playing: player?.playbackState === MprisPlaybackState.Playing
    readonly property color muted: albumTheme.muted
    readonly property color accent: "#1ed760"
    readonly property var albumTheme: cover.theme

    Timer {
        interval: 500
        running: root.playing && root.panelVisible
        repeat: true
        onTriggered: root.player?.positionChanged()
    }

    PanelWindow {
        id: panel
        visible: root.panelVisible
        screen: Quickshell.screens.reduce((left, next) => !left || next.x < left.x || (next.x === left.x && next.y < left.y) ? next : left, null)
        anchors.left: true
        anchors.right: true
        anchors.bottom: true
        margins.left: 0
        margins.right: 0
        margins.bottom: 0
        implicitHeight: 36
        color: "transparent"
        exclusionMode: ExclusionMode.Auto
        WlrLayershell.namespace: "spotify-widget"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

        Rectangle {
            anchors.fill: parent
            color: albumTheme.background
            Behavior on color { ColorAnimation { duration: 450 } }

            Rectangle {
                anchors.top: parent.top
                width: parent.width
                height: 1
                color: albumTheme.border
                Behavior on color { ColorAnimation { duration: 450 } }
            }

            Item {
                anchors.fill: parent
                anchors.leftMargin: 18
                anchors.rightMargin: 18
                anchors.topMargin: 4
                anchors.bottomMargin: 4

                RowLayout {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, (parent.width - transport.width) / 2 - 24)
                    spacing: 10

                    Item {
                        Layout.preferredWidth: 32
                        Layout.preferredHeight: 32
                        AlbumCover {
                            id: cover
                            anchors.fill: parent
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: cover.status !== Image.Ready
                            text: "♫"
                            color: root.accent
                            font.pixelSize: 20
                        }
                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: event => {
                                if (event.button === Qt.RightButton)
                                    root.openSpotify();
                                else
                                    root.expandedOpen = !root.expandedOpen;
                            }
                            hoverEnabled: true
                            ToolTip.visible: containsMouse
                            ToolTip.text: "Click: expand player · Right-click: open Spotify"
                            ToolTip.delay: 550
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Text {
                            Layout.fillWidth: true
                            text: root.player?.trackTitle || "Spotify"
                            textFormat: Text.PlainText
                            color: "#f5f5f5"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                        Text {
                            Layout.fillWidth: true
                            text: root.player ? [root.player.trackArtist, root.player.trackAlbum].filter(value => value).join("  ·  ") : "Open Spotify to start listening"
                            textFormat: Text.PlainText
                            color: root.muted
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                    }
                }

                RowLayout {
                    id: transport
                    anchors.centerIn: parent
                    width: Math.min(620, parent.width * 0.45)
                    spacing: 14
                    Transport {
                        player: root.player
                        hoverColor: albumTheme.hover
                    }
                    SeekBar {
                        Layout.fillWidth: true
                        player: root.player
                        mutedColor: root.muted
                        trackColor: albumTheme.track
                    }
                }

                Item {
                    anchors.right: parent.right
                    height: parent.height
                    width: Math.max(0, (parent.width - transport.width) / 2 - 24)

                    RowLayout {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 8
                        ToolButton {
                            id: deviceButton
                            implicitHeight: 28
                            implicitWidth: Math.min(deviceCaption.implicitWidth + 24, Math.max(40, parent.parent.width - 150))
                            enabled: !!root.output
                            hoverEnabled: true
                            onClicked: root.openOutput()
                            Accessible.name: "Select output device: " + root.outputName
                            background: Rectangle {
                                color: deviceButton.hovered ? albumTheme.hover : "transparent"
                                radius: 5
                            }
                            contentItem: Text {
                                id: deviceCaption
                                text: root.outputIcon + "  " + root.outputName + "  ›"
                                textFormat: Text.PlainText
                                color: deviceButton.hovered ? "white" : root.muted
                                font {
                                    family: "Noto Sans"
                                    pixelSize: 11
                                }
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                            }
                            ToolTip.visible: hovered
                            ToolTip.text: "Output device: " + root.outputName + "\nClick to change"
                            ToolTip.delay: 550
                        }
                        Image {
                            source: "icons/audio-volume-high-symbolic.svg"
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                        }
                        MusicSlider {
                            Layout.preferredWidth: Math.min(110, panel.width * 0.1)
                            trackColor: albumTheme.track
                            from: 0
                            to: 1
                            stepSize: 0.01
                            enabled: !!root.player?.canControl && !!root.player?.volumeSupported
                            value: root.player?.volume ?? 0
                            onMoved: root.player.volume = value
                            Accessible.name: "Spotify volume"
                            ToolTip.visible: hovered
                            ToolTip.text: "Spotify volume: " + Math.round(value * 100) + "%"
                        }
                    }
                }
            }
        }
    }
    ExpandedPlayer {
        screen: panel.screen
        visible: root.expandedOpen && root.panelVisible
        player: root.player
        outputName: root.outputName
        outputIcon: root.outputIcon
        onDismissed: root.expandedOpen = false
        onOutputRequested: root.openOutput()
        onSpotifyRequested: root.openSpotify()
    }
}
