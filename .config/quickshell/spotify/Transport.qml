pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell.Services.Mpris

RowLayout {
    id: transport
    required property var player
    property bool expanded: false
    property color hoverColor: "#303533"
    readonly property bool playing: player?.playbackState === MprisPlaybackState.Playing
    spacing: expanded ? 18 : 4

    component MediaButton: ToolButton {
        id: control
        property bool active: false
        property bool primary: false
        property string hint
        property string glyph
        implicitWidth: transport.expanded ? (primary ? 48 : 36) : (primary ? 26 : 24)
        implicitHeight: implicitWidth
        padding: transport.expanded ? 8 : 4
        focusPolicy: Qt.StrongFocus
        hoverEnabled: true
        opacity: enabled ? 1 : 0.3
        icon.width: transport.expanded ? 20 : 14
        icon.height: transport.expanded ? 20 : 14
        icon.source: "icons/" + glyph + ".svg"
        icon.color: primary ? "#111313" : (active ? "#1ed760" : (hovered ? "white" : "#a7acaa"))
        background: Rectangle {
            radius: height / 2
            color: control.primary ? (control.hovered ? "#1ed760" : "#fafafa") : (control.hovered ? transport.hoverColor : "transparent")
            border.width: control.visualFocus ? 1 : 0
            border.color: "#1ed760"
            Behavior on color {
                ColorAnimation {
                    duration: 120
                }
            }
        }
        ToolTip.visible: hovered
        ToolTip.text: hint
        ToolTip.delay: 550
        Accessible.name: hint
    }
    MediaButton {
        glyph: "media-playlist-shuffle-symbolic"
        hint: "Shuffle"
        enabled: !!transport.player?.canControl && !!transport.player?.shuffleSupported
        active: transport.player?.shuffle ?? false
        onClicked: transport.player.shuffle = !transport.player.shuffle
    }
    MediaButton {
        glyph: "media-skip-backward-symbolic"
        hint: "Previous track"
        enabled: !!transport.player?.canGoPrevious
        onClicked: transport.player.previous()
    }
    MediaButton {
        glyph: transport.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"
        hint: transport.playing ? "Pause" : "Play"
        primary: true
        enabled: !!transport.player?.canTogglePlaying
        onClicked: transport.player.togglePlaying()
    }
    MediaButton {
        glyph: "media-skip-forward-symbolic"
        hint: "Next track"
        enabled: !!transport.player?.canGoNext
        onClicked: transport.player.next()
    }
    MediaButton {
        glyph: transport.player?.loopState === MprisLoopState.Track ? "media-playlist-repeat-song-symbolic" : "media-playlist-repeat-symbolic"
        hint: "Repeat: " + MprisLoopState.toString(transport.player?.loopState ?? MprisLoopState.None)
        enabled: !!transport.player?.canControl && !!transport.player?.loopSupported
        active: !!transport.player && transport.player.loopState !== MprisLoopState.None
        onClicked: {
            const states = [MprisLoopState.None, MprisLoopState.Playlist, MprisLoopState.Track];
            transport.player.loopState = states[(states.indexOf(transport.player.loopState) + 1) % states.length];
        }
    }
}
