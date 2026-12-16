import QtQuick
import Quickshell
import Quickshell.Services.Mpris
import qs.components
import qs.services

// The "Song - Artist" box in the bar. Click it to open the media flyout
// (MediaFlyout.qml / MediaCard.qml); middle-click toggles play/pause.
// Track info now comes straight from MPRIS (same source as the flyout and the
// Cava module) instead of a `playerctl -F` process, so it updates instantly and
// the bar and the flyout can never disagree about which player is showing.
Item {
    id: root

    // Explicitly define the physical size so QML never collapses it
    width: 150
    height: 24

    // ---- which player to show ----
    // The one you picked in the flyout (while it still exists), else whichever
    // is playing, else the first one that has a track.
    property var manualPlayer: null
    readonly property var players: Mpris.players.values
    readonly property var player: pick()

    function pick() {
        const list = root.players;
        if (!list || list.length === 0)
            return null;
        if (root.manualPlayer && list.indexOf(root.manualPlayer) !== -1)
            return root.manualPlayer;
        for (let i = 0; i < list.length; i++) {
            if (list[i].playbackState === MprisPlaybackState.Playing)
                return list[i];
        }
        for (let j = 0; j < list.length; j++) {
            if (list[j].trackTitle)
                return list[j];
        }
        return list[0];
    }

    function cyclePlayer() {
        const list = root.players;
        if (!list || list.length < 2)
            return;
        root.manualPlayer = list[(list.indexOf(root.player) + 1) % list.length];
    }

    readonly property string trackInfo: {
        const p = root.player;
        if (!p || !p.trackTitle)
            return "Standby";
        return p.trackArtist ? p.trackTitle + " - " + p.trackArtist : p.trackTitle;
    }

    readonly property bool standby: !root.player || !root.player.trackTitle
    readonly property bool open: flyout.visible
    readonly property bool playing: !!root.player && root.player.playbackState === MprisPlaybackState.Playing

    // the title only scrolls while playing or hovered, otherwise it rests at the start
    readonly property bool scrolling: root.playing || hover.hovered

    HoverHandler {
        id: hover
    }

    // ---- scrolling title ----
    Item {
        anchors.fill: parent
        clip: true

        Text {
            id: scrollingText
            text: root.trackInfo
            color: root.open ? "#FEF709" : Theme.cyan
            font.family: Theme.lcdFont
            font.pixelSize: 22
            anchors.verticalCenter: parent.verticalCenter

            // resting position: left-aligned, or centred while on standby
            readonly property real restX: root.standby ? Math.max(0, (parent.width - implicitWidth) / 2) : 0
            x: restX

            function restartMarquee() {
                x = restX; // snap back when the song changes
                if (root.scrolling && implicitWidth > parent.width) {
                    marqueeAnim.restart();
                } else {
                    marqueeAnim.stop();
                }
            }
            onTextChanged: restartMarquee()
            onRestXChanged: restartMarquee()
            Connections {
                target: root
                function onScrollingChanged() {
                    scrollingText.restartMarquee();
                }
            }
            // fonts can load after the first layout; recheck when the width settles
            onImplicitWidthChanged: restartMarquee()
            Component.onCompleted: restartMarquee()

            SequentialAnimation {
                id: marqueeAnim
                loops: Animation.Infinite

                // 1. Pause at the beginning
                PauseAnimation {
                    duration: 2000
                }

                // 2. Scroll to the left
                NumberAnimation {
                    target: scrollingText
                    property: "x"
                    from: 0
                    to: Math.min(0, scrollingText.parent.width - scrollingText.implicitWidth - 20)
                    duration: Math.max(1000, (scrollingText.implicitWidth - scrollingText.parent.width) * 40)
                }

                // 3. Pause at the end
                PauseAnimation {
                    duration: 2000
                }

                // 4. Smoothly scroll back to the right (original position)
                NumberAnimation {
                    target: scrollingText
                    property: "x"
                    to: scrollingText.restX
                    // Uses the exact same duration formula for a consistent scroll speed
                    duration: Math.max(1000, (scrollingText.implicitWidth - scrollingText.parent.width) * 40)
                    easing.type: Easing.InOutQuad // Adds a slight deceleration as it reaches home
                }
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        cursorShape: Qt.PointingHandCursor
        onClicked: mouse => {
            if (mouse.button === Qt.MiddleButton) {
                if (root.player && root.player.canTogglePlaying)
                    root.player.togglePlaying();
            } else {
                flyout.toggle();
            }
        }
    }

    MediaFlyout {
        id: flyout
        target: root
        player: root.player
        players: root.players
        onCyclePlayer: root.cyclePlayer()
    }

    GlitchFx {}
}
