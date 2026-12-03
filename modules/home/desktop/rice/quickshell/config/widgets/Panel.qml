import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.services

// A dynamic island. Opened, it grows out of its pill on the bar into a card.
// Idle (idle: true), the pill stays up on the bar and shows pillText; clicking
// it opens the card. Outside clicks or Esc close the card.
PanelWindow {
    id: root

    // Key in Panels.current.
    required property string name
    // Where the island sits on the bar: Qt.AlignLeft, AlignHCenter or AlignRight.
    property int align: Qt.AlignRight
    property int cardWidth: 400
    // the pill's width when it has no text
    property int compactWidth: 56
    // stays up on the bar when closed
    property bool idle: false
    // the pill's label, when idle
    property string pillText: ""
    property alias spacing: body.spacing
    default property alias content: body.data

    readonly property bool open: Panels.current === name
    readonly property bool shown: open || idle
    readonly property int pillWidth: pillText !== "" ? pillMeasure.implicitWidth + Theme.padLg * 2 : compactWidth

    screen: Panels.screen
    visible: shown || card.opacity > 0
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusiveZone: 0
    color: "transparent"

    WlrLayershell.namespace: "haku-" + name
    // over the bar, so the card can grow across it
    WlrLayershell.layer: WlrLayer.Overlay
    // not exclusive, or waybar goes dead while a panel is open
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

    // open: everything outside the card closes it; idle: only the pill takes clicks
    mask: Region {
        item: root.open ? catcher : (root.idle ? card : null)
    }
    BackgroundEffect.blurRegion: Region {
        item: root.shown ? card : null
        radius: Theme.radius
    }

    MouseArea {
        id: catcher
        anchors.fill: parent
        onClicked: Panels.close()
    }

    Text {
        id: pillMeasure
        visible: false
        text: root.pillText
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize
        font.bold: true
    }

    Rectangle {
        id: card

        // the same spot as the pill: it grows from there, down over the bar
        x: root.align === Qt.AlignLeft ? Theme.gap * 2
            : root.align === Qt.AlignRight ? parent.width - width - Theme.gap * 2
            : Math.round((parent.width - width) / 2)
        y: Theme.gap
        width: root.open ? root.cardWidth : root.idle ? root.pillWidth : root.compactWidth
        height: root.open
            ? Math.min(body.implicitHeight + Theme.pad * 2, parent.height - y - Theme.gap)
            : Theme.barHeight

        // the bar islands' own corners and fill, so the pill is one of them
        radius: Theme.radius
        color: Theme.islandColor
        border.color: Theme.islandBorder
        border.width: Theme.borderWidth
        clip: true

        opacity: root.shown ? 1 : 0

        Behavior on width {
            NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
        Behavior on height {
            NumberAnimation { duration: Theme.slow; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
        }
        // no fade on the way open: the card is already over the pill
        Behavior on opacity {
            NumberAnimation { duration: root.open ? 0 : Theme.slow; easing.type: Easing.OutCubic }
        }

        focus: root.open
        Keys.onEscapePressed: Panels.close()

        // the pill's label, gone once the card is open
        Text {
            anchors.centerIn: parent
            text: root.pillText
            opacity: root.open ? 0 : 1
            color: Theme.foreground
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize
            font.bold: true

            Behavior on opacity {
                NumberAnimation { duration: Theme.fast }
            }
        }

        // a click on the pill opens it; on the open card it's absorbed here,
        // below the body so its controls still get their clicks
        MouseArea {
            anchors.fill: parent
            onClicked: if (!root.open) Panels.open(root.name)
        }

        ColumnLayout {
            id: body
            anchors.fill: parent
            anchors.margins: Theme.pad
            spacing: Theme.gapMd
            // the contents arrive once the card has opened
            opacity: root.open ? 1 : 0

            Behavior on opacity {
                NumberAnimation { duration: Theme.fast; easing.type: Easing.OutCubic }
            }
        }
    }
}
