import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.services

// Volume detail: output volume, microphone mute and the output device list.
ColumnLayout {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)

    spacing: 6

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }

    PanelSlider {
        Layout.fillWidth: true
        icon: String.fromCodePoint(root.sink && root.sink.audio && root.sink.audio.muted ? 0xF075F : 0xF057E)
        value: root.sink && root.sink.audio ? root.sink.audio.volume : 0
        dimmed: !!root.sink && !!root.sink.audio && root.sink.audio.muted
        onMoved: v => {
            if (!root.sink || !root.sink.audio)
                return;
            root.sink.audio.muted = false;
            root.sink.audio.volume = v;
        }
        onIconClicked: if (root.sink && root.sink.audio)
            root.sink.audio.muted = !root.sink.audio.muted
    }

    PanelRow {
        Layout.fillWidth: true
        icon: String.fromCodePoint(root.source && root.source.audio && root.source.audio.muted ? 0xF036D : 0xF036C)
        text: "Microphone"
        detail: root.source && root.source.audio && root.source.audio.muted ? "MUTED" : "LIVE"
        marked: !!root.source && !!root.source.audio && !root.source.audio.muted
        enabled: !!root.source
        onClicked: root.source.audio.muted = !root.source.audio.muted
    }

    Repeater {
        model: root.sinks

        delegate: PanelRow {
            required property var modelData
            Layout.fillWidth: true
            text: modelData.description || modelData.nickname || modelData.name
            marked: modelData === root.sink
            onClicked: Pipewire.preferredDefaultAudioSink = modelData
        }
    }
}
