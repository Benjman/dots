import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.common

// Workspaces on this bar's monitor as dots. The active one stretches into a glowing pill.
RowLayout {
    id: root

    required property HyprlandMonitor monitor

    readonly property var workspaces: Hyprland.workspaces.values
        .filter(w => w.id > 0 && w.monitor === root.monitor)
        .sort((a, b) => a.id - b.id)

    spacing: 0

    Repeater {
        model: ScriptModel {
            values: root.workspaces
        }

        delegate: MouseArea {
            id: ws

            required property HyprlandWorkspace modelData
            readonly property bool isActive: root.monitor?.activeWorkspace === modelData
            readonly property bool occupied: (modelData?.toplevels.values.length ?? 0) > 0
            readonly property bool urgent: modelData?.urgent ?? false

            implicitWidth: dot.width + 10
            implicitHeight: Theme.barHeight - 8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: modelData.activate()

            Rectangle {
                id: dot

                anchors.centerIn: parent
                width: ws.isActive ? 26 : ws.containsMouse ? 12 : 8
                height: ws.isActive ? 8 : width
                radius: height / 2
                color: ws.urgent ? Theme.critical
                     : ws.isActive ? Theme.accent
                     : ws.occupied || ws.containsMouse ? Theme.alpha(Theme.fg, 0.55)
                     : Theme.fgDim

                Behavior on width {
                    NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingBouncy }
                }
                Behavior on height {
                    NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easing }
                }
                Behavior on color {
                    ColorAnimation { duration: Theme.animNormal }
                }
            }

            // Soft glow behind the active pill.
            Rectangle {
                anchors.centerIn: dot
                width: dot.width + 8
                height: dot.height + 8
                radius: height / 2
                color: Theme.accent
                opacity: ws.isActive ? 0.16 : 0
                z: -1

                Behavior on opacity {
                    NumberAnimation { duration: Theme.animNormal }
                }
            }
        }
    }

    // Scroll over the workspaces to step through them.
    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => {
            const list = root.workspaces;
            const i = list.indexOf(root.monitor?.activeWorkspace);
            const next = list[i + (event.angleDelta.y < 0 ? 1 : -1)];
            if (next)
                next.activate();
        }
    }
}
