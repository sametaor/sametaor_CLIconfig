import QtQuick
import Quickshell
import qs.bar.clock
import qs.bar.controls
import qs.bar.media
import qs.bar.system
import qs.bar.tray
import qs.bar.workspace
import qs.bar.workspace.switcher
import qs.bar.workspace.overview
import qs.components
import qs.services

// The top bar window. Module x positions are in the bar-frame coordinates
// drawn by BarFrame.qml.
PanelWindow {
    id: bar

    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: stage.height
    color: "transparent"

    // full-height strip at a fixed x; its child is centred on that x
    component Slot: Item {
        anchors.top: parent.top
        anchors.bottom: parent.bottom
    }

    // everything inside is laid out at the 1920 px design size and scaled to the screen
    ScaledItem {
        id: stage
        designWidth: bar.width / Ui.scale
        designHeight: 60

        // a click on the bar's empty parts closes any open popup
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
            onPressed: Popups.closeAll()
        }

        BarFrame {
            anchors.fill: parent

            WorkspaceInfo {
                id: wsInfo
                anchors.left: parent.left
                anchors.leftMargin: 25
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -11
            }
            // click the tag name / logo to open the workspace switcher
            MouseArea {
                anchors.fill: wsInfo
                cursorShape: Qt.PointingHandCursor
                onClicked: switcher.toggle()
            }
            WorkspaceIndicator {
                anchors.left: parent.left
                anchors.leftMargin: 25
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: +20
            }
        }

        // where control-panel popups hang: the end of the ledge at y=30, i.e. the start of the
        // bar's bottom-right chamfer (x 1910); +1.5 puts the panel's line centre on that point
        Item {
            id: panelAnchor
            x: 1910 + 1.5
            y: 30
        }

        // the workspace switcher hangs from the left body's bottom edge (y 60) with its right edge
        // at the chamfer start (x 385); +1.5 on each is half the flyout's line
        Item {
            id: switcherAnchor
            x: 385 + 1.5
            y: 60 - 1.5
        }
        WorkspaceSwitcher {
            id: switcher
            target: switcherAnchor
        }

        // the resource flyout hangs from the lower bar's bottom edge (y 45), its right edge at the
        // step chamfer (x 1443.5); +1 on each is half the flyout's line so line centres land there
        Item {
            id: sysAnchor
            x: 1443.5 + 1.5
            y: 45 - 1.5
        }

        // right end: clipboard, wifi, sound, battery, control panel; the tray nests to their left
        ControlStrip {
            id: controls
            panelAnchor: panelAnchor
            anchors.right: parent.right
            anchors.rightMargin: 18
            anchors.top: parent.top
        }

        // may grow leftward only as far as the bar's y=30 ledge (x=1458 in BarFrame) + 12px
        TrayModule {
            anchors.right: controls.left
            anchors.rightMargin: controls.gap - controls.slant
            anchors.top: parent.top
            maxWidth: Math.max(60, controls.x + controls.slant - controls.gap - 1470)
        }

        MediaModule {
            height: 45
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: -145
            anchors.verticalCenter: parent.verticalCenter
            anchors.verticalCenterOffset: -5
        }

        Slot {
            x: 935
            Cava {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -10
            }
        }

        Slot {
            x: 1125
            ClockModule {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -6
            }
        }

        Slot {
            x: 633
            width: 140
            Screenshot {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -15
            }
        }

        Overview {
            x: 0
            y: 0
        }

        Slot {
            x: 1294
            width: 140
            SysMon {
                flyoutAnchor: sysAnchor
                anchors.centerIn: parent
                anchors.verticalCenterOffset: -8
            }
        }
    }
}
