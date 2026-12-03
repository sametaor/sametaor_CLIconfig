import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import qs.components
import qs.services

// Greeter for greetd. Runs inside cage as its own Quickshell config, see greetd.nix.
ShellRoot {
    FloatingWindow {
        id: win

        // login state
        readonly property var users: (Quickshell.env("SAMWAVE_USERS") || "").split(",").filter(u => u)
        property int userIndex: 0
        property var sessions: []
        property int sessionIndex: 0
        property string prompt: "PASSWORD"
        property string status: ""
        property bool statusError: false
        property bool echo: false
        property bool awaiting: false
        property bool busy: false
        property bool sessionOpen: false
        property bool leaving: false

        readonly property string user: users[userIndex] || ""
        readonly property var session: sessions[sessionIndex] || null

        function cycleUser(step) {
            if (users.length < 2 || busy)
                return;
            userIndex = (userIndex + users.length + step) % users.length;
            begin();
        }

        function cycleSession(step) {
            if (sessions.length > 1)
                sessionIndex = (sessionIndex + sessions.length + step) % sessions.length;
        }

        // (re)start authentication for the selected user
        function begin() {
            if (!user)
                return;
            if (sessionOpen)
                Greetd.cancelSession();
            awaiting = false;
            busy = true;
            sessionOpen = true;
            Greetd.createSession(user);
        }

        function submit() {
            if (busy || leaving)
                return;
            if (!sessionOpen) {
                begin();
                return;
            }
            if (awaiting) {
                awaiting = false;
                busy = true;
                status = "";
                Greetd.respond(field.text);
                field.text = "";
            }
        }

        function restoreLast() {
            try {
                const last = JSON.parse(lastFile.text());
                const u = users.indexOf(last.user);
                if (u >= 0)
                    userIndex = u;
                const s = sessions.findIndex(x => x.id === last.session);
                if (s >= 0)
                    sessionIndex = s;
            } catch (e) {}
        }

        Component.onCompleted: {
            try {
                sessions = JSON.parse(sessionsFile.text());
            } catch (e) {
                status = "NO SESSIONS FOUND";
                statusError = true;
            }
            restoreLast();
            begin();
        }

        color: "#0a0612"

        FileView {
            id: sessionsFile
            path: Quickshell.env("SAMWAVE_SESSIONS")
            blockLoading: true
        }

        FileView {
            id: lastFile
            path: Quickshell.env("SAMWAVE_STATE") + "/last.json"
            blockLoading: true
        }

        Timer {
            id: retry
            interval: 1400
            onTriggered: win.begin()
        }

        Timer {
            id: launchTimer
            interval: 450
            onTriggered: {
                const sh = Quickshell.env("SAMWAVE_SHELL") || "/bin/sh";
                Greetd.launch([sh, "-lc", "exec " + win.session.exec], ["XDG_SESSION_TYPE=wayland"]);
            }
        }

        Connections {
            target: Greetd

            function onAuthMessage(message, error, responseRequired, echoResponse) {
                win.busy = false;
                if (responseRequired) {
                    win.prompt = message.replace(/:\s*$/, "").toUpperCase();
                    win.echo = echoResponse;
                    win.awaiting = true;
                    field.text = "";
                    field.forceActiveFocus();
                } else {
                    win.status = message;
                    win.statusError = error;
                    win.busy = true;
                }
            }

            function onAuthFailure(message) {
                win.sessionOpen = false;
                win.awaiting = false;
                win.busy = true;
                win.status = message ? message.toUpperCase() : "ACCESS DENIED";
                win.statusError = true;
                retry.restart();
            }

            function onReadyToLaunch() {
                if (!win.session) {
                    win.status = "NO SESSION SELECTED";
                    win.statusError = true;
                    return;
                }
                lastFile.setText(JSON.stringify({
                    "user": win.user,
                    "session": win.session.id
                }));
                win.leaving = true;
                launchTimer.start();
            }

            function onError(error) {
                win.status = String(error).toUpperCase();
                win.statusError = true;
                win.sessionOpen = false;
                win.busy = false;
            }
        }

        SystemClock {
            id: clock
            precision: SystemClock.Seconds
        }

        Item {
            id: viewport
            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Tab) {
                    win.cycleSession(event.modifiers & Qt.ShiftModifier ? -1 : 1);
                    event.accepted = true;
                } else if (event.key === Qt.Key_Escape) {
                    win.begin();
                    event.accepted = true;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    win.submit();
                    event.accepted = true;
                } else if (!field.activeFocus) {
                    field.forceActiveFocus();
                }
            }

            Backdrop {
                anchors.fill: parent
            }

            // 1920x1080 design stage, scaled to the screen
            Item {
                id: stage
                width: 1920
                height: 1080
                anchors.centerIn: parent
                scale: Math.min(viewport.width / width, viewport.height / height)

                Column {
                    x: 110
                    y: 96
                    spacing: 4

                    Text {
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: Theme.cyan
                        font.family: Theme.font
                        font.pixelSize: 150
                        font.bold: true
                    }
                    Text {
                        text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy").toUpperCase()
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 28
                        leftPadding: 8
                    }
                }

                Text {
                    anchors.right: parent.right
                    anchors.rightMargin: 110
                    y: 110
                    text: (Quickshell.env("SAMWAVE_HOST") || "NIXOS").toUpperCase() + " // TTY1"
                    color: Theme.violet
                    font.family: Theme.font
                    font.pixelSize: 24
                    font.bold: true
                }

                ChamferBox {
                    id: panel
                    width: 640
                    height: 410
                    x: 1920 - 110 - width - 120
                    y: 330
                    cutTL: 30
                    cutBR: 30
                    lineWidth: 2
                    lineColor: Theme.cyan
                    fillColor: Theme.panelFill
                    innerStripes: ({
                            "tl": 2,
                            "br": 3
                        })
                    opacity: win.leaving ? 0 : 1

                    Behavior on opacity {
                        NumberAnimation {
                            duration: 350
                        }
                    }

                    Column {
                        anchors.fill: parent
                        anchors.leftMargin: 48
                        anchors.rightMargin: 48
                        anchors.topMargin: 40
                        anchors.bottomMargin: 36
                        spacing: 16

                        Row {
                            spacing: 14
                            Text {
                                text: "SAMWAVE"
                                color: Theme.magenta
                                font.family: Theme.font
                                font.pixelSize: 30
                                font.bold: true
                            }
                            Text {
                                text: "// ACCESS"
                                color: Theme.cyan
                                font.family: Theme.font
                                font.pixelSize: 30
                            }
                        }

                        Selector {
                            width: parent.width
                            label: "USER"
                            value: win.user
                            arrows: win.users.length > 1
                            onStep: n => win.cycleUser(n)
                        }

                        ChamferBox {
                            id: fieldBox
                            width: parent.width
                            height: 78
                            cutTL: 14
                            cutBR: 14
                            lineWidth: 2
                            lineColor: win.awaiting ? Theme.cyan : Theme.violet
                            fillColor: win.awaiting ? Theme.hoverFill : Theme.tileFill

                            Text {
                                x: 22
                                y: 8
                                text: win.prompt
                                color: Theme.dim
                                font.family: Theme.font
                                font.pixelSize: 15
                            }

                            TextInput {
                                id: field
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: 22
                                anchors.rightMargin: 22
                                y: 32
                                height: 36
                                enabled: win.awaiting
                                echoMode: win.echo ? TextInput.Normal : TextInput.Password
                                passwordCharacter: "●"
                                color: Theme.text
                                font.family: Theme.font
                                font.pixelSize: 26
                                clip: true
                                focus: true
                                selectByMouse: false
                                cursorDelegate: Rectangle {
                                    width: 14
                                    color: Theme.cyan
                                    opacity: field.activeFocus ? 1 : 0

                                    SequentialAnimation on opacity {
                                        loops: Animation.Infinite
                                        running: true
                                        NumberAnimation {
                                            to: 0.15
                                            duration: 520
                                        }
                                        NumberAnimation {
                                            to: 1
                                            duration: 520
                                        }
                                    }
                                }
                                onAccepted: win.submit()
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: field.forceActiveFocus()
                            }
                        }

                        Text {
                            width: parent.width
                            height: 24
                            text: win.status || (win.busy ? "WORKING..." : "")
                            color: win.statusError ? Theme.magenta : Theme.yellow
                            font.family: Theme.font
                            font.pixelSize: 20
                            elide: Text.ElideRight
                        }

                        Selector {
                            width: parent.width
                            label: "SESSION"
                            value: win.session ? win.session.name : "-"
                            arrows: win.sessions.length > 1
                            onStep: n => win.cycleSession(n)
                        }
                    }
                }

                Text {
                    x: panel.x + 4
                    y: panel.y + panel.height + 22
                    text: "ENTER  AUTHENTICATE      TAB  SESSION      ESC  RESTART"
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 18
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 110
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 80
                    spacing: 18

                    PowerButton {
                        glyph: String.fromCodePoint(0xF04B2)
                        label: "SUSPEND"
                        command: ["systemctl", "suspend"]
                    }
                    PowerButton {
                        glyph: String.fromCodePoint(0xF0709)
                        label: "REBOOT"
                        command: ["systemctl", "reboot"]
                    }
                    PowerButton {
                        glyph: String.fromCodePoint(0xF0425)
                        label: "POWER OFF"
                        command: ["systemctl", "poweroff"]
                    }
                }
            }

            Rectangle {
                anchors.fill: parent
                color: "black"
                opacity: win.leaving ? 1 : 0
                visible: opacity > 0

                Behavior on opacity {
                    NumberAnimation {
                        duration: 400
                    }
                }
            }
        }
    }
}
