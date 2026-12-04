import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets

// Download and upload speed, with the download history as a graph.
DeskCard {
    id: root

    padding: Theme.padMd
    spacing: Theme.gapXs

    RowLayout {
        Layout.fillWidth: true

        Text {
            Layout.fillWidth: true
            text: "down " + Math.round(Stats.netDown) + " KB/s"
            color: Theme.blue
            font.family: Theme.font
            font.features: Theme.numeric
            font.pointSize: Theme.popupFontSize
        }
        Text {
            text: "up " + Math.round(Stats.netUp) + " KB/s"
            color: Theme.orange
            font.family: Theme.font
            font.features: Theme.numeric
            font.pointSize: Theme.popupFontSize
        }
    }

    Graph {
        Layout.fillWidth: true
        Layout.preferredHeight: 48
        values: Stats.downHistory
        color: Theme.blue
        // at least 16 KB/s of scale, so an idle link reads flat
        max: Math.max(16, Math.max(...Stats.downHistory))
    }
}
