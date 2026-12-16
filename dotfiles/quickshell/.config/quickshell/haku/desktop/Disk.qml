import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.services

// How full the root and home disks are.
DeskCard {
    id: root

    property var disks: []

    padding: Theme.padMd
    spacing: Theme.gapXs

    Process {
        id: df
        command: ["sh", "-c", "df -P / /home 2>/dev/null | tail -n +2 | sort -u -k6,6"]
        stdout: StdioCollector {
            onStreamFinished: {
                root.disks = text.trim().split("\n").filter(l => l !== "").map(l => {
                    const f = l.trim().split(/\s+/)
                    return { mount: f[5], used: Number(f[4].replace("%", "")), total: Number(f[1]) / 1048576 }
                })
            }
        }
    }
    Timer {
        interval: 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: df.running = true
    }

    Text {
        text: "DISK"
        color: Theme.muted
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 2
        font.letterSpacing: 2
    }
    Repeater {
        model: root.disks

        ColumnLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: 3

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: modelData.mount
                    color: Theme.foreground
                    font.family: Theme.font
                    font.pointSize: Theme.popupFontSize
                }
                Text {
                    text: modelData.used + "% of " + Math.round(modelData.total) + " GiB"
                    color: modelData.used >= 90 ? Theme.red : Theme.subtext
                    font.family: Theme.font
                    font.features: Theme.numeric
                    font.pointSize: Theme.popupFontSize - 1
                }
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 6
                radius: 3
                color: Theme.surface

                Rectangle {
                    width: parent.width * Math.min(1, modelData.used / 100)
                    height: parent.height
                    radius: 3
                    color: modelData.used >= 90 ? Theme.red : Theme.cyan
                }
            }
        }
    }
}
