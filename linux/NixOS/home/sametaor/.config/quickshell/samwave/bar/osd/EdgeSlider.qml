import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// Volume / brightness meter in the strip under the bar: white outline, an icon cell, then a bar of
// "////" hatching, yellow up to the value and white beyond. Slides out from under the bar while its
// slot is shown. `parallel` is the "/ ... /" outline, otherwise the "\ ... /" one.
Item {
    id: root

    property var slot: null
    property string glyph: ""
    property bool parallel: true
    property real iconW: 37

    signal moved(real value)
    readonly property real s: 12.2          // slant run = strip height
    readonly property real step: 4.5

    // 0 .. 1, how far the value is along the bar
    readonly property real target: slot ? slot.value : 0
    property real frac: target
    Behavior on frac {
        enabled: !area.pressed
        Smooth {}
    }
    readonly property real sum0: iconW + s + step - 1
    readonly property real sumMax: width - 2
    readonly property int cells: Math.max(1, Math.floor((sumMax - sum0) / step))
    readonly property int lit: Math.round(frac * cells)
    readonly property color fillColor: slot && slot.dim ? Theme.dim : Theme.cyan

    property real p: slot && slot.shown ? 1 : 0
    Behavior on p {
        Smooth {
            duration: 170
        }
    }

    height: s
    visible: p > 0
    opacity: p
    transform: Translate {
        y: -16 * (1 - root.p)
    }

    Hatch {
        y: 1
        width: root.width
        height: root.height - 2
        color: root.fillColor
        step: root.step
        lineWidth: 1.4
        startSum: root.sum0
        endSum: root.sum0 + root.lit * root.step
    }

    Hatch {
        y: 1
        width: root.width
        height: root.height - 2
        color: Qt.alpha(Theme.magenta, 0.85)
        step: root.step
        lineWidth: 1.1
        startSum: root.sum0 + root.lit * root.step
        endSum: root.sumMax
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        PolyPath {
            strokeColor: Theme.cyan
            strokeWidth: 1.2
            fillColor: "transparent"
            points: root.parallel ? [[0, root.s], [root.s, 0], [root.width, 0], [root.width - root.s, root.s], [0, root.s]] : [[0, 0], [root.width, 0], [root.width - root.s, root.s], [root.s, root.s], [0, 0]]
        }

        // divider after the icon cell
        PolyPath {
            strokeColor: Theme.cyan
            strokeWidth: 1.2
            fillColor: "transparent"
            points: [[root.iconW, root.s], [root.iconW + root.s, 0]]
        }
    }

    // click or drag on the bar part, scroll anywhere on the meter
    readonly property real barX: iconW + s

    function valueAt(mx) {
        return Math.max(0, Math.min(1, (mx - barX) / (sumMax - barX)));
    }

    HoverHandler {
        id: hover
        onHoveredChanged: if (root.slot) root.slot.hold = hovered || area.pressed
    }

    WheelHandler {
        onWheel: event => root.moved(Math.max(0, Math.min(1, root.target + (event.angleDelta.y > 0 ? 0.05 : -0.05))))
    }

    MouseArea {
        id: area
        x: root.barX
        width: root.width - root.barX
        height: root.height
        enabled: root.p > 0.5
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: mouse => root.moved(root.valueAt(mouse.x + x))
        onPositionChanged: mouse => {
            if (pressed)
                root.moved(root.valueAt(mouse.x + x));
        }
        onPressedChanged: if (root.slot) root.slot.hold = pressed || hover.hovered
    }

    Text {
        x: (root.iconW + root.s) / 2 - width / 2
        y: (root.s - height) / 2
        text: root.glyph
        color: Theme.cyan
        font.family: Theme.iconFont
        font.pixelSize: 10
    }
}
