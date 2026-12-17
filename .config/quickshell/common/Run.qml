pragma Singleton

import Quickshell

// Starts programs through `uwsm app`, which gives each its own systemd scope.
// Plain execDetached would leave them in quickshell.service's cgroup, so
// restarting Quickshell would kill them.
Singleton {
    function app(command: list<string>): void {
        Quickshell.execDetached(["uwsm", "app", "--"].concat(command));
    }

    // A TUI in its own kitty window. The class is what Hyprland's window rules match.
    function tui(windowClass: string, command: list<string>): void {
        app(["kitty", "--class", windowClass].concat(command));
    }
}
