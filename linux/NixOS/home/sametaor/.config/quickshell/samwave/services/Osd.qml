pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire

// What the on-screen popup shows, and the watchers that trigger it: output volume, microphone,
// backlight, the lock keys, workspace changes and the playing track. Hotkeys change those behind the shell's back, so they are watched
// (pipewire for audio, sysfs for backlight and keyboard LEDs).
Singleton {
    id: root

    // one slot per kind: an event of a kind updates its card, cards of different kinds sit side by side
    // volume and brightness live in the bar (BarSliders); these are the popup cards
    readonly property var order: ["mic", "caps", "num", "scroll", "tag", "media"]
    readonly property var byKind: ({
            "volume": sVolume,
            "mic": sMic,
            "brightness": sBrightness,
            "caps": sCaps,
            "num": sNum,
            "scroll": sScroll,
            "tag": sTag,
            "media": sMedia
        })
    readonly property bool railShown: sVolume.shown || sBrightness.shown
    readonly property bool anyShown: sMic.shown || sCaps.shown || sNum.shown || sScroll.shown || sTag.shown || sMedia.shown

    OsdSlot {
        id: sVolume
        title: "Volume"
    }
    OsdSlot {
        id: sMic
        title: "Microphone"
    }
    OsdSlot {
        id: sBrightness
        title: "Brightness"
    }
    OsdSlot {
        id: sCaps
        title: "Caps Lock"
        mode: "toggle"
    }
    OsdSlot {
        id: sNum
        title: "Num Lock"
        mode: "toggle"
    }
    OsdSlot {
        id: sTag
        mode: "tag"
    }
    OsdSlot {
        id: sMedia
        mode: "media"
    }
    OsdSlot {
        id: sScroll
        title: "Scroll Lock"
        mode: "toggle"
    }

    // value 0..1 for the sliders; for the lock keys `on` is passed as the value (1 / 0)
    function show(kind, value, dim) {
        const slot = byKind[kind];
        if (!slot)
            return;
        const lock = kind === "caps" || kind === "num" || kind === "scroll";
        slot.value = Math.max(0, Math.min(1, value));
        slot.dim = !!dim && !lock;
        slot.on = value > 0;
        slot.text = lock ? (value > 0 ? "ON" : "OFF") : (dim ? "MUTE" : String(Math.round(slot.value * 100)));
        slot.shown = true;
        slot.hide.restart();
    }

    // the bar sliders write through these
    function setVolume(v) {
        if (!sink || !sink.audio)
            return;
        v = Math.max(0, Math.min(1, v));
        if (sink.audio.muted && v > 0)
            sink.audio.muted = false;
        sink.audio.volume = v;
        show("volume", v, false);
    }

    function setBrightness(v) {
        v = Math.max(0.01, Math.min(1, v));
        Quickshell.execDetached(["brightnessctl", "set", Math.round(v * 100) + "%"]);
        show("brightness", v, false);
    }

    // ---- workspace / tag ----

    Connections {
        target: Compositor
        function onActiveIdChanged() {
            if (!root.primed)
                return;
            const n = (Compositor.activeId - 1) % Compositor.count + 1;
            sTag.title = Compositor.workspaceLabel + " " + n;
            sTag.value = n;
            sTag.count = Compositor.count;
            sTag.shown = true;
            sTag.hide.restart();
        }
    }

    // ---- now playing ----

    readonly property var player: {
        const list = Mpris.players.values;
        return list.find(p => p.isPlaying) || list.find(p => p.trackTitle) || null;
    }

    property bool mediaQuiet: true
    Timer {
        id: mediaQuietTimer
        running: true
        interval: 900
        onTriggered: root.mediaQuiet = false
    }
    onPlayerChanged: {
        mediaQuiet = true;
        mediaQuietTimer.restart();
    }

    // title, artist and state arrive one after another: wait for them to settle
    Timer {
        id: mediaDebounce
        interval: 250
        onTriggered: {
            const p = root.player;
            if (!p || !root.primed || root.mediaQuiet)
                return;
            sMedia.title = p.trackTitle || "Unknown track";
            sMedia.text = p.trackArtist || "";
            sMedia.on = p.isPlaying;
            sMedia.shown = true;
            sMedia.hide.restart();
        }
    }

    Connections {
        target: root.player
        ignoreUnknownSignals: true
        function onTrackTitleChanged() {
            mediaDebounce.restart();
        }
        function onIsPlayingChanged() {
            mediaDebounce.restart();
        }
    }

    // the control panel has its own sliders on screen: only scrolling over them pops the OSD up
    property bool panelOpen: false

    // closing is delayed a little so the last slider change does not pop up after the panel is gone
    function setPanelOpen(open) {
        if (open) {
            panelClose.stop();
            panelOpen = true;
        } else {
            panelClose.restart();
        }
    }

    Timer {
        id: panelClose
        interval: 600
        onTriggered: root.panelOpen = false
    }

    // nothing pops up for what the shell finds on startup
    property bool primed: false
    Timer {
        running: true
        interval: 2500
        onTriggered: root.primed = true
    }

    // ---- audio ----

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    // a freshly bound device reports its values once; ignore that
    property bool quiet: true
    Timer {
        id: quietTimer
        running: true
        interval: 700
        onTriggered: root.quiet = false
    }
    onSinkChanged: {
        quiet = true;
        quietTimer.restart();
    }
    onSourceChanged: {
        quiet = true;
        quietTimer.restart();
    }

    readonly property bool live: primed && !quiet

    Connections {
        target: root.sink && root.sink.audio ? root.sink.audio : null
        ignoreUnknownSignals: true
        function onVolumeChanged() {
            if (root.live && !root.panelOpen)
                root.show("volume", root.sink.audio.volume, root.sink.audio.muted);
        }
        function onMutedChanged() {
            if (root.live && !root.panelOpen)
                root.show("volume", root.sink.audio.volume, root.sink.audio.muted);
        }
    }

    Connections {
        target: root.source && root.source.audio ? root.source.audio : null
        ignoreUnknownSignals: true
        function onVolumeChanged() {
            if (root.live && !root.panelOpen)
                root.show("mic", root.source.audio.volume, root.source.audio.muted);
        }
        function onMutedChanged() {
            if (root.live && !root.panelOpen)
                root.show("mic", root.source.audio.volume, root.source.audio.muted);
        }
    }

    // ---- backlight ----

    property string blDir: ""
    property real blMax: 0
    property real blLast: -1

    Process {
        running: true
        command: ["sh", "-c", "for d in /sys/class/backlight/*; do [ -e \"$d/brightness\" ] && echo \"$d\" && break; done"]
        stdout: StdioCollector {
            onStreamFinished: root.blDir = text.trim()
        }
    }

    FileView {
        id: blMaxFile
        path: root.blDir === "" ? "" : root.blDir + "/max_brightness"
        onLoaded: root.blMax = parseInt(text())
    }

    FileView {
        id: blFile
        path: root.blDir === "" ? "" : root.blDir + "/brightness"
        onLoaded: {
            const v = parseInt(text());
            if (root.blMax <= 0 || isNaN(v))
                return;
            if (root.blLast >= 0 && v !== root.blLast && root.primed && !root.panelOpen && !sBrightness.hold)
                root.show("brightness", v / root.blMax, false);
            root.blLast = v;
        }
    }

    // ---- lock keys (keyboard LEDs) ----

    property var ledPaths: []
    property var lockState: ({})

    Process {
        running: true
        command: ["sh", "-c", "for k in capslock numlock scrolllock; do for f in /sys/class/leds/*::$k/brightness; do [ -e \"$f\" ] && echo \"$k $f\"; done; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const kinds = {
                    "capslock": "caps",
                    "numlock": "num",
                    "scrolllock": "scroll"
                };
                root.ledPaths = text.trim().split("\n").filter(l => l !== "").map(l => {
                    const p = l.split(" ");
                    return {
                        "kind": kinds[p[0]],
                        "path": p[1]
                    };
                });
            }
        }
    }

    function updateLocks() {
        const now = {};
        for (let i = 0; i < leds.count; i++) {
            const led = leds.objectAt(i);
            if (led && led.known)
                now[led.kind] = (now[led.kind] || false) || led.on;
        }
        for (const k in now) {
            const was = lockState[k];
            if (was !== undefined && was !== now[k] && primed)
                show(k, now[k] ? 1 : 0, false);
        }
        lockState = now;
    }

    Instantiator {
        id: leds
        model: root.ledPaths

        delegate: FileView {
            required property var modelData
            property string kind: modelData.kind
            property bool on: false
            property bool known: false

            path: modelData.path
            onLoaded: {
                on = parseInt(text()) > 0;
                known = true;
                root.updateLocks();
            }
        }
    }

    Timer {
        interval: 250
        repeat: true
        running: root.ledPaths.length > 0 || root.blDir !== ""
        onTriggered: {
            for (let i = 0; i < leds.count; i++)
                leds.objectAt(i).reload();
            if (root.blDir !== "")
                blFile.reload();
        }
    }

    IpcHandler {
        target: "osd"

        // qs -c samwave ipc call osd show volume 0.5
        function show(kind: string, value: real): void {
            root.show(kind, value, false);
        }
    }
}
