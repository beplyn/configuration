import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// The year as a grid of days: the ones gone by filled, today ringed.
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Hours
    }

    padding: Theme.padMd
    spacing: Theme.gapXs

    readonly property int cell: 4
    readonly property int year: clock.date.getFullYear()
    readonly property int days: Math.round((new Date(year + 1, 0, 1) - new Date(year, 0, 1)) / 86400000)
    readonly property int today: Math.floor((clock.date - new Date(year, 0, 1)) / 86400000)

    Canvas {
        id: grid
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 54 * root.cell
        Layout.preferredHeight: 7 * root.cell

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            for (let i = 0; i < root.days; i++) {
                // column by week, row by weekday, like a calendar read down
                const x = Math.floor(i / 7) * root.cell, y = (i % 7) * root.cell
                ctx.fillStyle = i < root.today ? Theme.accent : Theme.surface
                ctx.fillRect(x, y, root.cell - 1, root.cell - 1)
            }
            const t = root.today
            ctx.strokeStyle = Theme.foreground
            ctx.lineWidth = 1
            ctx.strokeRect(Math.floor(t / 7) * root.cell - 0.5, (t % 7) * root.cell - 0.5, root.cell, root.cell)
        }
        onWidthChanged: requestPaint()
    }
    Connections {
        target: root
        function onTodayChanged() { grid.requestPaint() }
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: (root.today + 1) + " of " + root.days + " days of " + root.year
        color: Theme.subtext
        font.family: Theme.font
        font.features: Theme.numeric
        font.pointSize: Theme.popupFontSize - 2
    }
}
