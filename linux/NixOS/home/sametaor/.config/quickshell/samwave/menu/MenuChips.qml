import QtQuick
import qs.components
import qs.services

// Category filter for the APPS tab.
Flow {
    id: root

    property string current: ""

    signal chosen(string id)

    readonly property real chipH: 24
    spacing: 4

    Repeater {
        model: Launcher.categories

        delegate: ChamferBox {
            id: chip

            required property var modelData
            readonly property bool on: root.current === modelData.id

            width: label.implicitWidth + 18
            height: root.chipH
            cutTR: 6
            cutBL: 6
            fillColor: on ? Theme.hoverFill : "transparent"
            lineColor: on ? Theme.yellow : Qt.alpha(Theme.cyan, 0.4)

            Text {
                id: label
                anchors.centerIn: parent
                text: chip.modelData.label
                color: chip.on ? Theme.yellow : Theme.dim
                font.family: Theme.font
                font.pixelSize: 11
                font.letterSpacing: 1
            }

            ButtonFx {
                source: chipArea
                hoverScale: 1.04
                pressScale: 0.94
            }

            MouseArea {
                id: chipArea
                hoverEnabled: true
                anchors.fill: parent
                onClicked: root.chosen(chip.modelData.id)
            }
        }
    }
}
