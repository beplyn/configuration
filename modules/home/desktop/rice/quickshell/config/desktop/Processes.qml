import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services

// The three processes using the most CPU right now.
DeskCard {
    id: root

    property var rows: []

    padding: Theme.padMd
    spacing: Theme.gapXs

    Process {
        id: ps
        command: ["sh", "-c", "ps -eo comm,pcpu --sort=-pcpu --no-headers | head -n 3"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.rows = text.trim().split("\n").filter(l => l !== "").map(l => {
                    const i = l.lastIndexOf(" ")
                    return { name: l.slice(0, i).trim(), cpu: Number(l.slice(i + 1)) }
                })
            }
        }
    }
    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: ps.running = true
    }

    Text {
        text: "BUSIEST NOW"
        color: Theme.muted
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 2
        font.letterSpacing: 2
    }
    Repeater {
        model: root.rows

        RowLayout {
            required property var modelData
            Layout.fillWidth: true

            Text {
                Layout.fillWidth: true
                text: modelData.name
                elide: Text.ElideRight
                color: Theme.foreground
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
            }
            Text {
                text: modelData.cpu.toFixed(1) + "%"
                color: modelData.cpu >= 50 ? Theme.red : Theme.subtext
                font.family: Theme.font
                font.features: Theme.numeric
                font.pointSize: Theme.popupFontSize
            }
        }
    }
}
