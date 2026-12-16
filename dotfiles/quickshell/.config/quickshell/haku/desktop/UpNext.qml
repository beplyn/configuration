import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services

// The next three timed calendar events from now on.
DeskCard {
    id: root

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    padding: Theme.padMd
    spacing: Theme.gapXs

    // rechecked each time the events or the minute change
    readonly property var upcoming: {
        clock.date
        const t = Date.now()
        return Events.events
            .filter(e => !e.all_day && e.status !== "cancelled" && e.start_ts * 1000 >= t)
            .sort((a, b) => a.start_ts - b.start_ts)
            .slice(0, 3)
    }

    Text {
        text: "UP NEXT"
        color: Theme.muted
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 2
        font.letterSpacing: 2
    }
    Repeater {
        model: root.upcoming

        RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: Theme.gapSm

            Text {
                text: Qt.formatTime(new Date(modelData.start_ts * 1000), "HH:mm")
                color: Theme.accent
                font.family: Theme.font
                font.features: Theme.numeric
                font.pointSize: Theme.popupFontSize
            }
            Text {
                Layout.fillWidth: true
                text: modelData.title
                elide: Text.ElideRight
                color: Theme.foreground
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
            }
        }
    }
    Text {
        visible: root.upcoming.length === 0
        text: "nothing timed coming up"
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize
    }
}
