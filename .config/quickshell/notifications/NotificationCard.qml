import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs.common
import qs.services

// One notification. Used both for popups and inside the notification centre.
Rectangle {
    id: root

    required property var notification
    readonly property bool hovered: hover.containsMouse || close.containsMouse
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical

    readonly property string iconSource: {
        const n = notification;
        if (!n)
            return "";
        if (n.image)
            return n.image;
        if (n.appIcon.startsWith("/") || n.appIcon.includes("://"))
            return n.appIcon;
        return Quickshell.iconPath(n.appIcon || n.desktopEntry, true);
    }

    implicitHeight: content.implicitHeight + 28
    radius: Theme.popupRadius
    color: Theme.popupBg
    border.color: critical ? Theme.alpha(Theme.critical, 0.5) : Theme.border
    border.width: 1

    // Clicking the card runs the default action if there is one, otherwise dismisses it.
    MouseArea {
        id: hover

        anchors.fill: parent
        hoverEnabled: true
        onClicked: {
            const n = root.notification;
            const action = n?.actions.find(a => a.identifier === "default");
            if (action)
                action.invoke();
            else
                n?.dismiss();
        }
    }

    RowLayout {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 12

        // App icon / image.
        Item {
            Layout.alignment: Qt.AlignTop
            implicitWidth: 40
            implicitHeight: 40

            ClippingRectangle {
                anchors.fill: parent
                radius: 12
                color: Theme.surface
                visible: root.iconSource !== ""

                IconImage {
                    anchors.fill: parent
                    anchors.margins: root.notification?.image ? 0 : 7
                    source: root.iconSource
                }
            }

            IconChip {
                anchors.fill: parent
                visible: root.iconSource === ""
                size: 40
                icon: root.critical ? "priority_high" : "notifications"
                highlighted: true
            }
        }

        ColumnLayout {
            spacing: 2
            Layout.fillWidth: true

            RowLayout {
                spacing: 6
                Layout.fillWidth: true

                StyledText {
                    text: root.notification?.appName ?? ""
                    color: Theme.fgMuted
                    font.pixelSize: Theme.fontSizeSmall
                    Layout.maximumWidth: 200
                }

                StyledText {
                    text: Notifs.age(root.notification)
                    visible: text !== ""
                    color: Theme.fgDim
                    font.pixelSize: Theme.fontSizeSmall
                }

                Item {
                    Layout.fillWidth: true
                }

                // Close button, shown on hover.
                MouseArea {
                    id: close

                    implicitWidth: 22
                    implicitHeight: 22
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    opacity: root.hovered ? 1 : 0
                    onClicked: root.notification?.dismiss()

                    Behavior on opacity {
                        NumberAnimation { duration: Theme.animFast }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: width / 2
                        color: close.containsMouse ? Theme.surfaceHover : Theme.surface
                    }

                    Icon {
                        anchors.centerIn: parent
                        icon: "close"
                        size: 14
                        color: Theme.fgMuted
                    }
                }
            }

            StyledText {
                text: root.notification?.summary ?? ""
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
                Layout.fillWidth: true
            }

            StyledText {
                visible: text !== ""
                text: root.notification?.body ?? ""
                color: Theme.fgMuted
                font.weight: Font.Normal
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                maximumLineCount: 4
                lineHeight: 1.15
                linkColor: Theme.accent
                onLinkActivated: link => Qt.openUrlExternally(link)
                Layout.fillWidth: true
            }

            // Action buttons (except the implicit "default" action, which is the card click).
            RowLayout {
                readonly property var actions: (root.notification?.actions ?? []).filter(a => a.identifier !== "default")

                visible: actions.length > 0
                spacing: 6
                Layout.topMargin: 8

                Repeater {
                    model: parent.actions

                    delegate: TextButton {
                        required property NotificationAction modelData

                        text: modelData.text
                        onClicked: modelData.invoke()
                    }
                }
            }
        }
    }
}
