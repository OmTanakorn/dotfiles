pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: playerWindow
    required property var player
    property string outputName: "No output device"
    property string outputIcon: "󰕾"
    signal dismissed
    signal outputRequested
    signal spotifyRequested
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "spotify-expanded"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    color: "#18000000"
    onVisibleChanged: {
        if (visible)
            keyboard.forceActiveFocus();
    }

    component Copy: Text {
        color: "#f5f5f5"
        font {
            family: "Noto Sans"
            pixelSize: 13
        }
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }
    component Action: ToolButton {
        id: action
        implicitHeight: 32
        focusPolicy: Qt.StrongFocus
        contentItem: Text {
            text: action.text
            font {
                family: "Noto Sans"
                pixelSize: 12
            }
            color: action.hovered ? "white" : "#a7acaa"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
        background: Rectangle {
            color: action.hovered ? "#303533" : "transparent"
            radius: 6
            border.width: action.visualFocus ? 1 : 0
            border.color: "#1ed760"
        }
        Accessible.name: text
    }
    MouseArea {
        anchors.fill: parent
        onClicked: playerWindow.dismissed()
    }
    Item {
        id: keyboard
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: playerWindow.dismissed()
        Rectangle {
            id: card
            anchors {
                left: parent.left
                bottom: parent.bottom
                leftMargin: 16
                bottomMargin: 48
            }
            width: Math.min(360, playerWindow.width - 32)
            height: Math.min(content.implicitHeight + 40, playerWindow.height - 104)
            color: "#111313"
            radius: 14
            border.color: "#303533"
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
                    spacing: 12
                    RowLayout {
                        Layout.fillWidth: true
                        Copy {
                            text: playerWindow.player ? "NOW PLAYING" : "SPOTIFY"
                            color: "#a7acaa"
                            font {
                                pixelSize: 11
                                weight: Font.Medium
                                letterSpacing: 1.2
                            }
                            Layout.fillWidth: true
                        }
                        Action {
                            text: "×"
                            implicitWidth: 28
                            Accessible.name: "Close player"
                            onClicked: playerWindow.dismissed()
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: width
                        color: "#1a1e1c"
                        Image {
                            id: artwork
                            anchors.fill: parent
                            source: playerWindow.player?.trackArtUrl ?? ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize {
                                width: 640
                                height: 640
                            }
                        }
                        Copy {
                            anchors.centerIn: parent
                            visible: artwork.status !== Image.Ready
                            text: "♫"
                            color: "#1ed760"
                            font.pixelSize: 72
                        }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4
                        Copy {
                            Layout.fillWidth: true
                            text: playerWindow.player?.trackTitle || "Nothing playing"
                            font {
                                pixelSize: 19
                                weight: Font.DemiBold
                            }
                            wrapMode: Text.Wrap
                            maximumLineCount: 2
                        }
                        Copy {
                            Layout.fillWidth: true
                            text: playerWindow.player?.trackArtist || "Open Spotify to start listening"
                            color: "#a7acaa"
                        }
                        Copy {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: playerWindow.player?.trackAlbum ?? ""
                            color: "#a7acaa"
                            font.pixelSize: 11
                        }
                    }
                    SeekBar {
                        Layout.fillWidth: true
                        player: playerWindow.player
                        expanded: true
                    }
                    Transport {
                        Layout.alignment: Qt.AlignHCenter
                        player: playerWindow.player
                        expanded: true
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: "#303533"
                        Layout.topMargin: 4
                    }
                    Action {
                        Layout.fillWidth: true
                        text: playerWindow.outputIcon + "  " + playerWindow.outputName + "  ›"
                        Accessible.name: "Select output device: " + playerWindow.outputName
                        onClicked: playerWindow.outputRequested()
                    }
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10
                        Image {
                            source: "icons/audio-volume-high-symbolic.svg"
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                        }
                        MusicSlider {
                            id: volume
                            Layout.fillWidth: true
                            from: 0
                            to: 1
                            stepSize: 0.01
                            enabled: !!playerWindow.player?.canControl && !!playerWindow.player?.volumeSupported
                            value: playerWindow.player?.volume ?? 0
                            onMoved: playerWindow.player.volume = value
                            Accessible.name: "Spotify volume"
                            ToolTip.visible: hovered
                            ToolTip.text: "Spotify volume"
                        }
                        Copy {
                            text: Math.round((playerWindow.player?.volume ?? 0) * 100) + "%"
                            color: "#a7acaa"
                            font.pixelSize: 11
                        }
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 1
                        color: "#303533"
                    }
                    Action {
                        Layout.fillWidth: true
                        text: "Open Spotify ↗"
                        onClicked: playerWindow.spotifyRequested()
                    }
                }
            }
        }
    }
}
