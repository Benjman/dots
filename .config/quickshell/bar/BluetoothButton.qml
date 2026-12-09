import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import qs.common

// Left click: device popup. Right click: toggle the adapter on/off.
BarButton {
    id: root

    required property var bar

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter?.enabled ?? false
    readonly property var connected: adapter ? adapter.devices.values.filter(d => d.connected) : []

    visible: adapter !== null
    active: bar.openPopup === "bluetooth"
    onClicked: mouse => {
        if (mouse.button === Qt.RightButton && adapter)
            adapter.enabled = !adapter.enabled;
        else
            bar.togglePopup("bluetooth");
    }

    Icon {
        icon: !root.powered ? "bluetooth_disabled" : root.connected.length > 0 ? "bluetooth_connected" : "bluetooth"
        color: !root.powered ? Theme.fgDim : root.connected.length > 0 ? Theme.accent : Theme.fgMuted
    }

    StyledText {
        visible: root.connected.length > 0
        text: root.connected.length === 1 ? root.connected[0].name : `${root.connected.length} devices`
        Layout.maximumWidth: 120
    }

    BluetoothPopup {
        trigger: root
        bar: root.bar
        adapter: root.adapter
        open: root.active
        onCloseRequested: root.bar.openPopup = ""
    }
}
