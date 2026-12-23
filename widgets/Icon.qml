import QtQuick
import QtQuick.Effects
import "../theme"

// Icon image. Symbolic icons are colorized to a theme color; colored app icons use monochrome: false.
Item {
    id: root

    property string source: ""
    property real iconSize: 16
    property color color: Theme.text
    property bool monochrome: true
    property real opacityLevel: 1.0

    implicitWidth: iconSize
    implicitHeight: iconSize

    Image {
        id: img
        anchors.fill: parent
        source: root.source
        sourceSize: Qt.size(root.iconSize * 2, root.iconSize * 2)
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: !root.monochrome
        opacity: root.monochrome ? 1.0 : root.opacityLevel
    }

    MultiEffect {
        anchors.fill: parent
        source: img
        visible: root.monochrome && img.status === Image.Ready
        colorization: 1.0
        colorizationColor: root.color
        opacity: root.opacityLevel
    }
}
