import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import qs.common

// Workspaces on this bar's monitor as numbered chips. The active one is a glowing
// accent pill; workspaces with windows are brighter than empty ones.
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

            implicitWidth: chip.width + 4
            implicitHeight: Theme.barHeight - 8
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: modelData.activate()

            Rectangle {
                id: chip

                anchors.centerIn: parent
                width: Math.max(height, label.implicitWidth + 12) + (ws.isActive ? 10 : 0)
                height: 22
                radius: height / 2
                color: ws.urgent ? Theme.critical
                     : ws.isActive ? Theme.accent
                     : ws.containsMouse ? Theme.surfaceHover
                     : "transparent"

                Behavior on width {
                    NumberAnimation { duration: Theme.animNormal; easing.type: Theme.easingBouncy }
                }
                Behavior on color {
                    ColorAnimation { duration: Theme.animNormal }
                }

                StyledText {
                    id: label

                    anchors.centerIn: parent
                    text: ws.modelData?.name ?? ""
                    font.weight: ws.isActive ? Font.Bold : Font.Medium
                    color: ws.urgent || ws.isActive ? Theme.accentText
                         : ws.occupied ? Theme.fg
                         : Theme.fgDim
                }
            }

            // Soft glow behind the active chip.
            Rectangle {
                anchors.centerIn: chip
                width: chip.width + 8
                height: chip.height + 8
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
