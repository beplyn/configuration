import QtQuick
import QtQuick.Layouts
import Quickshell.Networking
import qs.services
import qs.widgets

// Opened from waybar's network pill: the link, Wi-Fi and VPN, without the rest of the dashboard.
Panel {
    id: root

    name: "network"
    align: Qt.AlignRight
    cardWidth: 380

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    readonly property var wifiNetwork: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property bool wiredUp: wired?.connected ?? false
    readonly property string mode: wiredUp ? "ethernet"
        : (wifi && Networking.wifiEnabled) ? "wifi" : "offline"

    component Label: Text {
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 1
    }

    // --- header ----------------------------------------------------------
    RowLayout {
        Layout.fillWidth: true
        spacing: Theme.gapMd

        Rectangle {
            implicitWidth: 42
            implicitHeight: 42
            radius: Theme.innerRadius
            color: Theme.alpha(root.mode === "offline" ? Theme.red : Theme.green, 0.18)

            Text {
                anchors.centerIn: parent
                text: root.mode === "ethernet" ? Icons.ethernet
                    : root.mode === "wifi" ? Icons.wifi
                    : Icons.wifiOff
                color: root.mode === "offline" ? Theme.red : Theme.green
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize + 6
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0

            Text {
                text: root.mode === "ethernet" ? "Ethernet" : root.mode === "wifi" ? "Wi-Fi" : "Offline"
                color: Theme.foreground
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize + 2
                font.bold: true
            }
            Label {
                text: root.mode === "ethernet" ? (root.wired.name ?? "")
                    : root.mode === "wifi" ? (root.wifiNetwork?.name ?? "Not connected")
                    : "Wi-Fi and cable off"
            }
        }
    }

    // --- details -----------------------------------------------------------
    GridLayout {
        Layout.fillWidth: true
        columns: 2
        rowSpacing: Theme.gapSm
        columnSpacing: Theme.gapSm

        Repeater {
            model: [
                { label: "Link", value: root.wired?.hasLink ? "Cable in" : "No cable" },
                { label: "Speed", value: root.wiredUp && root.wired.linkSpeed > 0 ? root.wired.linkSpeed + " Mb/s" : "–" }
            ]

            Surface {
                required property var modelData
                Layout.fillWidth: true
                spacing: Theme.gapXs

                Label { text: modelData.label }
                Text {
                    text: modelData.value
                    color: Theme.foreground
                    font.family: Theme.font
                    font.pointSize: Theme.popupFontSize + 1
                    font.bold: true
                }
            }
        }
    }

    // --- switches ----------------------------------------------------------
    IconButton {
        Layout.fillWidth: true
        visible: root.wifi !== null
        icon: Networking.wifiEnabled ? Icons.wifi : Icons.wifiOff
        label: Networking.wifiEnabled ? "Wi-Fi on" : "Wi-Fi off"
        filled: Networking.wifiEnabled
        onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
    }

    WifiList {
        Layout.fillWidth: true
        open: root.open
    }

    IconButton {
        Layout.fillWidth: true
        visible: true && VPN.available
        icon: Icons.vpn
        label: VPN.active ? "VPN on" : "VPN off"
        filled: VPN.active
        onClicked: VPN.toggle()
    }

    // --- vpn details while the tunnel is up -----------------------------------
    Surface {
        Layout.fillWidth: true
        visible: VPN.active
        spacing: Theme.gapXs

        Label { text: "Public IP" }
        Text {
            text: VPN.exit?.ip ?? ""
            color: Theme.foreground
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize
        }
        Label {
            text: [VPN.exit?.city, VPN.exit?.country].filter(s => s).join(", ")
        }
    }
}
