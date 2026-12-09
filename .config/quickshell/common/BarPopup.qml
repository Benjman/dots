import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland

// A frosted dropdown anchored below a bar widget. Eases in from the bar and
// closes when you click anywhere outside it and the bar.
PopupWindow {
    id: root

    required property Item trigger
    required property var bar          // the owning Bar (PanelWindow)
    property bool open: false
    property int contentWidth: 340
    default property alias content: body.data

    signal closeRequested

    // Anchor to the bottom-centre of the trigger, pushed down to clear the island.
    anchor.item: trigger
    anchor.rect.x: 0
    anchor.rect.y: 0
    anchor.rect.width: trigger.width
    anchor.rect.height: trigger.height + (Theme.barHeight - trigger.height) / 2 + Theme.popupGap
    anchor.edges: Edges.Bottom
    anchor.gravity: Edges.Bottom
    anchor.adjustment: PopupAdjustment.Slide

    implicitWidth: contentWidth
    implicitHeight: frame.implicitHeight + 16   // room for the entrance animation
    color: "transparent"
    visible: open || frame.opacity > 0

    HyprlandFocusGrab {
        active: root.open
        windows: [root, root.bar]
        onCleared: root.closeRequested()
    }

    Rectangle {
        id: frame

        width: parent.width
        implicitHeight: body.implicitHeight + Theme.popupPadding * 2
        height: implicitHeight
        radius: Theme.popupRadius
        color: Theme.popupBg
        border.color: Theme.border
        border.width: 1

        transformOrigin: Item.Top
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.96
        y: root.open ? 0 : -8

        Behavior on opacity {
            NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easing }
        }
        Behavior on scale {
            NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easing }
        }
        Behavior on y {
            NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easing }
        }

        ColumnLayout {
            id: body

            anchors.fill: parent
            anchors.margins: Theme.popupPadding
            spacing: 12
        }
    }
}
