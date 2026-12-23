import QtQuick
import "../theme"

// Interactive pill/circle background. Put content inside; hover and active tints animate calmly.
Item {
    id: root

    default property alias content: holder.data

    property real buttonWidth: 28
    property real buttonHeight: 28
    property real buttonRadius: Tokens.radius.capsule
    property bool active: false
    property color activeColor: Theme.primary
    property color hoverColor: Theme.alpha(Theme.surfaceContainerHighest, 0.55)
    property bool hovered: false
    property bool pressed: false

    signal clicked()

    implicitWidth: buttonWidth
    implicitHeight: buttonHeight

    Rectangle {
        anchors.fill: parent
        radius: root.buttonRadius
        color: root.active ? root.activeColor : (root.hovered ? root.hoverColor : "transparent")
        antialiasing: true

        Behavior on color {
            ColorAnimation { duration: Tokens.motion.fast; easing.type: Easing.OutCubic }
        }
    }

    Item {
        id: holder
        anchors.fill: parent
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onHoveredChanged: root.hovered = hovered
        onPressedChanged: root.pressed = pressed
        onClicked: root.clicked()
    }
}
