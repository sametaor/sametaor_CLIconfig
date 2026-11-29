import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Pipewire
import qs.services

// Audio devices to pick from: outputs when `output`, otherwise inputs.
ColumnLayout {
    id: root

    property bool output: true

    readonly property var current: output ? Pipewire.defaultAudioSink : Pipewire.defaultAudioSource
    readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio && n.isSink === root.output && !n.isStream)

    spacing: 4

    PwObjectTracker {
        objects: Pipewire.nodes.values
    }

    Repeater {
        model: root.nodes

        delegate: PanelRow {
            required property var modelData
            Layout.fillWidth: true
            text: modelData.description || modelData.nickname || modelData.name
            marked: modelData === root.current
            onClicked: {
                if (root.output)
                    Pipewire.preferredDefaultAudioSink = modelData;
                else
                    Pipewire.preferredDefaultAudioSource = modelData;
            }
        }
    }

    PanelRow {
        visible: root.nodes.length === 0
        Layout.fillWidth: true
        clickable: false
        text: "No devices"
    }
}
