import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services

// A dynamic island: a pill over the bar that stretches into the card when
// open and folds back into the pill when closed. Outside clicks or Esc close it.
PanelWindow {
    id: root

    // Key in Panels.current.
    required property string name
    // Where the island sits on the bar: Qt.AlignLeft, AlignHCenter or AlignRight.
    property int align: Qt.AlignRight
    property int cardWidth: 400
    // the pill's width before it opens
    // the bar's centre island is about this wide; the pill matches it
    property int compactWidth: 180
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
    // over the bar, so the island can grow across it
    WlrLayershell.layer: WlrLayer.Overlay
    // not exclusive, or waybar goes dead while a panel is open
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    mask: Region {
        item: root.open ? catcher : null
    }
    BackgroundEffect.blurRegion: Region {
        item: root.open ? card : null
        radius: Theme.radius
    }

    MouseArea {
        id: catcher
        anchors.fill: parent
        onClicked: Panels.close()
    }

    Rectangle {
        id: card

        // the island grows from its spot on the bar, the same edge it sits on
        x: root.align === Qt.AlignLeft ? Theme.gap * 2
            : root.align === Qt.AlignRight ? parent.width - width - Theme.gap * 2
            : Math.round((parent.width - width) / 2)
        y: Theme.gap
        width: root.open ? root.cardWidth : root.compactWidth
        height: root.open
            ? Math.min(body.implicitHeight + Theme.pad * 2, parent.height - y - Theme.gap)
            : Theme.barHeight

        // the bar island's own corners, so the card reads as the island grown out
        radius: Theme.radius
        color: Theme.cardColor
        border.color: Theme.cardBorder
        border.width: Theme.borderWidth
        clip: true

        opacity: root.open ? 1 : 0

        Behavior on width {
            NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
        Behavior on height {
            NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
        // appears at once over the bar's island, and folds away after it shrinks
        Behavior on opacity {
            NumberAnimation { duration: root.open ? 0 : Theme.slow; easing.type: Easing.OutCubic }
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
            // the contents arrive once the island has mostly opened
            opacity: root.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic }
            }
        }
    }
}
