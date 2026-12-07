import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets

// Commits across every repo: the days in a row with one, and today's count.
Surface {
    id: root

    padding: Theme.padMd
    spacing: Theme.gapXs

    function key(d) {
        return Qt.formatDate(d, "yyyy-MM-dd")
    }

    // Today's count, or 0 if none yet; a streak still counts when today is empty.
    readonly property int today: Commits.counts[key(new Date())] || 0
    readonly property int streak: {
        const counts = Commits.counts
        const now = new Date()
        let i = today > 0 ? 0 : 1
        let n = 0
        while ((counts[key(new Date(now.getFullYear(), now.getMonth(), now.getDate() - i))] || 0) > 0) {
            n++
            i++
        }
        return n
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.gapMd

        Repeater {
            model: [
                { value: root.streak, label: "day streak" },
                { value: root.today, label: root.today === 1 ? "commit today" : "commits today" }
            ]

            ColumnLayout {
                required property var modelData
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: String(modelData.value)
                    color: Theme.foreground
                    font.family: Theme.font
                    font.features: Theme.numeric
                    font.pointSize: Theme.popupFontSize + 10
                    font.bold: true
                }
                Text {
                    text: modelData.label
                    color: Theme.subtext
                    font.family: Theme.font
                    font.pointSize: Theme.popupFontSize - 1
                }
            }
        }
    }
}
