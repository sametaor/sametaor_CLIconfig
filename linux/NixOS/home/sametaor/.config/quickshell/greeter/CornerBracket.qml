import QtQuick
import QtQuick.Shapes
import qs.services

// Right-angle corner marker that sits in a chamfered corner of the pill beside it.
//   dir -1: bottom-left corner (up and right arms), dir 1: top-right corner (down and left arms)
// `corner` is where the bracket's corner point goes, in the parent's coordinates.
Item {
    id: root

    property int dir: 1
    property point corner: Qt.point(0, 0)
    property real arm: 13
    property bool active: true
    signal clicked

    readonly property real pad: 6
    readonly property real nudge: area.containsMouse ? 3 : 0

    width: arm + 2 * pad + 6
    height: width
    visible: active
    x: dir < 0 ? corner.x - pad - 6 - nudge : corner.x - width + pad + 6 + nudge
    y: dir < 0 ? corner.y - height + pad + 6 + nudge : corner.y - pad - 6 - nudge

    Behavior on x {
        NumberAnimation {
            duration: Theme.fast
        }
    }
    Behavior on y {
        NumberAnimation {
            duration: Theme.fast
        }
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: area.containsMouse ? Theme.magenta : Theme.text
            strokeWidth: 3
            fillColor: "transparent"
            capStyle: ShapePath.FlatCap
            joinStyle: ShapePath.MiterJoin
            startX: root.dir < 0 ? root.pad + 6 : root.width - root.pad - 6 - root.arm
            startY: root.dir < 0 ? root.height - root.pad - 6 - root.arm : root.pad + 6
            PathLine {
                x: root.dir < 0 ? root.pad + 6 : root.width - root.pad - 6
                y: root.dir < 0 ? root.height - root.pad - 6 : root.pad + 6
            }
            PathLine {
                x: root.dir < 0 ? root.pad + 6 + root.arm : root.width - root.pad - 6
                y: root.dir < 0 ? root.height - root.pad - 6 : root.pad + 6 + root.arm
            }
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
