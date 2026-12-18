import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import Quickshell.Services.Mpris
import Quickshell.Services.Pipewire
import qs.bar.notifications
import qs.components
import qs.services

// The control panel under the right-most bar button: power actions, quick toggles,
// sliders, a media strip and the notification history.
PopupWindow {
    id: root

    Component.onCompleted: {
        Modules.register("control", () => root.toggle());
        Modules.register("power", () => {
            if (root.visible && root.powerOpen) {
                root.visible = false;
                return;
            }
            root.visible = true;
            root.powerOpen = true;
        });
    }

    property Item target: null
    property real gap: -6
    // The window never resizes (that misrenders on some compositors): it is always wide enough
    // for the power grid and tall enough for the longest panel. Only the drawn frame grows and
    // shrinks, and the mask keeps the empty remainder click-through.
    readonly property real panelWidth: 380
    readonly property real gridGap: 10
    readonly property real designWidth: panelWidth + gridGap + 380
    readonly property real designHeight: 780

    property double closedAt: 0
    function toggle() {
        if (visible) {
            visible = false;
            return;
        }
        if (Date.now() - closedAt < 250)
            return;
        visible = true;
    }

    // ---- state ----
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property real volume: sink && sink.audio ? sink.audio.volume : 0
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real micVolume: source && source.audio ? source.audio.volume : 0
    readonly property bool muted: sink && sink.audio ? sink.audio.muted : false
    readonly property bool micMuted: source && source.audio ? source.audio.muted : false
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var player: pickPlayer()

    property string detail: ""          // open detail section: wifi | bluetooth | out | in
    property bool powerOpen: false
    property bool settingsOpen: false
    property bool keysOpen: false
    property bool nightOn: false
    property real brightness: 0
    property string host: ""
    property string uptime: ""

    function pickPlayer() {
        const list = Mpris.players.values;
        return list.find(p => p.playbackState === MprisPlaybackState.Playing) || list.find(p => p.trackTitle) || null;
    }

    readonly property bool airplane: !Wifi.radioOn && !(adapter && adapter.enabled)

    function toggleDetail(key) {
        root.detail = root.detail === key ? "" : key;
    }

    function toggleAirplane() {
        const on = root.airplane;
        Wifi.setRadio(on);
        if (adapter)
            adapter.enabled = on;
    }

    function setBrightness(v) {
        root.brightness = v;
        Quickshell.execDetached(["brightnessctl", "set", Math.max(1, Math.round(v * 100)) + "%"]);
    }

    function toggleNight() {
        root.nightOn = !root.nightOn;
        const on = "if command -v wlsunset >/dev/null; then setsid wlsunset -t 4000 -T 4000 -S 06:00 -s 18:00 >/dev/null 2>&1 & else setsid hyprsunset -t 4000 >/dev/null 2>&1 & fi";
        Quickshell.execDetached(["sh", "-c", root.nightOn ? on : "pkill -x wlsunset; pkill -x hyprsunset"]);
    }

    function refresh() {
        statusProc.running = true;
        brightnessProc.running = true;
    }

    visible: false
    color: "transparent"
    grabFocus: true
    mask: Region {
        item: frame

        Region {
            item: grid
        }
    }
    implicitWidth: scaled.width
    implicitHeight: scaled.height

    anchor.item: target
    anchor.edges: Edges.Bottom | Edges.Right
    anchor.gravity: Edges.Bottom | Edges.Left
    anchor.adjustment: PopupAdjustment.Slide
    anchor.margins.bottom: gap * Ui.scale

    onVisibleChanged: {
        Osd.setPanelOpen(visible);
        Popups.sync(root);
        if (visible) {
            refresh();
            Wifi.rescan();
            Notifs.markRead();
        } else {
            detail = "";
            powerOpen = false;
            settingsOpen = false;
            keysOpen = false;
            closedAt = Date.now();
        }
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    Process {
        id: statusProc
        command: ["sh", "-c", "echo \"$USER@$(hostname)\"; uptime -p | sed 's/^up //'; (pgrep -x wlsunset || pgrep -x hyprsunset) >/dev/null && echo on || echo off"]
        stdout: StdioCollector {
            onStreamFinished: {
                const l = text.trim().split("\n");
                root.host = l[0] || "";
                root.uptime = l[1] || "";
                root.nightOn = l[2] === "on";
            }
        }
    }

    Process {
        id: brightnessProc
        command: ["brightnessctl", "-m"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(",");
                root.brightness = f.length >= 4 ? parseInt(f[3]) / 100 : 0;
            }
        }
    }

    Process {
        id: caffeine
        command: ["systemd-inhibit", "--what=idle:sleep", "--who=CyberBar", "--why=Caffeine", "--mode=block", "sleep", "infinity"]
    }

    ScaledItem {
        id: scaled
        designWidth: root.designWidth
        designHeight: root.designHeight

        PowerGrid {
            id: grid
            y: outline.tabHeight
            open: root.powerOpen
            onDone: root.visible = false
        }

        Item {
            id: frame
            anchors.right: parent.right
            width: root.panelWidth
            height: Math.min(root.designHeight, 62 + body.implicitHeight + 40)
            focus: true

            Keys.onEscapePressed: root.visible = false
            Keys.onPressed: event => {
                if (root.powerOpen && grid.press(event.text))
                    event.accepted = true;
            }

            PanelFrame {
                id: outline
                anchors.fill: parent
            }

            GlitchFx {}

            // header tab: power menu and settings drawer, evenly spaced between the slants
            Row {
                readonly property real glyphWidth: 24
                readonly property real gap: (outline.tabInnerRight - outline.tabInnerLeft - 2 * glyphWidth) / 3

                x: outline.tabInnerLeft + gap
                y: (outline.tabHeight - height) / 2
                spacing: gap

                Repeater {
                    model: [
                        {
                            "glyph": 0xF0425,
                            "key": "power"
                        },
                        {
                            "glyph": 0xF0493,
                            "key": "settings"
                        }
                    ]

                    delegate: Text {
                        required property var modelData
                        readonly property bool open: modelData.key === "power" ? root.powerOpen : root.settingsOpen
                        width: 24
                        height: 24
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: String.fromCodePoint(modelData.glyph)
                        color: open || tabArea.containsMouse ? Theme.yellow : Theme.cyan
                        font.family: Theme.iconFont
                        font.pixelSize: 24

                        MouseArea {
                            id: tabArea
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                if (modelData.key === "power")
                                    root.powerOpen = !root.powerOpen;
                                else
                                    root.settingsOpen = !root.settingsOpen;
                            }
                        }
                    }
                }
            }

            ColumnLayout {
                id: body
                x: 22
                y: 62
                width: root.panelWidth - 44
                height: frame.height - 62 - 40
                spacing: 12

                // ---- settings drawer (gear) ----
                ColumnLayout {
                    Layout.fillWidth: true
                    visible: root.settingsOpen
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true

                        Text {
                            text: root.host
                            color: Theme.yellow
                            font.family: Theme.font
                            font.pixelSize: 13
                            font.bold: true
                        }
                        Item {
                            Layout.fillWidth: true
                        }
                        Text {
                            text: root.uptime !== "" ? "UP " + root.uptime : ""
                            color: Theme.dim
                            font.family: Theme.font
                            font.pixelSize: 10
                        }
                    }

                    ProfileRow {
                        Layout.fillWidth: true
                    }

                    PanelRow {
                        Layout.fillWidth: true
                        icon: String.fromCodePoint(0xF0B71)
                        text: "Auto-hide bar"
                        detail: Settings.autoHide ? "ON" : "OFF"
                        marked: Settings.autoHide
                        onClicked: Settings.autoHide = !Settings.autoHide
                    }

                    PanelRow {
                        Layout.fillWidth: true
                        icon: String.fromCodePoint(0xF035C)
                        text: "Menu layout"
                        detail: Settings.menuSidebar ? "SIDEBAR" : "CENTRED"
                        marked: Settings.menuSidebar
                        onClicked: Settings.menuSidebar = !Settings.menuSidebar
                    }

                    PanelRow {
                        Layout.fillWidth: true
                        icon: String.fromCodePoint(0xF030C)
                        text: "Keyboard shortcuts"
                        detail: root.keysOpen ? "HIDE" : "EDIT"
                        marked: root.keysOpen
                        onClicked: root.keysOpen = !root.keysOpen
                    }

                    Flickable {
                        Layout.fillWidth: true
                        Layout.preferredHeight: Math.min(236, keyList.implicitHeight)
                        visible: root.keysOpen
                        contentHeight: keyList.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: keyList
                            width: parent.width
                            spacing: 2

                            Repeater {
                                model: Modules.defs

                                delegate: KeybindRow {
                                    required property var modelData
                                    width: keyList.width
                                    label: modelData.label
                                    combo: Modules.combo(modelData.id)
                                    onReleased: frame.forceActiveFocus()
                                    onPicked: c => {
                                        Settings.setBind(modelData.id, c);
                                        Modules.changed();
                                    }
                                }
                            }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        visible: root.keysOpen
                        wrapMode: Text.WordWrap
                        text: "Written to config/binds.hypr.conf and config/binds.mango.conf in the shell folder; include the one for your compositor once."
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 10
                    }

                    MediaStrip {
                        Layout.fillWidth: true
                        player: root.player
                    }
                }

                // ---- quick toggles ----
                GridLayout {
                    Layout.fillWidth: true
                    columns: 3
                    columnSpacing: 8
                    rowSpacing: 8

                    ToggleTile {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        icon: Wifi.radioOn ? "󰖩" : "󰖪"
                        label: Wifi.connected ? Wifi.activeSsid : "Wi-Fi"
                        status: Wifi.radioOn ? "ON" : "OFF"
                        on: Wifi.radioOn
                        expandable: true
                        expanded: root.detail === "wifi"
                        onClicked: Wifi.setRadio(!Wifi.radioOn)
                        onExpandClicked: root.toggleDetail("wifi")
                    }
                    ToggleTile {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        icon: root.adapter && root.adapter.enabled ? "󰂯" : "󰂲"
                        label: "Bluetooth"
                        status: root.adapter && root.adapter.enabled ? "ON" : "OFF"
                        on: !!root.adapter && root.adapter.enabled
                        available: !!root.adapter
                        expandable: true
                        expanded: root.detail === "bluetooth"
                        onClicked: root.adapter.enabled = !root.adapter.enabled
                        onExpandClicked: root.toggleDetail("bluetooth")
                    }
                    ToggleTile {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        icon: Notifs.dnd ? "󰂛" : "󰂚"
                        label: "Do not disturb"
                        status: Notifs.dnd ? "ON" : "OFF"
                        on: Notifs.dnd
                        onClicked: Notifs.setDnd(!Notifs.dnd)
                    }
                    ToggleTile {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        icon: "󰖔"
                        label: "Night light"
                        status: root.nightOn ? "ON" : "OFF"
                        on: root.nightOn
                        onClicked: root.toggleNight()
                    }
                    ToggleTile {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        icon: "󰅶"
                        label: "Caffeine"
                        status: caffeine.running ? "ON" : "OFF"
                        on: caffeine.running
                        onClicked: caffeine.running = !caffeine.running
                    }
                    ToggleTile {
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        icon: String.fromCodePoint(0xF001D)
                        label: "Airplane mode"
                        status: root.airplane ? "ON" : "OFF"
                        on: root.airplane
                        onClicked: root.toggleAirplane()
                    }
                }

                // ---- wifi / bluetooth detail ----
                Reveal {
                    open: root.detail === "wifi"
                    WifiSection {
                        Layout.fillWidth: true
                    }
                }
                Reveal {
                    open: root.detail === "bluetooth"
                    BluetoothSection {
                        Layout.fillWidth: true
                    }
                }

                // ---- sliders: glyph = mute, chevron / right-click = device list ----
                PanelSlider {
                    Layout.fillWidth: true
                    icon: String.fromCodePoint(root.muted ? 0xF075F : (root.volume < 0.5 ? 0xF0580 : 0xF057E))
                    value: root.volume
                    dimmed: root.muted
                    expandable: true
                    expanded: root.detail === "out"
                    onMoved: v => {
                        if (!root.sink || !root.sink.audio)
                            return;
                        root.sink.audio.muted = false;
                        root.sink.audio.volume = v;
                    }
                    onIconClicked: if (root.sink && root.sink.audio)
                        root.sink.audio.muted = !root.sink.audio.muted
                    onWheeled: v => Osd.show("volume", v, false)
                    onExpandClicked: root.toggleDetail("out")
                }
                Reveal {
                    open: root.detail === "out"
                    DeviceList {
                        Layout.fillWidth: true
                        output: true
                    }
                }

                PanelSlider {
                    Layout.fillWidth: true
                    icon: String.fromCodePoint(root.micMuted ? 0xF036D : 0xF036C)
                    value: root.micVolume
                    dimmed: root.micMuted
                    expandable: true
                    expanded: root.detail === "in"
                    onMoved: v => {
                        if (!root.source || !root.source.audio)
                            return;
                        root.source.audio.muted = false;
                        root.source.audio.volume = v;
                    }
                    onIconClicked: if (root.source && root.source.audio)
                        root.source.audio.muted = !root.source.audio.muted
                    onWheeled: v => Osd.show("mic", v, false)
                    onExpandClicked: root.toggleDetail("in")
                }
                Reveal {
                    open: root.detail === "in"
                    DeviceList {
                        Layout.fillWidth: true
                        output: false
                    }
                }

                PanelSlider {
                    Layout.fillWidth: true
                    icon: String.fromCodePoint(0xF00E0)
                    value: root.brightness
                    onMoved: v => root.setBrightness(v)
                    onWheeled: v => Osd.show("brightness", v, false)
                    onIconClicked: root.setBrightness(root.brightness > 0.5 ? 0.1 : 1)
                }

                // ---- notifications ----
                RowLayout {
                    Layout.fillWidth: true

                    Decode {
                        value: "NOTIFICATIONS"
                        color: Theme.text
                        font.family: Theme.font
                        font.pixelSize: 12
                        font.letterSpacing: 1
                    }
                    Text {
                        text: Notifs.history.length > 0 ? "[" + Notifs.history.length + "]" : ""
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 12
                    }
                    Item {
                        Layout.fillWidth: true
                    }
                    Item {
                        implicitWidth: clearRow.implicitWidth
                        implicitHeight: clearRow.implicitHeight

                        Row {
                            id: clearRow
                            spacing: 5

                            Text {
                                text: String.fromCodePoint(0xF015A)
                                color: clearArea.containsMouse ? Theme.yellow : Theme.magenta
                                font.family: Theme.iconFont
                                font.pixelSize: 14
                            }
                            Decode {
                                value: "CLEAR"
                                color: clearArea.containsMouse ? Theme.yellow : Theme.text
                                font.family: Theme.font
                                font.pixelSize: 12
                            }
                        }

                        MouseArea {
                            id: clearArea
                            anchors.fill: parent
                            anchors.margins: -4
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: Notifs.clear()
                        }
                    }
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 0
                    Layout.preferredHeight: Notifs.history.length === 0 ? 44 : list.contentHeight
                    model: Notifs.history
                    spacing: 8
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: NotificationCard {
                        required property var modelData
                        required property int index
                        width: list.width
                        flip: index % 2 === 1
                        compact: true
                        app: modelData.app
                        icon: modelData.icon
                        entry: modelData.entry || ""
                        summary: modelData.summary
                        body: modelData.body
                        urgency: modelData.urgency
                        time: modelData.time
                        onCloseClicked: Notifs.remove(modelData.uid)
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: Notifs.history.length === 0
                        text: Notifs.dnd ? "Do not disturb is on" : "No notifications"
                        color: Theme.dim
                        font.family: Theme.font
                        font.pixelSize: 12
                    }
                }
            }
        }
    }
}
