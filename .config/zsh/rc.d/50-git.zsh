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

DOTS_PREFIX=(GIT_DIR="$REPOS/dots/.git" GIT_WORK_TREE="$HOME")

if command -v lazygit >/dev/null; then
  lazygit() {
    if git rev-parse --git-dir &>/dev/null 2>&1; then
      command lazygit "$@"
    elif [[ -n "$(env "${DOTS_PREFIX[@]}" git ls-files "$PWD" 2>/dev/null)" ]]; then
      env "${DOTS_PREFIX[@]}" lazygit "$@"
    else
      command lazygit "$@"
    fi
  }
  alias lg="lazygit"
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

dflg() { env "${DOTS_PREFIX[@]}" lazygit "$@"; }
dots() { env "${DOTS_PREFIX[@]}" git "$@"; }
