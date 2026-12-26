import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import qs.components
import qs.bar.notifications
import qs.services

// The lock screen UI for one output: the greeter's layout, with the bar's power actions,
// a music player and notifications. `ctx` is the Lock scope that owns the password and PAM.
Item {
    id: root

    required property var ctx
    property string screenName: ""

    property bool capsLock: false
    property bool numLock: false

    Component.onCompleted: field.focusField()

    Connections {
        target: fx
        function onUiOnChanged() {
            if (fx.uiOn)
                field.focusField();
        }
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Feeds {
        id: feeds
        quotesFile: root.ctx.quotesFile
        quotesFallback: root.ctx.quotesFallback
    }

    // keyboard lock LEDs, read from sysfs
    Process {
        id: lockProc
        command: ["sh", "-c", "for k in capslock numlock; do cat /sys/class/leds/*::$k/brightness 2>/dev/null | sort -nr | head -n1; echo; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const v = text.split("\n");
                root.capsLock = v[0].trim() === "1";
                root.numLock = v[1].trim() === "1";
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
            if (event.key === Qt.Key_Escape) {
                root.ctx.password = "";
                event.accepted = true;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                root.ctx.submit();
                event.accepted = true;
            } else if (!field.activeFocus) {
                field.focusField();
            }
        }

        Backdrop {
            id: backdrop
            anchors.fill: parent
            visible: !fx.has
            image: root.ctx.bgImage
            blur: root.ctx.bgBlur
            brightness: root.ctx.bgBrightness
            contrast: root.ctx.bgContrast
            saturation: root.ctx.bgSaturation
            dim: root.ctx.bgDim
        }

        FreezeFx {
            id: fx
            anchors.fill: parent
            dim: root.ctx.bgDim
            blurAmount: root.ctx.bgBlur > 0 ? root.ctx.bgBlur : 0.5
            source: root.ctx.freezeOk && root.screenName ? "file://" + root.ctx.freezeDir + "/samwave-freeze-" + root.screenName + "-" + root.ctx.freezeToken + ".ppm" : ""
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
            opacity: fx.uiAlpha
            visible: fx.uiOn

            property real enter: fx.uiOn ? 1 : 0
            Behavior on enter {
                NumberAnimation {
                    duration: Theme.slow
                    easing.type: Easing.BezierSpline
                    easing.bezierCurve: Theme.curve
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

            // ---- right column: news (shrinks to make room for the player), battery
            Item {
                id: rightStack
                x: 1573
                y: 304
                width: 303
                height: 637

                NewsPane {
                    width: parent.width
                    height: music.active ? parent.height - music.height - 25 : parent.height
                    cut: stage.cut
                    bigCut: stage.bigCut
                    visible: feeds.newsFeeds.length > 0
                    sources: feeds.sources
                    onWanted: index => feeds.ensure(index)
                    onLoadMore: index => feeds.more(index)
                }

                LockMusic {
                    id: music
                    y: parent.height - height
                    width: parent.width
                    height: 230
                    cut: stage.cut
                }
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

            // ---- centre: who and password
            Avatar {
                x: 960 - width / 2
                y: 410
                user: root.ctx.user
            }

            Pill {
                x: 960 - 136
                y: 576
                width: 272
                height: 34
                text: root.ctx.user
                cutTL: 14
                cutTR: 14
                cutBL: 0
                cutBR: 0
                fontSize: 22
            }

            PasswordField {
                id: field
                x: 960 - 136
                y: 618
                width: 272
                height: 34
                value: root.ctx.password
                busy: root.ctx.checking
                failed: root.ctx.statusError && !root.ctx.checking
                onEdited: text => root.ctx.password = text
                onAccepted: root.ctx.submit()

                Connections {
                    target: root.ctx

                    function onFailed() {
                        field.shake();
                    }
                }
            }

            Column {
                x: 960 - 160
                y: 662
                width: 320
                spacing: 2

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: root.capsLock
                    text: "[!] Caps lock"
                    color: Theme.yellow
                    font.family: Theme.font
                    font.pixelSize: 16
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: root.numLock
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
                        visible: root.ctx.checking
                        running: root.ctx.checking
                    }
                }
                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    text: root.ctx.checking ? "CHECKING..." : root.ctx.status
                    color: root.ctx.statusError ? Theme.magenta : Theme.cyan
                    font.family: Theme.font
                    font.pixelSize: 17
                    elide: Text.ElideRight
                }
            }

            // ---- under the password: latest notifications
            Column {
                x: 960 - 190
                y: 730
                width: 380
                spacing: 8

                Repeater {
                    model: Notifs.history.slice(0, 2)

                    NotificationCard {
                        required property var modelData
                        required property int index

                        width: parent.width
                        compact: true
                        flip: index % 2 === 1
                        app: modelData.app
                        icon: modelData.icon
                        entry: modelData.entry || ""
                        summary: modelData.summary
                        body: modelData.body
                        urgency: modelData.urgency
                        time: modelData.time
                        onCloseClicked: Notifs.remove(modelData.uid)
                    }
                }

                Text {
                    width: parent.width
                    horizontalAlignment: Text.AlignHCenter
                    visible: Notifs.history.length > 2
                    text: "+" + (Notifs.history.length - 2) + " more"
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 16
                }
            }

            // ---- bottom centre: the bar's power actions
            Row {
                x: 960 - width / 2
                y: 979
                spacing: 6

                PowerButton {
                    glyph: String.fromCodePoint(0xF0709)
                    label: "REBOOT"
                    command: ["systemctl", "reboot"]
                }
                PowerButton {
                    flip: true
                    glyph: String.fromCodePoint(0xF0343)
                    label: "LOG OUT"
                    action: () => Compositor.logout()
                }
                PowerButton {
                    glyph: String.fromCodePoint(0xF0425)
                    label: "POWER OFF"
                    command: ["systemctl", "poweroff"]
                }
                PowerButton {
                    flip: true
                    glyph: String.fromCodePoint(0xF04B2)
                    label: "SUSPEND"
                    confirm: false
                    command: ["systemctl", "suspend"]
                }
                PowerButton {
                    glyph: String.fromCodePoint(0xF0717)
                    label: "HIBERNATE"
                    command: ["systemctl", "hibernate"]
                }
                PowerButton {
                    flip: true
                    glyph: String.fromCodePoint(0xF006A)
                    label: "SOFT REBOOT"
                    command: ["systemctl", "soft-reboot"]
                }
            }
        }
    }

    BootOverlay {
        anchors.fill: parent
        target: viewport
        start: fx.uiOn
        ready: backdrop.ready && feeds.weather !== null
    }
}
