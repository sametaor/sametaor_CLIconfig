import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// The panel outline: header tab on the top-left (two parallel slants), chamfered
// bottom-right (three parallel slants). The tab's inner span is exposed so the
// header glyphs can be spaced evenly between its two slants.
Item {
    id: root

    property real lineWidth: 3
    property real stripeWidth: 2
    property real stripeGap: 8          // perpendicular distance between parallel slants
    property real cut: 30               // bottom-right chamfer
    property real tabHeight: 44
    property real tabSlant: 44          // 45 degrees, so equal to tabHeight
    property real tabWidth: 130         // where the tab's bottom line turns up
    property color lineColor: Theme.cyan
    property color fillColor: Theme.panelFill

    readonly property real step: stripeGap * Math.SQRT2
    // strokes are centred on their path, so the whole drawing is inset by half a line:
    // nothing is clipped at the window edge and the outer edge sits exactly on the item bounds
    readonly property real h: lineWidth / 2
    readonly property real x1: width - h
    readonly property real y1: height - h
    readonly property real tabY: h + tabHeight

    // horizontal span available for glyphs at the tab's mid-height: inner slant to right slant
    readonly property real tabInnerLeft: h + tabSlant / 2 + step
    readonly property real tabInnerRight: h + tabWidth + tabSlant / 2

    // starts mid-way down the left edge: a path starting on a corner has no join there
    readonly property string outline: "M" + h + " " + (height / 2) + " L" + h + " " + tabY + " L" + (h + tabSlant) + " " + h + " L" + x1 + " " + h + " L" + x1 + " " + (y1 - cut) + " L" + (x1 - cut) + " " + y1 + " L" + h + " " + y1 + " Z"
    readonly property string tabLine: "M" + h + " " + tabY + " L" + (h + tabWidth) + " " + tabY + " L" + (h + tabWidth + tabSlant) + " " + h
    readonly property string stripes: {
        let d = "M" + (h + step) + " " + tabY + " L" + (h + tabSlant + step) + " " + h + " ";
        for (let n = 1; n <= 2; n++) {
            const k = cut + n * step;
            d += "M" + x1 + " " + (y1 - k) + " L" + (x1 - k) + " " + y1 + " ";
        }
        return d;
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            fillColor: root.fillColor
            strokeColor: root.lineColor
            strokeWidth: root.lineWidth
            joinStyle: ShapePath.MiterJoin
            PathSvg {
                path: root.outline
            }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.lineColor
            strokeWidth: root.lineWidth
            joinStyle: ShapePath.MiterJoin
            PathSvg {
                path: root.tabLine
            }
        }
        ShapePath {
            fillColor: "transparent"
            strokeColor: root.lineColor
            strokeWidth: root.stripeWidth
            capStyle: ShapePath.FlatCap
            PathSvg {
                path: root.stripes
            }
        }
    }

    CircuitPattern {
        anchors.fill: parent
        unit: 22
        seed: 5
        clipPath: root.outline
    }
}
