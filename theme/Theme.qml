pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "."

QtObject {
    id: theme

    // Palette feed: matugen renders theme/matugen-palette.json.template into this file.
    readonly property string palettePath: {
        const override = Quickshell.env("VIBECODESHELL_PALETTE");
        if (override && override.length > 0) return override;
        const cache = Quickshell.env("XDG_CACHE_HOME");
        const home = Quickshell.env("HOME") || "";
        return (cache && cache.length > 0 ? cache : home + "/.cache") + "/vibecodeshell/palette.json";
    }

    property var rawRoles: ({})
    property bool loaded: false
    property bool ready: false

    // Color names avoid the `onXxx` form: QML reads those as signal handlers for `xxx`.
    // Values below are the fallback, used only when no palette file exists yet.
    property color surface: "#17181c"
    property color surfaceContainerLowest: "#121317"
    property color surfaceContainerLow: "#1b1c21"
    property color surfaceContainer: "#1f2025"
    property color surfaceContainerHigh: "#26272d"
    property color surfaceContainerHighest: "#2d2e35"
    property color surfaceVariant: "#2f3038"
    property color text: "#e5e2e9"
    property color textMuted: "#a9a7b3"
    property color outline: "#8f8e99"
    // Matugen's preset-safe role set lacks outline_variant and scrim.
    readonly property color outlineVariant: Qt.tint(surface, alpha(outline, 0.5))
    readonly property color scrim: "#000000"
    readonly property color shadow: "#000000"
    property color primary: "#b8c4ff"
    property color primaryText: "#1c275c"
    property color primaryContainer: "#374379"
    property color primaryContainerText: "#dde1ff"
    property color secondary: "#c2c5dd"
    property color secondaryText: "#2b2f42"
    property color secondaryContainer: "#3b3f52"
    property color secondaryContainerText: "#d8daf0"
    property color tertiary: "#e4bad9"
    property color tertiaryText: "#44273f"
    property color tertiaryContainer: "#5c3d56"
    property color tertiaryContainerText: "#ffd7f2"
    property color error: "#ffb4ab"
    property color errorText: "#690005"
    property color errorContainer: "#93000a"
    property color errorContainerText: "#ffdad6"
    property color inverseSurface: "#e5e2e9"
    property color inversePrimary: "#4c5890"

    readonly property bool isDark: luminance(surface) < 0.4

    Behavior on surface { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on surfaceContainerLowest { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on surfaceContainerLow { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on surfaceContainer { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on surfaceContainerHigh { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on surfaceContainerHighest { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on surfaceVariant { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on text { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on textMuted { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on outline { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on primary { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on primaryText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on primaryContainer { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on primaryContainerText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on secondary { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on secondaryText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on secondaryContainer { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on secondaryContainerText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on tertiary { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on tertiaryText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on tertiaryContainer { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on tertiaryContainerText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on error { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on errorText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on errorContainer { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on errorContainerText { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on inverseSurface { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }
    Behavior on inversePrimary { enabled: theme.ready; ColorAnimation { duration: Tokens.motion.base; easing.type: Easing.OutCubic } }

    function hex(value, fallback) {
        return (typeof value === "string" && /^#[0-9a-fA-F]{6}$/.test(value)) ? value : fallback;
    }

    function role(name, fallback) {
        const value = rawRoles ? rawRoles[name] : undefined;
        return hex(value, fallback || "#000000");
    }

    function alpha(c, a) {
        return Qt.rgba(c.r, c.g, c.b, a);
    }

    function channel(v) {
        return v <= 0.03928 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
    }

    function luminance(c) {
        return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
    }

    function contrast(a, b) {
        const la = luminance(a);
        const lb = luminance(b);
        return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05);
    }

    function applyPalette(data) {
        const r = data && typeof data === "object" && data.roles && typeof data.roles === "object" ? data.roles : null;
        if (!r) {
            console.warn("theme: palette has no roles object:", palettePath);
            return false;
        }
        rawRoles = r;

        surface = hex(r.surface, surface);
        surfaceContainerLowest = hex(r.surface_container_lowest, surfaceContainerLowest);
        surfaceContainerLow = hex(r.surface_container_low, surfaceContainerLow);
        surfaceContainer = hex(r.surface_container, surfaceContainer);
        surfaceContainerHigh = hex(r.surface_container_high, surfaceContainerHigh);
        surfaceContainerHighest = hex(r.surface_container_highest, surfaceContainerHighest);
        surfaceVariant = hex(r.surface_variant, surfaceVariant);
        text = hex(r.on_surface, text);
        textMuted = hex(r.on_surface_variant, textMuted);
        outline = hex(r.outline, outline);
        primary = hex(r.primary, primary);
        primaryText = hex(r.on_primary, primaryText);
        primaryContainer = hex(r.primary_container, primaryContainer);
        primaryContainerText = hex(r.on_primary_container, primaryContainerText);
        secondary = hex(r.secondary, secondary);
        secondaryText = hex(r.on_secondary, secondaryText);
        secondaryContainer = hex(r.secondary_container, secondaryContainer);
        secondaryContainerText = hex(r.on_secondary_container, secondaryContainerText);
        tertiary = hex(r.tertiary, tertiary);
        tertiaryText = hex(r.on_tertiary, tertiaryText);
        tertiaryContainer = hex(r.tertiary_container, tertiaryContainer);
        tertiaryContainerText = hex(r.on_tertiary_container, tertiaryContainerText);
        error = hex(r.error, error);
        errorText = hex(r.on_error, errorText);
        errorContainer = hex(r.error_container, errorContainer);
        errorContainerText = hex(r.on_error_container, errorContainerText);
        inverseSurface = hex(r.inverse_surface, inverseSurface);
        inversePrimary = hex(r.inverse_primary, inversePrimary);

        loaded = true;
        ready = true;
        return true;
    }

    property FileView file: FileView {
        path: theme.palettePath
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const rawText = typeof text === "function" ? text() : String(text);
            try {
                theme.applyPalette(JSON.parse(String(rawText || "")));
            } catch (e) {
                console.warn("theme: cannot parse palette", theme.palettePath, e);
            }
        }
    }

    Component.onCompleted: file.reload()
}
