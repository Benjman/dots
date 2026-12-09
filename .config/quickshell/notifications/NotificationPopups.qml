import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.common
import qs.services

// Stack of incoming notifications in the top-right corner of the focused monitor.
PanelWindow {
    id: root

    readonly property int defaultTimeout: 6000
    readonly property int maxTimeout: 15000

    screen: {
        const name = Hyprland.focusedMonitor?.name;
        return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
    }

    anchors {
        top: true
        right: true
    }
    margins {
        top: Theme.popupGap
        right: Theme.barMargin
    }
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell:notifications"
    color: "transparent"

    implicitWidth: 380
    implicitHeight: Math.max(1, list.contentHeight)
    visible: list.count > 0 || linger.running

    // Keep the window alive briefly so the last card can animate out.
    Timer {
        id: linger

        interval: Theme.animNormal + 60
    }

    ListView {
        id: list

        anchors.fill: parent
        spacing: 8
        interactive: false
        onCountChanged: if (count === 0) linger.restart()

        model: ScriptModel {
            values: Notifs.popups
        }

        delegate: NotificationCard {
            id: card

            required property var modelData
            property real remaining: 1

            notification: modelData
            width: ListView.view.width

            // Countdown. Critical notifications stay until dismissed; hovering pauses.
            NumberAnimation on remaining {
                from: 1
                to: 0
                running: !card.critical
                paused: running && card.hovered
                duration: {
                    const t = card.notification?.expireTimeout ?? 0;
                    return t > 0 ? Math.min(t * 1000, root.maxTimeout) : root.defaultTimeout;
                }
                onFinished: Notifs.dismissPopup(card.notification)
            }

            // Thin line showing time left.
            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.bottomMargin: 1
                anchors.leftMargin: Theme.popupRadius
                width: (parent.width - Theme.popupRadius * 2) * card.remaining
                height: 2
                radius: 1
                color: Theme.alpha(Theme.accent, 0.55)
                visible: !card.critical
            }
        }

        add: Transition {
            NumberAnimation { property: "x"; from: 80; to: 0; duration: Theme.animSlow; easing.type: Theme.easingBouncy }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: Theme.animNormal }
        }
        remove: Transition {
            NumberAnimation { property: "x"; to: 80; duration: Theme.animNormal; easing.type: Easing.InCubic }
            NumberAnimation { property: "opacity"; to: 0; duration: Theme.animNormal }
        }
        displaced: Transition {
            NumberAnimation { property: "y"; duration: Theme.animNormal; easing.type: Theme.easing }
        }
    }
}
