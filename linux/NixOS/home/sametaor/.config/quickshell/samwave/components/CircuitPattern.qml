import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import qs.services
import "circuit.js" as Circuit

// Faint circuit-board artwork pressed into a panel: a dark copy offset down-right and a light copy
// on top give the embossed look. Sits above the panel's own fill, so its colours still show through.
//   clipPath - closed SVG path of the panel shape in this item's coordinates (empty = the whole rectangle)
//   unit     - base length of the drawing; use about height/3 for a thin strip, 18-24 for flyouts
Item {
    id: root

    property string clipPath: ""
    property real unit: 20
    property int seed: 7
    property color color: Theme.cyan
    property color accentColor: Theme.magenta
    property real strength: 1

    // The artwork is drawn on a canvas that only ever grows, in steps, so a panel that resizes just
    // reveals or crops it instead of redrawing it somewhere else.
    property real artW: 0
    property real artH: 0
    readonly property real step: unit * 12
    onWidthChanged: if (width > artW)
        artW = Math.ceil((width + 1) / step) * step
    onHeightChanged: if (height > artH)
        artH = Math.ceil((height + 1) / step) * step
    readonly property var art: Circuit.build(Math.max(artW, width), Math.max(artH, height), unit, seed)
    readonly property real lineWidth: Math.max(0.6, Math.min(1.4, unit / 16))

    clip: true
    layer.enabled: clipPath !== ""
    layer.smooth: true
    layer.effect: MultiEffect {
        maskEnabled: true
        maskSource: mask
    }

    component Pass: Shape {
        id: pass
        property color line
        property color accent
        property real alpha: 1

        preferredRendererType: Shape.CurveRenderer
        opacity: alpha * root.strength

        ShapePath {
            strokeColor: pass.line
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            PathSvg {
                path: root.art.lines
            }
        }
        ShapePath {
            strokeColor: pass.accent
            strokeWidth: root.lineWidth
            fillColor: "transparent"
            PathSvg {
                path: root.art.accent
            }
        }
        ShapePath {
            strokeColor: pass.line
            strokeWidth: root.lineWidth * 1.6
            fillColor: "transparent"
            PathSvg {
                path: root.art.rings
            }
        }
        ShapePath {
            strokeColor: "transparent"
            fillColor: pass.line
            PathSvg {
                path: root.art.dots + root.art.blocks
            }
        }
    }

    // pressed edge
    Pass {
        x: 1
        y: 1
        line: "#000000"
        accent: "#000000"
        alpha: 0.4
    }
    // lit face
    Pass {
        line: root.color
        accent: root.accentColor
        alpha: 0.24
    }

    Item {
        id: mask
        visible: false
        layer.enabled: true
        width: root.width
        height: root.height

        Shape {
            anchors.fill: parent
            ShapePath {
                fillColor: "white"
                strokeColor: "transparent"
                PathSvg {
                    path: root.clipPath
                }
            }
        }
    }
}
