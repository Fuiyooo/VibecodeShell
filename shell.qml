import Quickshell
import Quickshell.Io
import QtQuick
import "core"
import "theme" as Theme
import "dev"

ShellRoot {
    id: root

    IpcHandler {
        target: "vibeshell"

        function status(): string {
            return Settings.status();
        }

        function taskbarSetMode(mode: string): void {
            Settings.setTaskbarMode(mode);
        }

        function taskbarSetState(state: string): void {
            Settings.setTaskbarState(state);
        }

        function taskbarToggle(): void {
            Settings.toggleTaskbar();
        }

        function taskbarCycle(): void {
            Settings.cycleTaskbar();
        }

        function notchSetEnabled(on: string): void {
            Settings.setNotchEnabled(on === "true" || on === "1");
        }

        function notchToggle(): void {
            Settings.toggleNotch();
        }
    }

    Connections {
        target: Settings
        function onChanged() {
            console.log("settings:", Settings.status());
        }
    }

    StatusCapsule {}

    Component.onCompleted: console.log("VibecodeShell ready:", Theme.Tokens.font.ui, Settings.status())
}
