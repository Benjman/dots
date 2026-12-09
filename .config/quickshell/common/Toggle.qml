import QtQuick

// A small pill-shaped on/off switch.
MouseArea {
    id: root

    property bool checked: false
    signal toggled(bool checked)

    implicitWidth: 38
    implicitHeight: 22
    cursorShape: Qt.PointingHandCursor
    onClicked: toggled(!checked)

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.checked ? Theme.accent : Theme.surfaceHover

        Behavior on color {
            ColorAnimation { duration: Theme.animNormal }
        }

        Rectangle {
            width: parent.height - 6
            height: width
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? parent.width - width - 3 : 3
            color: root.checked ? Theme.accentText : Theme.fgMuted

            Behavior on x {
                NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingBouncy }
            }
        }
    }
}
