import QtQuick
import qs.components
import qs.services

// One popup card: title, value and a meter. Fades in and out with its slot.
ChamferBox {
    glitch: true
    id: root

    property var slot: null

    property real shownP: slot && slot.shown ? 1 : 0
    Behavior on shownP {
        Smooth {
            duration: 160
        }
    }

    readonly property string mode: slot ? slot.mode : "meter"
    readonly property bool toggle: mode === "toggle"
    width: mode === "media" ? 330 : 250
    height: ({
            "meter": 84,
            "toggle": 54,
            "tag": 64,
            "media": 64
        })[mode]
    visible: shownP > 0
    opacity: shownP
    transform: Translate {
        y: -12 * (1 - root.shownP)
    }
    cutTR: 18
    cutBL: 18
    fillColor: Theme.panelFill
    lineColor: Theme.cyan
    lineWidth: 2.5
    innerStripes: ({
            "tr": 1,
            "bl": 1
        })
    innerStripeGap: 4

    Text {
        x: 16
        y: root.toggle ? (root.height - height) / 2 : (root.mode === "media" ? 8 : 7)
        width: root.mode === "media" ? root.width - 90 : implicitWidth
        elide: Text.ElideRight
        text: root.slot ? root.slot.title : ""
        color: Theme.text
        font.family: Theme.font
        font.pixelSize: root.mode === "media" ? 18 : 20
    }

    // lock keys: a switch instead of a meter
    ChamferBox {
        visible: root.toggle
        anchors.right: parent.right
        anchors.rightMargin: 24
        anchors.verticalCenter: parent.verticalCenter
        width: 64
        height: 28
        cutTR: 8
        cutBL: 8
        fillColor: root.slot && root.slot.on ? Theme.cyan : "transparent"
        lineColor: root.slot && root.slot.on ? Theme.cyan : Theme.dim
        lineWidth: 2

        Text {
            anchors.centerIn: parent
            text: root.slot ? root.slot.text : ""
            color: root.slot && root.slot.on ? Theme.panelFill : Theme.dim
            font.family: Theme.font
            font.pixelSize: 16
            font.letterSpacing: 1
        }
    }

    // now playing: artist and a play / pause box
    Text {
        visible: root.mode === "media"
        x: 16
        y: 36
        width: root.width - 90
        elide: Text.ElideRight
        text: root.slot ? root.slot.text : ""
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 14
    }

    ChamferBox {
        visible: root.mode === "media"
        anchors.right: parent.right
        anchors.rightMargin: 22
        anchors.verticalCenter: parent.verticalCenter
        width: 44
        height: 30
        cutTR: 8
        cutBL: 8
        fillColor: root.slot && root.slot.on ? Theme.cyan : "transparent"
        lineColor: root.slot && root.slot.on ? Theme.cyan : Theme.dim
        lineWidth: 2

        Text {
            anchors.centerIn: parent
            text: String.fromCodePoint(root.slot && root.slot.on ? 0xF040A : 0xF03E4)
            color: root.slot && root.slot.on ? Theme.panelFill : Theme.dim
            font.family: Theme.iconFont
            font.pixelSize: 18
        }
    }

    // workspace / tag: the strip of boxes with the current one lit
    Row {
        visible: root.mode === "tag"
        x: 14
        y: parent.height - height - 14
        spacing: 3

        Repeater {
            model: root.slot ? root.slot.count : 0
            delegate: Item {
                required property int index
                readonly property bool active: root.slot && index + 1 === root.slot.value
                readonly property real lw: active ? 1.6 : 1
                width: (root.width - 28 - (root.slot.count - 1) * 3) / root.slot.count
                height: 10

                ChamferBox {
                    anchors.fill: parent
                    anchors.margins: parent.lw / 2
                    cutTR: 3
                    cutBL: 3
                    lineWidth: parent.lw
                    fillColor: "transparent"
                    lineColor: parent.active ? Theme.yellow : Theme.cyan
                }

                ChamferBox {
                    anchors.fill: parent
                    anchors.margins: 3
                    visible: parent.active
                    cutTR: 1
                    cutBL: 1
                    lineWidth: 0
                    fillColor: Theme.yellow
                    lineColor: "transparent"
                }
            }
        }
    }

    Text {
        visible: root.mode === "tag"
        anchors.right: parent.right
        anchors.rightMargin: 20
        y: 10
        text: root.slot ? root.slot.value + " / " + root.slot.count : ""
        color: Theme.yellow
        font.family: Theme.font
        font.pixelSize: 16
    }

    Text {
        visible: root.mode === "meter"
        anchors.right: parent.right
        anchors.rightMargin: 20
        y: 30
        text: root.slot ? root.slot.text : ""
        color: root.slot && root.slot.dim ? Theme.dim : Theme.yellow
        font.family: Theme.font
        font.pixelSize: 17
    }

    MeterBar {
        visible: root.mode === "meter"
        x: 14
        y: parent.height - height - 13
        width: parent.width - 28
        height: 18
        value: root.slot ? root.slot.value : 0
        accent: root.slot && root.slot.dim ? Theme.dim : Theme.cyan
    }
}
