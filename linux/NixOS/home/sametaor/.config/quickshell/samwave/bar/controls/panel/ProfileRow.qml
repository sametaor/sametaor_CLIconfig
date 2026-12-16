import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.components
import qs.services

// Power profile: Saver / Balanced / Performance.
ColumnLayout {
    id: root

    spacing: 4

    RowLayout {
        Layout.fillWidth: true
        spacing: 6

        Decode {
            value: "PROFILE"
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 11
            font.letterSpacing: 1
        }

        Repeater {
            model: [
                {
                    "label": "Saver",
                    "profile": PowerProfile.PowerSaver
                },
                {
                    "label": "Balanced",
                    "profile": PowerProfile.Balanced
                },
                {
                    "label": "Performance",
                    "profile": PowerProfile.Performance
                }
            ]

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
