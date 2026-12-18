import QtQuick
import qs.components
import qs.services
import "calendarLayout.js" as Cal

// MONTH grid: weekday header row + a fixed 6x7 day grid (so the panel never resizes
// between months). Today is filled solid; days outside the shown month are dimmed.
Item {
    id: root
    clip: true

    implicitWidth: 330
    width: implicitWidth
    implicitHeight: content.implicitHeight + 2 * vMargin

    // Horizontal inset of the content; cellSize is derived from the width left after it.
    property real contentMargin: 14
    // Vertical inset, separate from contentMargin so trimming it doesn't shrink the cells.
    property real vMargin: 8

    // y (from this panel's top) where the day cells start; DateFlyout lines the spine up with it.
    readonly property real gridStartY: vMargin + 26 + 8 + 22 + 8
    // y where the weekday row starts.
    readonly property real gridTopY: vMargin + 26 + 8
    readonly property real gridHeight: 22 + 8 + (6 * (cellSize + 4) - 4)

    // the day the to-do list shows; clicking a cell picks it
    property string selectedKey: todayKey
    readonly property string todayKey: Todos.keyOf(today)

    property int weekStart: 0     // 0 = Sunday first, 1 = Monday
    property date today: new Date()
    property int viewYear: today.getFullYear()
    property int viewMonth: today.getMonth()

    readonly property var weeks: Cal.weeksFor(viewYear, viewMonth, weekStart)
    readonly property var labels: Cal.weekdayLabels(weekStart)
    readonly property real cellSize: Math.max(1, (root.width - 2 * contentMargin - 6 * 4) / 7)
    // flattened 6x7 grid (explicit x/y below instead of Row/Column, which misplace children in some Qt builds)
    readonly property var flatDays: {
        const out = [];
        for (let w = 0; w < weeks.length; w++)
            for (let d = 0; d < weeks[w].length; d++)
                out.push(weeks[w][d]);
        return out;
    }
    readonly property string monthName: Qt.locale().monthName(viewMonth, Locale.LongFormat)

    property color lineColor: "#36F8EC"
    property color accentColor: "#FEF709"
    property color textColor: "#36F8EC"
    property color dimColor: "#4a4460"
    property color cellColor: "#0a0612"
    property string fontFamily: Theme.font

    function keyOf(cell) {
        return Todos.key(cell.year, cell.month, cell.day);
    }

    function isToday(cell) {
        return Cal.sameDate(cell, today.getFullYear(), today.getMonth(), today.getDate());
    }

    function prevMonth() {
        const d = new Date(root.viewYear, root.viewMonth - 1, 1);
        root.viewYear = d.getFullYear();
        root.viewMonth = d.getMonth();
    }
    function nextMonth() {
        const d = new Date(root.viewYear, root.viewMonth + 1, 1);
        root.viewYear = d.getFullYear();
        root.viewMonth = d.getMonth();
    }
    function goToday() {
        root.viewYear = today.getFullYear();
        root.viewMonth = today.getMonth();
        root.selectedKey = root.todayKey;
    }

    Column {
        id: content
        anchors.fill: parent
        anchors.margins: root.contentMargin
        anchors.topMargin: root.vMargin
        anchors.bottomMargin: root.vMargin
        spacing: 8

        // ---- header: <  MONTH YEAR  > ----
        Item {
            width: parent.width
            height: 26

            Decode {
                anchors.centerIn: parent
                value: root.monthName.toUpperCase() + "  " + root.viewYear
                color: titleArea.containsMouse ? root.accentColor : root.lineColor
                font.family: root.fontFamily
                font.pixelSize: 21
                font.bold: true
                font.letterSpacing: 1

                // click the title to jump back to today
                MouseArea {
                    id: titleArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.goToday()
                }
            }
            Text {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: "\u2039"
                color: prevArea.containsMouse ? root.accentColor : root.lineColor
                font.pixelSize: 22
                property real nudge: 0
                transform: Translate {
                    x: nudge
                }
                NumberAnimation on nudge {
                    id: prevNudge
                    running: false
                    from: -9
                    to: 0
                    duration: Theme.slow
                    easing.type: Easing.OutBack
                    easing.overshoot: 3
                }
                MouseArea {
                    id: prevArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        prevNudge.restart();
                        root.prevMonth();
                    }
                }
            }
            Text {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: "\u203A"
                color: nextArea.containsMouse ? root.accentColor : root.lineColor
                font.pixelSize: 22
                property real nudge: 0
                transform: Translate {
                    x: nudge
                }
                NumberAnimation on nudge {
                    id: nextNudge
                    running: false
                    from: 9
                    to: 0
                    duration: Theme.slow
                    easing.type: Easing.OutBack
                    easing.overshoot: 3
                }
                MouseArea {
                    id: nextArea
                    anchors.fill: parent
                    anchors.margins: -6
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        nextNudge.restart();
                        root.nextMonth();
                    }
                }
            }
        }

        // ---- weekday row ----
        Item {
            width: parent.width
            height: 22
            clip: true
            Repeater {
                model: root.labels
                delegate: Rectangle {
                    id: label
                    required property string modelData
                    required property int index
                    x: index * (root.cellSize + 4)
                    width: root.cellSize
                    height: 22
                    color: root.cellColor
                    border.width: 2
                    border.color: root.lineColor
                    Text {
                        anchors.centerIn: parent
                        text: label.modelData
                        color: root.lineColor
                        font.family: root.fontFamily
                        font.pixelSize: 12
                    }
                }
            }
        }

        // ---- 6x7 day grid ----
        Item {
            width: parent.width
            height: 6 * (root.cellSize + 4) - 4
            clip: true
            Repeater {
                model: root.flatDays
                delegate: Rectangle {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool isToday: root.isToday(modelData)
                    readonly property string cellKey: root.keyOf(modelData)
                    readonly property bool selected: cellKey === root.selectedKey
                    readonly property int tasks: Todos.count(cellKey)
                    x: (index % 7) * (root.cellSize + 4)
                    y: Math.floor(index / 7) * (root.cellSize + 4)
                    width: root.cellSize
                    height: root.cellSize
                    color: isToday ? root.accentColor : root.cellColor
                    border.width: selected ? 3 : 2
                    border.color: selected ? "#f809c9" : (modelData.inMonth ? root.lineColor : root.dimColor)

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.selectedKey = cell.cellKey
                    }

                    // month change: cells power on in a diagonal sweep with a short flicker
                    SequentialAnimation {
                        id: bootAnim
                        PropertyAction {
                            target: cell
                            property: "opacity"
                            value: 0
                        }
                        PauseAnimation {
                            duration: (Math.floor(cell.index / 7) + cell.index % 7) * 24
                        }
                        PropertyAction {
                            target: cell
                            property: "opacity"
                            value: 1
                        }
                        PauseAnimation {
                            duration: 40
                        }
                        PropertyAction {
                            target: cell
                            property: "opacity"
                            value: 0.2
                        }
                        PauseAnimation {
                            duration: 50
                        }
                        PropertyAction {
                            target: cell
                            property: "opacity"
                            value: 1
                        }
                    }
                    Connections {
                        target: root
                        function onViewMonthChanged() {
                            bootAnim.restart();
                        }
                    }

                    // selection: the cell snaps in and a magenta ring flies out of it
                    onSelectedChanged: if (selected)
                        pulse.restart()
                    ParallelAnimation {
                        id: pulse
                        NumberAnimation {
                            target: ring
                            property: "scale"
                            from: 1
                            to: 1.3
                            duration: Theme.slow
                            easing.type: Easing.BezierSpline
                            easing.bezierCurve: Theme.curve
                        }
                        NumberAnimation {
                            target: ring
                            property: "opacity"
                            from: 0.9
                            to: 0
                            duration: Theme.slow
                        }
                        SequentialAnimation {
                            NumberAnimation {
                                target: cell
                                property: "scale"
                                to: 0.86
                                duration: 60
                            }
                            NumberAnimation {
                                target: cell
                                property: "scale"
                                to: 1
                                duration: Theme.base
                                easing.type: Easing.OutBack
                                easing.overshoot: 2.5
                            }
                        }
                    }
                    Rectangle {
                        id: ring
                        anchors.fill: parent
                        color: "transparent"
                        border.width: 2
                        border.color: "#f809c9"
                        opacity: 0
                    }

                    // one marker dot when the day has tasks
                    Rectangle {
                        visible: cell.tasks > 0
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                        width: 5
                        height: 5
                        color: cell.isToday ? "#1a1030" : root.accentColor
                    }

                    Text {
                        anchors.centerIn: parent
                        text: (cell.modelData.day < 10 ? "0" : "") + cell.modelData.day
                        color: cell.isToday ? "#1a1030" : (cell.modelData.inMonth ? root.textColor : root.dimColor)
                        font.family: root.fontFamily
                        font.pixelSize: 14
                    }
                }
            }
        }
    }

    // Frame around the weekday row + day cells, outset from the cells so the two borders don't merge.
    readonly property real frameGap: 4
    Rectangle {
        x: root.contentMargin - root.frameGap
        y: root.gridTopY - root.frameGap
        width: parent.width - 2 * root.contentMargin + 2 * root.frameGap
        height: root.gridHeight + 2 * root.frameGap
        color: "transparent"
        border.width: 3
        border.color: root.lineColor
    }
}
