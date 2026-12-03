// Keyboard-first SDDM greeter: a left column with the date, clock and card over a slow wallpaper.
// Colours and fonts come from Theme.qml, which default.nix generates from the Stylix palette.
import QtQuick 2.15
import SddmComponents 2.0

Rectangle
{
    id: root
    color: theme.background
    focus: true

    Theme { id: theme }

    // 0 to 1, eased in on start; everything fades and rises with it
    property real intro: 0
    Behavior on intro { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
    Component.onCompleted: intro = 1

    // where the accent goes: 0 on focus only, 1 also on the name and submit, 2 on the edges too
    // (F1, F2, F3 switch it live in sddm-preview; the password field takes the other keys)
    property int accentMode: 0
    Keys.onPressed: (event) =>
    {
        if (event.key === Qt.Key_F1) root.accentMode = 0;
        else if (event.key === Qt.Key_F2) root.accentMode = 1;
        else if (event.key === Qt.Key_F3) root.accentMode = 2;
        else return;
        event.accepted = true;
    }

    property int current: Math.max(0, userModel.lastIndex)
    property bool busy: false
    property bool failed: false

    readonly property string userName: nameAt(current)

    function nameAt(i)
    {
        if (userModel.count === 0) return sddm.lastUser;
        return String(userModel.data(userModel.index(i, 0), Qt.UserRole + 1) || "");
    }

    function labelAt(i)
    {
        if (userModel.count === 0) return "";
        var real = userModel.data(userModel.index(i, 0), Qt.UserRole + 2);
        return real ? String(real) : nameAt(i);
    }

    function cycle(step)
    {
        if (userModel.count < 2) return;
        current = (current + step + userModel.count) % userModel.count;
        root.failed = false;
        pass.forceActiveFocus();
    }

    function doLogin()
    {
        if (root.busy) return;
        root.busy = true;
        sddm.login(root.userName, pass.text, session.index);
    }

    // put the cursor in the password field as the greeter starts; the window
    // may not hold the keyboard yet, so keep asking for a few seconds
    Timer
    {
        id: focusOnStart
        interval: 150
        repeat: true
        running: true
        property int tries: 0
        onTriggered:
        {
            pass.forceActiveFocus();
            tries++;
            if (pass.activeFocus || tries > 20) stop();
        }
    }

    Connections
    {
        target: sddm
        function onLoginFailed()
        {
            root.busy = false;
            pass.text = "";
            root.failed = true;
            pass.forceActiveFocus();
            shake.restart();
        }
    }

    // wallpaper, slowly settling from a slight zoom
    Image
    {
        id: wallpaper
        anchors.fill: parent
        source: "file:///var/lib/wallpaper/current.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: root.intro
        NumberAnimation on scale { from: 1.08; to: 1.0; duration: 20000; easing.type: Easing.OutQuad; running: true }
    }

    // darker towards the bottom
    Rectangle
    {
        anchors.fill: parent
        opacity: root.intro
        gradient: Gradient
        {
            GradientStop { position: 0.0; color: theme.scrimTop }
            GradientStop { position: 1.0; color: theme.scrimBottom }
        }
    }

    // the column's half of the screen: solid, so the card reads on any wallpaper
    Rectangle
    {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: parent.width * 0.46
        color: theme.scrimBottom
        opacity: root.intro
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

    // the left column: the date and clock, then the card
    Column
    {
        id: header
        x: parent.width * 0.06
        y: parent.height * 0.14 - (1 - root.intro) * 16
        width: 340
        spacing: 0
        opacity: root.intro

        Text
        {
            id: date
            color: theme.primary
            font.family: theme.sans
            font.pixelSize: 16
        }

        Text
        {
            id: clock
            color: theme.bright
            font.family: theme.mono
            font.pixelSize: 112
            font.bold: true
            font.letterSpacing: -3
        }
    }

    Rectangle
    {
        id: card
        width: 340
        height: content.height + 72
        x: parent.width * 0.06
        y: parent.height * 0.14 + 190 + (1 - root.intro) * 24
        radius: theme.radius
        color: theme.card
        border.width: 1
        // the edge takes the accent while you type
        border.color: (root.accentMode === 2 || pass.activeFocus) ? theme.primary : theme.surface
        Behavior on border.color { ColorAnimation { duration: 200 } }
        opacity: root.intro
        transform: Translate { id: shift }

        SequentialAnimation
        {
            id: shake
            NumberAnimation { target: shift; property: "x"; to: 12; duration: 50 }
            NumberAnimation { target: shift; property: "x"; to: -12; duration: 50 }
            NumberAnimation { target: shift; property: "x"; to: 8; duration: 50 }
            NumberAnimation { target: shift; property: "x"; to: 0; duration: 50 }
        }

        Column
        {
            id: content
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 36
            width: 276
            spacing: 14

            // the avatar comes from ~/.pfp via the rebuild; initials until then
            Rectangle
            {
                id: avatar
                anchors.horizontalCenter: parent.horizontalCenter
                width: 120
                height: 120
                radius: 60
                color: theme.mantle
                border.width: 3
                border.color: theme.primary
                clip: true

                Text
                {
                    anchors.centerIn: parent
                    visible: picture.status !== Image.Ready
                    color: theme.primary
                    font.family: theme.sans
                    font.pixelSize: 44
                    font.bold: true
                    text: root.userName.charAt(0).toUpperCase()
                }

                Image
                {
                    id: picture
                    anchors.fill: parent
                    source: "file:///var/lib/AccountsService/icons/" + root.userName
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
            }

            // the name, large, with the switcher arrows either side; Up/Down from the field too
            Row
            {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8

                Text
                {
                    id: prev
                    width: 28
                    visible: userModel.count > 1
                    horizontalAlignment: Text.AlignHCenter
                    color: prevArea.containsMouse ? theme.primary : theme.subtext
                    font.family: theme.sans
                    font.pixelSize: 26
                    text: "‹"

                    Behavior on color { ColorAnimation { duration: 150 } }

                    MouseArea
                    {
                        id: prevArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.cycle(-1)
                    }
                }

                Text
                {
                    id: userLabel
                    width: 200
                    horizontalAlignment: Text.AlignHCenter
                    font.family: theme.sans
                    font.pixelSize: 22
                    font.bold: true
                    elide: Text.ElideRight
                    color: root.accentMode >= 1 ? theme.primary : theme.foreground
                    text: root.labelAt(root.current)
                }

                Text
                {
                    id: next
                    width: 28
                    visible: userModel.count > 1
                    horizontalAlignment: Text.AlignHCenter
                    color: nextArea.containsMouse ? theme.primary : theme.subtext
                    font.family: theme.sans
                    font.pixelSize: 26
                    text: "›"

                    Behavior on color { ColorAnimation { duration: 150 } }

                    MouseArea
                    {
                        id: nextArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.cycle(1)
                    }
                }
            }

            // the password field: taller, with the card's own corner radius, submit inside
            Rectangle
            {
                id: field
                width: parent.width
                height: 52
                radius: theme.innerRadius
                color: theme.mantle
                border.width: 1
                border.color: (root.accentMode === 2 || pass.activeFocus) ? theme.primary : theme.surface

                Behavior on border.color { ColorAnimation { duration: 150 } }

                Text
                {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    visible: pass.text.length === 0
                    color: theme.muted
                    font.family: theme.sans
                    font.pixelSize: 15
                    text: "Password"
                }

                TextInput
                {
                    id: pass
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 18
                    anchors.right: submit.left
                    anchors.rightMargin: 8
                    color: theme.foreground
                    font.family: theme.sans
                    font.pixelSize: 16
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    enabled: !root.busy
                    focus: true
                    onTextChanged: root.failed = false
                    Keys.onReturnPressed: root.doLogin()
                    Keys.onEnterPressed: root.doLogin()
                    Keys.onEscapePressed: pass.text = ""
                    Keys.onUpPressed: root.cycle(-1)
                    Keys.onDownPressed: root.cycle(1)
                }

                Rectangle
                {
                    id: submit
                    width: 38
                    height: 38
                    radius: theme.innerRadius
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    color: (root.accentMode >= 1 || submitArea.containsMouse || root.busy) ? theme.primary : theme.surface

                    Behavior on color { ColorAnimation { duration: 150 } }

                    Text
                    {
                        anchors.centerIn: parent
                        color: (submitArea.containsMouse || root.busy) ? theme.background : theme.subtext
                        font.family: theme.sans
                        font.pixelSize: 18
                        text: root.busy ? "…" : "→"
                    }

                    MouseArea
                    {
                        id: submitArea
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.doLogin()
                    }
                }
            }

            // one line for every state, always the same height so the card doesn't jump
            Text
            {
                id: status
                anchors.horizontalCenter: parent.horizontalCenter
                height: 16
                verticalAlignment: Text.AlignVCenter
                color: root.failed ? theme.red : (root.busy ? theme.subtext : theme.yellow)
                font.family: theme.sans
                font.pixelSize: 13
                text: root.busy ? "Logging in" : root.failed ? "Wrong password" : keyboard.capsLock ? "Caps Lock is on" : ""
            }

            // the session, a quiet row
            ComboBox
            {
                id: session
                width: parent.width
                height: 34
                model: sessionModel
                index: sessionModel.lastIndex
                color: theme.mantle
                borderColor: theme.surface
                focusColor: theme.primary
                hoverColor: theme.hover
                textColor: theme.subtext
                menuColor: theme.mantle
                font.family: theme.sans
                font.pixelSize: 13
                arrowColor: theme.subtext
            }

            // power, as small text buttons along the card's foot
            Row
            {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6

                Repeater
                {
                    model: [
                        { label: "Suspend", action: "suspend" },
                        { label: "Reboot", action: "reboot" },
                        { label: "Shut down", action: "powerOff" }
                    ]

                    Rectangle
                    {
                        id: power
                        width: powerLabel.implicitWidth + 20
                        height: 28
                        radius: theme.innerRadius
                        color: powerArea.containsMouse ? theme.hover : "transparent"
                        border.width: 1
                        border.color: powerArea.containsMouse ? theme.primary : "transparent"

                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on border.color { ColorAnimation { duration: 150 } }

                        Text
                        {
                            id: powerLabel
                            anchors.centerIn: parent
                            color: powerArea.containsMouse ? theme.primary : theme.muted
                            font.family: theme.sans
                            font.pixelSize: 12
                            text: modelData.label
                        }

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
    }
}
