import QtQuick

// The row of button boxes at the right end of the bar:
//   [clipboard] [sound] [battery - laptops only] [control panel]
// Boxes are parallelograms with the same slant, so they nest: spacing is
// (gap - slant), which keeps the horizontal distance between neighbouring
// slanted edges at exactly `gap` pixels.
Row {
    id: root

    property real slant: 15
    property real gap: 4
    property Item panelAnchor: null       // where the control panel hangs, set by Bar.qml

    spacing: gap - slant

    ClipboardModule {}
    SoundModule {}
    BatteryModule {}
    ControlModule {}
}
