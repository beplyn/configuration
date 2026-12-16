import QtQuick
import qs.services

// Days as a grid, a column per week with Monday on top. It fills the width it is given.
// Counts are keyed "yyyy-MM-dd": local days, or UTC days with utc set (LeetCode).
Item {
    id: root

    property var counts: ({})
    property bool utc: false
    // a day is active or not, rather than a count (Monkeytype)
    property bool binary: false
    // days before this key are not tracked yet; "" = all of them are
    property string since: ""
    property int weeks: 26
    property color tint: Theme.accent
    // the word after the count in the hover line
    property string unit: "days"
    // the intro's progress, 0 to 1
    property real reveal: 1
    // the day under the mouse, or null
    property var hovered: null

    readonly property int gap: 3
    readonly property real tile: Math.max(4, Math.floor((width + gap) / weeks) - gap)
    implicitHeight: 7 * (tile + gap) - gap

    function keyOf(d) {
        return utc ? d.toISOString().slice(0, 10) : Qt.formatDate(d, "yyyy-MM-dd")
    }
    readonly property string todayKey: keyOf(new Date())

    // one entry per day, oldest first, ending on today's column
    readonly property var days: {
        const now = new Date()
        const y = utc ? now.getUTCFullYear() : now.getFullYear()
        const m = utc ? now.getUTCMonth() : now.getMonth()
        const dd = utc ? now.getUTCDate() : now.getDate()
        const wd = ((utc ? now.getUTCDay() : now.getDay()) + 6) % 7
        const out = []
        for (let i = 0; i < weeks * 7; i++) {
            const off = i - (weeks - 1) * 7 - wd
            const d = utc ? new Date(Date.UTC(y, m, dd + off)) : new Date(y, m, dd + off)
            const key = keyOf(d)
            out.push({
                key: key,
                future: key > todayKey,
                untracked: since !== "" && key < since,
                count: counts[key] || 0
            })
        }
        return out
    }

    // the totals under the grid: the counts, and the days with any
    readonly property int total: days.reduce((s, c) => s + (c.future || c.untracked ? 0 : c.count), 0)
    readonly property int active: days.reduce((s, c) => s + (!c.future && !c.untracked && c.count > 0 ? 1 : 0), 0)
    readonly property int tracked: days.reduce((s, c) => s + (!c.future && !c.untracked ? 1 : 0), 0)

    function colorOf(c) {
        if (c.future) return "transparent"
        if (c.untracked) return Theme.alpha(Theme.muted, 0.12)
        if (c.count === 0) return Theme.surface
        if (binary) return root.tint
        return Theme.alpha(root.tint, c.count < 3 ? 0.35 : c.count < 6 ? 0.6 : 1)
    }

    function describe(c) {
        if (c.untracked) return "not tracked yet · " + c.key
        if (binary) return (c.count ? "streak grew" : "no streak day") + " · " + c.key
        return c.count + " " + unit + " on " + c.key
    }

    Repeater {
        model: root.days

        Rectangle {
            id: tileItem
            required property var modelData
            required property int index
            // each tile fades in a little after the one before it
            readonly property real start: index / root.days.length * 0.6

            x: Math.floor(index / 7) * (root.tile + root.gap)
            y: (index % 7) * (root.tile + root.gap)
            width: root.tile
            height: root.tile
            radius: 2
            color: root.colorOf(modelData)
            opacity: modelData.future ? 0 : Math.max(0, Math.min(1, (root.reveal - start) / 0.4))
            border.width: 1
            border.color: root.hovered === modelData ? Theme.foreground : "transparent"

            // today's tile beats when it has something in it
            SequentialAnimation on scale {
                running: tileItem.modelData.key === root.todayKey && tileItem.modelData.count > 0
                loops: Animation.Infinite
                NumberAnimation { to: 1.35; duration: 900; easing.type: Easing.InOutSine }
                NumberAnimation { to: 1; duration: 900; easing.type: Easing.InOutSine }
            }

            MouseArea {
                anchors.fill: parent
                enabled: !tileItem.modelData.future
                hoverEnabled: true
                onEntered: root.hovered = tileItem.modelData
                onExited: root.hovered = null
            }
        }
    }
}
