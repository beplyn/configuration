import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import qs.services
import qs.widgets

// The Wi-Fi list: fold it open to scan, click a network to join, type a password when asked.
// Shown by the network menu and the dashboard.
Surface {
    id: root

    // the card this list sits in is open; scanning only happens then
    property bool open: false

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    // Connected first, then strongest; hidden SSIDs dropped. The network taking a password
    // always stays in, or its row (and the half-typed password) would vanish when it drops
    // out of the top 8 in a crowded area.
    readonly property var wifiNetworks: {
        if (!wifi) return []
        const top = wifi.networks.values
            .filter(n => n.name !== "")
            .sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength))
            .slice(0, 8)
        if (pskTarget && !top.includes(pskTarget)) top.push(pskTarget)
        return top
    }
    // Network list stays folded so it doesn't push the sliders off screen.
    property bool networksOpen: false
    // The secured network waiting for a password, if any.
    property var pskTarget: null
    property string wifiError: ""
    onPskTargetChanged: wifiError = ""

    onOpenChanged: {
        networksOpen = false
        pskTarget = null
    }

    // Scan only while the list is on screen, and not while a password is being typed,
    // so the rows hold still under the prompt.
    Binding {
        target: root.wifi
        property: "scannerEnabled"
        value: root.open && root.networksOpen && Networking.wifiEnabled && root.pskTarget === null
        when: root.wifi !== null
    }

    // Quickshell only does PSK, so enterprise (username) networks go through nmcli.
    Process {
        id: eapJoin
        property string ssid: ""
        stderr: StdioCollector { id: eapErr }
        onExited: code => {
            if (code !== 0)
                root.wifiError = ssid + ": " + (eapErr.text.trim().split("\n").pop() || "authentication failed")
        }
    }
    function joinEap(network, identity, password) {
        wifiError = ""
        eapJoin.ssid = network.name
        eapJoin.environment = { EAP_IDENTITY: identity, EAP_PASSWORD: password }
        eapJoin.command = [Theme.bin.eapConnect, network.name]
        eapJoin.running = true
    }

    // One line of the wi-fi credential prompt.
    component Field: Rectangle {
        property alias input: field
        property alias hint: hintText.text
        property alias echoMode: field.echoMode
        signal accepted()
        signal escaped()

        Layout.fillWidth: true
        implicitHeight: 34
        radius: Theme.innerRadius - 2
        color: Theme.alpha(Theme.background, 0.6)
        border.color: field.activeFocus ? Theme.accent : Theme.surface
        border.width: Theme.borderWidth

        TextInput {
            id: field
            anchors.fill: parent
            anchors.leftMargin: Theme.padSm
            anchors.rightMargin: Theme.padSm
            verticalAlignment: TextInput.AlignVCenter
            color: Theme.foreground
            font.family: Theme.font
            font.pointSize: Theme.popupFontSize
            clip: true
            onVisibleChanged: if (visible) text = ""
            onAccepted: parent.accepted()
            Keys.onEscapePressed: parent.escaped()

            Text {
                id: hintText
                anchors.verticalCenter: parent.verticalCenter
                visible: field.text === ""
                color: Theme.muted
                font: field.font
            }
        }
    }

    Layout.fillWidth: true
    visible: true && root.wifi !== null && Networking.wifiEnabled
    spacing: Theme.gapXs

    // Click to fold the list open.
    Item {
        Layout.fillWidth: true
        implicitHeight: networksHeader.implicitHeight

        RowLayout {
            id: networksHeader
            anchors.fill: parent

            Heading {
                Layout.fillWidth: true
                text: "Wi-Fi networks"
            }
            Text {
                text: root.networksOpen ? Icons.chevronUp : Icons.chevronDown
                color: Theme.subtext
                font.family: Theme.font
                font.pointSize: Theme.popupFontSize
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.networksOpen = !root.networksOpen
                root.pskTarget = null
            }
        }
    }

    Text {
        visible: root.networksOpen && root.wifiNetworks.length === 0
        Layout.topMargin: Theme.gapXs
        text: "Scanning…"
        color: Theme.subtext
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 1
    }

    Repeater {
        // ScriptModel keeps rows (and a half-typed password) across scan updates.
        model: ScriptModel {
            values: root.networksOpen ? root.wifiNetworks : []
        }

        ColumnLayout {
            id: entry
            required property var modelData
            readonly property bool secured: modelData.security !== WifiSecurityType.Open
                && modelData.security !== WifiSecurityType.Owe
            // 802.1X: wants a username as well as a password.
            readonly property bool enterprise: modelData.security === WifiSecurityType.Wpa2Eap
                || modelData.security === WifiSecurityType.WpaEap
            readonly property bool joining: eapJoin.running && eapJoin.ssid === modelData.name
            readonly property bool asking: root.pskTarget === modelData

            Layout.fillWidth: true
            spacing: Theme.gapXs

            Connections {
                target: entry.modelData
                function onConnectionFailed(reason) {
                    root.wifiError = entry.modelData.name + ": " + ConnectionFailReason.toString(reason)
                }
            }

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 34
                radius: Theme.innerRadius - 2
                color: row.containsMouse ? Theme.hover : "transparent"

                Behavior on color {
                    ColorAnimation { duration: Theme.fast }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Theme.gapSm
                    anchors.rightMargin: Theme.gapSm
                    spacing: Theme.padSm

                    Text {
                        text: Icons.level(Icons.wifiLevels, entry.modelData.signalStrength * 100)
                        horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            Layout.preferredWidth: Theme.iconBox
                        color: entry.modelData.connected ? Theme.activeColor : Theme.foreground
                        font.family: Theme.font
                        font.pointSize: Theme.iconSm
                    }
                    Text {
                        Layout.fillWidth: true
                        text: entry.modelData.name
                        elide: Text.ElideRight
                        color: entry.modelData.connected ? Theme.activeColor : Theme.foreground
                        font.family: Theme.font
                        font.pointSize: Theme.popupFontSize
                        font.bold: entry.modelData.connected
                    }
                    Text {
                        text: entry.modelData.stateChanging || entry.joining ? "…"
                            : entry.modelData.connected ? Icons.check
                            : entry.modelData.known ? "Saved"
                            : entry.secured ? Icons.lock : ""
                        color: Theme.subtext
                        font.family: Theme.font
                        font.pointSize: Theme.popupFontSize - 1
                    }
                }

                MouseArea {
                    id: row
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        const n = entry.modelData
                        if (entry.joining) return
                        root.wifiError = ""
                        if (n.connected) n.disconnect()
                        else if (n.known || !entry.secured) n.connect()
                        else root.pskTarget = entry.asking ? null : n
                    }
                }
            }

            // password prompt for a new network; enterprise asks a username first
            function submit() {
                const pass = psk.input.text
                if (pass === "") return
                if (entry.enterprise) {
                    const user = identity.input.text
                    if (user === "") { identity.input.forceActiveFocus(); return }
                    root.joinEap(entry.modelData, user, pass)
                } else {
                    entry.modelData.connectWithPsk(pass)
                }
                root.pskTarget = null
            }

            onAskingChanged: if (asking) Qt.callLater(() => (enterprise ? identity : psk).input.forceActiveFocus())

            Field {
                id: identity
                visible: entry.asking && entry.enterprise
                hint: "Username, then Enter"
                onAccepted: if (input.text !== "") psk.input.forceActiveFocus()
                onEscaped: root.pskTarget = null
            }
            Field {
                id: psk
                visible: entry.asking
                echoMode: TextInput.Password
                hint: "Password, then Enter"
                onAccepted: entry.submit()
                onEscaped: root.pskTarget = null
            }
        }
    }

    Text {
        visible: root.wifiError !== ""
        Layout.fillWidth: true
        Layout.topMargin: Theme.gapXs
        text: root.wifiError
        wrapMode: Text.Wrap
        color: Theme.red
        font.family: Theme.font
        font.pointSize: Theme.popupFontSize - 1
    }
}
