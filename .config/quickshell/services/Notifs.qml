pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

// The notification daemon. Quickshell owns org.freedesktop.Notifications, so swaync
// (or any other daemon) must not be running at the same time.
Singleton {
    id: root

    // Do Not Disturb: notifications are still collected, but only critical ones pop up.
    property bool dnd: false

    // Every notification still held by the server, oldest first.
    readonly property var list: server.trackedNotifications.values

    // Notifications currently shown as popups, oldest first.
    property var popups: []

    // Arrival time per notification id, and a clock for "5m ago" labels.
    property var arrived: ({})
    property real now: Date.now()

    function age(n): string {
        const t = n ? arrived[n.id] : undefined;
        if (t === undefined)
            return "";
        const mins = Math.floor((now - t) / 60000);
        if (mins < 1) return "now";
        if (mins < 60) return `${mins}m`;
        const hours = Math.floor(mins / 60);
        return hours < 24 ? `${hours}h` : `${Math.floor(hours / 24)}d`;
    }

    Timer {
        interval: 30000
        running: true
        repeat: true
        onTriggered: root.now = Date.now()
    }

    function dismissPopup(n: Notification): void {
        popups = popups.filter(p => p !== n);
        // Transient notifications aren't meant to be kept in the history.
        if (n && n.transient)
            n.expire();
    }

    function clearAll(): void {
        for (const n of list.slice())
            n.dismiss();
    }

    NotificationServer {
        id: server

        keepOnReload: true
        persistenceSupported: true
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true

        onNotification: n => {
            n.tracked = true;
            root.arrived[n.id] = Date.now();
            root.now = Date.now();
            if (!root.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [...root.popups, n];
            n.closed.connect(() => root.popups = root.popups.filter(p => p !== n));
        }
    }

    // Lets you bind keys to e.g. `qs ipc call notifications toggleDnd`.
    IpcHandler {
        target: "notifications"

        function toggleDnd(): void {
            root.dnd = !root.dnd;
        }

        function clear(): void {
            root.clearAll();
        }
    }
}
