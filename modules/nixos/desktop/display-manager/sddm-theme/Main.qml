// SDDM greeter in the shell's flat look: one hairline card over the wallpaper.
// Colours and fonts are filled in by default.nix.
import QtQuick 2.15

Rectangle
{
    id: root
    color: "@background@"

    Image
    {
        anchors.fill: parent
        source: "file:///var/lib/wallpaper/current.png"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle
    {
        anchors.fill: parent
        color: "@scrim@"
    }

    Timer
    {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered:
        {
            clock.text = Qt.formatTime(new Date(), "HH:mm");
            date.text = Qt.formatDate(new Date(), "dddd, d MMMM");
        }
    }

    function doLogin()
    {
        sddm.login(user.text, pass.text, sessionModel.lastIndex);
    }

    Connections
    {
        target: sddm
        onLoginFailed:
        {
            status.text = "Wrong password";
            pass.text = "";
        }
    }

    Rectangle
    {
        id: card
        anchors.centerIn: parent
        width: 360
        height: column.height + 64
        color: "@card@"
        border.color: "@surface@"
        border.width: 1
        radius: @radius@

        Column
        {
            id: column
            anchors.top: parent.top
            anchors.topMargin: 32
            anchors.horizontalCenter: parent.horizontalCenter
            width: 296
            spacing: 14

            Text
            {
                id: clock
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                color: "@foreground@"
                font.family: "@mono@"
                font.bold: true
                font.pixelSize: 56
            }

            Text
            {
                id: date
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                color: "@foreground@"
                font.family: "@sans@"
                font.pixelSize: 18
            }

            Text
            {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                color: "@foreground@"
                font.family: "@sans@"
                font.pixelSize: 18
                font.bold: true
                text: "⚞^. .^⚟"
            }

            // the avatar rebuild installs for the user; blank until then
            Rectangle
            {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 80
                height: 80
                radius: 2
                color: "@background@"
                border.color: "@surface@"
                border.width: 1
                clip: true

                Image
                {
                    anchors.fill: parent
                    source: "file:///var/lib/AccountsService/icons/" + user.text
                    fillMode: Image.PreserveAspectCrop
                }
            }

            Rectangle
            {
                width: parent.width
                height: 40
                radius: 2
                color: "transparent"
                border.color: user.activeFocus ? "@blue@" : "@surface@"
                border.width: 1

                TextInput
                {
                    id: user
                    anchors.fill: parent
                    anchors.margins: 10
                    color: "@foreground@"
                    font.family: "@sans@"
                    font.pixelSize: 16
                    text: userModel.lastUser
                    KeyNavigation.tab: pass
                    KeyNavigation.down: pass
                }
            }

            Rectangle
            {
                width: parent.width
                height: 40
                radius: 2
                color: "transparent"
                border.color: pass.activeFocus ? "@blue@" : "@surface@"
                border.width: 1

                TextInput
                {
                    id: pass
                    anchors.fill: parent
                    anchors.margins: 10
                    color: "@foreground@"
                    font.family: "@sans@"
                    font.pixelSize: 16
                    echoMode: TextInput.Password
                    focus: true
                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()
                    KeyNavigation.tab: user
                    KeyNavigation.up: user
                }
            }

            Rectangle
            {
                width: parent.width
                height: 40
                radius: 2
                color: loginArea.containsMouse ? "@hover@" : "transparent"
                border.color: "@blue@"
                border.width: 1

                Text
                {
                    anchors.centerIn: parent
                    color: "@blue@"
                    font.family: "@sans@"
                    font.pixelSize: 16
                    font.bold: true
                    text: "Log in"
                }

                MouseArea
                {
                    id: loginArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: root.doLogin()
                }
            }

            Text
            {
                id: status
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                color: "@red@"
                font.family: "@sans@"
                font.pixelSize: 14
                text: ""
            }
        }
    }

    // power, bottom-right like the shell's corner buttons
    Row
    {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 32
        spacing: 12

        Repeater
        {
            model: [
                { label: "Reboot", action: 0 },
                { label: "Power off", action: 1 }
            ]

            Rectangle
            {
                width: 110
                height: 40
                radius: 2
                color: powerArea.containsMouse ? "@hover@" : "transparent"
                border.color: powerArea.containsMouse ? "@blue@" : "@surface@"
                border.width: 1

                Text
                {
                    anchors.centerIn: parent
                    color: powerArea.containsMouse ? "@blue@" : "@subtext@"
                    font.family: "@sans@"
                    font.pixelSize: 14
                    text: modelData.label
                }

                MouseArea
                {
                    id: powerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: modelData.action === 0 ? sddm.reboot() : sddm.powerOff()
                }
            }
        }
    }
}
