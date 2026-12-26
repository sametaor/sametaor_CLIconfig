import QtQuick
import QtQuick.Effects
import qs.services

// Covers a screen while its panels are still loading: `target` blurred and dimmed, with the striped
// sun and "NOW LOADING_" in front. It fades out once `ready` is true and `minMs` has passed, or after
// `maxMs` whatever happens (offline feeds never become ready). `start` delays the whole thing.
// Must be a sibling of `target`, not a child.
Item {
    id: root

    property Item target
    property bool start: true
    property bool ready: true
    property int minMs: 1500
    property int maxMs: 4500

    property bool elapsed: false
    property bool done: false
    readonly property bool shown: start && !done
    readonly property bool finish: elapsed && ready

    visible: opacity > 0
    opacity: shown ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: Theme.slow + 200
            easing.type: Easing.BezierSpline
            easing.bezierCurve: Theme.curveInOut
        }
    }

    onFinishChanged: if (finish)
        done = true

    function begin() {
        minTimer.restart();
        maxTimer.restart();
    }

    onStartChanged: if (start)
        begin()
    Component.onCompleted: if (start)
        begin()

    Timer {
        id: minTimer
        interval: root.minMs
        onTriggered: root.elapsed = true
    }

    Timer {
        id: maxTimer
        interval: root.maxMs
        onTriggered: root.done = true
    }

    ShaderEffectSource {
        id: snap
        anchors.fill: parent
        sourceItem: root.target
        live: root.visible
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: snap
        autoPaddingEnabled: false
        blurEnabled: true
        blurMax: 64
        blur: 1
        brightness: -0.1
        saturation: -0.2
    }

    Rectangle {
        anchors.fill: parent
        color: "#0a0612"
        opacity: 0.5
    }

    // the sun sits on a glowing horizon line
    Item {
        anchors.centerIn: parent
        width: 300
        height: 340

        SunLoader {
            id: sun
            anchors.horizontalCenter: parent.horizontalCenter
            y: 0
            width: 240
            height: 240
            running: root.visible
        }

        Rectangle {
            x: 0
            y: sun.height + 6
            width: parent.width
            height: 2
            color: Theme.cyan
        }
        Rectangle {
            x: 40
            y: sun.height + 14
            width: parent.width - 80
            height: 1
            color: Theme.magenta
            opacity: 0.7
        }
        Rectangle {
            x: 80
            y: sun.height + 20
            width: parent.width - 160
            height: 1
            color: Theme.magenta
            opacity: 0.4
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            y: sun.height + 40

            Decode {
                value: "NOW LOADING"
                resync: false
                color: Theme.magenta
                font.family: Theme.ttyFont
                font.pixelSize: 22
                font.letterSpacing: 3

                Timer {
                    interval: 3500
                    repeat: true
                    running: root.visible
                    onTriggered: parent.decode()
                }
            }
            Text {
                id: cursor
                text: "_"
                color: Theme.magenta
                font.family: Theme.ttyFont
                font.pixelSize: 22

                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    running: root.visible
                    NumberAnimation {
                        to: 0
                        duration: 1
                    }
                    PauseAnimation {
                        duration: 450
                    }
                    NumberAnimation {
                        to: 1
                        duration: 1
                    }
                    PauseAnimation {
                        duration: 450
                    }
                }
            }
        }
    }

    // keeps clicks from reaching the screen underneath
    MouseArea {
        anchors.fill: parent
        enabled: root.visible
    }
}
