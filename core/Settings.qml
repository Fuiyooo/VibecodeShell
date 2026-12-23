pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

QtObject {
    id: settings

    readonly property string dir: {
        const xdg = Quickshell.env("XDG_CONFIG_HOME");
        const home = Quickshell.env("HOME");
        const base = (xdg && xdg.length > 0) ? xdg : (home + "/.config");
        return base + "/vibecodeshell";
    }
    readonly property string path: dir + "/settings.json"

    property var raw: ({})
    property string lastWritten: ""

    readonly property bool taskbarEnabled: {
        const t = raw ? raw.taskbar : null;
        return t && t.enabled !== undefined ? !!t.enabled : true;
    }
    readonly property string taskbarMode: {
        const t = raw ? raw.taskbar : null;
        const m = t && t.mode !== undefined ? String(t.mode) : "capsules";
        return (m === "edge" || m === "capsules") ? m : "capsules";
    }
    readonly property bool taskbarAutohide: {
        const t = raw ? raw.taskbar : null;
        return t && t.autohide !== undefined ? !!t.autohide : false;
    }
    readonly property string taskbarState: !taskbarEnabled ? "off" : taskbarAutohide ? "hidden" : taskbarMode
    readonly property var taskbarPinned: {
        const t = raw ? raw.taskbar : null;
        return (t && Array.isArray(t.pinned)) ? t.pinned : [];
    }

    readonly property bool notchEnabled: {
        const n = raw ? raw.notch : null;
        return n && n.enabled !== undefined ? !!n.enabled : true;
    }

    signal changed()

    function ensureSection(obj, name) {
        if (!obj[name] || typeof obj[name] !== "object" || Array.isArray(obj[name])) {
            obj[name] = {};
        }
        return obj[name];
    }

    function mutate(fn) {
        let next;
        try {
            next = JSON.parse(JSON.stringify(raw || {}));
        } catch (e) {
            next = {};
        }
        if (!next || typeof next !== "object" || Array.isArray(next)) next = {};
        fn(next);
        persist(next);
    }

    function persist(next) {
        const text = JSON.stringify(next, null, 2) + "\n";
        raw = next;
        lastWritten = text;
        file.setText(text);
        changed();
    }

    function setTaskbarMode(mode) {
        if (mode !== "edge" && mode !== "capsules") {
            console.warn("settings: taskbar mode must be edge or capsules, got", mode);
            return;
        }
        mutate(function(o) {
            ensureSection(o, "taskbar").mode = mode;
        });
    }

    function setTaskbarState(state) {
        if (state !== "edge" && state !== "capsules" && state !== "hidden" && state !== "off") {
            console.warn("settings: taskbar state must be edge, capsules, hidden or off, got", state);
            return;
        }
        mutate(function(o) {
            const t = ensureSection(o, "taskbar");
            if (state === "off") {
                t.enabled = false;
                return;
            }
            t.enabled = true;
            if (state === "hidden") {
                t.autohide = true;
                return;
            }
            t.mode = state;
            t.autohide = false;
        });
    }

    function toggleTaskbar() {
        mutate(function(o) {
            const t = ensureSection(o, "taskbar");
            t.enabled = !(t.enabled !== undefined ? !!t.enabled : true);
        });
    }

    function cycleTaskbar() {
        const s = taskbarState;
        if (s === "edge") setTaskbarState("capsules");
        else if (s === "capsules") setTaskbarState("hidden");
        else if (s === "hidden") setTaskbarState("off");
        else setTaskbarState("edge");
    }

    function setNotchEnabled(on) {
        mutate(function(o) {
            ensureSection(o, "notch").enabled = !!on;
        });
    }

    function toggleNotch() {
        mutate(function(o) {
            const n = ensureSection(o, "notch");
            n.enabled = !(n.enabled !== undefined ? !!n.enabled : true);
        });
    }

    function status() {
        return JSON.stringify({
            taskbar: {
                enabled: taskbarEnabled,
                mode: taskbarMode,
                autohide: taskbarAutohide,
                state: taskbarState
            },
            notch: {
                enabled: notchEnabled
            }
        });
    }

    property FileView file: FileView {
        path: settings.path
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            const rawText = typeof text === "function" ? text() : String(text);
            const trimmed = String(rawText || "").trim();
            if (trimmed === "" || trimmed === settings.lastWritten.trim()) return;
            try {
                const parsed = JSON.parse(trimmed);
                if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                    settings.raw = parsed;
                    settings.lastWritten = JSON.stringify(parsed, null, 2) + "\n";
                    settings.changed();
                }
            } catch (e) {
                console.warn("settings: could not parse", settings.path, e);
            }
        }
    }

    property Process makeDir: Process {
        command: ["mkdir", "-p", settings.dir]
        onExited: settings.file.reload()
    }

    Component.onCompleted: makeDir.running = true
}
