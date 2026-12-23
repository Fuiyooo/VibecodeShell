// Dev harness only. Shows taskbar and notch state as a bottom capsule until the
// real taskbar replaces it in M5.
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../core"
import "../theme"

PanelWindow {
    id: win

    readonly property string state: Settings.taskbarState
    readonly property bool collapsed: state === "hidden"
    readonly property string label: "taskbar: " + state + "   notch: " + (Settings.notchEnabled ? "on" : "off")
    property real glassAlpha: 0.72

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
        // Glass recipe: translucent surfaceContainer tint at 0.72 over Hyprland blur,
        // flat with a 1px hairline. See DESIGN.md, Surfaces and glass budget.
        color: Theme.alpha(Theme.surfaceContainer, win.collapsed ? 0.55 : win.glassAlpha)
        border.width: win.collapsed ? 0 : 1
        border.color: Theme.alpha(Theme.outline, 0.28)

        Text {
            id: content
            anchors.centerIn: parent
            visible: !win.collapsed
            text: win.label
            color: Theme.text
            font.family: Tokens.font.ui
            font.pixelSize: Tokens.font.body
            font.weight: Tokens.font.regular
        }
    }
}
