import QtQuick
import QtQuick.Shapes
import qs.components
import qs.services

// The bar's drawn background: outer outline, the inner module frames and the
// decorative slashes. Everything is in bar coordinates (60px tall).
Item {
    id: root
    width: 1200
    height: 60

    property color backgroundColor: "#b3251933"
    property color borderColor: "#f809c9"
    property real borderWidth: 1.5

    readonly property color neon: "#36F8EC"
    readonly property color neonFill: "#1a00ffcc"

    layer.enabled: true

    layer.textureSize: Qt.size(width * Ui.scale, height * Ui.scale)
    layer.samples: 4

    // decorative slashes: x, y, width, height, rotation (about the top-left corner)
    readonly property var slashes: [[12, 6, 2, 20, 45], [12, 14, 2, 20, 45], [12, 22, 2, 20, 45], [12, 30, 2, 20, 45], [12, 38, 2, 20, 45], [12, 46, 2, 20, 45], [12, 54, 2, 20, 45], [1920, 11, 2, 16, 45], [1920, 3, 2, 16, 45], [1920, -5, 2, 16, 45], [11, 0, 2, 60, 0], [1908, 0, 2, 30, 0], [12, 40, 2, 360, -90], [372, 40, 2, 55, -135], [382, 30, 2, 24, -45], [679, 0, 2, 30, 0], [724, 0, 2, 30, 0]]

    // thin cyan guide lines
    readonly property var guides: [[900, 6, 1, 24, 0], [891, 40, 1, 14, -135], [1091, 6, 1, 24, 0], [1091, 30, 1, 14, -45]]

    Shape {
        anchors.fill: parent

        PolyPath {
            strokeColor: root.borderColor
            strokeWidth: root.borderWidth
            fillColor: root.backgroundColor
            points: [[12, 0], [root.width, 0], [root.width, 12], [1920, 20], [1910, 30], [1500, 30], [1458, 30], [1443.5, 45], [1000.5, 45], [985.5, 30], [970, 45], [725, 45], [725, 30], [680, 30], [665, 45], [400, 45], [385, root.height], [0, root.height], [0, 12], [12, 0]]
        }

        // inner module frames (the last two are open polylines, like the originals)
        PolyPath {
            strokeColor: root.neon
            strokeWidth: 1
            fillColor: root.neonFill
            points: [[412, 6], [390, 28], [400, 39], [450, 39], [516, 39], [550, 6], [412, 6]]
        }
        PolyPath {
            strokeColor: root.neon
            strokeWidth: 1
            fillColor: root.neonFill
            points: [[558, 6], [524, 39], [663, 39], [674, 28], [674, 6], [558, 6]]
        }
        PolyPath {
            strokeColor: root.neon
            strokeWidth: 1
            fillColor: root.neonFill
            points: [[731, 6], [983, 6], [983, 24], [969, 39], [731, 39], [731, 6]]
        }
        PolyPath {
            strokeColor: root.neon
            strokeWidth: 1
            fillColor: root.neonFill
            points: [[1250, 6], [987, 6], [987, 24], [1001, 39], [1250, 39], [1250, 6]]
        }
        PolyPath {
            strokeColor: "#FEF709"
            strokeWidth: 1
            fillColor: "#FEF709"
            points: [[414, 8], [394, 28], [399, 34], [425, 8]]
        }
        PolyPath {
            strokeColor: root.neon
            strokeWidth: 1
            fillColor: root.neon
            points: [[671, 12], [671, 28], [662, 36], [647, 36]]
        }
    }

    CircuitPattern {
        anchors.fill: parent
        unit: 7
        seed: 3
        clipPath: "M12 0 L" + root.width + " 0 L" + root.width + " 12 L1920 20 L1910 30 L1458 30 L1443.5 45 L1000.5 45 L985.5 30 L970 45 L725 45 L725 30 L680 30 L665 45 L400 45 L385 " + root.height + " L0 " + root.height + " L0 12 Z"
    }

    Repeater {
        model: root.slashes
        delegate: Rectangle {
            required property var modelData
            x: modelData[0]
            y: modelData[1]
            width: modelData[2]
            height: modelData[3]
            color: root.borderColor
            transform: Rotation {
                angle: modelData[4]
            }
        }
    }

    Repeater {
        model: root.guides
        delegate: Rectangle {
            required property var modelData
            x: modelData[0]
            y: modelData[1]
            width: modelData[2]
            height: modelData[3]
            color: "#00ffcc"
            transform: Rotation {
                angle: modelData[4]
            }
        }
    }
}
