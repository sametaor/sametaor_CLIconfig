pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Every bar module that can be opened from a key: `qs -c samwave ipc call modules toggle <id>`.
// The key combinations are edited in the control panel (Settings.binds) and written out as
// include files for Hyprland and mango, see writeBinds().
Singleton {
    id: root

    // bar: needs the bar on screen, so an auto-hidden bar is revealed first
    readonly property var defs: [
        {
            "id": "control",
            "label": "Control panel",
            "bar": true,
            "combo": "SUPER+ALT+C"
        },
        {
            "id": "power",
            "label": "Power menu",
            "bar": true,
            "combo": "SUPER+ALT+P"
        },
        {
            "id": "clock",
            "label": "Calendar and tasks",
            "bar": true,
            "combo": "SUPER+ALT+D"
        },
        {
            "id": "media",
            "label": "Media player",
            "bar": true,
            "combo": "SUPER+ALT+M"
        },
        {
            "id": "system",
            "label": "System resources",
            "bar": true,
            "combo": "SUPER+ALT+R"
        },
        {
            "id": "sound",
            "label": "Sound",
            "bar": true,
            "combo": "SUPER+ALT+V"
        },
        {
            "id": "clipboard",
            "label": "Clipboard",
            "bar": true,
            "combo": "SUPER+ALT+Y"
        },
        {
            "id": "battery",
            "label": "Battery",
            "bar": true,
            "combo": "SUPER+ALT+B"
        },
        {
            "id": "tray",
            "label": "Tray overflow",
            "bar": true,
            "combo": "SUPER+ALT+T"
        },
        {
            "id": "menu",
            "label": "Menu - all",
            "bar": false,
            "combo": "SUPER+ALT+A"
        },
        {
            "id": "menu-apps",
            "label": "Menu - applications",
            "bar": false,
            "combo": ""
        },
        {
            "id": "menu-windows",
            "label": "Menu - open windows",
            "bar": false,
            "combo": "SUPER+ALT+O"
        },
        {
            "id": "menu-procs",
            "label": "Menu - processes",
            "bar": false,
            "combo": ""
        },
        {
            "id": "menu-emoji",
            "label": "Menu - emoji",
            "bar": false,
            "combo": "SUPER+ALT+E"
        },
        {
            "id": "menu-cmds",
            "label": "Menu - commands",
            "bar": false,
            "combo": "SUPER+ALT+X"
        },
        {
            "id": "kbd",
            "label": "Keyboard backlight",
            "bar": false,
            "combo": ""
        },
        {
            "id": "workspaces",
            "label": "Workspace switcher",
            "bar": false,
            "combo": "SUPER+ALT+W"
        },
        {
            "id": "screenshot",
            "label": "Screenshot",
            "bar": false,
            "combo": "SUPER+ALT+S"
        },
        {
            "id": "lock",
            "label": "Lock screen",
            "bar": false,
            "combo": "SUPER+ALT+L"
        },
        {
            "id": "bar",
            "label": "Auto-hide the bar",
            "bar": false,
            "combo": "SUPER+ALT+H"
        }
    ]

    property var handlers: ({})
    property bool revealRequest: false
    property string pending: ""

    function register(id, fn) {
        const next = Object.assign({}, handlers);
        next[id] = fn;
        handlers = next;
    }

    function combo(id) {
        const set = Settings.binds[id];
        if (set !== undefined)
            return set;
        const def = defs.find(d => d.id === id);
        return def ? def.combo : "";
    }

    function toggle(id) {
        const def = defs.find(d => d.id === id);
        if (!def)
            return;
        if (id === "bar") {
            Settings.autoHide = !Settings.autoHide;
            return;
        }
        if (id === "lock") {
            Quickshell.execDetached(["sh", "-c", root.qs + " ipc call lock lock"]);
            return;
        }
        const fn = handlers[id];
        if (!fn)
            return;
        if (def.bar && Settings.autoHide && !Popups.any) {
            pending = id;
            revealRequest = true;
            revealTimer.restart();
            return;
        }
        fn();
    }

    // let the bar finish sliding in before a popup anchors to it
    Timer {
        id: revealTimer
        interval: 260
        onTriggered: {
            const fn = root.handlers[root.pending];
            if (fn)
                fn();
            root.revealRequest = false;
        }
    }

    IpcHandler {
        target: "modules"

        function toggle(id: string): void {
            root.toggle(id);
        }

        function list(): string {
            return root.defs.map(d => d.id).join(" ");
        }
    }

    // ---- key bind files ----

    // how to address this config from a keybind: `qs -c name` when it lives in ~/.config/quickshell
    readonly property string qs: {
        const dir = Quickshell.shellPath("");
        const base = Quickshell.env("HOME") + "/.config/quickshell/";
        return dir.startsWith(base) ? "qs -c " + dir.slice(base.length).replace(/\/$/, "") : "qs -p " + dir.replace(/\/$/, "");
    }

    function keyName(key, mango) {
        if (key.length === 1)
            return mango ? key.toLowerCase() : key.toUpperCase();
        return key;
    }

    function bindLines(mango) {
        let out = "# generated by the control panel - edit the keys there\n";
        for (const d of defs) {
            const c = combo(d.id);
            if (!c)
                continue;
            const parts = c.split("+");
            const key = keyName(parts.pop(), mango);
            const cmd = qs + " ipc call modules toggle " + d.id;
            out += mango ? "bind=" + parts.join("+") + "," + key + ",spawn_shell," + cmd + "\n" : "bind = " + parts.join(" ") + ", " + key + ", exec, " + cmd + "\n";
        }
        return out;
    }

    function writeBinds() {
        hyprFile.setText(bindLines(false));
        mangoFile.setText(bindLines(true));
    }

    FileView {
        id: hyprFile
        path: Settings.dir + "/binds.hypr.conf"
        atomicWrites: true
        printErrors: false
    }

    FileView {
        id: mangoFile
        path: Settings.dir + "/binds.mango.conf"
        atomicWrites: true
        printErrors: false
    }

    Process {
        id: reload
        command: Compositor.hyprland ? ["hyprctl", "reload"] : ["mmsg", "-d", "reload_config"]
    }

    // after the last edit: rewrite the files and make the compositor read them
    Timer {
        id: applyTimer
        interval: 800
        onTriggered: {
            root.writeBinds();
            reload.running = true;
        }
    }

    function changed() {
        applyTimer.restart();
    }

    Component.onCompleted: Qt.callLater(writeBinds)
}
