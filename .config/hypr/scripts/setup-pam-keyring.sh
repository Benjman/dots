#!/bin/sh
# Hyprland is started from tty1 (zsh rc.d/61-hypr.zsh), not a display manager,
# so login(1) must unlock gnome-keyring or Nextcloud prompts for the keyring
# password every session. Idempotent; appends after the existing includes
# rather than overwriting, so it survives distro changes to /etc/pam.d/login.
set -eu

f=/etc/pam.d/login

if grep -q pam_gnome_keyring "$f"; then
  echo "$f already unlocks gnome-keyring"
  exit 0
fi

sudo cp "$f" "$f.bak"
sudo sed -i \
  -e '/^auth[[:space:]].*include[[:space:]].*system-local-login/a -auth      optional     pam_gnome_keyring.so' \
  -e '/^session[[:space:]].*include[[:space:]].*system-local-login/a -session   optional     pam_gnome_keyring.so auto_start' \
  "$f"

if [ "$(grep -c pam_gnome_keyring "$f")" -ne 2 ]; then
  echo "unexpected $f layout; restoring backup" >&2
  sudo cp "$f.bak" "$f"
  exit 1
fi

echo "done (backup at $f.bak); log out of the TTY and back in"
