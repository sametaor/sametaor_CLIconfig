pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Everything the menu can list: applications, processes, emoji, commands on PATH and open windows,
// plus the search over them. Processes and commands are only collected while the menu needs them.
Singleton {
    id: root

    readonly property var tabs: [
        {
            "id": "all",
            "label": "ALL"
        },
        {
            "id": "apps",
            "label": "APPS"
        },
        {
            "id": "proc",
            "label": "PROC"
        },
        {
            "id": "emoji",
            "label": "EMOJI"
        },
        {
            "id": "cmds",
            "label": "CMDS"
        },
        {
            "id": "wins",
            "label": "WINS"
        }
    ]

    readonly property var categories: [
        {
            "id": "",
            "label": "ALL"
        },
        {
            "id": "dev",
            "label": "DEV"
        },
        {
            "id": "net",
            "label": "NET"
        },
        {
            "id": "media",
            "label": "MEDIA"
        },
        {
            "id": "games",
            "label": "GAMES"
        },
        {
            "id": "gfx",
            "label": "GFX"
        },
        {
            "id": "office",
            "label": "OFFICE"
        },
        {
            "id": "sys",
            "label": "SYS"
        },
        {
            "id": "util",
            "label": "UTIL"
        }
    ]

    function bucket(e) {
        const c = e.categories || [];
        const has = names => names.some(n => c.indexOf(n) >= 0);
        if (has(["Development", "IDE", "Debugger"]))
            return "dev";
        if (has(["Game"]))
            return "games";
        if (has(["Network", "WebBrowser", "Email", "Chat", "InstantMessaging", "FileTransfer"]))
            return "net";
        if (has(["AudioVideo", "Audio", "Video", "Player", "Music"]))
            return "media";
        if (has(["Graphics", "Photography"]))
            return "gfx";
        if (has(["Office"]))
            return "office";
        if (has(["System", "Settings", "Monitor", "PackageManager", "TerminalEmulator"]))
            return "sys";
        return "util";
    }

    // set by the menu while it is open
    property bool active: false
    property bool wantProcs: false
    property bool wantCmds: false

    property var procs: []
    property var commands: []
    property var emoji: []

    readonly property var apps: {
        const list = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        list.sort((a, b) => a.name.localeCompare(b.name));
        return list.map(e => ({
                    "kind": "app",
                    "key": "app:" + e.id,
                    "title": e.name,
                    "sub": e.genericName || e.comment || "",
                    "text": e.name + " " + (e.genericName || "") + " " + (e.keywords || []).join(" "),
                    "icon": e.icon || "",
                    "cat": bucket(e),
                    "entry": e
                }));
    }

    readonly property var windows: {
        const out = [];
        for (let ws = 1; ws <= Compositor.count; ws++)
            for (const w of Compositor.windows(ws)) {
                const r = w.ref;
                out.push({
                    "kind": "win",
                    "key": "win:" + w.key,
                    "title": r.title || r.appId || "window",
                    "sub": r.appId + "  ·  " + Compositor.workspaceLabel + " " + ws,
                    "text": r.title + " " + r.appId,
                    "appId": r.appId,
                    "ref": r,
                    "focused": w.focused
                });
            }
        return out;
    }

    // ---- search ----

    // 0 = no match; every word of the query has to match somewhere
    function score(words, text) {
        const t = text.toLowerCase();
        let total = 0;
        for (const w of words) {
            const i = t.indexOf(w);
            let s = 0;
            if (i === 0)
                s = 100;
            else if (i > 0)
                s = " -_./".indexOf(t[i - 1]) >= 0 ? 80 : 60;
            else {
                let j = 0;
                for (let k = 0; k < t.length && j < w.length; k++)
                    if (t[k] === w[j])
                        j++;
                s = j === w.length ? 20 : 0;
            }
            if (s === 0)
                return 0;
            total += s;
        }
        return total / words.length;
    }

    function weight(it) {
        return it.kind === "app" || it.kind === "cmd" ? (Settings.launches[it.key] || 0) : 0;
    }

    // empty query: most launched first, then the list's own order
    function pick(list, words, limit) {
        if (words.length === 0) {
            const w = list.map((it, i) => ({
                        "w": weight(it),
                        "i": i,
                        "it": it
                    }));
            w.sort((a, b) => b.w - a.w || a.i - b.i);
            return w.slice(0, limit).map(x => x.it);
        }
        const hit = [];
        for (const it of list) {
            const s = score(words, it.text);
            if (s > 0)
                hit.push({
                    "s": s + Math.min(weight(it), 30),
                    "it": it
                });
        }
        hit.sort((a, b) => b.s - a.s);
        return hit.slice(0, limit).map(h => h.it);
    }

    // + - * / % ^ and brackets; null when it is not plain arithmetic
    function calc(src) {
        const s = src.replace(/\s+/g, "").replace(/\*\*/g, "^");
        let i = 0;
        function fail() {
            throw new Error("bad");
        }
        function primary() {
            if (s[i] === "(") {
                i++;
                const v = sum();
                if (s[i] !== ")")
                    fail();
                i++;
                return v;
            }
            const m = s.slice(i).match(/^\d*\.?\d+/);
            if (!m)
                fail();
            i += m[0].length;
            return parseFloat(m[0]);
        }
        function unary() {
            if (s[i] === "-") {
                i++;
                return -unary();
            }
            if (s[i] === "+") {
                i++;
                return unary();
            }
            return primary();
        }
        function power() {
            const b = unary();
            if (s[i] === "^") {
                i++;
                return Math.pow(b, power());
            }
            return b;
        }
        function product() {
            let v = power();
            while (s[i] === "*" || s[i] === "/" || s[i] === "%") {
                const op = s[i++];
                const r = power();
                v = op === "*" ? v * r : (op === "/" ? v / r : v % r);
            }
            return v;
        }
        function sum() {
            let v = product();
            while (s[i] === "+" || s[i] === "-") {
                const op = s[i++];
                const r = product();
                v = op === "+" ? v + r : v - r;
            }
            return v;
        }
        try {
            const v = sum();
            if (i !== s.length || !isFinite(v))
                return null;
            return String(parseFloat(v.toPrecision(12)));
        } catch (e) {
            return null;
        }
    }

    function calcItem(q) {
        const v = calc(q);
        if (v === null)
            return null;
        return {
            "kind": "calc",
            "key": "calc",
            "title": "= " + v,
            "sub": q.trim(),
            "text": q,
            "value": v
        };
    }

    readonly property var emojiList: emoji.map(e => ({
                "kind": "emoji",
                "key": "emoji:" + e.c,
                "title": e.n,
                "sub": "",
                "text": e.n + " " + (e.k || ""),
                "char": e.c
            }))

    readonly property var cmdList: commands.map(c => ({
                "kind": "cmd",
                "key": "cmd:" + c,
                "title": c,
                "sub": "",
                "text": c,
                "cmd": c
            }))

    function procItems() {
        return procs.map(p => ({
                    "kind": "proc",
                    "key": "proc:" + p.pid,
                    "title": p.name,
                    "sub": "pid " + p.pid + "  ·  " + p.cpu.toFixed(1) + "% CPU  ·  " + p.mem.toFixed(1) + "% MEM",
                    "text": p.name + " " + p.pid,
                    "pid": p.pid
                }));
    }

    // the typed line itself, run through the shell
    function runItem(q) {
        return {
            "kind": "cmd",
            "key": "run",
            "title": q,
            "sub": "run in a shell",
            "text": q,
            "cmd": q,
            "line": true
        };
    }

    readonly property var prefixes: ({
            ">": "cmds",
            ":": "emoji",
            "@": "wins",
            "!": "proc",
            "=": "calc"
        })

    // a leading > : @ ! = switches the kind of search for that query
    function search(tab, query, cat) {
        let t = tab, q = query.trim();
        const m = q.match(/^([>:@!=])\s*(.*)$/);
        if (m) {
            t = prefixes[m[1]];
            q = m[2];
        }
        const words = q.toLowerCase().split(/\s+/).filter(w => w !== "");
        const first = words.slice(0, 1);
        const mathy = /^[\d\s.+\-*\/%^()]+$/.test(q) && /\d/.test(q) && /[+\-*\/%^]/.test(q.replace(/^\s*[-+]/, ""));
        if (t === "calc") {
            const c = calcItem(q);
            return c ? [c] : [];
        }
        if (t === "apps")
            return pick(cat === "" ? apps : apps.filter(a => a.cat === cat), words, 600);
        if (t === "wins")
            return pick(windows, words, 200);
        if (t === "proc")
            return pick(procItems(), words, 200);
        if (t === "emoji")
            return pick(emojiList, words, 100000);
        if (t === "cmds")
            return q === "" ? [] : [runItem(q)].concat(pick(cmdList, first, 60));
        let out = [];
        if (mathy) {
            const c = calcItem(q);
            if (c)
                out.push(c);
        }
        out = out.concat(pick(windows, words, words.length ? 5 : 8), pick(apps, words, words.length ? 8 : 30));
        if (words.length > 0 && !mathy)
            out = out.concat(pick(procItems(), words, 4), pick(emojiList, words, 6), pick(cmdList, first, 5), [runItem(q)]);
        return out;
    }

    // ---- actions ----

    function activate(item, alt, query) {
        if (item.kind === "app") {
            Settings.bump(item.key);
            item.entry.execute();
        } else if (item.kind === "win") {
            Compositor.focusWindow(item.ref);
        } else if (item.kind === "proc") {
            Quickshell.execDetached(["kill", alt ? "-KILL" : "-TERM", String(item.pid)]);
            refreshTimer.restart();
            return false;
        } else if (item.kind === "calc") {
            Quickshell.execDetached(["wl-copy", item.value]);
        } else if (item.kind === "emoji") {
            Quickshell.execDetached(["wl-copy", item.char]);
        } else if (item.kind === "cmd") {
            if (!item.line)
                Settings.bump(item.key);
            Quickshell.execDetached(["sh", "-c", item.line ? item.cmd : item.cmd + query.trim().replace(/^[>:@!=]\s*/, "").replace(/^\S+/, "")]);
        }
        return true;
    }

    function verb(item, alt) {
        return {
            "app": "LAUNCH",
            "win": "FOCUS",
            "proc": alt ? "KILL -9" : "KILL",
            "emoji": "COPY",
            "calc": "COPY",
            "cmd": "RUN"
        }[item.kind];
    }

    // ---- collectors ----

    Process {
        id: psProc
        command: ["sh", "-c", "ps -u \"$USER\" -o pid=,pcpu=,pmem=,user=,comm= --sort=-pcpu"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = [];
                for (const line of text.split("\n")) {
                    const m = line.trim().match(/^(\d+)\s+([\d.]+)\s+([\d.]+)\s+(\S+)\s+(.+)$/);
                    if (m)
                        out.push({
                            "pid": parseInt(m[1]),
                            "cpu": parseFloat(m[2]),
                            "mem": parseFloat(m[3]),
                            "user": m[4],
                            "name": m[5]
                        });
                }
                root.procs = out;
            }
        }
    }

    Timer {
        id: refreshTimer
        interval: 400
        onTriggered: if (!psProc.running)
            psProc.running = true
    }

    Timer {
        interval: 2500
        repeat: true
        running: root.active && root.wantProcs
        triggeredOnStart: true
        onTriggered: if (!psProc.running)
            psProc.running = true
    }

    Process {
        id: pathProc
        command: ["sh", "-c", "IFS=:; for d in $PATH; do ls -1 \"$d\" 2>/dev/null; done | sort -u"]
        stdout: StdioCollector {
            onStreamFinished: root.commands = text.split("\n").filter(c => c !== "")
        }
    }

    onWantCmdsChanged: if (wantCmds && commands.length === 0 && !pathProc.running)
        pathProc.running = true

    FileView {
        id: emojiFile
        path: Quickshell.shellPath("menu/emoji.json")
        printErrors: false
        onLoaded: {
            try {
                root.emoji = JSON.parse(text());
            } catch (e) {
                console.warn("Launcher: unreadable menu/emoji.json");
            }
        }
    }
}
