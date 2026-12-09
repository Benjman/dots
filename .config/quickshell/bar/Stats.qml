import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.common
import qs.services

// CPU, memory and CPU temperature as ring meters. Click to open btop.
BarButton {
    id: root

    padding: 10
    onClicked: Quickshell.execDetached(["kitty", "--class", "btop", "btop"])

    function tint(value, warn, crit, normal) {
        return value >= crit ? Theme.critical : value >= warn ? Theme.warn : normal;
    }

    component Stat: RowLayout {
        id: stat

        property string icon
        property real value         // 0..1, drives the ring
        property string label
        property color color

        spacing: 6

        Ring {
            value: stat.value
            color: stat.color
            icon: stat.icon
        }

        StyledText {
            id: valueText

            text: stat.label
            Layout.minimumWidth: digits.width

            TextMetrics {
                id: digits

                font: valueText.font
                text: "100%"
            }
        }
    }

    RowLayout {
        spacing: 12

        Stat {
            icon: "memory"
            value: SystemStats.cpu
            label: `${Math.round(SystemStats.cpu * 100)}%`
            color: root.tint(SystemStats.cpu, 0.7, 0.9, Theme.accent)
        }

        Stat {
            icon: "memory_alt"
            value: SystemStats.mem
            label: `${Math.round(SystemStats.mem * 100)}%`
            color: root.tint(SystemStats.mem, 0.75, 0.9, Theme.accent2)
        }

        Stat {
            visible: SystemStats.temp >= 0
            icon: "thermostat"
            value: (SystemStats.temp - 30) / 70   // 30°C empty, 100°C full
            label: `${Math.round(SystemStats.temp)}°`
            color: root.tint(SystemStats.temp, 75, 88, Theme.warm)
        }
    }
}
