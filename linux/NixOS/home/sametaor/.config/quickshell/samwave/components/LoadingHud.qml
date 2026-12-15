import QtQuick
import qs.services

// The loader: scrolling hex dump on the left, the striped sun in the middle, "NOW LOADING_" on the right.
Item {
    id: root

    property bool running: true

    implicitWidth: 380
    implicitHeight: 52

    function hexLines() {
        let lines = [];
        for (let i = 0; i < 8; i++) {
            let l = "0x" + (0x4F20 + i).toString(16).toUpperCase();
            for (let j = 0; j < 3; j++)
                l += " " + ("0" + Math.floor(Math.random() * 256).toString(16).toUpperCase()).slice(-2);
            lines.push(l);
        }
        return lines.join("\n");
    }

    Item {
        x: 0
        width: 120
        height: root.height
        clip: true

        Column {
            id: dump
            NumberAnimation on y {
                from: 0
                to: -dump.height / 2
                duration: 3000
                loops: Animation.Infinite
                running: root.running && root.visible
            }
            Repeater {
                model: 2
                Text {
                    text: root.hexLines()
                    color: Qt.alpha(Theme.cyan, 0.7)
                    font.family: Theme.ttyFont
                    font.pixelSize: 11
                    lineHeight: 13
                    lineHeightMode: Text.FixedHeight
                }
            }
        }
    }

    SunLoader {
        anchors.centerIn: parent
        running: root.running
    }

    Row {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        Decode {
            value: "NOW LOADING"
            resync: false
            color: Theme.magenta
            font.family: Theme.ttyFont
            font.pixelSize: 14
            font.letterSpacing: 1

            Timer {
                interval: 3500
                repeat: true
                running: root.running && root.visible
                onTriggered: parent.decode()
            }
        }
        Text {
            id: cursor
            text: "_"
            color: Theme.magenta
            font.family: Theme.ttyFont
            font.pixelSize: 14
            SequentialAnimation on opacity {
                loops: Animation.Infinite
                running: root.running && root.visible
                PropertyAnimation {
                    to: 0
                    duration: 1
                }
                PauseAnimation {
                    duration: 450
                }
                PropertyAnimation {
                    to: 1
                    duration: 1
                }
                PauseAnimation {
                    duration: 450
                }
            }
        }
    }
}
