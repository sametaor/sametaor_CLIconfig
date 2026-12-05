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

    signal failed

    function reset() {
        if (pam.active)
            pam.abort();
        password = "";
        status = "";
        statusError = false;
        checking = false;
    }

    function lock() {
        if (sessionLock.locked)
            return;
        reset();
        sessionLock.locked = true;
    }

    function unlock() {
        sessionLock.locked = false;
        reset();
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
            color: "#0a0612"

            LockScreen {
                anchors.fill: parent
                ctx: root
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
