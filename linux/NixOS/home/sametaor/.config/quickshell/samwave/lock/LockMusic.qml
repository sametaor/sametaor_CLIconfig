import QtQuick
import Quickshell.Services.Mpris
import qs.components
import qs.services

// Now-playing module; hidden when nothing is playing or paused
Module {
    id: root

    readonly property var player: pick()
    readonly property bool active: !!player && !!player.trackTitle && player.playbackState !== MprisPlaybackState.Stopped
    readonly property bool playing: !!player && player.playbackState === MprisPlaybackState.Playing

    property real pos: 0
    property real cut: 22

    function pick() {
        const list = Mpris.players.values;
        if (!list || list.length === 0)
            return null;
        return list.find(p => p.playbackState === MprisPlaybackState.Playing) || list.find(p => p.trackTitle) || list[0];
    }

    function fmt(sec) {
        if (!isFinite(sec) || sec < 0)
            return "--:--";
        const s = Math.floor(sec);
        return Math.floor(s / 60) + ":" + (s % 60 < 10 ? "0" : "") + (s % 60);
    }

    visible: active
    headerHeight: 40
    title: "MUSIC"
    cutTL: cut
    cutBR: cut

    // MprisPlayer.position doesn't update by itself
    Timer {
        interval: 1000
        running: root.visible && root.playing
        repeat: true
        triggeredOnStart: true
        onTriggered: root.pos = root.player.position
    }

    Connections {
        target: root

        function onPlayerChanged() {
            root.pos = root.player ? root.player.position : 0;
        }
    }

    ChamferBox {
        x: 18
        y: 14
        width: 84
        height: 84
        cutTL: 14
        cutBR: 14
        lineWidth: 2
        lineColor: Theme.cyan
        fillColor: "transparent"

        Image {
            anchors.fill: parent
            anchors.margins: 6
            source: root.player ? root.player.trackArtUrl : ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
        }
    }

    Column {
        x: 116
        y: 12
        width: parent.width - x - 18
        spacing: 2

        Text {
            width: parent.width
            text: root.player ? root.player.trackTitle : ""
            color: Theme.text
            font.family: Theme.font
            font.pixelSize: 19
            font.bold: true
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: root.player ? root.player.trackArtist : ""
            color: Theme.cyan
            font.family: Theme.font
            font.pixelSize: 16
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: root.player ? root.player.trackAlbum : ""
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 15
            elide: Text.ElideRight
        }
        Text {
            text: root.player ? root.fmt(root.pos) + (root.player.lengthSupported ? " / " + root.fmt(root.player.length) : "") : ""
            color: Theme.dim
            font.family: Theme.font
            font.pixelSize: 15
        }
    }

    MeterBar {
        x: 18
        y: 112
        width: parent.width - 36
        value: root.player && root.player.lengthSupported && root.player.length > 0 ? root.pos / root.player.length : 0
    }

    Row {
        x: (parent.width - width) / 2
        y: 144
        spacing: 26

        Repeater {
            model: [
                {
                    "glyph": 0xF04AE,
                    "enabled": () => root.player && root.player.canGoPrevious,
                    "run": () => root.player.previous()
                },
                {
                    "glyph": 0xF040A,
                    "enabled": () => root.player && root.player.canTogglePlaying,
                    "run": () => root.player.togglePlaying()
                },
                {
                    "glyph": 0xF04AD,
                    "enabled": () => root.player && root.player.canGoNext,
                    "run": () => root.player.next()
                }
            ]

            Text {
                required property var modelData
                readonly property bool isPlay: modelData.glyph === 0xF040A

                text: String.fromCodePoint(isPlay && root.playing ? 0xF03E4 : modelData.glyph)
                color: area.containsMouse ? Theme.yellow : Theme.magenta
                font.family: Theme.iconFont
                font.pixelSize: 34

                MouseArea {
                    id: area
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (parent.modelData.enabled()) parent.modelData.run()
                }
            }
        }
    }
}
