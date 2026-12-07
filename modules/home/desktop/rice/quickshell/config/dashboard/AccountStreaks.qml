import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets

// LeetCode and Monkeytype streaks. Each opening of the dashboard replays the intro:
// the numbers count up, the day grid fills in, and today's cell keeps beating.
ColumnLayout {
    id: root

    // the dashboard's open state
    property bool open: false
    spacing: Theme.gapMd
    Layout.fillWidth: true

    readonly property int weeks: 22
    readonly property string todayKey: new Date().toISOString().slice(0, 10)
    readonly property int todayCount: Streaks.leetCounts[todayKey] || 0
    // one entry per day, oldest first, ending on today's column (UTC, like LeetCode)
    readonly property var cells: {
        const counts = Streaks.leetCounts
        const now = new Date()
        const wd = (now.getUTCDay() + 6) % 7
        const out = []
        for (let i = 0; i < weeks * 7; i++) {
            const d = new Date(Date.UTC(now.getUTCFullYear(), now.getUTCMonth(), now.getUTCDate() + i - (weeks - 1) * 7 - wd))
            const key = d.toISOString().slice(0, 10)
            out.push({ key: key, future: key > todayKey, count: counts[key] || 0 })
        }
        return out
    }
    // the cell under the mouse, or null
    property var hovered: null

    // intro state, driven by the animation below
    property real reveal: 0
    property real shownLeet: 0
    property real shownMonkey: 0
    readonly property real monkeyRatio: open && Streaks.monkeyBest > 0
        ? Math.min(1, Streaks.monkeyStreak / Streaks.monkeyBest) : 0

    ParallelAnimation {
        id: intro
        NumberAnimation { target: root; property: "reveal"; from: 0; to: 1; duration: 1100; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "shownLeet"; from: 0; to: Streaks.leetStreak; duration: 900; easing.type: Easing.OutCubic }
        NumberAnimation { target: root; property: "shownMonkey"; from: 0; to: Streaks.monkeyStreak; duration: 900; easing.type: Easing.OutCubic }
    }

    onOpenChanged: if (open) intro.restart()

    // new numbers arriving while open play the intro again
    Connections {
        target: Streaks
        function onLeetStreakChanged() { if (root.open) intro.restart() }
        function onMonkeyStreakChanged() { if (root.open) intro.restart() }
    }

    function cellColor(c) {
        if (c.future) return "transparent"
        if (c.count === 0) return Theme.surface
        if (c.count < 3) return Theme.alpha(Theme.orange, 0.35)
        if (c.count < 6) return Theme.alpha(Theme.orange, 0.6)
        return Theme.orange
    }

    component Label: Text {
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 1
    }

    // --- leetcode: streak, today, and the last year of submissions ------------
    Surface {
        Layout.fillWidth: true
        visible: Streaks.leetUser !== ""
        padding: Theme.padMd
        spacing: Theme.gapMd

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapMd

            ColumnLayout {
                spacing: 0

                Label {
                    text: "LEETCODE"
                    font.letterSpacing: 2
                }
                Text {
                    text: Math.round(root.shownLeet)
                    color: Theme.orange
                    font.family: Theme.font
                    font.features: Theme.numeric
                    font.pointSize: Theme.popupFontSize + 12
                    font.bold: true
                }
                Label { text: "day streak" }
            }

            Item { Layout.fillWidth: true }

            ColumnLayout {
                Layout.alignment: Qt.AlignRight
                spacing: Theme.gapXs

                // a ring that breathes while there is a submission today
                Item {
                    Layout.alignment: Qt.AlignRight
                    implicitWidth: 12
                    implicitHeight: 12

                    Rectangle {
                        anchors.centerIn: parent
                        width: 8
                        height: 8
                        radius: 4
                        color: root.todayCount > 0 ? Theme.green : Theme.muted
                    }
                    Rectangle {
                        id: halo
                        anchors.centerIn: parent
                        width: 12
                        height: 12
                        radius: 6
                        color: "transparent"
                        border.width: 1
                        border.color: Theme.green
                        visible: root.todayCount > 0

                        SequentialAnimation on opacity {
                            running: halo.visible
                            loops: Animation.Infinite
                            NumberAnimation { to: 0; duration: 1100; easing.type: Easing.OutQuad }
                            NumberAnimation { to: 1; duration: 0 }
                        }
                        SequentialAnimation on scale {
                            running: halo.visible
                            loops: Animation.Infinite
                            NumberAnimation { to: 2.2; duration: 1100; easing.type: Easing.OutQuad }
                            NumberAnimation { to: 1; duration: 0 }
                        }
                    }
                }
                Label {
                    Layout.alignment: Qt.AlignRight
                    text: root.todayCount > 0 ? root.todayCount + " today" : "none today"
                }
                Label {
                    Layout.alignment: Qt.AlignRight
                    text: Streaks.leetActive + " active days"
                }
            }
        }

        // the day grid, a column per week, Monday on top
        Item {
            Layout.fillWidth: true
            implicitWidth: root.weeks * 14 - 3
            implicitHeight: 7 * 14 - 3

            Repeater {
                model: root.cells

                Rectangle {
                    id: cell
                    required property var modelData
                    required property int index
                    // each cell fades in a little after the one before it
                    readonly property real start: index / root.cells.length * 0.6

                    x: Math.floor(index / 7) * 14
                    y: (index % 7) * 14
                    width: 11
                    height: 11
                    radius: 2
                    color: root.cellColor(modelData)
                    opacity: modelData.future ? 0 : Math.max(0, Math.min(1, (root.reveal - start) / 0.4))
                    border.width: 1
                    border.color: root.hovered === modelData ? Theme.foreground : "transparent"

                    // today's cell beats when it has submissions
                    SequentialAnimation on scale {
                        running: cell.modelData.key === root.todayKey && cell.modelData.count > 0
                        loops: Animation.Infinite
                        NumberAnimation { to: 1.35; duration: 900; easing.type: Easing.InOutSine }
                        NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !cell.modelData.future
                        hoverEnabled: true
                        onEntered: root.hovered = cell.modelData
                        onExited: root.hovered = null
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: root.hovered
                ? root.hovered.count + (root.hovered.count === 1 ? " submission" : " submissions") + " on " + root.hovered.key
                : "last " + root.weeks + " weeks"
            elide: Text.ElideRight
            color: root.hovered ? Theme.foreground : Theme.subtext
            font.family: Theme.font
            font.pointSize: Theme.micro
        }
    }

    // --- monkeytype: streak against the best one ---------------------------------
    Surface {
        Layout.fillWidth: true
        visible: Streaks.monkeyUser !== ""
        padding: Theme.padMd
        spacing: Theme.gapMd

        RowLayout {
            Layout.fillWidth: true
            spacing: Theme.gapMd

            ColumnLayout {
                spacing: 0

                Label {
                    text: "MONKEYTYPE"
                    font.letterSpacing: 2
                }
                Text {
                    text: Math.round(root.shownMonkey)
                    color: Theme.yellow
                    font.family: Theme.font
                    font.features: Theme.numeric
                    font.pointSize: Theme.popupFontSize + 12
                    font.bold: true
                }
                Label { text: "day streak" }
            }

            Item { Layout.fillWidth: true }

            ColumnLayout {
                Layout.alignment: Qt.AlignRight
                spacing: 0

                Label {
                    Layout.alignment: Qt.AlignRight
                    text: "best"
                }
                Text {
                    Layout.alignment: Qt.AlignRight
                    text: Streaks.monkeyBest
                    color: Theme.foreground
                    font.family: Theme.font
                    font.features: Theme.numeric
                    font.pointSize: Theme.popupFontSize + 4
                    font.bold: true
                }
            }
        }

        // the bar sweeps to the streak's share of the best one
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Theme.surface

            Rectangle {
                height: parent.height
                radius: 3
                color: Theme.yellow
                width: parent.width * root.monkeyRatio

                Behavior on width {
                    NumberAnimation { duration: 900; easing.type: Easing.OutCubic }
                }
            }
        }

        Label {
            text: Streaks.monkeyStreak >= Streaks.monkeyBest && Streaks.monkeyBest > 0
                ? "at your best"
                : (Streaks.monkeyBest - Streaks.monkeyStreak) + " to your best"
        }
    }
}
