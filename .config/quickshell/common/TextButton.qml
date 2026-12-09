import QtQuick
import QtQuick.Layouts

// A compact button used inside popups, with an optional leading icon.
MouseArea {
    id: root

    property alias text: label.text
    property string icon: ""
    property bool accent: false

    implicitWidth: row.implicitWidth + 24
    implicitHeight: 30
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    Rectangle {
        anchors.fill: parent
        radius: height / 2
        color: root.accent ? (root.containsMouse ? Qt.lighter(Theme.accent, 1.08) : Theme.accent)
                           : (root.containsMouse ? Theme.surfaceHover : Theme.surface)

        Behavior on color {
            ColorAnimation { duration: Theme.animFast }
        }
    }

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: 6

        Icon {
            visible: root.icon !== ""
            icon: root.icon
            size: 15
            color: label.color
        }

        StyledText {
            id: label

            font.pixelSize: 12
            color: root.accent ? Theme.accentText : Theme.fg
        }
    }
}
