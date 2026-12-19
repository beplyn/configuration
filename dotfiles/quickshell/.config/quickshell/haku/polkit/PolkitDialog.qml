pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Polkit
import Quickshell.Wayland
import qs.services

// The polkit agent: when something asks for admin rights (pkexec, a system
// setting), a dimmed screen and a card ask for the password. It registers only
// while hyprpolkitagent isn't running, so the two never fight over the session:
// stop that one (systemctl --user disable --now hyprpolkitagent) and this takes over.
Scope {
    id: root

    property bool otherAgent: true

    Process {
        id: check
        command: ["pgrep", "-x", "hyprpolkitagent"]
        onExited: code => root.otherAgent = code === 0
    }
    Timer {
        interval: 20000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!check.running) check.running = true
    }

    Loader {
        active: !root.otherAgent
        sourceComponent: Scope {
            PolkitAgent {
                id: agent
            }

            Loader {
                active: agent.isActive && agent.flow !== null
                sourceComponent: PanelWindow {
                    id: win
                    readonly property var flow: agent.flow

                    screen: Panels.focusedScreen
                    anchors {
                        top: true
                        bottom: true
                        left: true
                        right: true
                    }
                    exclusionMode: ExclusionMode.Ignore
                    color: "transparent"
                    WlrLayershell.namespace: "haku-polkit"
                    WlrLayershell.layer: WlrLayer.Overlay
                    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

                    property real shown: 0
                    Component.onCompleted: shown = 1
                    Behavior on shown {
                        NumberAnimation { duration: Theme.slow; easing.type: Easing.OutCubic }
                    }

                    function submit() {
                        if (win.flow && win.flow.isResponseRequired) win.flow.submit(field.text)
                        field.text = ""
                    }

                    Rectangle {
                        anchors.fill: parent
                        color: Theme.alpha(Theme.background, 0.55 * win.shown)
                    }

                    Rectangle {
                        id: card
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: 16 * (1 - win.shown)
                        opacity: win.shown
                        width: 440
                        height: body.implicitHeight + Theme.padLg * 2
                        radius: Theme.radius
                        color: Theme.barColor
                        border.width: Theme.borderWidth
                        border.color: Theme.alpha(Theme.accent, 0.4)

                        property real shake: 0
                        transform: Translate { x: card.shake }
                        SequentialAnimation {
                            id: shakeAnim
                            NumberAnimation { target: card; property: "shake"; to: -12; duration: 50 }
                            NumberAnimation { target: card; property: "shake"; to: 10; duration: 70 }
                            NumberAnimation { target: card; property: "shake"; to: -5; duration: 60 }
                            NumberAnimation { target: card; property: "shake"; to: 0; duration: 50 }
                        }
                        Connections {
                            target: win.flow
                            function onSupplementaryIsErrorChanged() { if (win.flow.supplementaryIsError) shakeAnim.restart() }
                            function onFailedChanged() { if (win.flow.failed) shakeAnim.restart() }
                        }

                        ColumnLayout {
                            id: body
                            anchors.fill: parent
                            anchors.margins: Theme.padLg
                            spacing: Theme.gapMd

                            RowLayout {
                                spacing: Theme.gapMd
                                Text {
                                    text: Icons.lock
                                    color: Theme.accent
                                    font.family: Theme.font
                                    font.pointSize: Theme.iconLg
                                }
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Text {
                                        text: "Authentication required"
                                        color: Theme.foreground
                                        font.family: Theme.font
                                        font.pointSize: Theme.popupFontSize + 2
                                        font.bold: true
                                    }
                                    Text {
                                        text: win.flow?.actionId ?? ""
                                        color: Theme.muted
                                        elide: Text.ElideMiddle
                                        Layout.fillWidth: true
                                        font.family: Theme.font
                                        font.pointSize: Theme.popupFontSize - 2
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                text: win.flow?.message ?? ""
                                wrapMode: Text.WordWrap
                                color: Theme.subtext
                                font.family: Theme.font
                                font.pointSize: Theme.popupFontSize
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                implicitHeight: 42
                                radius: height / 2
                                color: Theme.track
                                border.width: Theme.borderWidth
                                border.color: win.flow?.supplementaryIsError ? Theme.red : Theme.alpha(Theme.accent, 0.6)
                                TextField {
                                    id: field
                                    anchors.fill: parent
                                    anchors.leftMargin: Theme.padMd
                                    anchors.rightMargin: Theme.padMd
                                    focus: true
                                    echoMode: win.flow?.responseVisible ? TextInput.Normal : TextInput.Password
                                    placeholderText: (win.flow?.inputPrompt ?? "Password").replace(/:\s*$/, "")
                                    placeholderTextColor: Theme.muted
                                    color: Theme.foreground
                                    font.family: Theme.font
                                    font.pointSize: Theme.popupFontSize
                                    background: null
                                    verticalAlignment: TextInput.AlignVCenter
                                    onAccepted: win.submit()
                                    Keys.onEscapePressed: win.flow?.cancelAuthenticationRequest()
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: text !== ""
                                text: win.flow?.supplementaryMessage ?? ""
                                wrapMode: Text.WordWrap
                                color: win.flow?.supplementaryIsError ? Theme.red : Theme.subtext
                                font.family: Theme.font
                                font.pointSize: Theme.popupFontSize - 1
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: Theme.gapSm
                                Item { Layout.fillWidth: true }
                                Repeater {
                                    model: [
                                        { label: "Cancel", accent: false, act: () => win.flow?.cancelAuthenticationRequest() },
                                        { label: "Authenticate", accent: true, act: () => win.submit() }
                                    ]
                                    Rectangle {
                                        id: btn
                                        required property var modelData
                                        implicitWidth: btnText.implicitWidth + Theme.padLg * 2
                                        implicitHeight: 36
                                        radius: height / 2
                                        color: btnArea.containsMouse ? Theme.hover : btn.modelData.accent ? Theme.alpha(Theme.accent, 0.22) : Theme.track
                                        border.width: btn.modelData.accent ? Theme.borderWidth : 0
                                        border.color: Theme.accent
                                        Text {
                                            id: btnText
                                            anchors.centerIn: parent
                                            text: btn.modelData.label
                                            color: Theme.foreground
                                            font.family: Theme.font
                                            font.pointSize: Theme.popupFontSize
                                        }
                                        MouseArea {
                                            id: btnArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: btn.modelData.act()
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
