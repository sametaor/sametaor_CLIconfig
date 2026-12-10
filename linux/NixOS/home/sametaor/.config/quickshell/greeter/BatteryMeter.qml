import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// Copy of the bar's MeterBar for the greeter: the media flyout's progress bar as a meter: hatched cap on the left,
// chamfered bottom-left and top-right corners (matching the battery module's bottom-left chamfer), fill clipped to the chamfer.
Item {
    id: root

    property real value: 0              // 0..1
    property color accent: Theme.cyan   // outline and fill
    readonly property real cut: 10

    readonly property real fx: cut + Math.max(0, Math.min(1, value)) * (width - cut - 3)
    readonly property real yt: Math.max(2, fx - (width - cut) + 3)

    implicitHeight: 22

    ChamferBox {
        anchors.fill: parent
        cutBL: root.cut
        cutTR: root.cut
        fillColor: "#22000000"
        lineColor: root.accent
        lineWidth: 1.5
    }

    // fill, clipped to the top-right chamfer
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.accent
            startX: root.cut
            startY: 2
            PathLine {
                x: Math.min(root.fx, root.width - root.cut - 1)
                y: 2
            }
            PathLine {
                x: root.fx
                y: root.yt
            }
            PathLine {
                x: root.fx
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
        transform: Scale {
            origin.y: root.height / 2 - 2
            yScale: -1
        }
    }
    Rectangle {
        x: root.cut
        y: 1
        width: 1
        height: root.height - 2
        color: root.accent
    }
}
