command -v uwsm >/dev/null && command -v start-hyprland >/dev/null || return 0

# hypr/style.lua and Quickshell's colors are generated from the wallpaper by
# wallust (see wallust/wallust.toml) and aren't tracked, so on a fresh machine
# generate them from the default wallpaper before Hyprland needs them.
if [[ ! -f $XDG_CONFIG_HOME/hypr/style.lua || ! -f $HOME/.local/state/wallust/colors.json ]]; then
  if ((${+commands[wallust]})); then
    bash "$XDG_CONFIG_HOME/hypr/scripts/wallpaper.sh" "$XDG_DATA_HOME/wallpapers/thunderstorm-sea.png"
  else
    print -u2 ":: wallust is not installed, so Hyprland's colors can't be generated"
    return 1
  fi
fi

# On tty1 with no graphical session yet, hand the login over to uwsm. It runs
# Hyprland and its services as systemd user units; logging out of Hyprland
# ends this login.
# (The tty test first skips uwsm's slow Python startup in every terminal.)
if [[ $TTY == /dev/tty1 ]] && uwsm check may-start; then
  # Unlock gnome keyring
  grep -qs pam_gnome_keyring /etc/pam.d/login ||
    print -u2 ":: keyring won't auto-unlock; run $XDG_CONFIG_HOME/hypr/scripts/setup-pam-keyring.sh"
  # Session units start from systemd, not this shell, so hand them the shell
  # variables Hyprland's binds rely on ($BROWSER).
  systemctl --user import-environment BROWSER EDITOR VISUAL
  exec uwsm start hyprland.desktop
fi
