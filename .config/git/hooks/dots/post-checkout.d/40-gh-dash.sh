#!/bin/sh
# First-run install of the gh-dash extension (`gh dash`, aliased to `gd` in
# zsh/rc.d/50-git.zsh). A no-op once installed; `gh extension upgrade` keeps
# it current from then on.
#
# Never fails the checkout. If gh is missing or the install fails, running
# `gh dash` / `gd` says how to install it.

# On the very first checkout zsh/env.d hasn't been sourced yet, so mirror its
# GH_DATA_DIR here; gh must see it to install where the zsh wrapper looks.
: "${XDG_DATA_HOME:=$HOME/.local/share}"
export GH_DATA_DIR="${GH_DATA_DIR:-$XDG_DATA_HOME/gh}"

[ -d "$GH_DATA_DIR/extensions/gh-dash" ] && exit 0
command -v gh >/dev/null 2>&1 || exit 0

# The $HOME checkout runs with GIT_DIR/GIT_WORK_TREE pointing at dots; keep
# them away from gh.
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

gh extension install dlvhdr/gh-dash </dev/null >/dev/null 2>&1
exit 0
