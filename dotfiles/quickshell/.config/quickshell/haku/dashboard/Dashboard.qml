import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets

// The one panel for the bar, in three modes chosen from the switch at the top:
// Calendar (the month and the agenda), Daily (the streaks) and Monitor (every process).
// The controls and media stay on the right in the first two; the failed units and the
// last rebuild sit in the footer in all of them. Opens from the centre clock, the bar's
// pills and the hotkey.
Panel {
    id: root

    name: "dashboard"
    align: Qt.AlignHCenter
    exclusiveKeys: true
    cardWidth: 980
    // the bar's centre clock, same glyph and text as waybar's (default.nix)
    islandText: "󰅐  " + Qt.formatDateTime(clock.date, "ddd dd  HH:mm")
    spacing: Theme.gapMd

    // 0 calendar, 1 daily, 2 monitor. Kept until quickshell restarts.
    property int mode: 0
    readonly property var modes: ["Calendar", "Daily", "Monitor"]

    // processes are sampled only while the monitor is on screen
    Binding {
        target: Procs
        property: "active"
        value: root.open && root.mode === 2
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

    // --- top bar: the time, the mode, the host -----------------------------------
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.gapMd

        ColumnLayout {
            Layout.preferredWidth: 220
            spacing: 0

            Text {
                text: Qt.formatDateTime(clock.date, "HH:mm")
                color: Theme.foreground
                font.family: Theme.font
                font.features: Theme.numeric
                font.pointSize: Theme.popupFontSize + 18
                font.bold: true
            }
            Text {
                text: Qt.formatDateTime(clock.date, "dddd, d MMMM")
                color: Theme.accent
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
            }
        }

        Item { Layout.fillWidth: true }

        // one switch for the three modes; the highlight slides to the one in use
        Rectangle {
            id: modeSwitch
            readonly property real slot: 112
            implicitWidth: slot * root.modes.length + 8
            implicitHeight: 38
            radius: Theme.innerRadius
            color: Theme.surface

            Rectangle {
                id: thumb
                x: 4 + root.mode * modeSwitch.slot
                y: 4
                width: modeSwitch.slot
                height: modeSwitch.height - 8
                radius: Theme.innerRadius - 2
                color: Theme.alpha(Theme.accent, 0.2)
                border.width: Theme.borderWidth
                border.color: Theme.accent

                Behavior on x {
                    NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic }
                }
            }

            Row {
                x: 4
                y: 4

                Repeater {
                    model: root.modes

                    Item {
                        required property string modelData
                        required property int index
                        width: modeSwitch.slot
                        height: modeSwitch.height - 8

                        Text {
                            anchors.centerIn: parent
                            text: parent.modelData
                            color: root.mode === parent.index ? Theme.foreground : Theme.subtext
                            font.family: Theme.font
                            font.pointSize: Theme.popupFontSize
                            font.bold: root.mode === parent.index
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.mode = parent.index
                        }
                    }
                }
            }
        }

        Item { Layout.fillWidth: true }

        Text {
            Layout.preferredWidth: 220
            horizontalAlignment: Text.AlignRight
            text: Stats.hostname
            color: Theme.subtext
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize
        }
    }

    // --- body: the mode on the left, the controls on the right -------------------
    RowLayout {
        visible: root.mode !== 2
        Layout.fillWidth: true
        Layout.alignment: Qt.AlignTop
        spacing: Theme.gapMd

        ColumnLayout {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            spacing: Theme.gapMd

            Surface {
                Layout.fillWidth: true
                padding: Theme.padMd
                visible: root.mode === 0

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
                visible: root.mode === 0

                Agenda {
                    Layout.fillWidth: true
                    day: calendar.selected
                    active: root.open && root.mode === 0
                }
            }

            StreakTabs {
                Layout.fillWidth: true
                visible: root.mode === 1
                open: root.open && root.mode === 1
            }
        }

        ColumnLayout {
            Layout.preferredWidth: 380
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
        }
    }

    ProcessMonitor {
        Layout.fillWidth: true
        visible: root.mode === 2
    }

    // --- footer: the system's state, in every mode -------------------------------
    SystemHealth {
        Layout.fillWidth: true
    }
}
