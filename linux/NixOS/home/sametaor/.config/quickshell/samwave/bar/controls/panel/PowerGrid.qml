import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.components
import qs.services

// The nine power actions, opened to the left of the panel from the header's power glyph.
// Letter keys trigger the matching tile; destructive tiles need a second press within 3 s.
Item {
    id: root

    property bool open: false
    property string armed: ""

    signal done

    readonly property real tileWidth: 112
    readonly property real tileHeight: 84
    readonly property real pad: 14

    function sh(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    readonly property var actions: [
        {
            "letter": "R",
            "label": "Reboot",
            "glyph": 0xF0709,
            "confirm": true,
            "run": () => sh("systemctl reboot")
        },
        {
            "letter": "X",
            "label": "Log out",
            "glyph": 0xF0343,
            "confirm": true,
            "run": () => Compositor.logout()
        },
        {
            "letter": "P",
            "label": "Power off",
            "glyph": 0xF0425,
            "confirm": true,
            "run": () => sh("systemctl poweroff")
        },
        {
            "letter": "L",
            "label": "Lock",
            "glyph": 0xF033E,
            "run": () => sh("loginctl lock-session")
        },
        {
            "letter": "S",
            "label": "Suspend",
            "glyph": 0xF04B2,
            "run": () => sh("systemctl suspend")
        },
        {
            "letter": "D",
            "label": "Restart bar",
            "glyph": 0xF0450,
            "run": () => Quickshell.reload(true)
        },
        {
            "letter": "U",
            "label": "Switch user",
            "glyph": 0xF0019,
            "run": () => sh("dm-tool switch-to-greeter || loginctl lock-session")
        },
        {
            "letter": "H",
            "label": "Hibernate",
            "glyph": 0xF0717,
            "confirm": true,
            "run": () => sh("systemctl hibernate")
        },
        {
            "letter": "B",
            "label": "Soft reboot",
            "glyph": 0xF006A,
            "confirm": true,
            "run": () => sh("systemctl soft-reboot")
        }
    ]

    function trigger(a) {
        if (a.confirm && root.armed !== a.letter) {
            root.armed = a.letter;
            disarm.restart();
            return;
        }
        root.armed = "";
        a.run();
        root.done();
    }

    // returns true when the key belonged to a tile
    function press(text) {
        const a = actions.find(x => x.letter === text.toUpperCase());
        if (!a)
            return false;
        trigger(a);
        return true;
    }

    onOpenChanged: armed = ""

    visible: open
    width: open ? 3 * tileWidth + 2 * 8 + 2 * pad : 0
    height: open ? 3 * tileHeight + 2 * 8 + 2 * pad + 22 : 0

    Timer {
        id: disarm
        interval: 3000
        onTriggered: root.armed = ""
    }

    ChamferBox {
        anchors.fill: parent
        cutTL: 24
        cutBR: 24
        fillColor: Theme.panelFill
        lineColor: Theme.cyan
        lineWidth: 3
    }

    GridLayout {
        x: root.pad
        y: root.pad
        columns: 3
        columnSpacing: 8
        rowSpacing: 8

        Repeater {
            model: root.actions

            delegate: Item {
                id: tile
                required property var modelData
                readonly property bool armed: root.armed === modelData.letter
                readonly property color tint: armed ? Theme.magenta : (area.containsMouse ? Theme.yellow : Theme.cyan)

                implicitWidth: root.tileWidth
                implicitHeight: root.tileHeight

                ChamferBox {
                    anchors.fill: parent
                    cutTR: 10
                    cutBL: 10
                    fillColor: tile.armed ? "#26f809c9" : (area.containsMouse ? Theme.hoverFill : Theme.tileFill)
                    lineColor: tile.tint
                }

                Text {
                    x: 8
                    y: 6
                    text: tile.modelData.letter
                    color: tile.tint
                    font.family: Theme.font
                    font.pixelSize: 11
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 12
                    text: String.fromCodePoint(tile.modelData.glyph)
                    color: tile.tint
                    font.family: Theme.iconFont
                    font.pixelSize: 30
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 9
                    text: tile.armed ? "Confirm?" : tile.modelData.label
                    color: tile.armed ? Theme.magenta : Theme.text
                    font.family: Theme.font
                    font.pixelSize: 12
                }

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.trigger(tile.modelData)
                }
            }
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 10
        text: "Press again to confirm"
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 10
    }
}
