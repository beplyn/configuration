import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets

// The one panel for the bar: the time and date, calendar and agenda on the
// left; quick settings and media on the right. Opens from the
// centre clock, and from the bar's pills and the hotkey.
Panel {
    id: root

    name: "dashboard"
    align: Qt.AlignHCenter
    cardWidth: 980
    // the bar's centre clock, same glyph and text as waybar's (default.nix)
    islandText: "󰅐  " + Qt.formatDateTime(clock.date, "ddd dd  HH:mm")
    spacing: Theme.gapMd

    // 0: calendar, agenda, failed units; 1: the daily stats. Kept until quickshell restarts.
    property int view: 0
    // the whole dashboard becomes a process monitor while this is on
    property bool monitor: false

    // processes are sampled only while the monitor is on screen
    Binding {
        target: Procs
        property: "active"
        value: root.open && root.monitor
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // --- top: the switch to the process monitor ---------------------------------
    RowLayout {
        Layout.fillWidth: true

        Item { Layout.fillWidth: true }

        Rectangle {
            id: monitorButton
            implicitWidth: monitorLabel.implicitWidth + 28
            implicitHeight: 28
            radius: Theme.innerRadius - 2
            color: root.monitor ? Theme.alpha(Theme.accent, 0.18)
                : monitorArea.containsMouse ? Theme.hover : "transparent"
            border.width: Theme.borderWidth
            border.color: root.monitor ? Theme.accent : "transparent"

            Behavior on color {
                ColorAnimation { duration: Theme.fast }
            }

            Text {
                id: monitorLabel
                anchors.centerIn: parent
                text: "Monitor"
                color: root.monitor ? Theme.foreground : Theme.subtext
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize - 1
                font.bold: root.monitor
            }

            MouseArea {
                id: monitorArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.monitor = !root.monitor
            }
        }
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
            visible: !root.monitor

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

            // one view at a time: the calendar, or the daily stats
            RowLayout {
                Layout.fillWidth: true
                spacing: Theme.gapXs

                Repeater {
                    model: ["Calendar", "Daily"]

                    Rectangle {
                        required property string modelData
                        required property int index
                        readonly property bool selected: index === root.view

                        Layout.fillWidth: true
                        implicitHeight: 32
                        radius: Theme.innerRadius - 2
                        color: selected ? Theme.alpha(Theme.accent, 0.18)
                            : choiceArea.containsMouse ? Theme.hover : "transparent"

                        Behavior on color {
                            ColorAnimation { duration: Theme.fast }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData
                            color: parent.selected ? Theme.foreground : Theme.subtext
                            font.family: Theme.font
                            font.pointSize: Theme.popupFontSize
                            font.bold: parent.selected
                        }

                        MouseArea {
                            id: choiceArea
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.view = index
                        }
                    }
                }
            }

            Surface {
                Layout.fillWidth: true
                padding: Theme.padMd
                visible: root.view === 0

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
                visible: root.view === 0

                Agenda {
                    Layout.fillWidth: true
                    day: calendar.selected
                    active: root.open && root.view === 0
                }
            }

            StreakTabs {
                Layout.fillWidth: true
                visible: root.view === 1
                open: root.open && root.view === 1
            }

            SystemHealth {
                Layout.fillWidth: true
                visible: root.view === 0
            }
        }

        // --- right: controls, media ------------------------------------------
        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: Theme.gapMd
            visible: !root.monitor

            ControlContent {
                Layout.fillWidth: true
                open: root.open
            }

            MediaPlayer {
                Layout.fillWidth: true
                active: root.open
            }
        }

        ProcessMonitor {
            Layout.fillWidth: true
            visible: root.monitor
        }
    }
}
