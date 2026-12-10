import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// Tall left pane: the live boot log fills it, with a tinted see-through band like the calendar spine
Item {
    id: root

    property real cut: 22
    property real cutTR: 66

    width: 303
    height: 638

    readonly property string band: "M11 11 L100 11 L292 203 L292 352 L11 71 Z"

    ChamferBox {
        anchors.fill: parent
        cutBL: root.cut
        cutTR: root.cutTR
        lineWidth: 2
        lineColor: Theme.cyan
        fillColor: "#b00a0612"
        pattern: true
        patternUnit: 18
        patternStrength: 0.6
        innerStripes: ({
                "tr": 2
            })
        innerStripeGap: 10
    }

    BootLog {
        anchors.fill: parent
        cutTR: root.cutTR
        cutBL: root.cut
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: "#99FEF709"
            strokeColor: "transparent"
            PathSvg {
                path: root.band
            }
        }
    }
}
