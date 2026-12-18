import QtQuick
import QtQuick.Effects
import qs.services

// Lock-in animation. `source` is a screenshot of the session taken just before locking, so the lock
// surface starts as the very same picture (the session looks paused), a scan line sweeps over it, then it
// tears and splits, settles into a dimmed blurred backdrop, and the lock UI flickers on in front of it.
//   uiOn / uiAlpha - drive the lock UI (visible when uiOn, opacity uiAlpha)
// Without a screenshot (`has` false) only the UI flicker plays, on top of the normal wallpaper.
Item {
    id: fx

    property string source: ""
    property real dim: 0.35
    property real blurAmount: 0.5
    property int hold: 450                 // how long the session stays frozen, in ms

    readonly property bool has: img.status === Image.Ready
    property bool uiOn: false
    property real uiAlpha: 0

    property real settle: 0                // 0 = the frozen frame as it was, 1 = dimmed and desaturated
    property bool blurred: false
    property bool split: false
    property bool paused: false
    property real scan: -1
    property real tearY: 0
    property real tearH: 0
    property real tearDx: 0

    property var seq: []
    property int idx: 0

    Behavior on settle {
        NumberAnimation {
            duration: Theme.slow
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curve
        }
    }

    function tear() {
        return [0.12 + Math.random() * 0.7, 0.03 + Math.random() * 0.07, (Math.random() < 0.5 ? -1 : 1) * (24 + Math.random() * 40)];
    }

    function run() {
        if (has && Theme.glitch) {
            paused = true;
            scanAnim.restart();
            seq = [
                {
                    "t": hold
                },
                {
                    "t": 55,
                    "paused": false,
                    "split": true,
                    "tear": tear()
                },
                {
                    "t": 40,
                    "split": false,
                    "tear": null,
                    "blurred": true,
                    "settle": 0.6
                },
                {
                    "t": 50,
                    "split": true,
                    "tear": tear(),
                    "settle": 1
                },
                {
                    "t": 40,
                    "split": false,
                    "tear": null,
                    "on": true,
                    "ui": 0.9
                },
                {
                    "t": 45,
                    "ui": 0.08
                },
                {
                    "t": 55,
                    "ui": 1,
                    "split": true,
                    "tear": tear()
                },
                {
                    "t": 40,
                    "split": false,
                    "tear": null,
                    "ui": 0.35
                },
                {
                    "t": 60,
                    "ui": 1
                }
            ];
        } else {
            blurred = true;
            settle = 1;
            seq = [
                {
                    "t": 60,
                    "on": true,
                    "ui": 0.9
                },
                {
                    "t": 45,
                    "ui": 0.1
                },
                {
                    "t": 50,
                    "ui": 1
                },
                {
                    "t": 40,
                    "ui": 0.4
                },
                {
                    "t": 60,
                    "ui": 1
                }
            ];
        }
        idx = 0;
        next();
    }

    function next() {
        if (idx >= seq.length)
            return;
        const s = seq[idx++];
        if (s.paused !== undefined)
            paused = s.paused;
        if (s.split !== undefined)
            split = s.split;
        if (s.tear !== undefined) {
            if (s.tear) {
                tearY = s.tear[0] * height;
                tearH = s.tear[1] * height;
                tearDx = s.tear[2];
            } else {
                tearH = 0;
            }
        }
        if (s.blurred !== undefined)
            blurred = s.blurred;
        if (s.settle !== undefined)
            settle = s.settle;
        if (s.on !== undefined)
            uiOn = s.on;
        if (s.ui !== undefined)
            uiAlpha = s.ui;
        step.interval = s.t;
        step.restart();
    }

    Timer {
        id: step
        onTriggered: fx.next()
    }

    NumberAnimation {
        id: scanAnim
        target: fx
        property: "scan"
        from: 0
        to: 1
        duration: fx.hold
        easing.type: Easing.InOutQuad
    }

    Component.onCompleted: run()

    Image {
        id: img
        anchors.fill: parent
        visible: false
        source: fx.source
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }

    MultiEffect {
        anchors.fill: parent
        visible: fx.has
        source: img
        autoPaddingEnabled: false
        blurEnabled: fx.blurred
        blurMax: 64
        blur: fx.blurAmount
        saturation: -0.5 * fx.settle
        brightness: -0.12 * fx.settle
    }

    Rectangle {
        anchors.fill: parent
        visible: fx.has
        color: "#0a0612"
        opacity: fx.settle * Math.min(0.85, fx.dim + 0.25)
    }

    // channel split: a cyan and a magenta copy slip apart for a moment
    Repeater {
        model: [
            {
                "dx": 7,
                "c": Theme.cyan
            },
            {
                "dx": -7,
                "c": Theme.magenta
            }
        ]

        MultiEffect {
            required property var modelData
            anchors.fill: parent
            anchors.leftMargin: modelData.dx
            anchors.rightMargin: -modelData.dx
            visible: fx.has && fx.split
            opacity: 0.4
            source: img
            autoPaddingEnabled: false
            colorization: 1
            colorizationColor: modelData.c
        }
    }

    // torn band: a strip of the frame shoved sideways
    Item {
        y: fx.tearY
        width: parent.width
        height: fx.tearH
        clip: true
        visible: fx.has && fx.tearH > 0

        Image {
            x: fx.tearDx
            y: -parent.y
            width: fx.width
            height: fx.height
            source: fx.source
            fillMode: Image.PreserveAspectCrop
            asynchronous: false
        }
    }

    // scan line sweeping down the frozen frame
    Item {
        anchors.fill: parent
        visible: fx.paused && fx.scan > 0 && fx.scan < 1

        Rectangle {
            y: fx.scan * parent.height - height
            width: parent.width
            height: 90
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: "transparent"
                }
                GradientStop {
                    position: 1
                    color: "#3036F8EC"
                }
            }
        }
        Rectangle {
            y: fx.scan * parent.height
            width: parent.width
            height: 2
            color: Theme.cyan
        }
    }

    Text {
        x: 28
        y: 24
        visible: fx.paused
        text: "SESSION HALTED"
        color: Theme.magenta
        font.family: Theme.ttyFont
        font.pixelSize: 14
        font.letterSpacing: 2

        SequentialAnimation on opacity {
            running: fx.paused
            loops: Animation.Infinite
            NumberAnimation {
                to: 0.3
                duration: 140
            }
            NumberAnimation {
                to: 1
                duration: 140
            }
        }
    }
}
