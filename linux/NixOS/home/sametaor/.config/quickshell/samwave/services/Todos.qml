pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Dated to-do items, saved to ~/.local/state/cyberbar/todos.json.
// item: { id, date: "YYYY-MM-DD", title, body, createdAt }
Singleton {
    id: root

    property var items: []
    property int nextId: 1

    readonly property string file: (Quickshell.env("XDG_STATE_HOME") || (Quickshell.env("HOME") + "/.local/state")) + "/cyberbar/todos.json"

    function pad(n) {
        return (n < 10 ? "0" : "") + n;
    }
    // month is 0-based, like JS dates
    function key(year, month, day) {
        return year + "-" + pad(month + 1) + "-" + pad(day);
    }
    function keyOf(date) {
        return key(date.getFullYear(), date.getMonth(), date.getDate());
    }

    function forDate(k) {
        return root.items.filter(t => t.date === k);
    }
    function count(k) {
        return forDate(k).length;
    }

    function add(k, title) {
        root.items = root.items.concat([
            {
                "id": root.nextId++,
                "date": k,
                "title": title,
                "body": "",
                "createdAt": new Date().toString()
            }
        ]);
        save();
    }
    function remove(id) {
        root.items = root.items.filter(t => t.id !== id);
        save();
    }
    // edits in place so open views keep their delegates; the debounce batches keystrokes
    function setBody(id, body) {
        const t = root.items.find(x => x.id === id);
        if (!t)
            return;
        t.body = body;
        saveTimer.restart();
    }

    function save() {
        const data = JSON.stringify(root.items);
        Quickshell.execDetached(["sh", "-c", "mkdir -p \"$(dirname \"$1\")\" && printf '%s' \"$2\" > \"$1\"", "_", root.file, data]);
    }

    function restore(text) {
        try {
            const d = JSON.parse(text);
            root.items = Array.isArray(d) ? d : [];
        } catch (e) {
            root.items = [];
        }
        root.nextId = root.items.reduce((m, t) => Math.max(m, t.id), 0) + 1;
    }

    Timer {
        id: saveTimer
        interval: 600
        onTriggered: root.save()
    }

    FileView {
        path: root.file
        printErrors: false
        onLoaded: root.restore(text())
    }
}
