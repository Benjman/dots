#!/usr/bin/env bash
# Usage: wallpaper.sh /path/to/wallpaper
#
# Sets the wallpaper and recolors the desktop from it. wallust renders the
# templates in ~/.config/wallust/; Quickshell watches its colors file and swaps
# the wallpaper and theme by itself, so only Hyprland needs a nudge.
set -eu

if [ $# -ne 1 ]; then
  echo "usage: $0 /path/to/wallpaper" >&2
  exit 1
fi

if [ ! -r "$1" ]; then
  echo ":: Wallpaper not found: $1" >&2
  exit 1
fi

wallust run "$(realpath "$1")"

# wallust only warns when a template is missing, so check its outputs exist.
for f in "$HOME/.config/hypr/style.lua" "$HOME/.local/state/wallust/colors.json"; do
  if [ ! -s "$f" ]; then
    echo ":: wallust didn't write $f; check ~/.config/wallust/wallust.toml" >&2
    exit 1
  fi
done

# Pick up the new border colors in hypr/style.lua.
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
  hyprctl reload >/dev/null
fi

echo ":: Wallpaper set: $1"
