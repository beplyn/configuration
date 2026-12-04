import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// How far through the day and the year we are, with the day's sunrise and sunset.
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    padding: Theme.padMd
    spacing: Theme.gapXs

    readonly property real dayFraction: (clock.date.getHours() * 60 + clock.date.getMinutes()) / 1440
    readonly property int yearLength: Math.round((new Date(clock.date.getFullYear() + 1, 0, 1) - new Date(clock.date.getFullYear(), 0, 1)) / 86400000)
    readonly property int yearDay: Math.floor((clock.date - new Date(clock.date.getFullYear(), 0, 1)) / 86400000) + 1

    // a label, a thin bar and a note under it
    component Bar: ColumnLayout {
        property string label
        property real fraction: 0
        property color fill: Theme.accent
        property string trailing: ""
        Layout.fillWidth: true
        spacing: 4

        RowLayout {
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: label
                color: Theme.foreground
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
            }
            Text {
                text: Math.round(fraction * 100) + "%"
                color: fill
                font.family: Theme.font
                font.features: Theme.numeric
                font.pointSize: Theme.popupFontSize
            }
        }
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 6
            radius: 3
            color: Theme.surface

            Rectangle {
                width: parent.width * Math.min(1, Math.max(0, fraction))
                height: parent.height
                radius: 3
                color: fill
            }
        }
        Text {
            text: trailing
            color: Theme.subtext
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize - 2
        }
    }

    Bar {
        label: "day"
        fraction: root.dayFraction
        fill: Theme.yellow
        trailing: "sunrise " + Qt.formatTime(NightLight.sunrise(clock.date), "HH:mm")
            + "   sunset " + Qt.formatTime(NightLight.sunset(clock.date), "HH:mm")
    }
    Bar {
        label: "year"
        fraction: root.yearDay / root.yearLength
        fill: Theme.green
        trailing: root.yearDay + " of " + root.yearLength
    }
}
