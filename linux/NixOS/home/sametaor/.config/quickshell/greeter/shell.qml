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

        // fill the whole screen
        readonly property size screenSize: Quickshell.screens.length ? Qt.size(Quickshell.screens[0].width, Quickshell.screens[0].height) : Qt.size(1920, 1080)
        implicitWidth: screenSize.width
        implicitHeight: screenSize.height
        minimumSize: screenSize
        maximumSize: screenSize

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
        property bool capsLock: false
        property bool numLock: false
        property int submitted: 0
        readonly property int dotCount: Math.min(15, awaiting ? field.text.length : submitted)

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
            console.log("samwave-greeter: createSession " + user);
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
                console.log("samwave-greeter: sending response (" + field.text.length + " chars)");
                submitted = field.text.length;
                Greetd.respond(field.text);
                field.text = "";
            }
        }

        // shell-style split of a .desktop Exec line (quotes honoured, %f/%u style field codes dropped)
        function splitCommand(line) {
            const out = [];
            let cur = "", quote = "", started = false;
            for (const ch of line) {
                if (quote) {
                    if (ch === quote)
                        quote = "";
                    else
                        cur += ch;
                } else if (ch === "\"" || ch === "'") {
                    quote = ch;
                    started = true;
                } else if (/\s/.test(ch)) {
                    if (started || cur) {
                        out.push(cur);
                        cur = "";
                        started = false;
                    }
                } else {
                    cur += ch;
                }
            }
            if (started || cur)
                out.push(cur);
            return out.filter(a => !/^%[a-zA-Z]$/.test(a));
        }

        // tuigreet for this round: the launcher script sees the flag and switches
        function textLogin() {
            Quickshell.execDetached([Quickshell.env("SAMWAVE_TOUCH") || "touch", Quickshell.env("SAMWAVE_ONCE")]);
            quitTimer.start();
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
            // tells the launcher script that the UI loaded (otherwise it falls back to tuigreet)
            if (Quickshell.env("SAMWAVE_READY"))
                Quickshell.execDetached([Quickshell.env("SAMWAVE_TOUCH") || "touch", Quickshell.env("SAMWAVE_READY")]);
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
            id: quitTimer
            interval: 250
            onTriggered: Qt.quit()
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
                // run the session's Exec line directly with the desktop variables, the way tuigreet does
                const cmd = win.splitCommand(win.session.exec);
                const desktop = win.session.desktop || win.session.name;
                const env = ["XDG_SESSION_TYPE=wayland", "XDG_SESSION_DESKTOP=" + desktop, "XDG_CURRENT_DESKTOP=" + desktop, "DESKTOP_SESSION=" + win.session.id];
                console.log("samwave-greeter: launching " + JSON.stringify(cmd) + " env " + JSON.stringify(env));
                Greetd.launch(cmd, env);
            }
        }

        Connections {
            target: Greetd

            function onAuthMessage(message, error, responseRequired, echoResponse) {
                console.log("samwave-greeter: authMessage '" + message + "' error=" + error + " respond=" + responseRequired);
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
                console.log("samwave-greeter: authFailure '" + message + "'");
                win.sessionOpen = false;
                win.awaiting = false;
                win.busy = true;
                win.status = message ? message.toUpperCase() : "ACCESS DENIED";
                win.statusError = true;
                shaker.restart();
                retry.restart();
            }

            function onReadyToLaunch() {
                console.log("samwave-greeter: readyToLaunch, session=" + (win.session ? win.session.id : "none"));
                if (!win.session) {
                    win.status = "NO SESSION SELECTED";
                    win.statusError = true;
                    return;
                }
                lastFile.setText(JSON.stringify({
                    "user": win.user,
                    "session": win.session.id
                }));
                // marks the login as handed over, so the launcher script exits 0 whatever cage returns
                if (Quickshell.env("SAMWAVE_LAUNCHED"))
                    Quickshell.execDetached([Quickshell.env("SAMWAVE_TOUCH") || "touch", Quickshell.env("SAMWAVE_LAUNCHED")]);
                win.leaving = true;
                launchTimer.start();
            }

            function onError(error) {
                console.log("samwave-greeter: error " + error);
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

        Feeds {
            id: feeds
            quotesFallback: "/etc/samwave/quotes.json"
        }

        // keyboard lock LEDs, read from sysfs
        Process {
            id: lockProc
            command: [Quickshell.env("SAMWAVE_SHELL") || "/bin/sh", "-c", "for k in capslock numlock; do cat /sys/class/leds/*::$k/brightness 2>/dev/null | sort -nr | head -n1; echo; done"]
            stdout: StdioCollector {
                onStreamFinished: {
                    const v = text.split("\n");
                    win.capsLock = v[0].trim() === "1";
                    win.numLock = v[1].trim() === "1";
                }
            }
        }

        Timer {
            interval: 600
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: lockProc.running = true
        }

        Item {
            id: viewport
            anchors.fill: parent
            focus: true

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Tab) {
                    win.cycleSession(event.modifiers & Qt.ShiftModifier ? -1 : 1);
                    event.accepted = true;
                } else if (event.key === Qt.Key_F12) {
                    win.textLogin();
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
                id: backdrop
                anchors.fill: parent
            }

            // 1920x1080 design stage, scaled to the screen
            Item {
                id: stage
                width: 1920
                height: 1080
                readonly property real cut: 22
                readonly property real bigCut: 66
                anchors.centerIn: parent
                scale: Math.min(viewport.width / width, viewport.height / height) * (0.96 + 0.04 * enter)
                opacity: win.leaving ? 0 : enter

                property real enter: 0
                Component.onCompleted: enter = 1
                Behavior on enter {
                    NumberAnimation {
                        duration: Theme.slow
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curve
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 350
                        easing.type: Easing.BezierSpline
                        easing.bezierCurve: Theme.curveInOut
                    }
                }

                // ---- top centre: time and date
                Text {
                    x: 0
                    y: 66
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "HH:mm")
                    color: Theme.text
                    font.family: Theme.clockFont
                    font.pixelSize: 150
                    font.bold: false
                }

                Rectangle {
                    x: 710
                    y: 236
                    width: 500
                    height: 2
                    color: Theme.cyan
                }

                Text {
                    x: 0
                    y: 248
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 36
                }

                // ---- left column
                Module {
                    x: 44
                    y: 29
                    width: 303
                    height: 250
                    title: feeds.weather ? feeds.weather.city.toUpperCase() : "LOCATION"
                    cutTL: stage.cut
                    cutBR: stage.bigCut

                    Column {
                        x: 22
                        y: 14
                        width: parent.width - 44
                        spacing: 6
                        visible: !!feeds.weather

                        Text {
                            text: feeds.weather ? feeds.weather.temp + "°C" : ""
                            color: Theme.cyan
                            font.family: Theme.font
                            font.pixelSize: 44
                        }
                        Text {
                            text: feeds.weather ? "Feels like " + feeds.weather.feels + "°C" : ""
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 24
                        }
                        Text {
                            width: parent.width
                            text: feeds.weather ? feeds.weather.desc : ""
                            color: Theme.text
                            font.family: Theme.font
                            font.pixelSize: 18
                            elide: Text.ElideRight
                        }
                        Text {
                            text: feeds.weather ? "Wind " + feeds.weather.wind + " m/s" : ""
                            color: Theme.dim
                            font.family: Theme.font
                            font.pixelSize: 18
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !feeds.weather
                        text: "NO DATA"
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 20
                    }
                }

                ViewPane {
                    cut: stage.cut
                    height: 747
                    x: 44
                    y: 304
                }

                // ---- right column
                Module {
                    x: 1573
                    y: 29
                    width: 303
                    height: 250
                    title: "QOTD"
                    cutTR: stage.cut
                    cutBL: stage.bigCut

                    Column {
                        anchors.fill: parent
                        anchors.margins: 22
                        anchors.topMargin: 14
                        spacing: 8

                        Marquee {
                            width: parent.width
                            height: 118
                            vertical: true
                            text: "\u201c" + feeds.quote.text + "\u201d"
                            color: Theme.text
                            pixelSize: 19
                        }
                        Marquee {
                            width: parent.width
                            height: 26
                            visible: text !== ""
                            text: feeds.quote.author ? "- " + feeds.quote.author : ""
                            color: Theme.yellow
                            pixelSize: 18
                        }
                    }
                }

                NewsPane {
                    x: 1573
                    y: 304
                    width: 303
                    height: 637
                    cut: stage.cut
                    bigCut: stage.bigCut
                    visible: feeds.newsFeeds.length > 0
                    sources: feeds.sources
                    onWanted: index => feeds.ensure(index)
                    onLoadMore: index => feeds.more(index)
                }

                Module {
                    x: 1573
                    y: 966
                    width: 303
                    height: 85
                    headerHeight: 36
                    title: "BATTERY"
                    cutTR: stage.cut
                    cutBL: stage.cut
                    visible: Battery.present

                    BatteryMeter {
                        x: 18
                        y: 12
                        width: 210
                        value: Battery.percent / 100
                        accent: Battery.percent <= 15 && !Battery.charging ? Theme.magenta : Theme.cyan
                    }

                    Text {
                        x: 238
                        y: 8
                        text: Battery.percent + "%"
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 24
                    }
                }

                // ---- centre: login
                Avatar {
                    x: 960 - width / 2
                    y: 410
                    user: win.user
                }

                Arrow {
                    x: 960 - 75 - 70
                    y: 440
                    dir: -1
                    active: win.users.length > 1
                    onClicked: win.cycleUser(-1)
                }

                Arrow {
                    x: 960 + 75 + 34
                    y: 440
                    dir: 1
                    active: win.users.length > 1
                    onClicked: win.cycleUser(1)
                }

                Pill {
                    x: 960 - 136
                    y: 576
                    width: 272
                    height: 34
                    text: win.user
                    cutTL: 14
                    cutTR: 14
                    cutBL: 0
                    cutBR: 0
                    fontSize: 22
                }

                Pill {
                    id: fieldBox
                    x: 960 - 136 + shake
                    y: 618
                    width: 272
                    height: 34
                    cutTL: 0
                    cutTR: 0
                    cutBL: 14
                    cutBR: 14
                    property real shake: 0
                    lineColor: win.statusError && !win.awaiting ? Theme.magenta : win.awaiting ? Theme.cyan : Theme.violet

                    Behavior on lineColor {
                        ColorAnimation {
                            duration: 200
                        }
                    }

                    SequentialAnimation {
                        id: shaker
                        NumberAnimation { target: fieldBox; property: "shake"; to: 14; duration: 50 }
                        NumberAnimation { target: fieldBox; property: "shake"; to: -12; duration: 80 }
                        NumberAnimation { target: fieldBox; property: "shake"; to: 8; duration: 70 }
                        NumberAnimation { target: fieldBox; property: "shake"; to: -4; duration: 60 }
                        NumberAnimation { target: fieldBox; property: "shake"; to: 0; duration: 50 }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: win.dotCount === 0 && field.text.length === 0
                        text: win.awaiting ? win.prompt : "..."
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 16
                    }

                    TextInput {
                        id: field
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        anchors.rightMargin: 16
                        verticalAlignment: TextInput.AlignVCenter
                        horizontalAlignment: TextInput.AlignHCenter
                        enabled: win.awaiting
                        echoMode: win.echo ? TextInput.Normal : TextInput.Password
                        passwordCharacter: "\u25cf"
                        color: win.echo ? Theme.text : "transparent"
                        font.family: Theme.font
                        font.pixelSize: 18
                        clip: true
                        focus: true
                        selectByMouse: false
                        cursorVisible: false
                        cursorDelegate: Item {}
                        onAccepted: win.submit()
                    }

                    // password dots pop in as you type and ripple while the login is checked
                    Row {
                        x: (parent.width - width) / 2
                        height: parent.height
                        spacing: 6
                        visible: !win.echo

                        Repeater {
                            model: win.dotCount

                            ChamferBox {
                                id: dot
                                required property int index
                                property real grow: 0

                                anchors.verticalCenter: parent.verticalCenter
                                width: 10
                                height: 10
                                cutTL: 3
                                cutBR: 3
                                lineWidth: 1
                                lineColor: "transparent"
                                scale: grow
                                fillColor: win.statusError && !win.awaiting ? Theme.magenta : Theme.cyan
                                Component.onCompleted: grow = 1

                                Behavior on grow {
                                    NumberAnimation {
                                        duration: 180
                                        easing.type: Easing.OutBack
                                    }
                                }

                                SequentialAnimation on opacity {
                                    running: win.busy && !win.awaiting
                                    loops: Animation.Infinite
                                    onRunningChanged: if (!running) dot.opacity = 1

                                    PauseAnimation { duration: dot.index * 70 }
                                    NumberAnimation { to: 0.25; duration: 220 }
                                    NumberAnimation { to: 1; duration: 220 }
                                    PauseAnimation { duration: Math.max(0, (win.dotCount - dot.index) * 70) }
                                }
                            }
                        }

                        Rectangle {
                            id: caret
                            width: 9
                            height: 18
                            anchors.verticalCenter: parent.verticalCenter
                            visible: win.awaiting && field.activeFocus && win.dotCount > 0
                            color: Theme.cyan

                            SequentialAnimation on opacity {
                                running: caret.visible
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.1; duration: 500 }
                                NumberAnimation { to: 1; duration: 500 }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.IBeamCursor
                        onClicked: field.forceActiveFocus()
                    }
                }

                Column {
                    x: 960 - 160
                    y: 664
                    width: 320
                    spacing: 2

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: win.capsLock
                        text: "[!] Caps lock"
                        color: Theme.yellow
                        font.family: Theme.font
                        font.pixelSize: 16
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        visible: win.numLock
                        text: "[!] Num lock"
                        color: Theme.yellow
                        font.family: Theme.font
                        font.pixelSize: 16
                    }
                    Item {
                        width: parent.width
                        height: 52
                        LoadingHud {
                            width: Math.min(parent.width, 380)
                            anchors.horizontalCenter: parent.horizontalCenter
                            visible: win.busy
                            running: win.busy
                        }
                    }
                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: win.status || (win.busy ? "WORKING..." : "")
                        color: win.statusError ? Theme.magenta : Theme.cyan
                        font.family: Theme.font
                        font.pixelSize: 17
                        elide: Text.ElideRight
                    }
                }

                CornerBracket {
                    dir: -1
                    corner: Qt.point(960 - 95, 764 + 32)
                    active: win.sessions.length > 1
                    onClicked: win.cycleSession(-1)
                }

                Pill {
                    x: 960 - 95
                    y: 764
                    width: 190
                    height: 32
                    text: win.session ? win.session.name : "-"
                    cutTL: 0
                    cutBR: 0
                    cutTR: 14
                    cutBL: 14
                    fontSize: 18
                }

                CornerBracket {
                    dir: 1
                    corner: Qt.point(960 + 95, 764)
                    active: win.sessions.length > 1
                    onClicked: win.cycleSession(1)
                }

                Pill {
                    x: 960 - 95
                    y: 871
                    width: 190
                    height: 32
                    text: "F12  TEXT LOGIN"
                    textColor: Theme.yellow
                    lineColor: Theme.yellow
                    cutTL: 0
                    cutBR: 0
                    cutTR: 14
                    cutBL: 14
                    fontSize: 16

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: win.textLogin()
                    }
                }

                // ---- bottom centre: power
                Row {
                    x: 960 - width / 2
                    y: 979
                    spacing: 6

                    PowerButton {
                        glyph: String.fromCodePoint(0xF0425)
                        label: "POWER OFF"
                        command: ["systemctl", "poweroff"]
                    }
                    PowerButton {
                        flip: true
                        glyph: String.fromCodePoint(0xF0709)
                        label: "REBOOT"
                        command: ["systemctl", "reboot"]
                    }
                    PowerButton {
                        glyph: String.fromCodePoint(0xF04B2)
                        label: "SLEEP"
                        command: ["systemctl", "suspend"]
                    }
                    PowerButton {
                        flip: true
                        glyph: String.fromCodePoint(0xF0717)
                        label: "HIBERNATE"
                        command: ["systemctl", "hibernate"]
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

        BootOverlay {
            anchors.fill: parent
            target: viewport
            ready: backdrop.ready && feeds.weather !== null
        }
    }
}
