import QtQuick
import qs.components
import QtQuick.Shapes
import qs.services

// Thin chevron, dir -1 = left, 1 = right
Item {
    id: root

    property int dir: 1
    property bool active: true
    signal clicked

    width: 36
    height: 52
    visible: active

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: area.containsMouse ? Theme.magenta : Theme.text
            strokeWidth: 3
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            startX: root.dir < 0 ? root.width - 6 : 6
            startY: 4
            PathLine {
                x: root.dir < 0 ? 6 : root.width - 6
                y: root.height / 2
            }
            PathLine {
                x: root.dir < 0 ? root.width - 6 : 6
                y: root.height - 4
            }
        }
    }

    ButtonFx {
        source: area
        hoverScale: 1.05
        pressScale: 0.93
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
