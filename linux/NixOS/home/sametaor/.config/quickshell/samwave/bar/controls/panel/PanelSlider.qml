import QtQuick
import QtQuick.Layouts
import qs.components
import qs.services

// Glyph + the media flyout's progress bar (hatched cap, chamfered corners) + percentage.
// Glyph click -> iconClicked (mute). Chevron or glyph right-click -> expandClicked (device list).
Item {
    id: root

    property string icon: ""
    property real value: 0              // 0..1
    property bool dimmed: false
    property bool expandable: false
    property bool expanded: false

    signal moved(real value)
    signal wheeled(real value)
    signal iconClicked
    signal expandClicked

    readonly property color accent: area.containsMouse || area.pressed ? Theme.yellow : Theme.cyan

    implicitHeight: 30

    // scroll anywhere on the row to nudge by 5%
    WheelHandler {
        onWheel: event => {
            const v = Math.max(0, Math.min(1, root.value + (event.angleDelta.y > 0 ? 0.05 : -0.05)));
            root.moved(v);
            root.wheeled(v);
        }
    }

    RowLayout {
        anchors.fill: parent
        spacing: 10

        Text {
            Layout.preferredWidth: 28
            horizontalAlignment: Text.AlignHCenter
            text: root.icon
            color: iconArea.containsMouse ? Theme.yellow : (root.dimmed ? Theme.dim : Theme.cyan)
            font.family: Theme.iconFont
            font.pixelSize: 24

            MouseArea {
                id: iconArea
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                cursorShape: Qt.PointingHandCursor
                onClicked: mouse => mouse.button === Qt.RightButton ? root.expandClicked() : root.iconClicked()
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 22
            Layout.alignment: Qt.AlignVCenter
            opacity: root.dimmed ? 0.45 : 1

            MeterBar {
                id: bar
                anchors.fill: parent
                value: root.value
                accent: root.accent
                animate: !area.pressed
            }

            MouseArea {
                id: area
                x: bar.cut
                width: bar.width - bar.cut
                height: bar.height
                hoverEnabled: true
                preventStealing: true
                cursorShape: Qt.PointingHandCursor
                onPressed: mouse => root.moved(Math.max(0, Math.min(1, mouse.x / width)))
                onPositionChanged: mouse => {
                    if (pressed)
                        root.moved(Math.max(0, Math.min(1, mouse.x / width)));
                }
            }
        }

        Text {
            Layout.preferredWidth: 38
            horizontalAlignment: Text.AlignRight
            text: root.dimmed ? "MUTE" : Math.round(root.value * 100) + "%"
            color: root.dimmed ? Theme.dim : Theme.yellow
            font.family: Theme.font
            font.pixelSize: 11
        }

        // reserved even when not expandable so every bar ends at the same x
        Text {
            Layout.preferredWidth: 18
            horizontalAlignment: Text.AlignHCenter
            text: root.expandable ? String.fromCodePoint(root.expanded ? 0xF0143 : 0xF0140) : ""
            color: chevronArea.containsMouse || root.expanded ? Theme.yellow : Theme.cyan
            font.family: Theme.iconFont
            font.pixelSize: 16

            MouseArea {
                id: chevronArea
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                enabled: root.expandable
                cursorShape: Qt.PointingHandCursor
                onClicked: root.expandClicked()
            }
        }
    }
}
