import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.SystemTray
import Quickshell.Wayland
import qs.common

// The top bar for one monitor: floating glass islands on the left, centre and right.
PanelWindow {
    id: bar

    required property var modelData

    // Name of the popup currently open on this bar ("" when none). Only one at a time.
    property string openPopup: ""

    readonly property HyprlandMonitor monitor: Hyprland.monitorFor(screen)

    function togglePopup(name: string): void {
        openPopup = openPopup === name ? "" : name;
    }

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    implicitHeight: Theme.barHeight + Theme.barMargin
    exclusiveZone: implicitHeight
    color: "transparent"
    WlrLayershell.namespace: "quickshell:bar"

    Item {
        anchors.fill: parent
        anchors.topMargin: Theme.barMargin
        anchors.leftMargin: Theme.barMargin
        anchors.rightMargin: Theme.barMargin

        Island {
            anchors.left: parent.left
            padding: 12

            Workspaces {
                monitor: bar.monitor
            }
        }

        Island {
            anchors.horizontalCenter: parent.horizontalCenter

            Clock {
                bar: bar
            }
        }

        Row {
            anchors.right: parent.right
            spacing: Theme.islandGap
            layoutDirection: Qt.RightToLeft

            Island {
                BluetoothButton {
                    bar: bar
                }

                BatteryButton {
                    bar: bar
                }

                NotifButton {
                    bar: bar
                }
            }

            Island {
                visible: SystemTray.items.values.length > 0

                Tray {
                    bar: bar
                }
            }

            Island {
                Stats {}
            }
        }
    }
}
