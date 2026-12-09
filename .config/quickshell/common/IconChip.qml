import QtQuick

// An icon on a soft rounded tile, used for list rows and popup headers.
Rectangle {
    id: root

    property string icon
    property bool highlighted: false
    property int size: 34

    implicitWidth: size
    implicitHeight: size
    radius: size * 0.32
    color: highlighted ? Theme.accentSoft : Theme.surface

    Behavior on color {
        ColorAnimation { duration: Theme.animNormal }
    }

    Icon {
        anchors.centerIn: parent
        icon: root.icon
        size: root.size * 0.52
        color: root.highlighted ? Theme.accent : Theme.fgMuted
    }
}
