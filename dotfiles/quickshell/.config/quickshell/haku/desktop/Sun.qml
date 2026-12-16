import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// The day's sun: its arc from sunrise to sunset, where it is on it now, and how
// long until the next change. Reads the night light's cached times, so it does
// no solar maths of its own.
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    padding: Theme.padMd
    spacing: Theme.gapXs

    readonly property var now: clock.date
    readonly property bool up: now >= NightLight.sunriseAt && now < NightLight.sunsetAt
    // 0 at sunrise, 1 at sunset; 0 at night
    readonly property real frac: up
        ? (now - NightLight.sunriseAt) / (NightLight.sunsetAt - NightLight.sunriseAt) : 0

    // "3h 40m" or "25m"
    function span(ms) {
        const mins = Math.max(0, Math.floor(ms / 60000))
        const h = Math.floor(mins / 60), m = mins % 60
        return h > 0 ? h + "h " + m + "m" : m + "m"
    }

    onFracChanged: arc.requestPaint()
    onUpChanged: arc.requestPaint()

    Canvas {
        id: arc
        Layout.alignment: Qt.AlignHCenter
        Layout.preferredWidth: 232
        Layout.preferredHeight: 84

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            const hy = height - 14, cx = width / 2, r = width / 2 - 14

            // the horizon, and the day's whole arc, dim
            ctx.lineWidth = 2
            ctx.strokeStyle = Theme.surface
            ctx.beginPath()
            ctx.moveTo(8, hy)
            ctx.lineTo(width - 8, hy)
            ctx.stroke()
            ctx.strokeStyle = Theme.muted
            ctx.beginPath()
            ctx.arc(cx, hy, r, Math.PI, 2 * Math.PI)
            ctx.stroke()

            if (!root.up) return
            // the part of it gone by, bright, and the sun on it
            const a = Math.PI + Math.PI * root.frac
            ctx.strokeStyle = Theme.yellow
            ctx.beginPath()
            ctx.arc(cx, hy, r, Math.PI, a)
            ctx.stroke()
            ctx.fillStyle = Theme.yellow
            ctx.beginPath()
            ctx.arc(cx + r * Math.cos(a), hy + r * Math.sin(a), 6, 0, 2 * Math.PI)
            ctx.fill()
        }
    }

    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: "rise " + Qt.formatTime(NightLight.sunriseAt, "HH:mm")
            color: Theme.subtext
            font.family: Theme.font
            font.features: Theme.numeric
            font.pointSize: Theme.popupFontSize - 1
        }
        Text {
            text: "set " + Qt.formatTime(NightLight.sunsetAt, "HH:mm")
            color: Theme.subtext
            font.family: Theme.font
            font.features: Theme.numeric
            font.pointSize: Theme.popupFontSize - 1
        }
    }

    Text {
        Layout.alignment: Qt.AlignHCenter
        text: root.up ? root.span(NightLight.sunsetAt - root.now) + " of light left"
            : "sun up in " + root.span(NightLight.nextSunriseAt - root.now)
        color: root.up ? Theme.yellow : Theme.foreground
        font.family: Theme.font
        font.features: Theme.numeric
        font.pointSize: Theme.popupFontSize
    }
}
