import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services
import qs.widgets

// Desktop widgets on the wallpaper: clock, system load, now playing, and what the bar does not show (upcoming events, day and year progress, network speed).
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

    // the next three timed events from today on, earliest first
    readonly property var upcoming: {
        clock.date
        const t = Date.now()
        return Events.events
            .filter(e => !e.all_day && e.status !== "cancelled" && e.start_ts * 1000 >= t)
            .sort((a, b) => a.start_ts - b.start_ts)
            .slice(0, 3)
    }

    readonly property real dayFraction: (clock.date.getHours() * 60 + clock.date.getMinutes()) / 1440
    readonly property int yearLength: Math.round((new Date(clock.date.getFullYear() + 1, 0, 1) - new Date(clock.date.getFullYear(), 0, 1)) / 86400000)
    readonly property int yearDay: Math.floor((clock.date - new Date(clock.date.getFullYear(), 0, 1)) / 86400000) + 1
    readonly property real yearFraction: yearDay / yearLength
    readonly property string sunriseText: Qt.formatTime(NightLight.sunrise(clock.date), "HH:mm")
    readonly property string sunsetText: Qt.formatTime(NightLight.sunset(clock.date), "HH:mm")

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

        // --- what the bar does not show ---------------------------------------
        DeskCard {
            Layout.fillWidth: true
            padding: Theme.padMd
            spacing: Theme.gapXs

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

        DeskCard {
            Layout.fillWidth: true
            padding: Theme.padMd
            spacing: Theme.gapXs

            Bar {
                label: "day"
                fraction: root.dayFraction
                fill: Theme.yellow
                trailing: "sunrise " + root.sunriseText + "   sunset " + root.sunsetText
            }
            Bar {
                label: "year"
                fraction: root.yearFraction
                fill: Theme.green
                trailing: root.yearDay + " of " + root.yearLength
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
    }
}
