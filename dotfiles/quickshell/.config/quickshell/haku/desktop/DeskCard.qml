import QtQuick
import QtQuick.Layouts
import qs.services

// One card on the desktop: the panels' look, sized to its content.
Rectangle {
    id: root

    property int padding: Theme.padMd
    property alias spacing: body.spacing
    default property alias content: body.data

    Layout.fillWidth: true
    implicitWidth: 260
    implicitHeight: body.implicitHeight + padding * 2
    radius: Theme.radius
    color: Theme.cardColor
    border.width: Theme.borderWidth
    border.color: Theme.cardBorder

    ColumnLayout {
        id: body
        anchors.fill: parent
        anchors.margins: root.padding
        spacing: Theme.gapSm
    }
}
