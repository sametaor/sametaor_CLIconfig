import QtQuick
import qs.components
import qs.services

// Search / command line. `cutTL` makes room for a chamfered card corner above it.
ChamferBox {
    id: root

    property string placeholder: "SEARCH"
    property alias text: field.text
    property alias input: field

    // list / grid switch on the right (APPS tab)
    property bool showToggle: false
    property bool gridOn: false

    signal keyPressed(var event)
    signal toggled

    height: 52
    cutTR: 12
    cutBL: 12
    fillColor: "#33000000"
    lineColor: Theme.text
    lineWidth: 2
    innerStripes: ({
            "bl": 1
        })
    innerStripeGap: 5

    ChamferBox {
        x: 12 + root.cutTL
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        height: 34
        fillColor: "transparent"
        lineColor: Theme.text
        lineWidth: 2

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(0xF002)
            color: Theme.cyan
            font.family: Theme.iconFont
            font.pixelSize: 16
        }
    }

    ChamferBox {
        visible: root.showToggle
        x: root.width - 20 - width - 8
        anchors.verticalCenter: parent.verticalCenter
        width: 34
        height: 34
        cutTR: 8
        cutBL: 8
        fillColor: root.gridOn ? Theme.hoverFill : "transparent"
        lineColor: root.gridOn ? Theme.yellow : Qt.alpha(Theme.text, 0.6)
        lineWidth: 1.5

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(root.gridOn ? 0xF00A : 0xF0C9)
            color: root.gridOn ? Theme.yellow : Theme.cyan
            font.family: Theme.iconFont
            font.pixelSize: 15
        }

        MouseArea {
            anchors.fill: parent
            onClicked: root.toggled()
        }
    }

    TextInput {
        id: field
        x: 60 + root.cutTL
        anchors.verticalCenter: parent.verticalCenter
        width: root.width - x - 24 - (root.showToggle ? 46 : 0)
        color: Theme.text
        selectionColor: Theme.magenta
        font.family: Theme.font
        font.pixelSize: 20
        clip: true
        focus: true
        Keys.onPressed: event => root.keyPressed(event)

        Text {
            anchors.verticalCenter: parent.verticalCenter
            visible: field.text === ""
            text: root.placeholder
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 20
            font.letterSpacing: 2
        }
    }
}
