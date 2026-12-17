//@ pragma UseQApplication
// UseQApplication is required for native tray menus (QsMenuAnchor).

import QtQuick
import Quickshell
import qs.background
import qs.bar
import qs.launcher
import qs.lock
import qs.notifications
import qs.session

ShellRoot {
    // Per-monitor wallpaper and bar; created/destroyed as monitors come and go.
    Variants {
        model: Quickshell.screens

        Wallpaper {}
    }

    Variants {
        model: Quickshell.screens

        Bar {}
    }

    // Notification popups follow the focused monitor.
    NotificationPopups {}

    // Opened through `qs ipc call <target> ...` from Hyprland binds and hypridle.
    Launcher {}

    PowerMenu {
        lock: screenLock
    }

    Lock {
        id: screenLock
    }
}
