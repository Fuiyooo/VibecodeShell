import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../core"
import "../theme"
import "../widgets"

Item {
    id: root

    property int revision: 0
    property var groups: []

    readonly property string activeAddress: Hyprland.activeToplevel ? String(Hyprland.activeToplevel.address || "") : ""
    readonly property string normalizedActiveAddress: {
        let a = activeAddress.trim();
        if (a.indexOf("address:") === 0) a = a.substring(8);
        return a;
    }
    function normAddress(a) {
        let s = String(a || "").trim();
        if (s.indexOf("address:") === 0) s = s.substring(8);
        if (s.indexOf("0x") === 0) s = s.substring(2);
        return s;
    }

    implicitWidth: row.width
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    function focusWindow(address) {
        if (!address || typeof Hyprland === "undefined") return;
        const target = formatWindowAddress(address);
        if (Hyprland.usingLua !== false) {
            Hyprland.dispatch("hl.dsp.focus({ window = \"" + target + "\" })");
        } else {
            Hyprland.dispatch("focuswindow " + target);
        }
    }

    function launchEntry(entry) {
        if (!entry) return;
        try {
            if (typeof entry.execute === "function") {
                entry.execute();
                return;
            }
        } catch (e) {}
        if (entry.command && entry.command.length > 0) {
            Quickshell.execDetached({ command: entry.command, workingDirectory: entry.workingDirectory || "" });
        }
    }

    function openLauncher() {
        Quickshell.execDetached(["rofi", "-show", "drun"]);
    }

    function rebuild() {
        const out = [];
        const index = {};
        const pinned = Settings.taskbarPinned || [];

        for (let i = 0; i < pinned.length; i++) {
            const rawId = String(pinned[i] || "").trim();
            if (rawId === "") continue;
            const entry = Apps.entryFor(rawId);
            if (!entry) continue;
            const key = String(entry.id || rawId).replace(/\.desktop$/i, "").toLowerCase();
            if (index[key] !== undefined) continue;
            const info = Apps.iconInfoForEntry(entry, key);
            index[key] = out.length;
            out.push({
                key: key,
                name: entry.name || rawId,
                icon: info.source,
                monochrome: info.monochrome,
                active: false,
                running: false,
                address: "",
                entry: entry
            });
        }

        if (typeof Hyprland !== "undefined" && Hyprland.toplevels && Hyprland.toplevels.values) {
            const list = Hyprland.toplevels.values;
            const activeAddr = root.activeAddress;
            for (let i = 0; i < list.length; i++) {
                const t = list[i];
                if (!t) continue;
                const ipc = t.lastIpcObject || {};
                const cls = String(ipc["class"] || ipc.initialClass || (t.wayland ? t.wayland.appId : "") || "").trim();
                const entry = cls !== "" ? Apps.entryFor(cls) : null;
                const key = entry && entry.id
                    ? String(entry.id).replace(/\.desktop$/i, "").toLowerCase()
                    : (cls !== "" ? cls.toLowerCase() : String(t.address || ""));
                const isActive = activeAddr !== "" && normAddress(t.address) === normAddress(activeAddr);
                if (index[key] !== undefined) {
                    const existing = out[index[key]];
                    existing.running = true;
                    existing.active = existing.active || isActive || !!t.activated;
                    if (!existing.address || isActive || t.activated) existing.address = String(t.address || "");
                    if (!existing.entry && entry) existing.entry = entry;
                } else {
                    const iconClass = cls !== "" ? cls : "application-x-executable-symbolic";
                    const info = Apps.iconInfoForEntry(entry, iconClass);
                    index[key] = out.length;
                    out.push({
                        key: key,
                        name: cls !== "" ? Apps.nameForClass(cls) : "Window",
                        icon: info.source,
                        monochrome: info.monochrome,
                        active: isActive || !!t.activated,
                        running: true,
                        address: String(t.address || ""),
                        entry: entry
                    });
                }
            }
        }

        root.groups = out;
    }

    function activateGroup(group) {
        if (!group) return;
        if (group.running && group.address) {
            focusWindow(group.address);
        } else if (group.entry) {
            launchEntry(group.entry);
        }
    }

    function formatWindowAddress(address) {
        let s = String(address || "").trim();
        if (s.indexOf("address:") === 0) s = s.substring(8);
        if (s.indexOf("0x") !== 0) s = "0x" + s;
        return "address:" + s;
    }

    Component.onCompleted: {
        if (typeof Hyprland !== "undefined" && typeof Hyprland.refreshToplevels === "function") {
            Hyprland.refreshToplevels();
        }
        rebuild();
    }
    onRevisionChanged: rebuild()

    Connections {
        target: (typeof Hyprland !== "undefined" && Hyprland.toplevels) ? Hyprland.toplevels : null
        function onValuesChanged() { root.revision++; }
    }

    Connections {
        target: typeof Hyprland !== "undefined" ? Hyprland : null
        function onActiveToplevelChanged() { root.revision++; }
        function onRawEvent(event) {
            if (!event || !event.name) return;
            const n = event.name;
            if (n === "activewindow" || n === "activewindowv2" || n === "openwindow" || n === "closewindow" || n === "movewindow" || n === "workspace" || n === "focusedmon") {
                root.revision++;
            }
        }
    }

    Connections {
        target: Settings
        function onChanged() { root.revision++; }
    }

    Connections {
        target: DesktopEntries.applications ? DesktopEntries.applications : null
        function onValuesChanged() { root.revision++; }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        PillButton {
            id: launcherButton
            buttonWidth: 30
            buttonHeight: 28
            activeColor: Theme.alpha(Theme.primary, 0.18)
            onClicked: root.openLauncher()

            Icon {
                anchors.centerIn: parent
                iconSize: 17
                source: Apps.resolveIcon("view-app-grid-symbolic")
                color: launcherButton.hovered ? Theme.text : Theme.textMuted
            }
        }

        Repeater {
            model: root.groups

            delegate: PillButton {
                id: appButton
                required property var modelData
                buttonWidth: 30
                buttonHeight: 28
                active: modelData.active
                activeColor: Theme.alpha(Theme.primary, 0.18)
                onClicked: root.activateGroup(modelData)

                Icon {
                    anchors.centerIn: parent
                    iconSize: 18
                    monochrome: modelData.monochrome
                    opacityLevel: appButton.active ? 1.0 : (appButton.hovered ? 0.95 : 0.82)
                    source: modelData.icon
                    color: Theme.text
                }

                Rectangle {
                    visible: modelData.active
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 2
                    width: 4
                    height: 4
                    radius: 2
                    color: Theme.primary
                }
            }
        }
    }
}
