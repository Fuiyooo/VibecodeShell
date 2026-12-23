import Quickshell
import Quickshell.Io
import QtQuick
import "core"
import "theme"
import "bar"
import "dev"

ShellRoot {
    id: root

    property bool palettePreviewOpen: false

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

        function themeStatus(): string {
            return JSON.stringify({
                loaded: Theme.loaded,
                dark: Theme.isDark,
                surface: String(Theme.surface),
                primary: String(Theme.primary),
                palette: Theme.palettePath
            });
        }

        function devPalettePreview(on: string): void {
            root.palettePreviewOpen = on === "true" || on === "1";
        }
    }

    Connections {
        target: Settings
        function onChanged() {
            console.log("settings:", Settings.status());
        }
    }

    Connections {
        target: Theme
        function onReadyChanged() {
            console.log("theme:", Theme.loaded ? "palette" : "fallback");
        }
    }

    TaskbarWindow {}
    PalettePreview { open: root.palettePreviewOpen }

    Component.onCompleted: console.log("VibecodeShell ready:", Tokens.font.ui, Settings.status(), "theme:", Theme.loaded ? "palette" : "fallback")
}
