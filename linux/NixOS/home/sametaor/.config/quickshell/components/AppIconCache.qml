pragma Singleton
import QtQuick

QtObject {
    // plain object on purpose: filled in place, no change notifications needed
    readonly property var map: ({})
}
