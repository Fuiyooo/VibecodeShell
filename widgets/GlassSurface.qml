import QtQuick
import "../theme"

// Flat glass material for taskbar surfaces and capsules.
// Blur comes from the Hyprland layer rule on the owning namespace; shadow is not allowed here.
Rectangle {
    id: panel

    property real tintAlpha: 0.72
    property color tint: Theme.surfaceContainer
    property real hairlineAlpha: 0.28

    radius: Tokens.radius.capsule
    color: Theme.alpha(tint, tintAlpha)
    border.width: 1
    border.color: Theme.alpha(Theme.outline, hairlineAlpha)
    antialiasing: true

    Behavior on color {
        ColorAnimation { duration: Tokens.motion.fast; easing.type: Easing.OutCubic }
    }
}
