import QtQuick
import QtQuick.Window
import QtQuick.Shapes
import qs.services

// Drop it inside any panel: the panel powers on with a few random flickers, and now and then glitches
// again (a dropout plus a cyan / magenta channel split). Looks like unstable hardware, changes no layout.
Item {
    id: fx

    property bool glitch: Theme.glitch
    property string outlinePath: ""        // SVG path of the panel outline for the split; empty = plain rectangle
    property int bootDelay: 0              // extra delay before this panel powers on
    property int idleMin: 7000
    property int idleMax: 18000

    property real alpha: glitch ? 0 : 1
    property bool ghost: false
    property bool running: false

    anchors.fill: parent
    z: 100

    property var steps: []
    property int idx: 0

    function play(list) {
        steps = list;
        idx = 0;
        running = true;
        next();
    }

    function next() {
        if (idx >= steps.length) {
            running = false;
            ghost = false;
            alpha = 1;
            return;
        }
        alpha = steps[idx][0];
        ghost = steps[idx][1];
        stepTimer.interval = steps[idx][2];
        stepTimer.restart();
        idx++;
    }

    Timer {
        id: stepTimer
        onTriggered: fx.next()
    }

    Timer {
        id: idle
        repeat: false
        onTriggered: {
            fx.play([[1, true, 50], [0.3, false, 50], [1, true, 70], [0.6, false, 40]]);
            idle.interval = fx.idleMin + Math.random() * (fx.idleMax - fx.idleMin);
            idle.restart();
        }
    }

    function boot() {
        if (!glitch)
            return;
        stepTimer.stop();
        running = true;
        alpha = 0;
        bootTimer.interval = bootDelay + 40 + Math.random() * (fx.firstBoot ? 900 : 200);
        fx.firstBoot = false;
        bootTimer.restart();
    }

    property bool firstBoot: true
    readonly property var win: Window.window

    // popups and the menu are separate windows: boot again whenever the window comes up
    Connections {
        target: fx.win
        ignoreUnknownSignals: true
        function onVisibleChanged() {
            if (fx.win && fx.win.visible)
                fx.boot();
        }
    }

    onVisibleChanged: if (visible)
        boot()
    Component.onCompleted: if (visible)
        boot()

    Timer {
        id: bootTimer
        onTriggered: {
            fx.play([[1, true, 50], [0.15, false, 60], [1, true, 40], [0.4, false, 50], [1, true, 40]]);
            idle.interval = fx.idleMin + Math.random() * (fx.idleMax - fx.idleMin);
            idle.restart();
        }
    }

    Binding {
        target: fx.parent
        property: "opacity"
        value: fx.alpha
        when: fx.running
    }

    Repeater {
        model: [
            {
                "dx": 3,
                "c": Theme.cyan
            },
            {
                "dx": -3,
                "c": Theme.magenta
            }
        ]

        Shape {
            required property var modelData

            visible: fx.ghost
            x: modelData.dx
            width: fx.width
            height: fx.height
            preferredRendererType: Shape.CurveRenderer

            ShapePath {
                strokeColor: modelData.c
                strokeWidth: 1
                fillColor: "transparent"
                joinStyle: ShapePath.MiterJoin

                PathSvg {
                    path: fx.outlinePath !== "" ? fx.outlinePath : "M0 0 L" + fx.width + " 0 L" + fx.width + " " + fx.height + " L0 " + fx.height + " Z"
                }
            }
        }
    }
}
