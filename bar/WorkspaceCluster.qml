import QtQuick
import Quickshell
import Quickshell.Hyprland
import "../theme"
import "../widgets"

Item {
    id: root

    property int revision: 0
    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 0

    readonly property var workspaces: {
        const r = root.revision;
        const occupied = {};
        let max = 5;
        if (typeof Hyprland !== "undefined" && Hyprland.workspaces && Hyprland.workspaces.values) {
            for (let i = 0; i < Hyprland.workspaces.values.length; i++) {
                const ws = Hyprland.workspaces.values[i];
                if (!ws) continue;
                const id = ws.id;
                if (id >= 1 && id < 100) occupied[id] = true;
                if (id > max && id < 100) max = Math.min(id, 9);
            }
        }
        const out = [];
        for (let n = 1; n <= max; n++) {
            out.push({ id: n, occupied: occupied[n] === true });
        }
        return out;
    }

    implicitWidth: row.width
    implicitHeight: 28
    width: implicitWidth
    height: implicitHeight

    function focusWorkspace(id) {
        if (typeof Hyprland === "undefined") return;
        if (Hyprland.usingLua !== false) {
            Hyprland.dispatch("hl.dsp.focus({ workspace = " + id + " })");
        } else {
            Hyprland.dispatch("workspace " + id);
        }
    }

    Connections {
        target: (typeof Hyprland !== "undefined" && Hyprland.workspaces) ? Hyprland.workspaces : null
        function onValuesChanged() { root.revision++; }
    }

    Connections {
        target: typeof Hyprland !== "undefined" ? Hyprland : null
        function onFocusedWorkspaceChanged() { root.revision++; }
        function onRawEvent(event) {
            if (!event || !event.name) return;
            const n = event.name;
            if (n === "workspace" || n === "workspacev2" || n === "createworkspace" || n === "destroyworkspace" || n === "movewindow" || n === "openwindow" || n === "closewindow") {
                root.revision++;
            }
        }
    }

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: root.workspaces

            delegate: PillButton {
                id: wsButton
                required property var modelData
                buttonWidth: 28
                buttonHeight: 28
                active: root.activeId === modelData.id
                activeColor: Theme.primary
                onClicked: root.focusWorkspace(modelData.id)

                Text {
                    anchors.centerIn: parent
                    text: String(wsButton.modelData.id)
                    color: wsButton.active ? Theme.primaryText : (wsButton.modelData.occupied ? Theme.text : Theme.textMuted)
                    font.family: Tokens.font.ui
                    font.pixelSize: Tokens.font.body
                    font.weight: wsButton.active ? Tokens.font.semibold : Tokens.font.regular
                }
            }
        }
    }
}
