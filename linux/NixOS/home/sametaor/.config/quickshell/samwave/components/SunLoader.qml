import QtQuick
import qs.services

// The loader: a striped retro sun. Its bands drift down and wrap, and the whole disc breathes.
// Each band is cut to the chord of the circle at its height, so no masking is needed.
Item {
    id: root

    property bool running: true
    property int bands: 7
    property color topColor: Theme.yellow
    property color bottomColor: Theme.magenta

    implicitWidth: 52
    implicitHeight: 52

    readonly property real r: Math.min(width, height) / 2
    property real phase: 0

    NumberAnimation on phase {
        from: 0
        to: 1
        duration: 2200
        loops: Animation.Infinite
        running: root.running && root.visible
    }

    SequentialAnimation on scale {
        loops: Animation.Infinite
        running: root.running && root.visible
        NumberAnimation {
            to: 1.07
            duration: 900
            easing.type: Easing.InOutSine
        }
        NumberAnimation {
            to: 1
            duration: 900
            easing.type: Easing.InOutSine
        }
    }

    Repeater {
        model: root.bands

        Rectangle {
            id: band
            required property int index

            // position 0..1 down the disc, drifting with the phase and wrapping
            readonly property real pos: ((index + root.phase) / root.bands) % 1
            readonly property real bandH: Math.max(1.5, root.r * 2 / root.bands * (0.35 + 0.65 * pos))
            readonly property real cy: pos * root.r * 2
            readonly property real dy: Math.abs(cy + bandH / 2 - root.r)
            readonly property real chord: dy >= root.r ? 0 : 2 * Math.sqrt(root.r * root.r - dy * dy)

            width: chord
            height: bandH
            x: root.width / 2 - width / 2
            y: cy
            visible: chord > 1
            color: Qt.rgba(root.topColor.r + (root.bottomColor.r - root.topColor.r) * pos, root.topColor.g + (root.bottomColor.g - root.topColor.g) * pos, root.topColor.b + (root.bottomColor.b - root.topColor.b) * pos, 1)
        }
    }
}
