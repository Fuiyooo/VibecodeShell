import Quickshell
import QtQuick
import "theme" as Theme

ShellRoot {
    id: root

    Component.onCompleted: console.log("VibecodeShell skeleton ready:", Theme.Tokens.font.ui)
}
