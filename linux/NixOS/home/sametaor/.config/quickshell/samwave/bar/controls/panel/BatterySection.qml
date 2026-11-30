import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.services

// Battery detail: charge, time left and the power profile.
ColumnLayout {
    id: root

    spacing: 4

    PanelRow {
        Layout.fillWidth: true
        clickable: false
        text: Battery.present ? Battery.percent + "%  " + Battery.stateText : "No battery"
        detail: Battery.present ? Battery.fmt(Battery.seconds) : ""
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Repeater {
            model: [{
                    "label": "Saver",
                    "profile": PowerProfile.PowerSaver
                }, {
                    "label": "Balanced",
                    "profile": PowerProfile.Balanced
                }, {
                    "label": "Performance",
                    "profile": PowerProfile.Performance
                }]

            delegate: Rectangle {
                id: seg
                required property var modelData
                readonly property bool current: PowerProfiles.profile === modelData.profile
                visible: modelData.profile !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile
                Layout.fillWidth: true
                Layout.preferredHeight: 24
                color: current ? "#26FEF709" : (segArea.containsMouse ? Theme.hoverFill : "transparent")
                border.width: 1
                border.color: current ? Theme.yellow : Theme.cyan

                Text {
                    anchors.centerIn: parent
                    text: seg.modelData.label
                    color: seg.current ? Theme.yellow : Theme.text
                    font.family: Theme.font
                    font.pixelSize: 11
                }

                MouseArea {
                    id: segArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: PowerProfiles.profile = seg.modelData.profile
                }
            }
        }
    }
}
