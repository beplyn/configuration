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
    Component.onCompleted:
    {
        intro = 1;
        arrive.start();
    }

    // the card's parts arrive one after another, after the card has risen
    SequentialAnimation
    {
        id: arrive
        PauseAnimation { duration: 450 }
        NumberAnimation { targets: [avatar]; property: "opacity"; to: 1; duration: 380; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 90 }
        NumberAnimation { targets: [nameRow]; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 90 }
        NumberAnimation { targets: [field]; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 90 }
        NumberAnimation { targets: [session, powerRow]; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
    }

    property int current: Math.max(0, userModel.lastIndex)
    property int pendingStep: 0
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

    // the switch plays out: the avatar and name shrink away, the next user comes in
    function cycle(step)
    {
        if (userModel.count < 2) return;
        pendingStep = step;
        switchAnim.restart();
    }

    function applyStep()
    {
        current = (current + pendingStep + userModel.count) % userModel.count;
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
        width: 400
        spacing: 0
        opacity: root.intro

        Text
        {
            id: date
            color: theme.primary
            font.family: theme.sans
            font.pixelSize: 18
        }

        Text
        {
            id: clock
            color: theme.bright
            font.family: theme.mono
            font.pixelSize: 132
            font.bold: true
            font.letterSpacing: -3
        }
    }

    Rectangle
    {
        id: card
        width: 400
        height: content.height + 72
        x: parent.width * 0.06
        y: parent.height * 0.14 + 214 + (1 - root.intro) * 24
        radius: theme.radius
        color: theme.card
        border.width: 1
        // the edge takes the accent while you type
        border.color: pass.activeFocus ? theme.primary : theme.surface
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

        // the user switch: the avatar and name shrink and fade, the next user springs in
        SequentialAnimation
        {
            id: switchAnim

            ParallelAnimation
            {
                NumberAnimation { targets: [avatar, userLabel]; property: "opacity"; to: 0; duration: 110; easing.type: Easing.InCubic }
                NumberAnimation { targets: [avatar, userLabel]; property: "scale"; to: 0.9; duration: 110; easing.type: Easing.InCubic }
            }
            ScriptAction { script: root.applyStep() }
            ParallelAnimation
            {
                NumberAnimation { targets: [avatar, userLabel]; property: "opacity"; to: 1; duration: 240; easing.type: Easing.OutCubic }
                NumberAnimation { targets: [avatar, userLabel]; property: "scale"; to: 1; duration: 320; easing.type: Easing.OutBack; easing.overshoot: 0.6 }
            }
        }

        Column
        {
            id: content
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            anchors.topMargin: 40
            width: 336
            spacing: 16

            // the avatar comes from ~/.pfp via the rebuild; initials until then
            Rectangle
            {
                id: avatar
                anchors.horizontalCenter: parent.horizontalCenter
                width: 144
                height: 144
                radius: 72
                color: theme.mantle
                border.width: 3
                border.color: theme.primary
                clip: true
                opacity: 0

                // the ring breathes, slowly
                SequentialAnimation on border.width
                {
                    loops: Animation.Infinite
                    NumberAnimation { to: 6; duration: 1800; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 3; duration: 1800; easing.type: Easing.InOutSine }
                }

                Text
                {
                    anchors.centerIn: parent
                    visible: picture.status !== Image.Ready
                    color: theme.primary
                    font.family: theme.sans
                    font.pixelSize: 52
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
                id: nameRow
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 8
                opacity: 0

                Text
                {
                    id: prev
                    width: 34
                    visible: userModel.count > 1
                    horizontalAlignment: Text.AlignHCenter
                    color: prevArea.containsMouse ? theme.primary : theme.subtext
                    font.family: theme.sans
                    font.pixelSize: 30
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
                    width: 240
                    horizontalAlignment: Text.AlignHCenter
                    font.family: theme.sans
                    font.pixelSize: 26
                    font.bold: true
                    elide: Text.ElideRight
                    color: theme.primary
                    text: root.labelAt(root.current)
                }

                Text
                {
                    id: next
                    width: 34
                    visible: userModel.count > 1
                    horizontalAlignment: Text.AlignHCenter
                    color: nextArea.containsMouse ? theme.primary : theme.subtext
                    font.family: theme.sans
                    font.pixelSize: 30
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
                height: 60
                opacity: 0
                radius: theme.innerRadius
                color: theme.mantle
                border.width: 1
                border.color: pass.activeFocus ? theme.primary : theme.surface

                Behavior on border.color { ColorAnimation { duration: 150 } }

                Text
                {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    visible: pass.text.length === 0
                    color: theme.muted
                    font.family: theme.sans
                    font.pixelSize: 17
                    text: "Password"
                }

                TextInput
                {
                    id: pass
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.leftMargin: 22
                    anchors.right: submit.left
                    anchors.rightMargin: 8
                    color: theme.foreground
                    font.family: theme.sans
                    font.pixelSize: 18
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
                    width: 44
                    height: 44
                    radius: theme.innerRadius
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    color: theme.primary
                    scale: submitArea.pressed ? 0.94 : (submitArea.containsMouse ? 1.08 : 1)

                    Behavior on scale { NumberAnimation { duration: 180; easing.type: Easing.OutBack; easing.overshoot: 0.8 } }

                    Text
                    {
                        anchors.centerIn: parent
                        color: theme.background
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
                height: 18
                verticalAlignment: Text.AlignVCenter
                color: root.failed ? theme.red : (root.busy ? theme.subtext : theme.yellow)
                font.family: theme.sans
                font.pixelSize: 15
                text: root.busy ? "Logging in" : root.failed ? "Wrong password" : keyboard.capsLock ? "Caps Lock is on" : ""

                Behavior on color { ColorAnimation { duration: 200 } }
            }

            // the session, a quiet row
            ComboBox
            {
                id: session
                width: parent.width
                height: 34
                opacity: 0
                model: sessionModel
                index: sessionModel.lastIndex
                color: theme.mantle
                borderColor: theme.surface
                focusColor: theme.primary
                hoverColor: theme.hover
                textColor: theme.subtext
                menuColor: theme.mantle
                font.family: theme.sans
                font.pixelSize: 15
                arrowColor: theme.subtext
            }

            // power, as small text buttons along the card's foot
            Row
            {
                id: powerRow
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 6
                opacity: 0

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
                        height: 32
                        radius: theme.innerRadius
                        color: powerArea.containsMouse ? theme.hover : "transparent"
                        border.width: 1
                        border.color: powerArea.containsMouse ? theme.primary : "transparent"
                        scale: powerArea.pressed ? 0.96 : 1

                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on border.color { ColorAnimation { duration: 150 } }
                        Behavior on scale { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                        Text
                        {
                            id: powerLabel
                            anchors.centerIn: parent
                            color: powerArea.containsMouse ? theme.primary : theme.muted
                            font.family: theme.sans
                            font.pixelSize: 14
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
