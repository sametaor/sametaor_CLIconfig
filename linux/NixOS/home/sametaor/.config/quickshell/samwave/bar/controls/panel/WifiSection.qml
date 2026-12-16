import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services

// The network list that unfolds under the Wi-Fi tile: connect, enter a password,
// rescan, open the advanced editor.
ColumnLayout {
    id: root

    spacing: 4

    Text {
        Layout.fillWidth: true
        visible: Wifi.status !== ""
        text: Wifi.status
        color: Theme.magenta
        font.family: Theme.font
        font.pixelSize: 10
        elide: Text.ElideRight
    }

    Text {
        Layout.fillWidth: true
        visible: !Wifi.radioOn || Wifi.networks.length === 0
        horizontalAlignment: Text.AlignHCenter
        text: Wifi.radioOn ? "No networks found" : "Wi-Fi is off"
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 11
    }

    ListView {
        id: list
        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 190)
        visible: Wifi.radioOn && Wifi.networks.length > 0
        model: Wifi.radioOn ? Wifi.networks : []
        spacing: 2
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        delegate: Column {
            id: net
            required property var modelData
            width: list.width

            Rectangle {
                width: parent.width
                height: 26
                color: rowArea.containsMouse ? Theme.hoverFill : (net.modelData.active ? "#26FEF709" : "transparent")
                border.width: 1
                border.color: net.modelData.active ? Theme.yellow : "#4036F8EC"

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.right: meta.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: net.modelData.ssid
                    color: net.modelData.active ? Theme.yellow : Theme.text
                    font.family: Theme.font
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }

                Text {
                    id: meta
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: (net.modelData.security === "" ? "open" : net.modelData.security.split(" ")[0]) + "  " + net.modelData.signal + "%"
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 10
                }

                MouseArea {
                    id: rowArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: Wifi.activate(net.modelData)
                }
            }

            // password entry for a secured network we don't know yet
            Rectangle {
                visible: Wifi.pendingSsid === net.modelData.ssid
                width: parent.width
                height: 26
                color: "#40000000"
                border.width: 1
                border.color: Theme.cyan

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    visible: pw.text === ""
                    text: "password, then Enter"
                    color: Theme.dim
                    font.family: Theme.font
                    font.pixelSize: 11
                }

                TextInput {
                    id: pw
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: Theme.text
                    font.family: Theme.font
                    font.pixelSize: 12
                    clip: true
                    selectByMouse: true
                    onVisibleChanged: {
                        if (visible)
                            forceActiveFocus();
                        else
                            text = "";
                    }
                    onAccepted: {
                        Wifi.connectWithPassword(net.modelData.ssid, text);
                        text = "";
                    }
                }
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 14

        Decode {
            value: "RESCAN"
            color: scanArea.containsMouse ? Theme.yellow : Theme.cyan
            font.family: Theme.font
            font.pixelSize: 10

            MouseArea {
                id: scanArea
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Wifi.rescan()
            }
        }
        Decode {
            value: "ADVANCED"
            color: advArea.containsMouse ? Theme.yellow : Theme.cyan
            font.family: Theme.font
            font.pixelSize: 10

            MouseArea {
                id: advArea
                anchors.fill: parent
                anchors.margins: -4
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Quickshell.execDetached(["nm-connection-editor"])
            }
        }
        Item {
            Layout.fillWidth: true
        }
        Text {
            text: Wifi.busy ? "WORKING..." : ""
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 10
        }
    }
}
