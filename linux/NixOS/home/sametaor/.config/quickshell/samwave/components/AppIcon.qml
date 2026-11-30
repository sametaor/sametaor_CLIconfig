import QtQuick
import Quickshell
import Quickshell.Widgets

// App icon from a window class / app id (desktop entry first, then the icon theme).
IconImage {
    id: root

    property string appId: ""

    // lookups are slowish, so each class is resolved once for the whole shell
    readonly property var cache: AppIconCache.map

    source: {
        if (appId === "")
            return Quickshell.iconPath("application-x-executable", true);
        if (cache[appId] === undefined) {
            const entry = DesktopEntries.heuristicLookup(appId);
            cache[appId] = Quickshell.iconPath((entry && entry.icon) ? entry.icon : appId.toLowerCase(), "application-x-executable");
        }
        return cache[appId];
    }
}
