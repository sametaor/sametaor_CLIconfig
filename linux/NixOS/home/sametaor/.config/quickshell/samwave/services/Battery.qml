pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.UPower

// The laptop battery, if any (UPower's combined display device first).
Singleton {
    id: root

    readonly property var displayDev: UPower.displayDevice
    readonly property var laptopBattery: {
        const devs = UPower.devices.values;
        for (let i = 0; i < devs.length; i++) {
            if (devs[i].isLaptopBattery && devs[i].isPresent)
                return devs[i];
        }
        return null;
    }
    readonly property var bat: (displayDev && displayDev.type === UPowerDeviceType.Battery && displayDev.isPresent) ? displayDev : laptopBattery
    readonly property bool present: !!bat

    // Quickshell reports charge as 0..1; tolerate 0..100 too
    readonly property real percent: present ? Math.round(bat.percentage <= 1 ? bat.percentage * 100 : bat.percentage) : 0
    readonly property bool charging: present && bat.state === UPowerDeviceState.Charging
    readonly property bool full: present && bat.state === UPowerDeviceState.FullyCharged
    readonly property bool discharging: present && bat.state === UPowerDeviceState.Discharging
    readonly property string stateText: charging ? "Charging" : (full ? "Full" : (discharging ? "Discharging" : "Idle"))
    readonly property real seconds: !present ? 0 : (charging ? bat.timeToFull : bat.timeToEmpty)

    // battery glyph for the current charge (Material Design icons in the Nerd Font)
    readonly property string icon: {
        if (!present)
            return String.fromCodePoint(0xF0091);
        if (charging)
            return String.fromCodePoint(0xF0084);
        const step = Math.round(percent / 10);
        return String.fromCodePoint(step >= 10 ? 0xF0079 : (step <= 0 ? 0xF008E : 0xF007A + step - 1));
    }

    function fmt(sec) {
        if (!sec || sec <= 0)
            return "-";
        const h = Math.floor(sec / 3600);
        const m = Math.floor((sec % 3600) / 60);
        return h > 0 ? h + "h " + (m < 10 ? "0" : "") + m + "m" : m + "m";
    }
}
