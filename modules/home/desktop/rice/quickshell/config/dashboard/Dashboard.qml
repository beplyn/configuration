import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets

// The one panel for the bar: the time and date, calendar and agenda on the
// left; quick settings, media and system stats on the right. Opens from the
// centre clock, and from the bar's pills and the hotkey.
Panel {
    id: root

    name: "dashboard"
    align: Qt.AlignHCenter
    cardWidth: 980
    // the bar's centre clock, same glyph and text as waybar's (default.nix)
    islandText: "󰅐  " + Qt.formatDateTime(clock.date, "ddd dd  HH:mm")
    spacing: Theme.gapMd

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    RowLayout {
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: Theme.gapMd

        // --- left: when it is, and what is coming --------------------------
        ColumnLayout {
            Layout.preferredWidth: 380
            Layout.alignment: Qt.AlignTop
            spacing: Theme.gapMd

            RowLayout {
                Layout.fillWidth: true
                Layout.leftMargin: Theme.gapXs
                Layout.rightMargin: Theme.gapXs

                ColumnLayout {
                    spacing: -Theme.gapXs / 2

                    Text {
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        color: Theme.foreground
                        font.family: Theme.font
                        font.features: Theme.numeric
                        font.pointSize: Theme.popupFontSize + 20
                        font.bold: true
                    }
                    Text {
                        text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                        color: Theme.accent
                        font.family: Theme.font
                        font.pointSize: Theme.popupFontSize + 2
                    }
                }

                Item { Layout.fillWidth: true }

                ColumnLayout {
                    Layout.alignment: Qt.AlignBottom
                    spacing: Theme.gapXs

                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: (Quickshell.env("USER") ?? "") + "@" + Stats.hostname
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pointSize: Theme.popupFontSize
                    }
                    Text {
                        Layout.alignment: Qt.AlignRight
                        text: Icons.uptime + "  up " + Stats.uptime
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pointSize: Theme.popupFontSize
                    }
                }
            }

            Surface {
                Layout.fillWidth: true
                padding: Theme.padMd

                Calendar {
                    id: calendar
                    Layout.fillWidth: true
                    today: clock.date
                    // back to the current month whenever the dashboard opens
                    resetOn: root.open
                }
            }

            Surface {
                Layout.fillWidth: true
                padding: Theme.gapMd

                Agenda {
                    Layout.fillWidth: true
                    day: calendar.selected
                    active: root.open
                }
            }
        }

        // --- right: controls, media, stats ----------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: Theme.gapMd

            ControlContent {
                Layout.fillWidth: true
                open: root.open
            }

            MediaPlayer {
                Layout.fillWidth: true
                active: root.open
            }

            SystemHealth {
                Layout.fillWidth: true
            }

            Surface {
                Layout.fillWidth: true
                padding: Theme.padMd

                RowLayout {
                    Layout.fillWidth: true

                    StatRing {
                        Layout.fillWidth: true
                        icon: Icons.cpu
                        label: "CPU"
                        value: Stats.cpu / 100
                        text: Stats.cpu + "%"
                        color: Stats.cpu >= 90 ? Theme.red : Stats.cpu >= 70 ? Theme.yellow : Theme.blue
                    }
                    StatRing {
                        Layout.fillWidth: true
                        icon: Icons.memory
                        label: Stats.memUsedGiB.toFixed(1) + " GiB"
                        value: Stats.memory / 100
                        text: Stats.memory + "%"
                        color: Stats.memory >= 90 ? Theme.red : Stats.memory >= 75 ? Theme.yellow : Theme.cyan
                    }
                    StatRing {
                        Layout.fillWidth: true
                        visible: Stats.hasTemperature
                        icon: Icons.temperature
                        label: "Temp"
                        // 30–100 °C mapped onto the ring
                        value: (Stats.temperature - 30) / 70
                        text: Stats.temperature + "°"
                        color: Stats.temperature >= 85 ? Theme.red : Theme.orange
                    }
                }
            }
        }
    }
}
