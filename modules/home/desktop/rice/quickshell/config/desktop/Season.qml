import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// Days to the next equinox or solstice, northern hemisphere, on their usual dates.
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    padding: Theme.padMd
    spacing: Theme.gapXs

    readonly property var marks: [
        { month: 2, day: 20, name: "spring equinox", color: Theme.green },
        { month: 5, day: 21, name: "summer solstice", color: Theme.yellow },
        { month: 8, day: 22, name: "autumn equinox", color: Theme.orange },
        { month: 11, day: 21, name: "winter solstice", color: Theme.blue }
    ]

    // the next mark from today on, this year's or next year's
    readonly property var next: {
        const y = clock.date.getFullYear()
        const today = new Date(y, clock.date.getMonth(), clock.date.getDate())
        for (const yr of [y, y + 1])
            for (const m of marks) {
                const d = new Date(yr, m.month, m.day)
                if (d >= today) return { name: m.name, color: m.color, days: Math.round((d - today) / 86400000) }
            }
        return { name: "", color: Theme.muted, days: 0 }
    }

    Text {
        text: "NEXT"
        color: Theme.muted
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 2
        font.letterSpacing: 2
    }
    Text {
        text: root.next.days === 0 ? "today" : root.next.days
        color: root.next.color
        font.family: Theme.font
        font.features: Theme.numeric
        font.pointSize: Theme.popupFontSize + 10
        font.bold: true
    }
    Text {
        visible: root.next.days !== 0
        text: (root.next.days === 1 ? "day" : "days") + " to the " + root.next.name
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize
    }
    Text {
        visible: root.next.days === 0
        text: root.next.name
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize
    }
}
