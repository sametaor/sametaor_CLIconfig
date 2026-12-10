pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// Notification daemon (replaces dunst/mako) with a history that survives restarts.
//   live     : notifications currently shown as toasts
//   history  : every notification received, newest first (persisted to disk)
Singleton {
    id: root

    property bool dnd: false
    property var history: []
    property int maxHistory: 100

    readonly property var live: server.trackedNotifications
    readonly property int unread: history.filter(h => !h.read).length
    readonly property string file: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/cyberbar/notifications.json"

    function record(n) {
        const entry = {
            "uid": Date.now() + "-" + n.id,
            "app": n.appName,
            "icon": n.appIcon,
            "entry": n.desktopEntry,
            "summary": n.summary,
            "body": n.body,
            "urgency": n.urgency,
            "time": Date.now(),
            "read": false
        };
        root.history = [entry].concat(root.history).slice(0, root.maxHistory);
        root.save();
    }

    function remove(uid) {
        root.history = root.history.filter(h => h.uid !== uid);
        root.save();
    }

    function clear() {
        root.history = [];
        root.save();
    }

    function markRead() {
        if (root.unread === 0)
            return;
        root.history = root.history.map(h => Object.assign({}, h, {
                "read": true
            }));
        root.save();
    }

    function setDnd(on) {
        root.dnd = on;
        root.save();
    }

    function save() {
        const data = JSON.stringify({
            "dnd": root.dnd,
            "history": root.history
        });
        Quickshell.execDetached(["sh", "-c", "mkdir -p \"$(dirname \"$1\")\" && printf '%s' \"$2\" > \"$1\"", "_", root.file, data]);
    }

    function restore(text) {
        try {
            const d = JSON.parse(text);
            root.dnd = !!d.dnd;
            root.history = Array.isArray(d.history) ? d.history : [];
        } catch (e) {
            root.history = [];
        }
    }

    function ago(ms) {
        const s = Math.max(0, Math.floor((Date.now() - ms) / 1000));
        if (s < 60)
            return "now";
        if (s < 3600)
            return Math.floor(s / 60) + "m";
        if (s < 86400)
            return Math.floor(s / 3600) + "h";
        return Math.floor(s / 86400) + "d";
    }

    NotificationServer {
        id: server
        actionsSupported: true
        bodyMarkupSupported: true
        imageSupported: true
        persistenceSupported: true

        onNotification: n => {
            root.record(n);
            // do-not-disturb keeps them in the history but shows no toast (critical still shows)
            n.tracked = !root.dnd || n.urgency === NotificationUrgency.Critical;
        }
    }

    FileView {
        path: root.file
        printErrors: false
        onLoaded: root.restore(text())
    }
}
