import QtQuick
import QtQuick.Shapes
import Quickshell
import qs.components
import qs.services

// Keyboard backlight switch in the pocket under the screenshot button. Runs the commands in
// config/settings.json (kbdOnCmd / kbdOffCmd) and remembers which one ran last.
Item {
    id: root

    // pocket in bar coordinates: slanted left side, flat top, straight right side, open at the bottom
    x: 665
    y: 30
    width: 60
    height: 15

    function toggle() {
        Settings.kbdOn = !Settings.kbdOn;
        Quickshell.execDetached(["sh", "-c", Settings.kbdOn ? Settings.kbdOnCmd : Settings.kbdOffCmd]);
    }

    Component.onCompleted: Modules.register("kbd", () => root.toggle())

    HoverHandler {
        id: hover
        cursorShape: Qt.PointingHandCursor
    }

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        PolyPath {
            strokeColor: "transparent"
            fillColor: Settings.kbdOn ? Theme.cyan : (hover.hovered ? Theme.hoverFill : Theme.tileFill)
            points: [[3, 15], [16, 2], [57, 2], [57, 15], [3, 15]]
        }

        PolyPath {
            strokeColor: Theme.cyan
            strokeWidth: 1.2
            fillColor: "transparent"
            points: [[3, 14.2], [16, 2], [57, 2], [57, 14.2], [3, 14.2]]
        }
    }

    Rectangle {
        x: 36 - width / 2 + 1
        y: 9 - height / 2
        width: 6
        height: 6
        radius: 3
        color: Settings.kbdOn ? Theme.magenta : Theme.dim
    }

    ButtonFx {
        source: kbdArea
        hoverScale: 1
        pressScale: 0.92
    }

    MouseArea {
        id: kbdArea
        hoverEnabled: true
        anchors.fill: parent
        onClicked: root.toggle()
    }

    GlitchFx {}
}
