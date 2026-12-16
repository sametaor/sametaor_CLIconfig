import QtQuick
import QtQuick.Shapes
import qs.services

// Popup background with 45° cut corners (top-left and bottom-right).
Item {
    id: cf

    property real cut: 12
    property color fillColor: "#f01a1030"
    property color lineColor: "#36F8EC"
    property real lineWidth: 1
    property bool pattern: true
    property real patternUnit: 20
    property int patternSeed: 11
    // inset by half the stroke so the outline isn't clipped by the window edge
    readonly property real o: lineWidth / 2

    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.textureSize: Qt.size(width * Ui.scale, height * Ui.scale)
        layer.samples: 4

        ShapePath {
            strokeColor: cf.lineColor
            strokeWidth: cf.lineWidth
            fillColor: cf.fillColor
            joinStyle: ShapePath.MiterJoin

            startX: cf.o + cf.cut
            startY: cf.o
            PathLine {
                x: cf.width - cf.o
                y: cf.o
            }
            PathLine {
                x: cf.width - cf.o
                y: cf.height - cf.o - cf.cut
            }
            PathLine {
                x: cf.width - cf.o - cf.cut
                y: cf.height - cf.o
            }
            PathLine {
                x: cf.o
                y: cf.height - cf.o
            }
            PathLine {
                x: cf.o
                y: cf.o + cf.cut
            }
            PathLine {
                x: cf.o + cf.cut
                y: cf.o
            }
        }
    }

    Loader {
        anchors.fill: parent
        active: cf.pattern
        sourceComponent: CircuitPattern {
            unit: cf.patternUnit
            seed: cf.patternSeed
            clipPath: "M" + (cf.o + cf.cut) + " " + cf.o + " L" + (cf.width - cf.o) + " " + cf.o + " L" + (cf.width - cf.o) + " " + (cf.height - cf.o - cf.cut) + " L" + (cf.width - cf.o - cf.cut) + " " + (cf.height - cf.o) + " L" + cf.o + " " + (cf.height - cf.o) + " L" + cf.o + " " + (cf.o + cf.cut) + " Z"
        }
    }

    GlitchFx {
        outlinePath: "M" + cf.cut + " 0 L" + cf.width + " 0 L" + cf.width + " " + (cf.height - cf.cut) + " L" + (cf.width - cf.cut) + " " + cf.height + " L0 " + cf.height + " L0 " + cf.cut + " Z"
    }
}
