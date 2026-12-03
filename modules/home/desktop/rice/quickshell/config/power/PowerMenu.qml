import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.services
import qs.widgets

// Session menu, a dynamic island: arrows or Tab move, Enter or a letter picks,
// Escape cancels. Log out, reboot and shut down ask twice.
Panel {
    id: root

    name: "power"
    align: Qt.AlignRight
    cardWidth: 300
    compactWidth: 56
    // opened from a keybind, so it needs the keys without a click first
    exclusiveKeys: true

    property int current: 0
    // the row waiting for its second press, or -1
    property int armed: -1

    readonly property var actions: [
        { key: "L", icon: Icons.lock, label: "Lock", verb: "lock", tint: Theme.accent, confirm: false, act: () => Session.lock() },
        { key: "S", icon: Icons.sleep, label: "Sleep", verb: "sleep", tint: Theme.blue, confirm: false, act: () => Session.suspend() },
        { key: "E", icon: Icons.exit, label: "Log out", verb: "log out", tint: Theme.yellow, confirm: true, act: () => Session.logout() },
        { key: "R", icon: Icons.reboot, label: "Reboot", verb: "reboot", tint: Theme.orange, confirm: true, act: () => Session.reboot() },
        { key: "P", icon: Icons.power, label: "Shut down", verb: "shut down", tint: Theme.red, confirm: true, act: () => Session.poweroff() }
    ]

    function select(i) {
        current = (i + actions.length) % actions.length
        if (armed !== current) armed = -1
    }

    function choose(i) {
        select(i)
        const a = actions[i]
        if (a.confirm && armed !== i) {
            armed = i
            return
        }
        Panels.close()
        a.act()
    }

    onOpenChanged: {
        current = 0
        armed = -1
        if (open) keys.forceActiveFocus()
    }

    // the key handling lives in a focus scope inside the card, so it gets the keys
    FocusScope {
        id: keys
        Layout.fillWidth: true
        implicitHeight: list.implicitHeight

        Keys.onUpPressed: root.select(root.current - 1)
        Keys.onDownPressed: root.select(root.current + 1)
        Keys.onTabPressed: root.select(root.current + 1)
        Keys.onBacktabPressed: root.select(root.current - 1)
        Keys.onReturnPressed: root.choose(root.current)
        Keys.onEnterPressed: root.choose(root.current)
        Keys.onPressed: e => {
            const i = root.actions.findIndex(a => a.key === e.text.toUpperCase())
            if (i < 0) return
            root.choose(i)
            e.accepted = true
        }

        ColumnLayout {
            id: list
            width: parent.width
            spacing: Theme.gapSm

            // --- who, and how long ---------------------------------------
            Text {
                Layout.fillWidth: true
                text: "Goodbye, " + (Quickshell.env("USER") ?? "")
                color: Theme.foreground
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize + 4
                font.bold: true
            }
            Text {
                Layout.fillWidth: true
                Layout.bottomMargin: Theme.gapXs
                text: Icons.uptime + "  up " + Stats.uptime
                color: Theme.subtext
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize - 1
            }

            // --- actions: one row each -------------------------------------
            Repeater {
                model: root.actions

                Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool selected: root.current === index
                    readonly property bool isArmed: root.armed === index

                    Layout.fillWidth: true
                    implicitHeight: 52
                    radius: Theme.innerRadius
                    color: isArmed ? modelData.tint
                        : selected ? Theme.alpha(modelData.tint, 0.14)
                        : "transparent"
                    border.width: Theme.borderWidth
                    border.color: selected ? modelData.tint : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: Theme.fast }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: Theme.padSm
                        anchors.rightMargin: Theme.padSm
                        spacing: Theme.gapMd

                        // the glyph in a soft disc
                        Rectangle {
                            implicitWidth: 34
                            implicitHeight: 34
                            radius: height / 2
                            color: row.isArmed ? Theme.alpha(Theme.background, 0.2)
                                : Theme.alpha(row.modelData.tint, 0.14)

                            Text {
                                anchors.centerIn: parent
                                text: row.modelData.icon
                                color: row.isArmed ? Theme.background : row.modelData.tint
                                font.family: Theme.font
                                font.pointSize: Theme.iconMd
                            }
                        }

                        Text {
                            Layout.fillWidth: true
                            text: row.isArmed ? "Press again to " + row.modelData.verb : row.modelData.label
                            elide: Text.ElideRight
                            color: row.isArmed ? Theme.background : Theme.foreground
                            font.family: Theme.font
                            font.pointSize: Theme.popupFontSize
                            font.bold: true
                        }

                        // the key that picks it
                        Text {
                            text: row.modelData.key
                            color: row.isArmed ? Theme.background : Theme.muted
                            font.family: Theme.font
                            font.pointSize: Theme.popupFontSize - 2
                            font.bold: true
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.select(row.index)
                        onClicked: root.choose(row.index)
                    }
                }
            }

            // --- hint -----------------------------------------------------
            Text {
                Layout.fillWidth: true
                Layout.topMargin: Theme.gapXs
                horizontalAlignment: Text.AlignHCenter
                text: root.armed >= 0
                    ? "Press again to confirm  ·  Esc to cancel"
                    : "↑ ↓ select  ·  Enter or a letter  ·  Esc"
                color: root.armed >= 0 ? root.actions[root.armed].tint : Theme.subtext
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize - 2
                wrapMode: Text.WordWrap
            }
        }
    }
}
