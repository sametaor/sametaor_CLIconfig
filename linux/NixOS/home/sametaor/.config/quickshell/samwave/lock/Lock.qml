import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam

// In-session lock screen on ext-session-lock-v1, so it works on every compositor that supports the protocol.
// Lock:    qs -c samwave ipc call lock lock     (also `loginctl lock-session` and lock-before-sleep)
// Recover: if the shell dies or reloads while locked the compositor keeps the screen locked (by design).
//          From a TTY: restart the shell, then `qs -c samwave ipc call lock lock` and unlock normally,
//          or `qs -c samwave ipc call lock unlock` if PAM is misconfigured.
Scope {
    id: root

    property string password: ""
    property string status: ""
    property bool statusError: false
    property bool checking: false

    readonly property bool locked: sessionLock.locked
    readonly property string user: Quickshell.env("USER") || ""
    readonly property string pamName: Quickshell.env("SAMWAVE_LOCK_PAM") || "samwave-lock"

    // PAM service to use: samwave-lock when it exists (see LOCK.md), otherwise the always present "login"
    property string pamConfig: "login"

    // wallpaper settings, read from lock.conf next to shell.qml
    // empty wallpaper in lock.conf = the greeter's (samwave.greeter.background.image, linked at /etc/samwave/wallpaper)
    readonly property string greeterBg: Quickshell.env("SAMWAVE_BG") || "/etc/samwave/wallpaper"
    property string bgImage: greeterBg
    property real bgBlur: 0.4
    property real bgBrightness: 0
    property real bgContrast: 0
    property real bgSaturation: 0
    property real bgDim: 0.35
    // the NixOS option samwave.greeter.quotes / quotesFile ends up in /etc/samwave/quotes.json; lock.conf can point elsewhere
    property string quotesFile: Quickshell.env("SAMWAVE_QUOTES") || "/etc/samwave/quotes.json"
    property string quotesFallback: Quickshell.shellPath("lock/quotes.json")

    // lock-in animation: the session is captured with grim first so the lock surface can start as the same picture
    property bool freeze: true
    property bool capturing: false
    property bool freezeOk: false
    property int freezeToken: 0
    readonly property string freezeDir: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"

    signal failed

    function applyConfig(text) {
        const conf = {};
        for (const line of text.split("\n")) {
            const m = line.match(/^\s*([a-z]+)\s*=\s*(.*?)\s*$/);
            if (m)
                conf[m[1]] = m[2];
        }
        const num = (key, fallback) => {
            const v = parseFloat(conf[key]);
            return isNaN(v) ? fallback : v;
        };
        const path = p => p.startsWith("~/") ? Quickshell.env("HOME") + p.slice(1) : p && !p.startsWith("/") ? Quickshell.shellPath(p) : p;
        bgImage = path(conf.wallpaper || "") || greeterBg;
        if (conf.quotes)
            quotesFile = path(conf.quotes);
        bgBlur = num("blur", 0.4);
        bgBrightness = num("brightness", 0);
        bgContrast = num("contrast", 0);
        bgSaturation = num("saturation", 0);
        bgDim = num("dim", 0.35);
        freeze = conf.freeze !== "false";
    }

    function reset() {
        if (pam.active)
            pam.abort();
        password = "";
        status = "";
        statusError = false;
        checking = false;
    }

    function lock() {
        if (sessionLock.locked || capturing)
            return;
        reset();
        if (!freeze) {
            freezeOk = false;
            sessionLock.locked = true;
            return;
        }
        capturing = true;
        freezeToken++;
        const names = Quickshell.screens.map(s => s.name);
        capture.command = ["sh", "-c", 'd="$1"; t="$2"; shift 2; rm -f "$d"/samwave-freeze-*; for o in "$@"; do grim -o "$o" -t ppm "$d/samwave-freeze-$o-$t.ppm" & done; wait', "sh", freezeDir, String(freezeToken)].concat(names);
        capture.running = true;
        guard.restart();
    }

    // the screenshot is done (or took too long): lock either way
    function engage(ok) {
        if (!capturing)
            return;
        guard.stop();
        capturing = false;
        freezeOk = ok;
        sessionLock.locked = true;
    }

    function unlock() {
        sessionLock.locked = false;
        reset();
        cleanup.running = true;
    }

    function submit() {
        if (checking || !password)
            return;
        status = "";
        statusError = false;
        checking = pam.start();
        if (!checking) {
            status = "AUTHENTICATION ERROR";
            statusError = true;
            failed();
        }
    }

    Process {
        id: capture
        onExited: (code, status) => root.engage(code === 0)
    }

    Timer {
        id: guard
        interval: 1500
        onTriggered: {
            capture.running = false;
            root.engage(false);
        }
    }

    Process {
        id: cleanup
        command: ["sh", "-c", 'rm -f "$1"/samwave-freeze-*', "sh", root.freezeDir]
    }

    FileView {
        path: Quickshell.shellPath("lock/lock.conf")
        watchChanges: true
        printErrors: false
        onLoaded: root.applyConfig(text())
        onFileChanged: reload()
    }

    FileView {
        path: "/etc/pam.d/" + root.pamName
        printErrors: false
        onLoaded: if (!pam.active)
            root.pamConfig = root.pamName
    }

    PamContext {
        id: pam
        config: root.pamConfig
        user: root.user

        onPamMessage: {
            if (responseRequired) {
                respond(root.password);
            } else {
                root.status = message;
                root.statusError = messageIsError;
            }
        }

        onCompleted: result => {
            if (result === PamResult.Success) {
                root.unlock();
                return;
            }
            root.checking = false;
            root.password = "";
            root.status = result === PamResult.Error ? "AUTHENTICATION ERROR" : result === PamResult.MaxTries ? "TOO MANY TRIES" : "ACCESS DENIED";
            root.statusError = true;
            root.failed();
        }

        // an error is always followed by completed(Error), which does the cleanup
        onError: root.status = "AUTHENTICATION ERROR"
    }

    WlSessionLock {
        id: sessionLock

        WlSessionLockSurface {
            id: surface
            color: "#0a0612"

            LockScreen {
                anchors.fill: parent
                ctx: root
                screenName: surface.screen ? surface.screen.name : ""
            }
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            root.lock();
        }

        function unlock(): void {
            root.unlock();
        }

        function isLocked(): bool {
            return root.locked;
        }
    }

    // loginctl lock-session, idle daemons and lock-before-sleep all arrive as logind signals
    Process {
        id: logind
        running: true
        command: ["dbus-monitor", "--system", "type='signal',interface='org.freedesktop.login1.Session',member='Lock'", "type='signal',interface='org.freedesktop.login1.Manager',member='PrepareForSleep'"]

        property bool sleepSignal: false

        stdout: SplitParser {
            onRead: line => {
                if (line.indexOf("member=Lock") !== -1) {
                    root.lock();
                } else if (line.indexOf("member=PrepareForSleep") !== -1) {
                    logind.sleepSignal = true;
                } else if (logind.sleepSignal) {
                    logind.sleepSignal = false;
                    if (line.indexOf("boolean true") !== -1)
                        root.lock();
                }
            }
        }
    }
}
