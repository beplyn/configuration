import QtQuick
import QtQuick.Layouts
import qs.services
import qs.widgets

// The playing track, with previous / play-pause / next. Nothing else:
// the control centre stays quiet.
Rectangle {
    id: root

    readonly property var player: Session.player

    implicitHeight: 56
    radius: Theme.innerRadius
    color: Theme.alpha(Theme.foreground, 0.05)

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.padMd
        anchors.rightMargin: Theme.padSm
        spacing: Theme.gapSm

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Text {
                Layout.fillWidth: true
                text: root.player?.trackTitle ?? ""
                elide: Text.ElideRight
                color: Theme.foreground
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
                font.bold: true
            }
            Text {
                Layout.fillWidth: true
                text: root.player?.trackArtist ?? ""
                elide: Text.ElideRight
                color: Theme.subtext
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize - 1
            }
        }

        IconButton {
            icon: Icons.previous
            size: 30
            onClicked: root.player?.previous()
        }
        IconButton {
            icon: root.player?.isPlaying ? Icons.pause : Icons.play
            size: 30
            filled: root.player?.isPlaying ?? false
            onClicked: root.player?.togglePlaying()
        }
        IconButton {
            icon: Icons.next
            size: 30
            onClicked: root.player?.next()
        }
    }
}
