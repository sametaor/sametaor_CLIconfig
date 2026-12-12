import QtQuick
import QtQuick.Shapes
import qs.services

// The media flyout's progress bar as a reusable meter: hatched cap on the left,
// chamfered top-left and bottom-right corners, fill clipped to the chamfer.
Item {
    id: root

    property real value: 0              // 0..1
    property color accent: Theme.cyan   // outline and fill
    readonly property real cut: 10

    property bool animate: true
    property real shownValue: value
    Behavior on shownValue {
        enabled: root.animate
        Smooth {}
    }

    readonly property real fx: cut + Math.max(0, Math.min(1, shownValue)) * (width - cut - 3)
    readonly property real yb: Math.min(height - 2, width + height - cut - 3 - fx)

    implicitHeight: 22

    ChamferBox {
        anchors.fill: parent
        cutTL: root.cut
        cutBR: root.cut
        fillColor: "#22000000"
        lineColor: root.accent
        lineWidth: 1.5
    }

    // fill, clipped to the bottom-right chamfer
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.accent
            startX: root.cut
            startY: 2
            PathLine {
                x: root.fx
                y: 2
            }
            PathLine {
                x: root.fx
                y: root.yb
            }
            PathLine {
                x: Math.min(root.fx, root.width - root.cut - 1)
                y: root.height - 2
            }
            PathLine {
                x: root.cut
                y: root.height - 2
            }
        }
    }

    Hatch {
        x: 2
        y: 2
        width: root.cut - 2
        height: root.height - 4
        color: Theme.magenta
        step: 6
        lineWidth: 2
        startSum: root.cut - 4 + 3
    }
    Rectangle {
        x: root.cut
        y: 1
        width: 1
        height: root.height - 2
        color: root.accent
    }
}
