// Dev harness only: palette and contrast proof sheet, toggled with
// `scripts/vibe devPalettePreview true`. Removed once real surfaces use the theme.
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import "../core"
import "../theme"

PanelWindow {
    id: win

    property bool open: false

    visible: open
    anchors.right: true
    margins.right: 16
    anchors.top: true
    margins.top: win.screen ? Math.round((win.screen.height - win.implicitHeight) / 2) : 200
    implicitWidth: 300
    implicitHeight: root.implicitHeight + 32
    color: "transparent"
    WlrLayershell.namespace: "vibeshell-dev-preview"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.exclusionMode: ExclusionMode.Ignore
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Rectangle {
        anchors.fill: parent
        radius: Tokens.radius.surface
        color: Theme.surfaceContainerLow
        border.width: 1
        border.color: Theme.outlineVariant
    }

    ColumnLayout {
        id: root
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 16
        spacing: 12

        Text {
            text: Theme.isDark ? "Palette  ·  dark" : "Palette  ·  light"
            color: Theme.text
            font.family: Tokens.font.ui
            font.pixelSize: Tokens.font.title
            font.weight: Tokens.font.semibold
        }

        RowLayout {
            spacing: 6
            Repeater {
                model: [
                    { label: "surface", value: Theme.surface },
                    { label: "low", value: Theme.surfaceContainerLow },
                    { label: "container", value: Theme.surfaceContainer },
                    { label: "high", value: Theme.surfaceContainerHigh },
                    { label: "highest", value: Theme.surfaceContainerHighest }
                ]
                Rectangle {
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 34
                    radius: Tokens.radius.control / 2
                    color: modelData.value
                    border.width: 1
                    border.color: Theme.outlineVariant
                    Text {
                        anchors.centerIn: parent
                        text: modelData.label
                        color: Theme.textMuted
                        font.family: Tokens.font.ui
                        font.pixelSize: 10
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 56
            radius: Tokens.radius.control
            color: Theme.surfaceContainerHigh
            Text {
                anchors.fill: parent
                anchors.margins: 10
                text: "Body text on raised surface\nSecondary line here"
                color: Theme.text
                wrapMode: Text.WordWrap
                font.family: Tokens.font.ui
                font.pixelSize: Tokens.font.body
                lineHeight: 1.25
            }
        }

        RowLayout {
            spacing: 8
            Rectangle {
                implicitWidth: 96
                implicitHeight: 32
                radius: Tokens.radius.control
                color: Theme.primary
                Text {
                    anchors.centerIn: parent
                    text: "Primary"
                    color: Theme.primaryText
                    font.family: Tokens.font.ui
                    font.pixelSize: Tokens.font.body
                    font.weight: Tokens.font.semibold
                }
            }
            Rectangle {
                implicitWidth: 96
                implicitHeight: 32
                radius: Tokens.radius.control
                color: Theme.secondaryContainer
                Text {
                    anchors.centerIn: parent
                    text: "Secondary"
                    color: Theme.secondaryContainerText
                    font.family: Tokens.font.ui
                    font.pixelSize: Tokens.font.body
                    font.weight: Tokens.font.semibold
                }
            }
            Rectangle {
                implicitWidth: 64
                implicitHeight: 32
                radius: Tokens.radius.capsule
                color: Theme.tertiaryContainer
                Text {
                    anchors.centerIn: parent
                    text: "Capsule"
                    color: Theme.tertiaryContainerText
                    font.family: Tokens.font.ui
                    font.pixelSize: Tokens.font.caption
                }
            }
        }

        RowLayout {
            spacing: 10
            Text {
                text: "Error: no adapter"
                color: Theme.error
                font.family: Tokens.font.ui
                font.pixelSize: Tokens.font.body
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: "caption"
                color: Theme.textMuted
                font.family: Tokens.font.ui
                font.pixelSize: Tokens.font.caption
            }
        }
    }
}
