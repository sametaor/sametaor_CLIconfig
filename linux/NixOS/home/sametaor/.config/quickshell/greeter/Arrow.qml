import QtQuick
import qs.components
import QtQuick.Shapes
import qs.services

// Thin chevron, dir -1 = left, 1 = right. angled: a right-angle arrow instead, dir -1 = up-left, 1 = down-right
Item {
    id: root

    property int dir: 1
    property bool active: true
    property bool angled: false
    signal clicked

    width: 36
    height: 52
    visible: active

    Shape {
        anchors.fill: parent
        visible: !root.angled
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

    // right-angle arrow on a 36 x 36 grid pointing down-right, turned half a turn for the left side
    Shape {
        visible: root.angled
        anchors.centerIn: parent
        width: 36
        height: 36
        rotation: root.dir < 0 ? 180 : 0
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: area.containsMouse ? Theme.magenta : Theme.text
            strokeWidth: 2.5
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            startX: 7
            startY: 7
            PathLine {
                x: 28
                y: 28
            }
        }
        ShapePath {
            strokeColor: area.containsMouse ? Theme.magenta : Theme.text
            strokeWidth: 2.5
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            startX: 28
            startY: 12
            PathLine {
                x: 28
                y: 28
            }
            PathLine {
                x: 12
                y: 28
            }
        }
        ShapePath {
            strokeColor: Theme.magenta
            strokeWidth: 1.2
            fillColor: "transparent"
            startX: 5
            startY: 14
            PathLine {
                x: 12
                y: 21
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
