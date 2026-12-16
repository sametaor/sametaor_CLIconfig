import QtQuick
import QtQuick.Shapes
import qs.services

// Rectangle with any corner cut at 45°.
//   innerStripes - echo lines inside the box parallel to a chamfer, e.g. { bl: 2, tr: 1 }
//   plugCorners  - corners whose cut notch is filled solid, e.g. ["br"]
Item {
    id: root

    property real cutTL: 0
    property real cutTR: 0
    property real cutBL: 0
    property real cutBR: 0

    property bool glitch: false          // power-on flicker and idle glitches (GlitchFx)
    property color fillColor: "#1a00ffcc"
    property color lineColor: "#36F8EC"
    property real lineWidth: 1

    // circuit-board artwork pressed into the fill (see CircuitPattern)
    property bool pattern: false
    property real patternUnit: 20
    property int patternSeed: 7
    property real patternStrength: 1

    property var innerStripes: ({})
    // centre-to-centre distance (perpendicular to the chamfer) between the chamfer and each echo line
    property real innerStripeGap: 7
    property color innerStripeColor: lineColor
    property real innerStripeWidth: lineWidth

    property var plugCorners: []
    property color plugColor: "#FEF709"

    readonly property string outline: {
        const w = width, h = height;
        let d = "M" + cutTL + " 0 L" + (w - cutTR) + " 0";
        if (cutTR > 0)
            d += " L" + w + " " + cutTR;
        d += " L" + w + " " + (h - cutBR);
        if (cutBR > 0)
            d += " L" + (w - cutBR) + " " + h;
        d += " L" + cutBL + " " + h;
        if (cutBL > 0)
            d += " L0 " + (h - cutBL);
        d += " L0 " + cutTL;
        if (cutTL > 0)
            d += " L" + cutTL + " 0";
        return d;
    }

    // Echo line n sits n * gap perpendicular to the chamfer (n * gap * SQRT2 along each axis)
    // and ends on the two box edges that meet at that corner.
    readonly property string innerStripePath: {
        const w = width, h = height, step = innerStripeGap * Math.SQRT2;
        const corners = [{
                "name": "tl",
                "cut": cutTL,
                "line": k => [k, 0, 0, k]
            }, {
                "name": "tr",
                "cut": cutTR,
                "line": k => [w - k, 0, w, k]
            }, {
                "name": "bl",
                "cut": cutBL,
                "line": k => [0, h - k, k, h]
            }, {
                "name": "br",
                "cut": cutBR,
                "line": k => [w, h - k, w - k, h]
            }];
        let d = "";
        for (const c of corners)
            for (let n = 1; n <= (innerStripes[c.name] || 0); n++) {
                const p = c.line(c.cut + n * step);
                d += "M" + p[0] + " " + p[1] + " L" + p[2] + " " + p[3] + " ";
            }
        return d;
    }

    readonly property string plugPath: {
        const w = width, h = height;
        const plugged = name => plugCorners.indexOf(name) !== -1;
        let d = "";
        if (plugged("tl") && cutTL > 0)
            d += "M0 0 L" + cutTL + " 0 L0 " + cutTL + " Z ";
        if (plugged("tr") && cutTR > 0)
            d += "M" + (w - cutTR) + " 0 L" + w + " 0 L" + w + " " + cutTR + " Z ";
        if (plugged("bl") && cutBL > 0)
            d += "M0 " + (h - cutBL) + " L0 " + h + " L" + cutBL + " " + h + " Z ";
        if (plugged("br") && cutBR > 0)
            d += "M" + (w - cutBR) + " " + h + " L" + w + " " + h + " L" + w + " " + (h - cutBR) + " Z ";
        return d;
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.lineColor
            strokeWidth: root.lineWidth
            fillColor: root.fillColor
            joinStyle: ShapePath.MiterJoin
            PathSvg {
                path: root.outline
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: root.pattern
        sourceComponent: CircuitPattern {
            unit: root.patternUnit
            seed: root.patternSeed
            strength: root.patternStrength
            clipPath: root.outline + " Z"
        }
    }

    Shape {
        anchors.fill: parent
        visible: root.innerStripePath.length > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.innerStripeColor
            strokeWidth: root.innerStripeWidth
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            PathSvg {
                path: root.innerStripePath
            }
        }
    }

    Shape {
        anchors.fill: parent
        visible: root.plugCorners.length > 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillColor: root.plugColor
            PathSvg {
                path: root.plugPath
            }
        }
    }

    GlitchFx {
        glitch: root.glitch && Theme.glitch
        outlinePath: root.outline + " Z"
    }
}
