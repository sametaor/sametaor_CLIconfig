import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// Tall left pane: a card with a see-through slanted window cut into it, like the calendar spine
Item {
    id: root

    width: 303
    height: 638

    readonly property string hole: "M11 11 L100 11 L292 203 L292 352 L11 71 Z"

    // the card hides the parts of the log that fall outside the window
    BootLog {
        x: 11
        y: 11
        width: 281
        height: 341
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "#0a0612"
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            PathSvg {
                path: frame.outline + " " + root.hole
            }
        }
    }

    // translucent tint over the window
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "#1236F8EC"
            strokeColor: Theme.cyan
            strokeWidth: 2
            joinStyle: ShapePath.MiterJoin
            PathSvg {
                path: root.hole
            }
        }
    }

    ChamferBox {
        id: frame
        anchors.fill: parent
        cutBL: 44
        cutTR: 157
        lineWidth: 2
        lineColor: Theme.cyan
        fillColor: "transparent"
        innerStripes: ({
                "tr": 1
            })
        innerStripeGap: 20
    }
}
