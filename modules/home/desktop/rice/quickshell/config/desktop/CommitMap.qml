import QtQuick
import QtQuick.Layouts
import qs.services

// Commits per day in the dotfiles repo, GitHub-style: a column per week, Monday on top.
DeskCard {
    id: root

    padding: Theme.padMd
    spacing: Theme.gapXs

    readonly property int cell: 9
    readonly property int step: cell + 3
    readonly property int weeks: Math.ceil(Commits.span / 7)

    // one entry per cell, oldest first, ending on today's column
    readonly property var cells: {
        const counts = Commits.counts
        const now = new Date()
        const wd = (now.getDay() + 6) % 7
        const out = []
        for (let i = 0; i < weeks * 7; i++) {
            const d = new Date(now.getFullYear(), now.getMonth(), now.getDate() + i - (weeks - 1) * 7 - wd)
            const key = Qt.formatDate(d, "yyyy-MM-dd")
            out.push({ future: d > now, count: counts[key] || 0 })
        }
        return out
    }
    readonly property int total: cells.reduce((sum, c) => sum + c.count, 0)

    function cellColor(c) {
        if (c.future) return "transparent"
        if (c.count === 0) return Theme.surface
        if (c.count < 3) return Theme.alpha(Theme.accent, 0.35)
        if (c.count < 6) return Theme.alpha(Theme.accent, 0.6)
        return Theme.accent
    }

    Text {
        text: "COMMITS"
        color: Theme.muted
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 2
        font.letterSpacing: 2
    }

    Item {
        Layout.fillWidth: true
        implicitWidth: root.weeks * root.step - 3
        implicitHeight: 7 * root.step - 3

        Repeater {
            model: root.cells

            Rectangle {
                required property var modelData
                required property int index
                x: Math.floor(index / 7) * root.step
                y: (index % 7) * root.step
                width: root.cell
                height: root.cell
                radius: 2
                color: root.cellColor(modelData)
            }
        }
    }

    Text {
        text: root.total + " in the last " + root.weeks + " weeks"
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.micro
    }
}
