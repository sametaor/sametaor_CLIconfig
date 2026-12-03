import QtQuick
import qs.components
import qs.services

// "LABEL  value  < >" row; arrows are only shown when there is something to switch to
ChamferBox {
    id: root

    property string label
    property string value
    property bool arrows: true
    signal step(int n)

    height: 54
    cutTL: 12
    cutBR: 12
    lineWidth: 2
    lineColor: Theme.violet
    fillColor: Theme.tileFill

    Text {
        x: 22
        anchors.verticalCenter: parent.verticalCenter
        text: root.label
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 16
    }

    Text {
        anchors.centerIn: parent
        text: root.value
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: 24
        font.bold: true
    }

    Repeater {
        model: root.arrows ? [-1, 1] : []

        Text {
            required property int modelData
            anchors.verticalCenter: parent.verticalCenter
            x: modelData < 0 ? parent.width - 78 : parent.width - 42
            text: String.fromCodePoint(modelData < 0 ? 0xF0141 : 0xF0142)
            color: arrowArea.containsMouse ? Theme.magenta : Theme.cyan
            font.family: Theme.iconFont
            font.pixelSize: 24

            MouseArea {
                id: arrowArea
                anchors.fill: parent
                anchors.margins: -8
                hoverEnabled: true
                onClicked: root.step(modelData)
            }
        }
    }
}
