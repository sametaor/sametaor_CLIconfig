import QtQuick
import qs.components
import qs.services

// Chamfered password box: dots pop in as you type, ripple while checking, and the box shakes on a wrong password
Pill {
    id: root

    property string value
    property string placeholder: "PASSWORD"
    property bool busy: false
    property bool failed: false

    readonly property int dotCount: Math.min(15, value.length)

    signal edited(string text)
    signal accepted

    function focusField() {
        field.forceActiveFocus();
    }

    function shake() {
        shaker.restart();
    }

    property real shakeX: 0
    transform: Translate {
        x: root.shakeX
    }

    cutTL: 0
    cutTR: 0
    cutBL: 14
    cutBR: 14
    lineColor: failed ? Theme.magenta : Theme.cyan

    Behavior on lineColor {
        ColorAnimation {
            duration: 200
        }
    }

    SequentialAnimation {
        id: shaker
        NumberAnimation { target: root; property: "shakeX"; to: 14; duration: 50 }
        NumberAnimation { target: root; property: "shakeX"; to: -12; duration: 80 }
        NumberAnimation { target: root; property: "shakeX"; to: 8; duration: 70 }
        NumberAnimation { target: root; property: "shakeX"; to: -4; duration: 60 }
        NumberAnimation { target: root; property: "shakeX"; to: 0; duration: 50 }
    }

    Text {
        anchors.centerIn: parent
        visible: root.dotCount === 0
        text: root.placeholder
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 16
    }

    TextInput {
        id: field
        anchors.fill: parent
        enabled: !root.busy
        echoMode: TextInput.Password
        color: "transparent"
        cursorDelegate: Item {}
        selectByMouse: false
        focus: true
        onTextEdited: root.edited(text)
        onAccepted: root.accepted()

        Connections {
            target: root

            function onValueChanged() {
                if (field.text !== root.value)
                    field.text = root.value;
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            onClicked: field.forceActiveFocus()
        }
    }

    Row {
        x: (parent.width - width) / 2
        height: parent.height
        spacing: 6

        Repeater {
            model: root.dotCount

            ChamferBox {
                id: dot
                required property int index
                property real grow: 0

                anchors.verticalCenter: parent.verticalCenter
                width: 10
                height: 10
                cutTL: 3
                cutBR: 3
                lineWidth: 1
                lineColor: "transparent"
                scale: grow
                fillColor: root.failed ? Theme.magenta : Theme.cyan
                Component.onCompleted: grow = 1

                Behavior on grow {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutBack
                    }
                }

                SequentialAnimation on opacity {
                    running: root.busy
                    loops: Animation.Infinite
                    onRunningChanged: if (!running) dot.opacity = 1

                    PauseAnimation { duration: dot.index * 70 }
                    NumberAnimation { to: 0.25; duration: 220 }
                    NumberAnimation { to: 1; duration: 220 }
                    PauseAnimation { duration: Math.max(0, (root.dotCount - dot.index) * 70) }
                }
            }
        }

        Rectangle {
            id: caret
            width: 9
            height: 18
            anchors.verticalCenter: parent.verticalCenter
            visible: !root.busy && field.activeFocus && root.dotCount > 0
            color: Theme.cyan

            SequentialAnimation on opacity {
                running: caret.visible
                loops: Animation.Infinite
                NumberAnimation { to: 0.1; duration: 500 }
                NumberAnimation { to: 1; duration: 500 }
            }
        }
    }
}
