// Minimal SDDM greeter, keyboard first. Colours and fonts come from Theme.qml,
// which default.nix generates from the Stylix palette.
import QtQuick 2.15
import SddmComponents 2.0

Rectangle
{
    id: root
    color: theme.background

    Theme { id: theme }

    Image
    {
        anchors.fill: parent
        source: "file:///var/lib/wallpaper/current.jpg"
        fillMode: Image.PreserveAspectCrop
    }

    Rectangle
    {
        anchors.fill: parent
        color: theme.scrim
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
        sddm.login(user.text, pass.text, session.index);
    }

    Connections
    {
        target: sddm
        function onLoginFailed()
        {
            pass.text = "";
            status.text = "Wrong password";
            shake.restart();
        }
    }

    Column
    {
        id: column
        anchors.centerIn: parent
        spacing: 18
        transform: Translate { id: shift }

        Text
        {
            id: clock
            anchors.horizontalCenter: parent.horizontalCenter
            color: theme.bright
            font.family: theme.mono
            font.pixelSize: 80
            font.bold: true
        }

        Text
        {
            id: date
            anchors.horizontalCenter: parent.horizontalCenter
            color: theme.subtext
            font.family: theme.sans
            font.pixelSize: 18
        }

        Item { width: 1; height: 16 }

        // avatar from the rebuild's copy, else a plain head-and-shoulders mark
        Rectangle
        {
            id: avatar
            anchors.horizontalCenter: parent.horizontalCenter
            width: 96
            height: 96
            radius: width / 2
            color: theme.mantle
            border.color: theme.primary
            border.width: 2
            clip: true

            Image
            {
                id: face
                anchors.fill: parent
                source: "file:///var/lib/AccountsService/icons/" + user.text
                fillMode: Image.PreserveAspectCrop
            }

            Rectangle
            {
                visible: face.status !== Image.Ready
                anchors.horizontalCenter: parent.horizontalCenter
                y: 16
                width: 36
                height: 36
                radius: 18
                color: theme.surface
            }

            Rectangle
            {
                visible: face.status !== Image.Ready
                anchors.horizontalCenter: parent.horizontalCenter
                y: 60
                width: 64
                height: 56
                radius: 28
                color: theme.surface
            }
        }

        TextInput
        {
            id: user
            anchors.horizontalCenter: parent.horizontalCenter
            color: theme.foreground
            font.family: theme.sans
            font.pixelSize: 18
            horizontalAlignment: TextInput.AlignHCenter
            text: userModel.lastUser
            KeyNavigation.tab: pass
            KeyNavigation.down: pass
        }

        Rectangle
        {
            id: field
            anchors.horizontalCenter: parent.horizontalCenter
            width: 280
            height: 44
            radius: 2
            color: theme.mantle
            border.width: 1
            border.color: pass.activeFocus ? theme.primary : theme.surface

            Behavior on border.color { ColorAnimation { duration: 150 } }

            TextInput
            {
                id: pass
                anchors.fill: parent
                anchors.margins: 12
                color: theme.foreground
                font.family: theme.sans
                font.pixelSize: 16
                echoMode: TextInput.Password
                focus: true
                Keys.onReturnPressed: root.doLogin()
                Keys.onEnterPressed: root.doLogin()
                KeyNavigation.tab: user
                KeyNavigation.up: user
            }
        }

        Text
        {
            id: caps
            anchors.horizontalCenter: parent.horizontalCenter
            visible: keyboard.capsLock
            color: theme.subtext
            font.family: theme.sans
            font.pixelSize: 13
            text: "Caps Lock is on"
        }

        Text
        {
            id: status
            anchors.horizontalCenter: parent.horizontalCenter
            color: theme.red
            font.family: theme.sans
            font.pixelSize: 13
            text: ""
        }
    }

    SequentialAnimation
    {
        id: shake
        NumberAnimation { target: shift; property: "x"; to: 12; duration: 50 }
        NumberAnimation { target: shift; property: "x"; to: -12; duration: 50 }
        NumberAnimation { target: shift; property: "x"; to: 8; duration: 50 }
        NumberAnimation { target: shift; property: "x"; to: 0; duration: 50 }
    }

    // session pill, bottom-left, out of the way of the focus
    ComboBox
    {
        id: session
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 32
        width: 200
        height: 36
        model: sessionModel
        index: sessionModel.lastIndex
        color: theme.mantle
        borderColor: theme.surface
        focusColor: theme.primary
        hoverColor: theme.hover
        textColor: theme.subtext
        menuColor: theme.mantle
        font.family: theme.sans
        font.pixelSize: 14
        arrowColor: theme.subtext
    }

    // power, bottom-right, text only until hovered
    Row
    {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 32
        spacing: 20

        Repeater
        {
            model: [
                { label: "Suspend", action: "suspend" },
                { label: "Reboot", action: "reboot" },
                { label: "Shut down", action: "powerOff" }
            ]

            Text
            {
                id: power
                color: powerArea.containsMouse ? theme.primary : theme.subtext
                font.family: theme.sans
                font.pixelSize: 14
                text: modelData.label

                Behavior on color { ColorAnimation { duration: 150 } }

                MouseArea
                {
                    id: powerArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked:
                    {
                        if (modelData.action === "suspend") sddm.suspend();
                        else if (modelData.action === "reboot") sddm.reboot();
                        else sddm.powerOff();
                    }
                }
            }
        }
    }
}
