pragma Singleton
import QtQuick
import Quickshell

QtObject {
    id: apps

    function resolveIcon(name) {
        if (!name) return "";
        const s = String(name);
        if (s.indexOf("image://") === 0 || s.indexOf("file://") === 0 || s.indexOf("http://") === 0 || s.indexOf("https://") === 0) return s;
        if (s.charAt(0) === "/") return "file://" + s;
        const clean = s.replace(/\.(png|svg|xpm|ico)$/i, "");
        const resolved = Quickshell.iconPath(clean, true);
        if (!resolved || resolved.length === 0) return "";
        return resolved.charAt(0) === "/" ? "file://" + resolved : resolved;
    }

    function entryFor(appClass) {
        if (!appClass) return null;
        const key = String(appClass).trim();
        if (key === "") return null;
        try {
            const entry = DesktopEntries.heuristicLookup(key);
            if (entry) return entry;
        } catch (e) {}
        try {
            const direct = DesktopEntries.byId(key) || DesktopEntries.byId(key + ".desktop");
            if (direct) return direct;
        } catch (e) {}
        return null;
    }

    function iconForClass(appClass) {
        const entry = entryFor(appClass);
        if (entry && entry.icon) {
            const src = resolveIcon(entry.icon);
            if (src !== "") return src;
        }
        const direct = resolveIcon(appClass);
        if (direct !== "") return direct;
        return resolveIcon("application-x-executable-symbolic");
    }

    function iconInfoForEntry(entry, fallbackClass) {
        if (entry && entry.icon) {
            const src = resolveIcon(entry.icon);
            if (src !== "") return { source: src, monochrome: false };
        }
        return iconInfoForClass(fallbackClass || (entry && entry.startupClass) || "");
    }

    function iconInfoForClass(appClass) {
        const entry = entryFor(appClass);
        if (entry && entry.icon) {
            const src = resolveIcon(entry.icon);
            if (src !== "") return { source: src, monochrome: false };
        }
        const direct = resolveIcon(appClass);
        if (direct !== "") return { source: direct, monochrome: false };
        return { source: resolveIcon("application-x-executable-symbolic"), monochrome: true };
    }

    function nameForClass(appClass) {
        const entry = entryFor(appClass);
        if (entry && entry.name) return entry.name;
        const raw = String(appClass || "").trim();
        if (raw === "") return "Window";
        return raw;
    }
}
