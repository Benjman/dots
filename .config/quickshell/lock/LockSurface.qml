import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.common

// What one monitor shows while locked: the blurred wallpaper, a clock and the
// password field. State (password, errors) lives in Lock.qml.
WlSessionLockSurface {
    id: root

    required property var lock     // lock/Lock.qml

    color: Theme.schemeBg

    Image {
        id: wallpaper

        anchors.fill: parent
        source: Theme.wallpaper !== "" ? `file://${Theme.wallpaper}` : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        autoPaddingEnabled: false
        blurEnabled: true
        blur: 1
        blurMax: 64
        brightness: -0.12
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    ColumnLayout {
        anchors.centerIn: parent
        spacing: 6

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.pixelSize: 104
            font.weight: Font.DemiBold
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            text: Qt.formatDateTime(clock.date, "dddd d MMMM")
            color: Theme.fgMuted
            font.pixelSize: 20
        }

        Rectangle {
            id: field

            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 36
            implicitWidth: 300
            implicitHeight: 48
            radius: height / 2
            color: Theme.popupBg
            border.width: 2
            border.color: root.lock.error !== "" ? Theme.critical : input.activeFocus ? Theme.alpha(Theme.accent, 0.6) : Theme.border

            Behavior on border.color {
                ColorAnimation { duration: Theme.animFast }
            }

            transform: Translate {
                id: shift
            }

            // Shake on a failed attempt.
            SequentialAnimation {
                id: shake

                loops: 2
                NumberAnimation { target: shift; property: "x"; to: -10; duration: 45 }
                NumberAnimation { target: shift; property: "x"; to: 10; duration: 90 }
                NumberAnimation { target: shift; property: "x"; to: 0; duration: 45 }
            }

            Connections {
                target: root.lock
                function onErrorChanged() {
                    if (root.lock.error !== "")
                        shake.restart();
                }
            }

            TextInput {
                id: input

                anchors.fill: parent
                anchors.leftMargin: 20
                anchors.rightMargin: 20
                focus: true
                // readOnly, not enabled: disabling would drop keyboard focus.
                readOnly: root.lock.checking
                echoMode: TextInput.Password
                passwordCharacter: "•"
                horizontalAlignment: TextInput.AlignHCenter
                verticalAlignment: TextInput.AlignVCenter
                color: Theme.fg
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeLarge
                font.letterSpacing: 2
                clip: true

                // Shared with the other monitors' surfaces through Lock.qml.
                text: root.lock.password
                onTextChanged: root.lock.password = text
                onAccepted: root.lock.tryUnlock()
                Keys.onEscapePressed: root.lock.password = ""
            }

            StyledText {
                anchors.centerIn: parent
                visible: input.text === ""
                text: "Password"
                color: Theme.fgDim
                font.weight: Font.Normal
            }
        }

        StyledText {
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 4
            // Keep the space so the layout doesn't jump when an error appears.
            text: root.lock.error !== "" ? root.lock.error : " "
            color: Theme.critical
            font.pixelSize: Theme.fontSizeSmall
        }
    }
}
