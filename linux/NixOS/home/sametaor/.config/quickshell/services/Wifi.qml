pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Wi-Fi state and actions through NetworkManager's nmcli (used by the control panel).
//   needs:  networkmanager (nmcli)   optional: nm-connection-editor
Singleton {
    id: root

    property bool radioOn: true
    property string activeSsid: ""
    property int activeSignal: 0
    property var networks: []          // [{ ssid, signal, security, saved, active }]
    property var savedNames: []
    property string pendingSsid: ""    // secured network waiting for a password
    property string status: ""         // last error from nmcli
    property bool busy: false

    readonly property bool connected: activeSsid !== ""
    readonly property int level: !connected ? 0 : (activeSignal >= 67 ? 3 : (activeSignal >= 34 ? 2 : 1))

    function setRadio(on) {
        root.radioOn = on;
        Quickshell.execDetached(["nmcli", "radio", "wifi", on ? "on" : "off"]);
        rescanTimer.restart();
    }

    function rescan() {
        Quickshell.execDetached(["nmcli", "device", "wifi", "rescan"]);
        root.refresh();
        rescanTimer.restart();
    }

    // ---- parsing ----
    // nmcli -t escapes ':' inside values as '\:'
    function splitTerse(line) {
        const parts = [];
        let cur = "";
        for (let i = 0; i < line.length; i++) {
            const c = line[i];
            if (c === "\\" && i + 1 < line.length) {
                cur += line[i + 1];
                i++;
            } else if (c === ":") {
                parts.push(cur);
                cur = "";
            } else {
                cur += c;
            }
        }
        parts.push(cur);
        return parts;
    }

    function parse(text) {
        let section = "";
        let radio = "enabled";
        const saved = [];
        const best = {};
        let active = "";
        let activeSig = 0;
        const lines = text.split("\n");
        for (let i = 0; i < lines.length; i++) {
            const line = lines[i];
            if (line === "")
                continue;
            if (line.startsWith("@")) {
                section = line;
                continue;
            }
            if (section === "@radio") {
                radio = line.trim();
            } else if (section === "@saved") {
                const f = splitTerse(line);
                if (f.length >= 2 && (f[1] === "802-11-wireless" || f[1] === "wifi"))
                    saved.push(f[0]);
            } else if (section === "@list") {
                const f = splitTerse(line);   // IN-USE, SSID, SIGNAL, SECURITY
                if (f.length < 4 || f[1] === "")
                    continue;
                const sig = parseInt(f[2]) || 0;
                const isActive = f[0] === "*";
                if (isActive) {
                    active = f[1];
                    activeSig = sig;
                }
                const cur = best[f[1]];
                if (!cur || isActive || (!cur.active && sig > cur.signal)) {
                    best[f[1]] = {
                        "ssid": f[1],
                        "signal": sig,
                        "security": f[3],
                        "active": isActive || (cur ? cur.active : false)
                    };
                }
            }
        }
        const list = Object.keys(best).map(k => best[k]);
        list.forEach(n => n.saved = saved.indexOf(n.ssid) !== -1);
        list.sort((a, b) => (b.active - a.active) || (b.signal - a.signal));
        root.radioOn = radio === "enabled";
        root.savedNames = saved;
        root.networks = list;
        root.activeSsid = active;
        root.activeSignal = activeSig;
    }

    function refresh() {
        scanner.running = true;
    }

    // ---- actions ----
    function run(label, cmd) {
        if (connector.running)
            return;
        root.busy = true;
        root.status = "";
        connector.label = label;
        connector.command = cmd;
        connector.running = true;
    }

    function activate(n) {
        if (n.active) {
            run("Disconnect", ["nmcli", "connection", "down", "id", n.ssid]);
        } else if (n.saved || n.security === "") {
            root.pendingSsid = "";
            run("Connect", n.saved ? ["nmcli", "connection", "up", "id", n.ssid] : ["nmcli", "device", "wifi", "connect", n.ssid]);
        } else {
            root.pendingSsid = (root.pendingSsid === n.ssid) ? "" : n.ssid;
        }
    }

    function connectWithPassword(ssid, password) {
        if (password === "")
            return;
        root.pendingSsid = "";
        run("Connect", ["nmcli", "device", "wifi", "connect", ssid, "password", password]);
    }

    Process {
        id: scanner
        command: ["sh", "-c", "echo @radio; nmcli -t -f WIFI radio 2>/dev/null; " + "echo @saved; nmcli -t -f NAME,TYPE connection show 2>/dev/null; " + "echo @list; nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Process {
        id: connector
        property string label: ""
        stderr: StdioCollector {
            id: errOut
        }
        onExited: (code, status) => {
            root.busy = false;
            if (code !== 0)
                root.status = (errOut.text.trim() || (connector.label + " failed")).split("\n")[0];
            root.refresh();
        }
    }

    // after asking NetworkManager to rescan, re-read the list once it settles
    Timer {
        id: rescanTimer
        interval: 2500
        onTriggered: root.refresh()
    }
}
