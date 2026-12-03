import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

// Desktop widgets on the wallpaper: clock, system load, now playing.
// Background layer and click-through, so windows and the bar sit above them.
PanelWindow {
    id: root

    screen: Quickshell.screens[0] ?? null
    anchors {
        top: true
        right: true
    }
    margins {
        // below the bar, on the same gap as the panels
        top: Theme.gap * 2 + Theme.barHeight
        right: Theme.gap * 2
    }
    implicitWidth: 260
    implicitHeight: column.implicitHeight
    // measure from the screen's top edge, not below waybar's reserved space
    exclusionMode: ExclusionMode.Ignore
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.namespace: "haku-desktop"
    WlrLayershell.layer: WlrLayer.Background

    mask: Region {}

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    ColumnLayout {
        id: column
        width: parent.width
        spacing: Theme.gapSm

        DeskCard {
            Layout.fillWidth: true
            padding: Theme.padMd

            Text {
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Theme.foreground
                font.family: Theme.font
                font.features: Theme.numeric
                font.pointSize: Theme.popupFontSize + 26
                font.bold: true
            }
            Text {
                text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                color: Theme.accent
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
            }
        }

        DeskCard {
            Layout.fillWidth: true
            padding: Theme.padMd
            spacing: Theme.gapXs

            RowLayout {
                Layout.fillWidth: true
                Text {
                    Layout.fillWidth: true
                    text: "CPU " + Stats.cpu + "%"
                    color: Theme.blue
                    font.family: Theme.font
                    font.features: Theme.numeric
                    font.pointSize: Theme.popupFontSize
                }
                Text {
                    text: "RAM " + Stats.memory + "%"
                    color: Theme.cyan
                    font.family: Theme.font
                    font.features: Theme.numeric
                    font.pointSize: Theme.popupFontSize
                }
            }

            Graph {
                Layout.fillWidth: true
                Layout.preferredHeight: 56
                values: Stats.cpuHistory
                color: Theme.blue
            }
        }

        DeskCard {
            Layout.fillWidth: true
            visible: Session.player !== null
            padding: Theme.padMd

            Text {
                Layout.fillWidth: true
                text: Session.player?.trackTitle ?? ""
                elide: Text.ElideRight
                color: Theme.foreground
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
            }
            Text {
                Layout.fillWidth: true
                text: Session.player?.trackArtist ?? ""
                elide: Text.ElideRight
                color: Theme.subtext
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize - 1
            }
        }
    }
}
