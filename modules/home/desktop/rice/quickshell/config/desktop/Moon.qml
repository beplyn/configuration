import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// The moon's phase and how much of its face is lit, worked out from the date.
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    padding: Theme.padMd
    spacing: Theme.gapXs

    // a known new moon (2000-01-06 18:14 UTC) and the mean length of a lunar month
    readonly property real synodic: 29.530588853
    readonly property real age: {
        const days = Date.UTC(clock.date.getFullYear(), clock.date.getMonth(), clock.date.getDate(),
            clock.date.getHours(), clock.date.getMinutes()) / 86400000
        const ref = Date.UTC(2000, 0, 6, 18, 14) / 86400000
        return (((days - ref) % synodic) + synodic) % synodic
    }
    readonly property real lit: (1 - Math.cos(2 * Math.PI * age / synodic)) / 2
    readonly property string phase: age < 1.85 || age > 27.7 ? "new moon"
        : age < 6.4 ? "waxing crescent"
        : age < 8.4 ? "first quarter"
        : age < 13.8 ? "waxing gibbous"
        : age < 15.7 ? "full moon"
        : age < 21.5 ? "waning gibbous"
        : age < 23.5 ? "last quarter"
        : "waning crescent"

    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: root.phase
            color: Theme.foreground
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize
        }
        Text {
            text: Math.round(root.lit * 100) + "% lit"
            color: Theme.subtext
            font.family: Theme.font
            font.features: Theme.numeric
            font.pointSize: Theme.popupFontSize - 1
        }
    }
    Text {
        text: "day " + Math.floor(root.age) + " of " + Math.round(root.synodic)
        color: Theme.muted
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 2
    }
}
