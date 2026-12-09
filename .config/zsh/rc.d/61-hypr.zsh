command -v start-hyprland >/dev/null || return 0

# hypr/style.{conf,lua} and tofi/config are generated from the wal palette by
# hypr/scripts/wallpaper-post.sh and aren't tracked, so rebuild any that are
# missing (fresh machine, or a pull that untracked them) before Hyprland needs
# them: from the cached palette if there is one, else by running wal on the
# default wallpaper.
_hypr_generate_colors() {
  local f
  for f in "$XDG_CONFIG_HOME"/{hypr/style.conf,hypr/style.lua,tofi/config}; do
    [[ -f $f ]] && continue
    if [[ -r $XDG_CACHE_HOME/wal/colors.sh ]]; then
      bash "$XDG_CONFIG_HOME/hypr/scripts/wallpaper-post.sh"
    elif ((${+commands[wal]})); then
      bash "$XDG_CONFIG_HOME/hypr/scripts/wallpaper.sh" "$XDG_DATA_HOME/wallpapers/thunderstorm-sea.png"
    else
      print -u2 ":: wal is not installed, so Hyprland's colors can't be generated"
      return 1
    fi
    return
  done
}
_hypr_generate_colors || { unset -f _hypr_generate_colors; return 1; }
unset -f _hypr_generate_colors

if [[ "$(tty)" == "/dev/tty1" ]]; then
  # Unlock gnome keyring
  grep -qs pam_gnome_keyring /etc/pam.d/login ||
    print -u2 ":: keyring won't auto-unlock; run $XDG_CONFIG_HOME/hypr/scripts/setup-pam-keyring.sh"
  pgrep -x Hyprland >/dev/null || start-hyprland &
fi
