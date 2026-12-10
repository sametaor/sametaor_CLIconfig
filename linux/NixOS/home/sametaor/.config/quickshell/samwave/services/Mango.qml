pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "mangoParse.js" as Parse

// Mango (mangowm) state and actions over `mmsg`. Any `mmsg watch` event triggers a
// re-read of `mmsg get all-tags` / `all-clients`, so only the `get` output is parsed.
Singleton {
    id: root

    readonly property int tagCount: Parse.TAGS
    property string monitor: ""
    property int activeTag: 1
    property var occupied: []
    property var urgent: []
    property var layouts: []            // layout name per tag, e.g. "tile", "scroller"
    property var clients: []
    readonly property var focusedClient: {
        const f = clients.filter(c => c.focused);
        return f.find(c => c.tag === activeTag) || f[0] || null;
    }

    // mmsg finds mango's socket through MANGO_INSTANCE_SIGNATURE, which a systemd-started
    // Quickshell may not inherit; any process mango spawned still carries it.
    property string signature: ""
    property bool ready: false
    property bool sampled: false
    property string lastTags: ""
    property string lastClients: ""

    function mmsg(args) {
        return ["sh", "-c", "export PATH=\"$PATH:/run/current-system/sw/bin:/etc/profiles/per-user/$USER/bin\"; exec mmsg \"$@\"", "mmsg"].concat(args);
    }

    readonly property var env: signature !== "" ? ({
            "MANGO_INSTANCE_SIGNATURE": signature
        }) : ({})

    function view(n) {
        root.activeTag = n;
        Quickshell.execDetached({
            "command": mmsg(["dispatch", "view," + n]),
            "environment": env
        });
        debounce.restart();
    }

    // clients on tag `ws`, each with the wlr toplevel handle matched by app id + title
    function windows(ws) {
        const handles = ToplevelManager.toplevels.values.slice();
        const out = [];
        const list = root.clients.filter(c => c.tag === ws);
        for (const c of list) {
            const at = handles.findIndex(h => h.appId === c.appId && h.title === c.title);
            out.push({
                "key": c.id,
                "focused": c.focused,
                "ref": {
                    "title": c.title,
                    "appId": c.appId,
                    "urgent": c.urgent,
                    "tag": c.tag,
                    "monitor": c.monitor,
                    "geom": c.geom,
                    "wayland": at >= 0 ? handles.splice(at, 1)[0] : null
                }
            });
        }
        return out;
    }

    function focusWindow(w) {
        view(w.tag);
        if (w.wayland)
            w.wayland.activate();
    }

    function applyTags(text) {
        try {
            if (text === root.lastTags)
                return;
            root.lastTags = text;
            const t = Parse.parseTags(JSON.parse(text));
            if (!t)
                return;
            root.monitor = t.monitor;
            if (t.tag > 0)
                root.activeTag = t.tag;
            root.occupied = t.occupied;
            root.urgent = t.urgent;
            root.layouts = t.layouts;
        } catch (e) {
            console.warn("Mango: unreadable `mmsg get all-tags` output:", text.substring(0, 300));
        }
    }

    function applyClients(text) {
        try {
            if (text === root.lastClients)
                return;
            root.lastClients = text;
            const raw = JSON.parse(text);
            root.clients = Parse.parseClients(raw);
            if (!root.sampled && root.clients.length > 0) {
                root.sampled = true;
                console.warn("Mango: client sample:", text.substring(0, 600));
            }
        } catch (e) {
            console.warn("Mango: unreadable `mmsg get all-clients` output:", text.substring(0, 200));
        }
    }

    function refresh() {
        if (!root.ready)
            return;
        if (!tagsQuery.running)
            tagsQuery.running = true;
        if (!clientsQuery.running)
            clientsQuery.running = true;
    }

    Process {
        id: finder
        command: ["sh", "-c", "if [ -n \"$MANGO_INSTANCE_SIGNATURE\" ]; then echo \"$MANGO_INSTANCE_SIGNATURE\"; exit; fi; for e in /proc/[0-9]*/environ; do [ -r \"$e\" ] || continue; v=$(tr '\\0' '\\n' < \"$e\" 2>/dev/null | sed -n 's/^MANGO_INSTANCE_SIGNATURE=//p' | head -n1); if [ -n \"$v\" ]; then echo \"$v\"; exit; fi; done"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.signature = text.trim();
                root.ready = true;
                root.refresh();
            }
        }
    }

    Process {
        id: tagsQuery
        command: root.mmsg(["get", "all-tags"])
        environment: root.env
        stdout: StdioCollector {
            onStreamFinished: root.applyTags(text)
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "")
                console.warn("Mango: mmsg get all-tags:", text.trim())
        }
    }

    Process {
        id: clientsQuery
        command: root.mmsg(["get", "all-clients"])
        environment: root.env
        stdout: StdioCollector {
            onStreamFinished: root.applyClients(text)
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "")
                console.warn("Mango: mmsg get all-clients:", text.trim())
        }
    }

    // mmsg may buffer its watch output when piped, so keybind-driven changes are also polled
    Timer {
        interval: 250
        running: root.ready
        repeat: true
        onTriggered: root.refresh()
    }

    Timer {
        id: debounce
        interval: 60
        onTriggered: root.refresh()
    }

    component Feed: Process {
        id: feed

        required property string topic
        command: root.mmsg(["watch", topic])
        environment: root.env
        running: root.ready
        stdout: SplitParser {
            onRead: debounce.restart()
        }
        // mango not up yet or mmsg missing: retry
        onExited: retry.start()

        property Timer retry: Timer {
            interval: 3000
            onTriggered: feed.running = root.ready
        }
    }

    Feed {
        topic: "all-tags"
    }

    Feed {
        topic: "all-clients"
    }
}
