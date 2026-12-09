import QtQuick
import QtQuick.Layouts

// A rounded pane of frosted glass holding a group of bar widgets.
// Resizes smoothly as its contents change.
Rectangle {
    id: root

    default property alias content: row.data
    property int padding: Theme.islandPadding
    property alias spacing: row.spacing

    implicitWidth: row.implicitWidth + padding * 2
    implicitHeight: Theme.barHeight
    radius: Theme.radius
    color: Theme.bg
    border.color: Theme.border
    border.width: 1
    clip: true

    Behavior on implicitWidth {
        NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easing }
    }
    Behavior on color {
        ColorAnimation { duration: Theme.animSlow }
    }

    RowLayout {
        id: row

        anchors.verticalCenter: parent.verticalCenter
        x: root.padding
        spacing: 2
    }
}
