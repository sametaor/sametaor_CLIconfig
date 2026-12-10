import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import qs.components
import qs.services

// Application / window / process / emoji / command menu. One full-screen overlay holding the card.
//   keys: type to search, Up/Down (Left/Right in the emoji grid) to move, Enter to run, Shift+Enter to
//   kill -9 a process, Tab / Shift+Tab or Ctrl+1..6 to switch tab, Ctrl+M to flip the layout, Esc to close.
//   IPC: qs -c samwave ipc call menu toggle <all|apps|proc|emoji|cmds|wins>
PanelWindow {
    id: win

    property bool wantOpen: false
    property string tab: "all"
    property real progress: 0
    property int sel: 0
    property string selKey: ""
    property string appCat: ""

    readonly property var results: Launcher.search(tab, card.query, appCat)
    readonly property bool grid: tab === "emoji" || (tab === "apps" && Settings.menuGrid)

    readonly property string hint: {
        if (tab === "all" && card.query === "")
            return ">  CMD     :  EMOJI     @  WIN     !  PROC     =  CALC";
        const it = results[sel];
        let h = "↑↓ MOVE   ⏎ " + (it ? Launcher.verb(it, false) : "OPEN");
        if (it && it.kind === "proc")
            h += "   ⇧⏎ KILL -9";
        if (tab === "apps")
            h += "   ^G GRID   ALT+←→ CATEGORY";
        return h + "   ⇥ TABS   ^M LAYOUT   ESC";
    }

    function open(id) {
        Popups.closeAll();
        tab = id || "all";
        card.query = "";
        setSel(0);
        wantOpen = true;
        focusTimer.restart();
    }

    function close() {
        wantOpen = false;
    }

    function toggle(id) {
        if (wantOpen && (tab === (id || "all")))
            close();
        else if (wantOpen)
            setTab(id || "all");
        else
            open(id);
    }

    function setTab(id) {
        tab = id;
        selKey = "";
        sel = 0;
    }

    function cycleCat(d) {
        const n = Launcher.categories.length;
        const i = Launcher.categories.findIndex(c => c.id === appCat);
        appCat = Launcher.categories[(i + d + n) % n].id;
        selKey = "";
        sel = 0;
    }

    function cycleTab(d) {
        const n = Launcher.tabs.length;
        const i = Launcher.tabs.findIndex(t => t.id === tab);
        setTab(Launcher.tabs[(i + d + n) % n].id);
    }

    function setSel(i) {
        sel = i;
        selKey = results[i] ? results[i].key : "";
    }

    function move(d) {
        if (results.length === 0)
            return;
        setSel(Math.max(0, Math.min(results.length - 1, sel + d)));
    }

    function activate(i, alt) {
        const item = results[i];
        if (item && Launcher.activate(item, alt, card.query))
            close();
    }

    // the list refreshes under the cursor (processes re-sort); keep the same entry selected
    onResultsChanged: {
        const i = results.findIndex(r => r.key === selKey);
        sel = i >= 0 ? i : Math.max(0, Math.min(sel, results.length - 1));
    }

    Connections {
        target: card
        function onQueryChanged() {
            win.selKey = "";
            win.sel = 0;
        }
    }

    function handleKey(event) {
        const k = event.key;
        const ctrl = (event.modifiers & Qt.ControlModifier) !== 0;
        const shift = (event.modifiers & Qt.ShiftModifier) !== 0;
        event.accepted = true;
        if (k === Qt.Key_Escape)
            close();
        else if (k === Qt.Key_Tab)
            cycleTab(1);
        else if (k === Qt.Key_Backtab)
            cycleTab(-1);
        else if (ctrl && k >= Qt.Key_1 && k <= Qt.Key_6)
            setTab(Launcher.tabs[k - Qt.Key_1].id);
        else if (ctrl && k === Qt.Key_G)
            Settings.menuGrid = !Settings.menuGrid;
        else if (tab === "apps" && (event.modifiers & Qt.AltModifier) && (k === Qt.Key_Left || k === Qt.Key_Right))
            cycleCat(k === Qt.Key_Right ? 1 : -1);
        else if (ctrl && k === Qt.Key_M)
            Settings.menuSidebar = !Settings.menuSidebar;
        else if (k === Qt.Key_Return || k === Qt.Key_Enter)
            activate(sel, shift);
        else if (k === Qt.Key_Down || (ctrl && (k === Qt.Key_J || k === Qt.Key_N)))
            move(grid ? card.gridCols : 1);
        else if (k === Qt.Key_Up || (ctrl && (k === Qt.Key_K || k === Qt.Key_P)))
            move(grid ? -card.gridCols : -1);
        else if (grid && k === Qt.Key_Right)
            move(1);
        else if (grid && k === Qt.Key_Left)
            move(-1);
        else if (k === Qt.Key_PageDown)
            move(8);
        else if (k === Qt.Key_PageUp)
            move(-8);
        else
            event.accepted = false;
    }

    visible: wantOpen || progress > 0
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "cyberbar-menu"
    WlrLayershell.keyboardFocus: wantOpen ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }

    Behavior on progress {
        NumberAnimation {
            duration: 220
            easing.type: Easing.OutCubic
        }
    }
    onWantOpenChanged: progress = wantOpen ? 1 : 0

    Timer {
        id: focusTimer
        interval: 40
        onTriggered: card.input.forceActiveFocus()
    }

    Binding {
        target: Launcher
        property: "active"
        value: win.wantOpen
    }
    Binding {
        target: Launcher
        property: "wantProcs"
        value: win.wantOpen && (win.tab === "proc" || (win.tab === "all" && card.query !== ""))
    }
    Binding {
        target: Launcher
        property: "wantCmds"
        value: win.wantOpen && (win.tab === "cmds" || win.tab === "all")
    }

    Component.onCompleted: {
        Modules.register("menu", () => win.toggle("all"));
        Modules.register("menu-apps", () => win.toggle("apps"));
        Modules.register("menu-procs", () => win.toggle("proc"));
        Modules.register("menu-emoji", () => win.toggle("emoji"));
        Modules.register("menu-cmds", () => win.toggle("cmds"));
        Modules.register("menu-windows", () => win.toggle("wins"));
    }

    IpcHandler {
        target: "menu"

        function toggle(tab: string): void {
            win.toggle(tab);
        }
        function open(tab: string): void {
            win.open(tab);
        }
        function close(): void {
            win.close();
        }
        function layout(): void {
            Settings.menuSidebar = !Settings.menuSidebar;
        }
    }

    ScaledItem {
        id: stage
        designWidth: win.width / Ui.scale
        designHeight: win.height / Ui.scale

        Rectangle {
            anchors.fill: parent
            color: "#66050309"
            opacity: win.progress

            MouseArea {
                anchors.fill: parent
                onClicked: win.close()
            }
        }

        MenuCard {
            id: card
            sidebar: Settings.menuSidebar
            sidebarHeight: stage.designHeight - Ui.barHeight / Ui.scale - 16
            tab: win.tab
            appCat: win.appCat
            gridView: Settings.menuGrid
            hint: win.hint
            results: win.results
            sel: win.sel
            opacity: win.progress
            scale: 0.94 + 0.06 * win.progress
            transformOrigin: sidebar ? Item.TopLeft : Item.Center
            x: sidebar ? 0 : (stage.designWidth - width) / 2
            y: sidebar ? Ui.barHeight / Ui.scale : (stage.designHeight - height) / 2

            onChosen: id => win.setTab(id)
            onCategoryChosen: id => {
                win.appCat = id;
                win.setSel(0);
            }
            onGridToggled: Settings.menuGrid = !Settings.menuGrid
            onKeyPressed: event => win.handleKey(event)
            onActivated: i => win.activate(i, false)
            onHovered: i => win.setSel(i)

            MouseArea {
                anchors.fill: parent
                z: -1
            }
        }
    }
}
