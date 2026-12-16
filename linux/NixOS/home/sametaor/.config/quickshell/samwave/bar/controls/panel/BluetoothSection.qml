import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.components
import qs.services

// Bluetooth detail: power, paired devices (click to connect/disconnect), scan.
ColumnLayout {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property var devices: Bluetooth.devices.values.filter(d => d.paired || d.connected)

    spacing: 4

    PanelRow {
        Layout.fillWidth: true
        text: "Bluetooth"
        detail: !root.adapter ? "N/A" : (root.adapter.enabled ? "ON" : "OFF")
        marked: !!root.adapter && root.adapter.enabled
        enabled: !!root.adapter
        onClicked: root.adapter.enabled = !root.adapter.enabled
    }

    Decode {
        Layout.fillWidth: true
        visible: !!root.adapter && root.adapter.enabled && root.devices.length === 0
        horizontalAlignment: Text.AlignHCenter
        value: "No paired devices"
        color: Theme.dim
        font.family: Theme.font
        font.pixelSize: 11
    }

    Repeater {
        model: root.adapter && root.adapter.enabled ? root.devices : []

        delegate: PanelRow {
            required property var modelData
            Layout.fillWidth: true
            text: modelData.name || modelData.deviceName || modelData.address
            detail: modelData.connected ? "connected" : ""
            marked: modelData.connected
            onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
        }
    }

    PanelRow {
        Layout.fillWidth: true
        visible: !!root.adapter && root.adapter.enabled
        text: "Scan for devices"
        detail: root.adapter && root.adapter.discovering ? "scanning..." : ""
        onClicked: root.adapter.discovering = !root.adapter.discovering
    }
}
