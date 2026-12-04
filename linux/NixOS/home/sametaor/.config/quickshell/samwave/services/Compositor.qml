pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland

// One interface over Hyprland and mango. Hyprland is used when its instance
// signature is in the environment, otherwise mango (mmsg).
Singleton {
    id: root

    readonly property bool hyprland: (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || "") !== ""
    readonly property bool mango: !hyprland

    readonly property int count: mango ? Mango.tagCount : 10
    readonly property int activeId: mango ? Mango.activeTag : (Hyprland.focusedMonitor && Hyprland.focusedMonitor.activeWorkspace ? Hyprland.focusedMonitor.activeWorkspace.id : 1)
    readonly property int nextId: mango ? activeId % count + 1 : activeId + 1
    readonly property string workspaceLabel: mango ? "TAG" : "WS"
    readonly property string focusedTitle: {
        if (mango)
            return Mango.focusedClient ? Mango.focusedClient.title : "";
        return Hyprland.activeToplevel ? Hyprland.activeToplevel.title : "";
    }

    // The switcher always shows 10 cells; mango has 9 tags, so cell 10 is tag 1 again.
    readonly property int switcherCount: 10
    function switcherTarget(cell) {
        return cell > count ? 1 : cell;
    }

    // Re-read window positions (Hyprland only reports them on request).
    function refresh() {
        if (hyprland)
            Hyprland.refreshToplevels();
    }

    // Window rectangle as fractions (0..1) of its monitor, or null when unknown.
    function geometryOf(t) {
        const o = t.lastIpcObject;
        const m = t.workspace ? t.workspace.monitor : null;
        if (!o || !o.at || !o.size || !m || !m.width || !m.height)
            return null;
        const w = m.width / (m.scale || 1), h = m.height / (m.scale || 1);
        return {
            "x": (o.at[0] - m.x) / w,
            "y": (o.at[1] - m.y) / h,
            "w": o.size[0] / w,
            "h": o.size[1] / h
        };
    }

    // mango can run a different layout on every tag; Hyprland draws real window positions instead
    function layoutOf(i) {
        return mango ? (Mango.layouts[i - 1] || "") : "";
    }

    function occupied(i) {
        return mango && !!Mango.occupied[i - 1];
    }

    function urgent(i) {
        return mango && !!Mango.urgent[i - 1];
    }

    function logout() {
        // ends the login session, which works the same under UWSM for Hyprland and mango
        Quickshell.execDetached(["sh", "-c", "loginctl terminate-session \"$XDG_SESSION_ID\" || loginctl terminate-user \"$USER\""]);
    }

    function view(n) {
        if (mango)
            Mango.view(n);
        else
            hypr.focusWorkspace(n);
    }

    // Windows on workspace `ws`:
    // [{ key, focused, ref: { title, appId, urgent, tag, address, wayland } }]
    function windows(ws) {
        if (mango)
            return Mango.windows(ws);
        const out = [];
        const src = Hyprland.toplevels.values;
        for (let i = 0; i < src.length; i++) {
            const t = src[i];
            if (!t || !t.address || !t.workspace)
                continue;
            const id = t.workspace.id;
            if (id !== ws)
                continue;
            const cls = t.wayland && t.wayland.appId ? t.wayland.appId : ((t.lastIpcObject && t.lastIpcObject.class) || "");
            out.push({
                "key": t.address,
                "focused": t === Hyprland.activeToplevel,
                "geom": geometryOf(t),
                "ref": {
                    "title": t.title || "",
                    "appId": cls,
                    "urgent": !!t.urgent,
                    "tag": id,
                    "address": t.address,
                    "wayland": t.wayland
                }
            });
        }
        return out;
    }

    function focusWindow(w) {
        if (!w)
            return;
        if (mango)
            Mango.focusWindow(w);
        else
            hypr.focusWindow(w.address);
    }

    HyprDispatch {
        id: hypr
    }
}
