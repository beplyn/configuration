import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services

// floating card under waybar; outside clicks or Esc close it
PanelWindow {
    id: root

    // Key in Panels.current.
    required property string name
    // Where the card hangs from waybar: Qt.AlignLeft, AlignHCenter or AlignRight.
    property int align: Qt.AlignRight
    property int cardWidth: 400
    property alias spacing: body.spacing
    default property alias content: body.data

    readonly property bool open: Panels.current === name

    screen: Panels.screen
    visible: open || card.opacity > 0
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.namespace: "haku-" + name
    WlrLayershell.layer: WlrLayer.Top
    // not exclusive, or waybar goes dead while a panel is open
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region {
        item: root.open ? catcher : null
    }
    BackgroundEffect.blurRegion: Region {
        item: root.open ? card : null
        radius: Theme.islandRadius
    }

    MouseArea {
        id: catcher
        anchors.fill: parent
        onClicked: Panels.close()
    }

    Rectangle {
        id: card

        x: root.align === Qt.AlignLeft ? Theme.gap
            : root.align === Qt.AlignRight ? parent.width - width - Theme.gap
            : Math.round((parent.width - width) / 2)
        // hangs below the bar, grows out of its top edge like a dynamic island
        y: Theme.gap * 2 + Theme.barHeight
        width: root.cardWidth
        height: Math.min(body.implicitHeight + Theme.pad * 2, parent.height - y - Theme.gap)

        radius: Theme.islandRadius
        color: Theme.cardColor
        border.color: Theme.cardBorder
        border.width: Theme.borderWidth
        clip: true

        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.6
        transformOrigin: Item.Top

        Behavior on opacity {
            NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic }
        }
        Behavior on y {
            NumberAnimation { duration: Theme.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.easing }
        }
        // a little overshoot as it settles, like the island springing open
        Behavior on scale {
            NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 1.15 }
        }
        Behavior on height {
            NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic }
        }

        focus: root.open
        Keys.onEscapePressed: Panels.close()

        // Keeps clicks on the card from reaching the catcher.
        MouseArea {
            anchors.fill: parent
        }

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: Theme.pad
            spacing: Theme.gapMd
        }
    }
}
