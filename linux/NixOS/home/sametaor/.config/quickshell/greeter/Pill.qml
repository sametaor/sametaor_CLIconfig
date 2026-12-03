import QtQuick
import qs.components
import qs.services

// Small box with all four corners cut, text centred
ChamferBox {
    id: root

    property string text
    property color textColor: Theme.text
    property real fontSize: 22
    default property alias content: inner.data

    cutTL: 9
    cutTR: 9
    cutBL: 9
    cutBR: 9
    lineWidth: 2
    lineColor: Theme.cyan
    fillColor: "#b00a0612"

    Text {
        anchors.centerIn: parent
        width: parent.width - 28
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
        text: root.text
        color: root.textColor
        font.family: Theme.font
        font.pixelSize: root.fontSize
    }

    Item {
        id: inner
        anchors.fill: parent
    }
}
