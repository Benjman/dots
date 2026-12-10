git-identity() {
  local cfg="$XDG_STATE_HOME/git/config"
  local name email
  read -r "name?Git author name: "
  read -r "email?Git author email: "
  if [[ -z "$name" || -z "$email" ]]; then
    print -u2 "git-identity: both name and email are required."
    return 1
  fi
  mkdir -p "${cfg:h}" || return 1
  [[ -e "$cfg" ]] || (
    umask 077
    : >"$cfg"
  ) || return 1
  git config --file "$cfg" user.name "$name" &&
    git config --file "$cfg" user.email "$email" || return 1
  print "Wrote git identity to $cfg"
}

if ! command git config --get user.email >/dev/null 2>&1; then
  print -u2 "git: no user.email configured; run \`git-identity\` to set it."
fi

# `git worktree add` → cd into the new worktree after hooks finish.
# Detects the new path by diffing `git worktree list` before/after, so any
# argument form (-b, --detach, commit-ish, ...) works.
git() {
  if [[ $1 == worktree && $2 == add ]]; then
    local before new
    before=$(command git worktree list --porcelain | command grep '^worktree ' | sort)
    command git "$@" || return
    new=$(comm -13 <(print -r -- "$before") \
      <(command git worktree list --porcelain | command grep '^worktree ' | sort))
    if [[ -n $new ]]; then
      cd "${new#worktree }" || return
    fi
  else
    command git "$@"
  fi
}

DOTS_GIT_DIR="$REPOS/dots/.git"
alias dots='git --git-dir="$DOTS_GIT_DIR" --work-tree="$HOME"'

if command -v lazygit >/dev/null; then
  lazygit() {
    if command git rev-parse --git-dir &>/dev/null; then
      command lazygit "$@"
    elif [[ -n $(command git --git-dir="$DOTS_GIT_DIR" --work-tree="$HOME" \
      ls-files -- "$PWD" 2>/dev/null | head -1) ]]; then
      command lazygit -g "$DOTS_GIT_DIR" -w "$HOME" "$@"
    else
      command lazygit "$@"
    fi
  }
  alias lg="lazygit"
  alias dflg='command lazygit -g "$DOTS_GIT_DIR" -w "$HOME"'
fi

# `gh dash` → explain how to install the extension instead of gh's generic
# unknown-command error. The post-checkout hook installs it on bootstrap.
gh() {
  if [[ $1 == dash && ! -d $GH_DATA_DIR/extensions/gh-dash ]]; then
    print -u2 "gh dash: extension not installed; run \`gh extension install dlvhdr/gh-dash\`."
    return 1
  fi
  command gh "$@"
}
alias gd="gh dash"
