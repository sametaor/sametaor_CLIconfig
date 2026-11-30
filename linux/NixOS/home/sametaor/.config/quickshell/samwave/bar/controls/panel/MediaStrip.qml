import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import qs.services

// Now playing: title, artist and previous / play-pause / next.
Rectangle {
    id: root

    property var player: null

    visible: !!player
    implicitHeight: 40
    color: Theme.tileFill
    border.width: 1
    border.color: Theme.cyan

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 6
        spacing: 6

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Text {
                Layout.fillWidth: true
                text: root.player ? root.player.trackTitle : ""
                color: Theme.cyan
                font.family: Theme.font
                font.pixelSize: 12
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                text: root.player ? root.player.trackArtist : ""
                color: Theme.dim
                font.family: Theme.font
                font.pixelSize: 10
                elide: Text.ElideRight
            }
        }

        Repeater {
            model: [
                {
                    "glyph": 0xF04AE,
                    "act": "previous"
                },
                {
                    "glyph": 0xF040A,
                    "act": "toggle"
                },
                {
                    "glyph": 0xF04AD,
                    "act": "next"
                }
            ]

            delegate: Text {
                required property var modelData
                readonly property bool playing: !!root.player && root.player.playbackState === MprisPlaybackState.Playing
                text: String.fromCodePoint(modelData.act === "toggle" && playing ? 0xF03E4 : modelData.glyph)
                color: mediaArea.containsMouse ? Theme.yellow : Theme.cyan
                font.family: Theme.iconFont
                font.pixelSize: 18

                MouseArea {
                    id: mediaArea
                    anchors.fill: parent
                    anchors.margins: -3
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const p = root.player;
                        if (!p)
                            return;
                        if (modelData.act === "previous")
                            p.previous();
                        else if (modelData.act === "next")
                            p.next();
                        else
                            p.togglePlaying();
                    }
                }
            }
        }
    }
}
