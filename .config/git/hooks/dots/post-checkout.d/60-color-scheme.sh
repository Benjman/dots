#!/bin/sh
# Prefer dark mode system-wide. Apps that follow the XDG settings portal
# (Firefox's "System theme", libadwaita/GTK4, Electron) read color-scheme from
# org.gnome.desktop.interface via xdg-desktop-portal-gtk; the
# gtk-application-prefer-dark-theme key in gtk-3.0/settings.ini doesn't reach
# them. That setting lives in dconf, not a file this repo can track, so set it
# here. Symlinked into post-merge.d and post-rewrite.d so a pull applies it.
#
# A no-op once set. Never fails the checkout.

[ "$(uname -s)" = Linux ] || exit 0
command -v gsettings >/dev/null 2>&1 || exit 0

schema=org.gnome.desktop.interface
[ "$(gsettings get "$schema" color-scheme 2>/dev/null)" = "'prefer-dark'" ] && exit 0

echo "color-scheme: setting $schema color-scheme to prefer-dark..."
gsettings set "$schema" color-scheme prefer-dark ||
  echo "color-scheme: gsettings failed; re-run 'dots checkout' to retry" >&2
exit 0
