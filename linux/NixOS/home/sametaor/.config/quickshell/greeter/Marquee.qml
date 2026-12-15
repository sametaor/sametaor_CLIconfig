import QtQuick
import qs.services

// Text that scrolls back and forth when it does not fit: sideways for one line, up and down when `vertical`
// (wrapped text in a fixed-height box). Short text just sits there, aligned right.
Item {
    id: root

    property string text
    property color color: Theme.text
    property string fontFamily: Theme.font
    property real pixelSize: 18
    property bool italic: true
    property bool vertical: false
    property int pause: 2200

    clip: true
    implicitHeight: vertical ? 100 : label.implicitHeight

    readonly property real overflow: vertical ? Math.max(0, label.implicitHeight - height) : Math.max(0, label.implicitWidth - width)
    property real pos: 0

    onTextChanged: pos = 0
    onOverflowChanged: pos = 0

    Text {
        id: label
        width: root.vertical ? root.width : implicitWidth
        x: root.vertical ? 0 : (root.overflow > 0 ? -root.pos : root.width - implicitWidth)
        y: root.vertical ? -root.pos : 0
        text: root.text
        color: root.color
        font.family: root.fontFamily
        font.pixelSize: root.pixelSize
        font.italic: root.italic
        wrapMode: root.vertical ? Text.WordWrap : Text.NoWrap
        horizontalAlignment: Text.AlignRight
    }

    SequentialAnimation {
        running: root.overflow > 0 && root.visible
        loops: Animation.Infinite

        PauseAnimation {
            duration: root.pause
        }
        NumberAnimation {
            target: root
            property: "pos"
            from: 0
            to: root.overflow
            duration: Math.max(1200, root.overflow * 35)
            easing.type: Easing.InOutSine
        }
        PauseAnimation {
            duration: root.pause
        }
        NumberAnimation {
            target: root
            property: "pos"
            to: 0
            duration: Math.max(1200, root.overflow * 35)
            easing.type: Easing.InOutSine
        }
    }
}
