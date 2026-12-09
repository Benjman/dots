import QtQuick
import QtQuick.Layouts
import qs.common
import qs.services

// Shows the laptop battery when there is one, otherwise the peripheral closest to empty.
// Hidden entirely when there's nothing with a battery.
BarButton {
    id: root

    required property var bar

    readonly property var device: Batteries.laptop ?? Batteries.lowestPeripheral

    visible: device !== null
    active: bar.openPopup === "battery"
    onClicked: bar.togglePopup("battery")

    Icon {
        icon: root.device ? (root.device.isLaptopBattery ? Batteries.batteryIcon(root.device) : Batteries.deviceIcon(root.device)) : ""
        color: root.device ? Batteries.levelColor(root.device, Theme.fgMuted) : Theme.fgMuted
    }

    StyledText {
        text: root.device ? `${Math.round(root.device.percentage * 100)}%` : ""
        color: root.device ? Batteries.levelColor(root.device, Theme.fg) : Theme.fg
    }

    BarPopup {
        trigger: root
        bar: root.bar
        open: root.active
        contentWidth: 320
        onCloseRequested: root.bar.openPopup = ""

        PopupHeader {
            icon: Batteries.laptop ? Batteries.batteryIcon(Batteries.laptop) : "battery_full"
            title: "Batteries"
            subtitle: Batteries.laptop
                ? `${Math.round(Batteries.laptop.percentage * 100)}% · ${Batteries.isCharging(Batteries.laptop) ? "Charging" : "On battery"}`
                : `${Batteries.peripherals.length} device${Batteries.peripherals.length === 1 ? "" : "s"}`
        }

        Repeater {
            model: [Batteries.laptop, ...Batteries.peripherals].filter(d => d)

            delegate: RowLayout {
                id: entry

                required property var modelData

                spacing: 12
                Layout.fillWidth: true

                IconChip {
                    icon: Batteries.deviceIcon(entry.modelData)
                    size: 36
                }

                ColumnLayout {
                    spacing: 6
                    Layout.fillWidth: true

                    RowLayout {
                        Layout.fillWidth: true

                        StyledText {
                            text: Batteries.deviceName(entry.modelData)
                            Layout.fillWidth: true
                        }

                        StyledText {
                            text: `${Math.round(entry.modelData.percentage * 100)}%`
                            color: Batteries.levelColor(entry.modelData, Theme.fgMuted)
                            font.pixelSize: 12
                        }
                    }

                    // Level bar.
                    Rectangle {
                        Layout.fillWidth: true
                        implicitHeight: 6
                        radius: 3
                        color: Theme.track

                        Rectangle {
                            width: parent.width * entry.modelData.percentage
                            height: parent.height
                            radius: 3
                            color: Batteries.levelColor(entry.modelData, Theme.accent)

                            Behavior on width {
                                NumberAnimation { duration: Theme.animSlow; easing.type: Theme.easing }
                            }
                        }
                    }
                }
            }
        }
    }
}
