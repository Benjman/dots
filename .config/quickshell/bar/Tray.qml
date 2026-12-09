import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import qs.common

// System tray. Left click: activate. Middle: secondary action. Right: menu.
RowLayout {
    id: root

    required property var bar

    spacing: 0

    Repeater {
        model: SystemTray.items

        delegate: MouseArea {
            id: item

            required property SystemTrayItem modelData

            implicitWidth: Theme.barHeight - Theme.islandPadding * 2
            implicitHeight: implicitWidth
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            onClicked: mouse => {
                if (mouse.button === Qt.LeftButton && !modelData.onlyMenu)
                    modelData.activate();
                else if (mouse.button === Qt.MiddleButton)
                    modelData.secondaryActivate();
                else if (modelData.hasMenu)
                    menu.open();
            }

            Rectangle {
                anchors.fill: parent
                radius: Theme.innerRadius
                color: item.containsMouse || menu.visible ? Theme.surface : "transparent"

                Behavior on color {
                    ColorAnimation { duration: Theme.animFast }
                }
            }

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: item.modelData.icon
                scale: item.containsMouse ? 1.12 : 1

                Behavior on scale {
                    NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingBouncy }
                }
            }

            QsMenuAnchor {
                id: menu

                menu: item.modelData.menu
                anchor.item: item
                anchor.rect.width: item.width
                anchor.rect.height: item.height + Theme.islandPadding + Theme.popupGap
                anchor.edges: Edges.Bottom
                anchor.gravity: Edges.Bottom
            }
        }
    }
}
