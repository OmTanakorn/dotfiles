import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: osd
    required property var theme
    property string pendingKind: ""
    property string readingKind: ""
    property string kind: ""
    property int level: 0
    property bool muted: false
    readonly property bool brightness: kind === "brightness"
    readonly property bool microphone: kind === "microphone"
    readonly property string label: brightness ? "Brightness" : microphone ? "Microphone" : "Volume"

    visible: hideTimer.running
    anchors.bottom: true
    margins.bottom: 64
    implicitWidth: 260
    implicitHeight: 64
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    mask: Region {}
    WlrLayershell.namespace: "quickshell-level-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    function request(nextKind) {
        if (nextKind !== "volume" && nextKind !== "microphone" && nextKind !== "brightness")
            return;
        pendingKind = nextKind;
        readPending();
    }

    function readPending() {
        if (reader.running || !pendingKind)
            return;
        readingKind = pendingKind;
        pendingKind = "";
        reader.command = readingKind === "brightness"
            ? ["brightnessctl", "-c", "backlight", "-m"]
            : ["wpctl", "get-volume", readingKind === "microphone" ? "@DEFAULT_AUDIO_SOURCE@" : "@DEFAULT_AUDIO_SINK@"];
        reader.running = true;
    }

    Process {
        id: reader
        stdout: StdioCollector { id: result }
        onExited: exitCode => {
            const isBrightness = osd.readingKind === "brightness";
            const match = isBrightness
                ? result.text.match(/,([\d.]+)%,/)
                : result.text.match(/^Volume:\s+([\d.]+)/);
            if (exitCode === 0 && match && (!osd.pendingKind || osd.pendingKind === osd.readingKind)) {
                osd.level = Math.round(Number(match[1]) * (isBrightness ? 1 : 100));
                osd.muted = !isBrightness && result.text.includes("[MUTED]");
                osd.kind = osd.readingKind;
                hideTimer.restart();
            }
            Qt.callLater(osd.readPending);
        }
    }

    Timer {
        id: hideTimer
        interval: 1300
    }

    Rectangle {
        anchors.fill: parent
        radius: 4
        color: osd.theme.bg
        border.color: osd.theme.border

        RowLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

            PixelIcon {
                name: osd.brightness ? "sun" : osd.microphone
                    ? (osd.muted ? "mic-off" : "mic")
                    : (osd.muted ? "volume-x" : "volume-3")
                ink: osd.muted ? osd.theme.danger : osd.theme.fg
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 7
                RowLayout {
                    Layout.fillWidth: true
                    Text {
                        Layout.fillWidth: true
                        text: osd.label
                        color: osd.theme.fg
                        font { family: "Noto Sans"; pixelSize: 13; weight: Font.Medium }
                    }
                    Text {
                        text: osd.muted ? "Muted" : osd.level + "%"
                        color: osd.muted ? osd.theme.danger : osd.theme.fg
                        font { family: "Noto Sans"; pixelSize: 13; weight: Font.Medium }
                    }
                }
                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 4
                    color: osd.theme.border
                    Rectangle {
                        width: osd.muted ? 0 : Math.round(parent.width * Math.max(0, Math.min(osd.level, 100)) / 100)
                        height: parent.height
                        color: osd.theme.accent
                    }
                }
            }
        }
    }
}
