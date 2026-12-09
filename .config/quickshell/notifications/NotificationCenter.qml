import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common
import qs.services

// Notification history, opened from the bell in the bar.
BarPopup {
    id: root

    contentWidth: 400

    PopupHeader {
        icon: Notifs.dnd ? "notifications_off" : "notifications"
        highlighted: !Notifs.dnd
        title: "Notifications"
        subtitle: Notifs.dnd ? "Do not disturb"
            : list.count === 0 ? "Nothing new"
            : list.count === 1 ? "1 notification"
            : `${list.count} notifications`

        Toggle {
            checked: Notifs.dnd
            onToggled: checked => Notifs.dnd = checked
        }
    }

    // Newest first; scrolls once it gets tall.
    ListView {
        id: list

        Layout.fillWidth: true
        Layout.preferredHeight: Math.min(contentHeight, 520)
        visible: count > 0
        clip: true
        spacing: 6
        boundsBehavior: Flickable.StopAtBounds

        model: ScriptModel {
            values: [...Notifs.list].reverse()
        }

        delegate: NotificationCard {
            required property var modelData

            notification: modelData
            width: ListView.view.width
            color: Theme.surface
            border.color: "transparent"
            radius: 14
        }

        add: Transition {
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animNormal }
        }
        remove: Transition {
            NumberAnimation { property: "x"; to: 60; duration: Theme.animNormal; easing.type: Easing.InCubic }
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.animNormal }
        }
        displaced: Transition {
            NumberAnimation { property: "y"; duration: Theme.animNormal; easing.type: Theme.easing }
        }
    }

    // Empty state.
    ColumnLayout {
        visible: list.count === 0
        spacing: 8
        Layout.fillWidth: true
        Layout.topMargin: 16
        Layout.bottomMargin: 16

        Icon {
            icon: "done_all"
            size: 34
            color: Theme.fgDim
            Layout.alignment: Qt.AlignHCenter
        }

        StyledText {
            text: "You're all caught up"
            color: Theme.fgMuted
            Layout.alignment: Qt.AlignHCenter
        }
    }

    TextButton {
        visible: list.count > 0
        text: "Clear all"
        icon: "clear_all"
        Layout.alignment: Qt.AlignRight
        onClicked: Notifs.clearAll()
    }
}
