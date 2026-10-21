import QtQuick
import QtQuick.Controls

Slider {
    id: control
    property color accent: "#1ed760"
    property color trackColor: "#414644"
    implicitHeight: 24
    padding: 0
    hoverEnabled: true
    focusPolicy: Qt.StrongFocus
    opacity: enabled ? 1 : 0.35
    background: Rectangle {
        x: control.leftPadding
        y: control.topPadding + control.availableHeight / 2 - height / 2
        width: control.availableWidth
        height: 3
        radius: 2
        color: control.trackColor
        Rectangle {
            width: control.visualPosition * parent.width
            height: parent.height
            radius: 2
            color: control.hovered || control.pressed || control.visualFocus ? control.accent : "#eeeeee"
        }
    }
    handle: Rectangle {
        x: control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.topPadding + control.availableHeight / 2 - height / 2
        width: 10
        height: 10
        radius: 5
        color: "white"
        visible: control.hovered || control.pressed || control.visualFocus
    }
}
