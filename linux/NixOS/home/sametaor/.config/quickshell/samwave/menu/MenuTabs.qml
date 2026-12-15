import QtQuick
import qs.components
import qs.services

Item {
    id: root

    property string current: "all"
    readonly property real spacing: 4

    signal chosen(string id)

    height: 34

    Repeater {
        model: Launcher.tabs

        delegate: ChamferBox {
            id: tab

            required property var modelData
            required property int index
            readonly property bool on: root.current === modelData.id

            x: index * (width + root.spacing)
            width: (root.width - root.spacing * (Launcher.tabs.length - 1)) / Launcher.tabs.length
            height: root.height
            cutTR: 8
            cutBL: 8
            fillColor: on ? Theme.hoverFill : Theme.tileFill
            lineColor: on ? Theme.yellow : Qt.alpha(Theme.cyan, 0.6)
            lineWidth: on ? 2 : 1

            Decode {
                anchors.centerIn: parent
                value: tab.modelData.label
                color: tab.on ? Theme.yellow : Theme.text
                font.family: Theme.font
                font.pixelSize: 14
                font.letterSpacing: 1
            }

            ButtonFx {
                source: tabArea
                hoverScale: 1.04
                pressScale: 0.94
            }

            MouseArea {
                id: tabArea
                hoverEnabled: true
                anchors.fill: parent
                onClicked: root.chosen(tab.modelData.id)
            }
        }
    }
}
