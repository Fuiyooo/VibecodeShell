// Dev harness only. Shows taskbar and notch state as a bottom capsule until the
// real taskbar replaces it in M5. Neutral colors are temporary; final colors
// come from the matugen palette pipeline in M2.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../core"
import "../theme" as Theme

PanelWindow {
    id: win

    readonly property string state: Settings.taskbarState
    readonly property bool collapsed: state === "hidden"
    readonly property string label: "taskbar: " + state + "   notch: " + (Settings.notchEnabled ? "on" : "off")

    visible: state !== "off"
    anchors.bottom: true
    margins.bottom: 8
    implicitWidth: collapsed ? 28 : content.implicitWidth + 28
    implicitHeight: collapsed ? 4 : 36
    color: "transparent"
    WlrLayershell.namespace: "vibeshell-dev"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusionMode: ExclusionMode.Ignore

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: "#161a20"
        opacity: win.collapsed ? 0.55 : 0.94
        border.width: win.collapsed ? 0 : 1
        border.color: Qt.rgba(1, 1, 1, 0.10)

        Text {
            id: content
            anchors.centerIn: parent
            visible: !win.collapsed
            text: win.label
            color: Qt.rgba(0.96, 0.96, 0.96, 0.92)
            font.family: Theme.Tokens.font.ui
            font.pixelSize: 12
            font.weight: Theme.Tokens.font.regular
        }
    }
}
