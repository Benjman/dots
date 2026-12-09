import QtQuick
import QtQuick.Layouts

// A clickable segment inside an island, with a soft hover/active highlight.
MouseArea {
    id: root

    default property alias content: row.data
    property bool active: false
    property int padding: 9

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.barHeight - Theme.islandPadding * 2
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    Rectangle {
        anchors.fill: parent
        radius: Theme.innerRadius
        color: root.active ? Theme.surfaceHover : root.containsMouse ? Theme.surface : "transparent"

        Behavior on color {
            ColorAnimation { duration: Theme.animFast }
        }
    }

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: 7
    }
}
