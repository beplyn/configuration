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
        NumberAnimation { targets: [carousel]; property: "opacity"; to: 1; duration: 380; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 90 }
        NumberAnimation { targets: [nameRow, hint]; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 90 }
        NumberAnimation { targets: [field]; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
        PauseAnimation { duration: 90 }
        NumberAnimation { targets: [session, powerRow]; property: "opacity"; to: 1; duration: 320; easing.type: Easing.OutCubic }
    }

    property int current: Math.max(0, userModel.lastIndex)
    property bool busy: false
    property bool failed: false
    // a short red flash on the field after a wrong password
    property bool flashing: false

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

    // the carousel slides to the next or previous user; the new one is in the middle
    function cycle(step)
    {
        if (userModel.count < 2) return;
        current = (current + step + userModel.count) % userModel.count;
        root.failed = false;
        pass.forceActiveFocus();
    }

    // the keyboard layout's short name, when there is more than one layout
    function layoutName()
    {
        try
        {
            var l = keyboard.layouts;
            return (l && l.length > 1) ? String(l[keyboard.layout].shortName) : "";
        }
        catch (e)
        {
            return "";
        }
    }

    function doLogin()
    {
        if (root.busy) return;
        root.busy = true;
        sddm.login(root.userName, pass.text, session.index);
    }

    // Enter logs in from anywhere in the greeter, not only from the field
    Keys.onReturnPressed: root.doLogin()
    Keys.onEnterPressed: root.doLogin()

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

    Timer
    {
        id: flashTimer
        interval: 700
        onTriggered: root.flashing = false
    }

    Connections
    {
        target: sddm
        function onLoginFailed()
        {
            root.busy = false;
            pass.text = "";
            root.failed = true;
            root.flashing = true;
            flashTimer.restart();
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

    // the layout is designed on a 2560x1440 screen and scales to fit whichever monitor it is on
    Item
    {
        id: stage
        width: 2560
        height: 1440
        anchors.centerIn: parent
        scale: Math.min(root.width / 2560, root.height / 1440)

        // the left column: the date and clock, then the card
        Column
        {
            id: header
            x: stage.width * 0.06
            y: stage.height * 0.14 - (1 - root.intro) * 16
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

        // the keyboard layout, and num lock when it is off, at the foot of the column
        Text
        {
            id: keyInfo
            x: stage.width * 0.06
            y: stage.height - 64
            opacity: root.intro
            color: theme.subtext
            font.family: theme.sans
            font.pixelSize: 14
            text: {
                var layout = root.layoutName();
                var numOff = !keyboard.numLock;
                if (layout !== "" && numOff) return layout + "   ·   Num Lock off";
                if (numOff) return "Num Lock off";
                return layout;
            }
        }

        Rectangle
        {
            id: card
            width: 400
            height: content.height + 72
            x: stage.width * 0.06
            y: stage.height * 0.14 + 214 + (1 - root.intro) * 24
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

            // a faint light line along the top edge: the card reads as slightly raised
            Rectangle
            {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: theme.radius
                anchors.rightMargin: theme.radius
                height: 1
                color: Qt.rgba(1, 1, 1, 0.08)
            }

            Column
            {
                id: content
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: 40
                width: 336
                spacing: 16

                // the users, as a carousel: the selected one in the middle, the others faded
                // to either side and cut off at the edges; the wheel or the arrows move it
                Item
                {
                    id: carousel
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 336
                    height: 168
                    clip: true
                    opacity: 0

                    WheelHandler
                    {
                        onWheel: (event) => root.cycle(event.angleDelta.y > 0 ? -1 : 1)
                    }

                    Repeater
                    {
                        model: userModel

                        Rectangle
                        {
                            id: bubble
                            required property int index
                            readonly property int offset: index - root.current
                            readonly property bool selected: offset === 0

                            width: 144
                            height: 144
                            y: 12
                            x: (carousel.width - width) / 2 + offset * 160
                            scale: selected ? 1 : Math.max(0.6, 0.8 - 0.1 * Math.abs(offset))
                            opacity: selected ? 1 : (Math.abs(offset) <= 1 ? 0.35 : 0)
                            radius: 72
                            color: theme.mantle
                            border.width: 3
                            border.color: theme.primary
                            clip: true

                            Behavior on x { NumberAnimation { duration: 380; easing.type: Easing.OutBack; easing.overshoot: 0.5 } }
                            Behavior on scale { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
                            Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

                            // the selected ring breathes, slowly
                            SequentialAnimation
                            {
                                running: bubble.selected
                                loops: Animation.Infinite
                                NumberAnimation { target: bubble; property: "border.width"; to: 6; duration: 1800; easing.type: Easing.InOutSine }
                                NumberAnimation { target: bubble; property: "border.width"; to: 3; duration: 1800; easing.type: Easing.InOutSine }
                            }

                            // the avatar comes from ~/.pfp via the rebuild; initials until then
                            Text
                            {
                                anchors.centerIn: parent
                                visible: picture.status !== Image.Ready
                                color: theme.primary
                                font.family: theme.sans
                                font.pixelSize: 52
                                font.bold: true
                                text: root.nameAt(bubble.index).charAt(0).toUpperCase()
                            }

                            Image
                            {
                                id: picture
                                anchors.fill: parent
                                source: "file:///var/lib/AccountsService/icons/" + root.nameAt(bubble.index)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                            }
                        }
                    }

                    // while logging in, a thin accent arc turns around the selected user
                    Canvas
                    {
                        id: busyArc
                        x: carousel.width / 2 - 84
                        y: 0
                        width: 168
                        height: 168
                        visible: root.busy
                        property real angle: 0

                        NumberAnimation on angle
                        {
                            running: busyArc.visible
                            from: 0
                            to: 2 * Math.PI
                            duration: 900
                            loops: Animation.Infinite
                        }

                        onAngleChanged: requestPaint()

                        onPaint:
                        {
                            var ctx = getContext("2d");
                            ctx.reset();
                            ctx.lineWidth = 3;
                            ctx.lineCap = "round";
                            ctx.strokeStyle = String(theme.primary);
                            ctx.beginPath();
                            ctx.arc(width / 2, height / 2, 80, angle, angle + 1.4);
                            ctx.stroke();
                        }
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

                // how to move between users, only when there is more than one
                Text
                {
                    id: hint
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: userModel.count > 1
                    opacity: 0
                    color: theme.subtext
                    font.family: theme.sans
                    font.pixelSize: 13
                    text: "scroll or ← → to switch user"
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
                    border.color: root.flashing ? theme.red : (pass.activeFocus ? theme.primary : theme.surface)

                    Behavior on border.color { ColorAnimation { duration: 150 } }

                    Text
                    {
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.leftMargin: 22
                        visible: pass.text.length === 0
                        color: theme.subtext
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
                                color: powerArea.containsMouse ? theme.primary : theme.subtext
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
}
