-- Launched by uwsm (see zsh/rc.d/61-hypr.zsh). Environment lives in
-- ~/.config/uwsm/env*, and background services (Quickshell, hypridle, polkit
-- agent) are systemd user units under ~/.config/systemd/user/, so this config
-- has no env or autostart section.
require("hyprland/keybinds")
require("hyprland/monitors")
require("hyprland/options")
require("hyprland/window_rules")
