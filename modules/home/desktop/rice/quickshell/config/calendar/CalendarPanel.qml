import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets
import qs.dashboard

// Under the centre clock: the date, the month and the picked day's events.
Panel {
    id: root

    name: "calendar"
    align: Qt.AlignHCenter
    cardWidth: 340
    // the bar's centre clock, same glyph and text as waybar's (default.nix)
    islandText: "󰅐  " + Qt.formatDateTime(clock.date, "ddd dd  HH:mm")
    spacing: Theme.gapMd

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ColumnLayout {
        Layout.fillWidth: true
        spacing: 0

        Text {
            text: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
            color: Theme.accent
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize
        }
    }

    Calendar {
        id: calendar
        Layout.fillWidth: true
        today: clock.date
        // back to the current month each time the panel opens
        resetOn: root.open
    }

    Divider {}

    Agenda {
        Layout.fillWidth: true
        day: calendar.selected
        active: root.open
    }
}
