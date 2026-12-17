import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import qs.common

// Lock / log out / suspend / hibernate / reboot / shut down, on the focused monitor.
// Toggle: `qs ipc call powermenu toggle`. Press an action's letter, or move with
// the arrow keys and press Enter. Escape or a click outside closes it.
Scope {
    id: root

    required property var lock     // lock/Lock.qml
    property bool open: false

    readonly property var actions: [
        { key: "l", icon: "lock", label: "Lock", run: () => root.lock.lock() },
        { key: "e", icon: "logout", label: "Log out", run: () => Quickshell.execDetached(["uwsm", "stop"]) },
        // hypridle locks the session before sleeping.
        { key: "u", icon: "bedtime", label: "Suspend", run: () => Quickshell.execDetached(["systemctl", "suspend"]) },
        { key: "h", icon: "downloading", label: "Hibernate", run: () => Quickshell.execDetached(["systemctl", "hibernate"]) },
        { key: "r", icon: "restart_alt", label: "Reboot", run: () => Quickshell.execDetached(["systemctl", "reboot"]) },
        { key: "s", icon: "power_settings_new", label: "Shut down", run: () => Quickshell.execDetached(["systemctl", "poweroff"]) },
    ]

    function trigger(action: var): void {
        open = false;
        action.run();
    }

    IpcHandler {
        target: "powermenu"

        function toggle(): void {
            root.open = !root.open;
        }
    }

    LazyLoader {
        active: root.open

        PanelWindow {
            id: window

            property int current: 0

            screen: {
                const name = Hyprland.focusedMonitor?.name;
                return Quickshell.screens.find(s => s.name === name) ?? Quickshell.screens[0];
            }
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
            WlrLayershell.namespace: "quickshell:powermenu"
            // Below the blur rule's ignore_alpha, so only the panel itself is frosted.
            color: Qt.rgba(0, 0, 0, 0.25)

            MouseArea {
                anchors.fill: parent
                onClicked: root.open = false
            }

            Item {
                anchors.fill: parent
                focus: true

                Keys.onPressed: event => {
                    const n = root.actions.length;
                    const match = root.actions.find(a => a.key === event.text.toLowerCase());
                    if (event.key === Qt.Key_Escape)
                        root.open = false;
                    else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space)
                        root.trigger(root.actions[window.current]);
                    else if (event.key === Qt.Key_Right || event.key === Qt.Key_Tab)
                        window.current = (window.current + 1) % n;
                    else if (event.key === Qt.Key_Left || event.key === Qt.Key_Backtab)
                        window.current = (window.current - 1 + n) % n;
                    else if (match)
                        root.trigger(match);
                    else
                        return;
                    event.accepted = true;
                }
            }

            Rectangle {
                id: panel

                anchors.centerIn: parent
                width: row.implicitWidth + Theme.popupPadding * 2
                height: row.implicitHeight + Theme.popupPadding * 2
                radius: Theme.popupRadius
                color: Theme.popupBg
                border.color: Theme.border
                border.width: 1

                ParallelAnimation {
                    running: true

                    NumberAnimation { target: panel; property: "opacity"; from: 0; to: 1; duration: Theme.animNormal; easing.type: Theme.easing }
                    NumberAnimation { target: panel; property: "scale"; from: 0.94; to: 1; duration: Theme.animNormal; easing.type: Theme.easingBouncy }
                }

                // Swallow clicks so they don't reach the close-on-click area.
                MouseArea {
                    anchors.fill: parent
                }

                RowLayout {
                    id: row

                    anchors.centerIn: parent
                    spacing: 8

                    Repeater {
                        model: root.actions

                        delegate: MouseArea {
                            id: tile

                            required property var modelData
                            required property int index
                            readonly property bool selected: window.current === index

                            implicitWidth: 112
                            implicitHeight: 112
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: window.current = index
                            // Index into root.actions: modelData may arrive without its run() function.
                            onClicked: root.trigger(root.actions[index])

                            Rectangle {
                                anchors.fill: parent
                                radius: Theme.radius
                                color: tile.selected ? Theme.accentSoft : Theme.surface
                                border.color: tile.selected ? Theme.alpha(Theme.accent, 0.5) : "transparent"
                                border.width: 1

                                Behavior on color {
                                    ColorAnimation { duration: Theme.animFast }
                                }
                            }

                            ColumnLayout {
                                anchors.centerIn: parent
                                spacing: 8

                                Icon {
                                    Layout.alignment: Qt.AlignHCenter
                                    icon: tile.modelData.icon
                                    size: 34
                                    color: tile.selected ? Theme.accent : Theme.fg
                                }

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: tile.modelData.label
                                }

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: tile.modelData.key.toUpperCase()
                                    color: Theme.fgDim
                                    font.pixelSize: Theme.fontSizeSmall
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
