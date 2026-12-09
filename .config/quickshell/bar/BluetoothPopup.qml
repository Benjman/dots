import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.common

BarPopup {
    id: root

    property var adapter

    readonly property bool powered: adapter?.enabled ?? false
    readonly property var devices: (adapter?.devices.values ?? [])
        .filter(d => d.paired || d.connected)
        .sort((a, b) => (b.connected - a.connected) || a.name.localeCompare(b.name))
    readonly property int connectedCount: devices.filter(d => d.connected).length

    function deviceIcon(icon: string): string {
        if (icon.startsWith("audio-headset")) return "headset_mic";
        if (icon.startsWith("audio")) return "headphones";
        if (icon === "input-mouse") return "mouse";
        if (icon === "input-keyboard") return "keyboard";
        if (icon === "input-gaming") return "sports_esports";
        if (icon.startsWith("phone")) return "smartphone";
        if (icon === "computer") return "computer";
        return "bluetooth";
    }

    contentWidth: 340

    PopupHeader {
        icon: root.powered ? "bluetooth" : "bluetooth_disabled"
        highlighted: root.powered
        title: "Bluetooth"
        subtitle: !root.powered ? "Off"
            : root.connectedCount === 0 ? "No devices connected"
            : root.connectedCount === 1 ? "1 device connected"
            : `${root.connectedCount} devices connected`

        Toggle {
            checked: root.powered
            onToggled: checked => root.adapter.enabled = checked
        }
    }

    // Paired devices; click to connect/disconnect.
    ColumnLayout {
        visible: root.powered
        spacing: 2
        Layout.fillWidth: true

        Repeater {
            model: ScriptModel {
                values: root.devices
            }

            delegate: MouseArea {
                id: row

                required property BluetoothDevice modelData
                readonly property bool busy: modelData.state === BluetoothDeviceState.Connecting
                    || modelData.state === BluetoothDeviceState.Disconnecting

                Layout.fillWidth: true
                implicitHeight: 50
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: modelData.connected = !modelData.connected

                Rectangle {
                    anchors.fill: parent
                    radius: 12
                    color: row.containsMouse ? Theme.surface : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: Theme.animFast }
                    }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 6
                    anchors.rightMargin: 10
                    spacing: 12

                    IconChip {
                        icon: root.deviceIcon(row.modelData.icon)
                        highlighted: row.modelData.connected
                        size: 36

                        SequentialAnimation on opacity {
                            running: row.busy
                            loops: Animation.Infinite
                            alwaysRunToEnd: true
                            NumberAnimation { to: 0.4; duration: 600 }
                            NumberAnimation { to: 1; duration: 600 }
                        }
                    }

                    ColumnLayout {
                        spacing: 1
                        Layout.fillWidth: true

                        StyledText {
                            text: row.modelData.name
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: row.busy ? (row.modelData.state === BluetoothDeviceState.Connecting ? "Connecting…" : "Disconnecting…")
                                : row.modelData.connected ? "Connected" : "Not connected"
                            font.pixelSize: 12
                            font.weight: Font.Normal
                            color: row.modelData.connected ? Theme.accent : Theme.fgMuted
                        }
                    }

                    // Battery pill.
                    Rectangle {
                        visible: row.modelData.connected && row.modelData.batteryAvailable
                        implicitWidth: batteryRow.implicitWidth + 14
                        implicitHeight: 22
                        radius: height / 2
                        color: Theme.surface

                        RowLayout {
                            id: batteryRow

                            anchors.centerIn: parent
                            spacing: 3

                            Icon {
                                icon: "battery_full"
                                size: 13
                                rotation: 90
                                color: Theme.fgMuted
                            }

                            StyledText {
                                text: `${Math.round(row.modelData.battery * 100)}%`
                                font.pixelSize: Theme.fontSizeSmall
                                color: Theme.fgMuted
                            }
                        }
                    }
                }
            }
        }

        StyledText {
            visible: root.devices.length === 0
            text: "No paired devices yet"
            color: Theme.fgMuted
            Layout.alignment: Qt.AlignHCenter
            Layout.topMargin: 8
            Layout.bottomMargin: 8
        }
    }

    // Pairing and other management happens in bluetui.
    TextButton {
        text: "Manage devices"
        icon: "tune"
        Layout.alignment: Qt.AlignRight
        onClicked: {
            root.closeRequested();
            Quickshell.execDetached(["kitty", "--class", "bluetui", "bluetui"]);
        }
    }
}
