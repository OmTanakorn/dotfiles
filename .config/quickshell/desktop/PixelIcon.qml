import QtQuick
import QtQuick.Effects

MultiEffect {
    id: icon
    property string name: ""
    property color ink: "white"
    implicitWidth: 24
    implicitHeight: 24
    source: image
    colorization: 1
    colorizationColor: ink

    Image {
        id: image
        anchors.fill: parent
        visible: false
        source: icon.name ? "icons/" + icon.name + ".svg" : ""
        smooth: false
    }
}
