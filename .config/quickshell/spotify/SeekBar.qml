pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: seekBar
    required property var player
    property bool expanded: false
    property color mutedColor: "#a7acaa"
    property color trackColor: "#414644"
    property bool dirty: false
    property real pendingPosition: 0
    property string pendingTrack: ""
    onPlayerChanged: dirty = false
    implicitHeight: expanded ? 42 : 24

    function clock(seconds) {
        const value = Math.max(0, Math.floor(seconds || 0));
        return Math.floor(value / 60) + ":" + String(value % 60).padStart(2, "0");
    }
    Text {
        id: elapsed
        anchors.left: parent.left
        anchors.verticalCenter: seekBar.expanded ? undefined : parent.verticalCenter
        anchors.bottom: seekBar.expanded ? parent.bottom : undefined
        text: seekBar.clock(slider.pressed ? slider.value : (seekBar.player?.position ?? 0))
        color: seekBar.mutedColor
        font {
            family: "Noto Sans"
            pixelSize: seekBar.expanded ? 11 : 10
        }
    }
    MusicSlider {
        id: slider
        trackColor: seekBar.trackColor
        objectName: "track-position"
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
        }
        anchors.leftMargin: seekBar.expanded ? 0 : elapsed.width + 8
        anchors.rightMargin: seekBar.expanded ? 0 : duration.width + 8
        from: 0
        to: Math.max(1, seekBar.player?.length ?? 0)
        enabled: !!seekBar.player?.canSeek && !!seekBar.player?.positionSupported
        Accessible.name: "Track position"
        Binding {
            target: slider
            property: "value"
            value: seekBar.player?.position ?? 0
            when: !slider.pressed
            restoreMode: Binding.RestoreNone
        }
        function commit() {
            const shouldSeek = seekBar.dirty && seekBar.player?.canSeek && seekBar.player?.uniqueId === seekBar.pendingTrack;
            seekBar.dirty = false;
            if (shouldSeek)
                seekBar.player.position = seekBar.pendingPosition;
        }
        onMoved: {
            seekBar.pendingPosition = value;
            seekBar.pendingTrack = seekBar.player?.uniqueId ?? "";
            seekBar.dirty = true;
            if (!pressed)
                commit();
        }
        onPressedChanged: {
            if (!pressed)
                commit();
        }
    }
    Text {
        id: duration
        anchors.right: parent.right
        anchors.verticalCenter: seekBar.expanded ? undefined : parent.verticalCenter
        anchors.bottom: seekBar.expanded ? parent.bottom : undefined
        text: seekBar.clock(seekBar.player?.length ?? 0)
        color: seekBar.mutedColor
        font {
            family: "Noto Sans"
            pixelSize: seekBar.expanded ? 11 : 10
        }
    }
}
