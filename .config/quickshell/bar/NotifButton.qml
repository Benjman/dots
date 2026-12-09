import QtQuick
import QtQuick.Layouts
import qs.common
import qs.services
import qs.notifications

// Left click: notification centre. Right click: toggle Do Not Disturb.
BarButton {
    id: root

    required property var bar

    readonly property int count: Notifs.list.length

    active: bar.openPopup === "notifications"
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton)
            Notifs.dnd = !Notifs.dnd;
        else
            bar.togglePopup("notifications");
    }

    Item {
        implicitWidth: bell.implicitWidth
        implicitHeight: bell.implicitHeight

        Icon {
            id: bell

            icon: Notifs.dnd ? "notifications_off" : "notifications"
            color: Notifs.dnd ? Theme.fgDim : root.count > 0 ? Theme.fg : Theme.fgMuted
        }

        // Unread dot.
        Rectangle {
            x: parent.width - width + 1
            y: 0
            width: 7
            height: 7
            radius: 3.5
            color: Theme.accent
            border.color: Theme.base
            border.width: 1.5
            scale: root.count > 0 && !Notifs.dnd ? 1 : 0

            Behavior on scale {
                NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingBouncy }
            }
        }
    }

    NotificationCenter {
        trigger: root
        bar: root.bar
        open: root.active
        onCloseRequested: root.bar.openPopup = ""
    }
}
