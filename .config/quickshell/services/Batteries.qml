pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import qs.common

// Laptop battery (if any) plus peripheral batteries (mice, keyboards, headsets…) from UPower.
Singleton {
    id: root

    readonly property var laptop: UPower.devices.values.find(d => d.isLaptopBattery && d.isPresent) ?? null

    readonly property var peripherals: UPower.devices.values.filter(d =>
        !d.isLaptopBattery && !d.powerSupply
        && d.type !== UPowerDeviceType.LinePower && d.type !== UPowerDeviceType.Battery)
        .sort((a, b) => a.percentage - b.percentage)

    // The peripheral closest to running out.
    readonly property var lowestPeripheral: peripherals.length > 0 ? peripherals[0] : null

    function isCharging(d) {
        return d.state === UPowerDeviceState.Charging || d.state === UPowerDeviceState.PendingCharge
            || d.state === UPowerDeviceState.FullyCharged;
    }

    function batteryIcon(d) {
        if (isCharging(d))
            return "battery_charging_full";
        if (d.percentage >= 0.95)
            return "battery_full";
        return `battery_${Math.round(d.percentage * 6)}_bar`;
    }

    function deviceIcon(d) {
        switch (d.type) {
        case UPowerDeviceType.Mouse: return "mouse";
        case UPowerDeviceType.Keyboard: return "keyboard";
        case UPowerDeviceType.Headset: return "headset_mic";
        case UPowerDeviceType.Headphones: return "headphones";
        case UPowerDeviceType.Speakers: return "speaker";
        case UPowerDeviceType.GamingInput: return "sports_esports";
        case UPowerDeviceType.Phone: return "smartphone";
        case UPowerDeviceType.Tablet: return "tablet";
        case UPowerDeviceType.Pen: return "stylus";
        case UPowerDeviceType.Touchpad: return "touchpad_mouse";
        case UPowerDeviceType.Wearable: return "watch";
        default: return batteryIcon(d);
        }
    }

    function deviceName(d) {
        if (d.isLaptopBattery)
            return "Laptop";
        return d.model || UPowerDeviceType.toString(d.type);
    }

    function levelColor(d, normal) {
        if (isCharging(d))
            return Theme.good;
        if (d.percentage <= 0.15)
            return Theme.critical;
        if (d.percentage <= 0.3)
            return Theme.warn;
        return normal;
    }
}
