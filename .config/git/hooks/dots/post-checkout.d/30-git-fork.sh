#!/bin/sh
# First-run install of the git fork (per-worktree refs/stash) as the git on
# PATH via ~/.local/bin. Clones it into ~/.local/share/repos/git using the
# usual layout (bare .git plus a master worktree), adds git/git as upstream,
# then builds and installs it. A no-op once the clone exists; from then on
# git/post-merge.d/10-build-install.sh rebuilds whenever master moves.
#
# Never fails the checkout: on error it says how to retry and exits 0.

: "${XDG_DATA_HOME:=$HOME/.local/share}"

repo="$XDG_DATA_HOME/repos/git"
origin=git@github.com:Benjman/git.git
upstream=git@github.com:git/git.git

[ -e "$repo/.git" ] && exit 0

# The $HOME checkout runs with GIT_DIR/GIT_WORK_TREE pointing at dots; keep
# them out of the clone and build.
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

fail() {
  echo "git-fork: $*; rm -rf '$repo' and re-run 'dots checkout' to retry" >&2
  exit 0
}

echo "git-fork: cloning $origin into $repo (first run, this takes a while)..."
mkdir -p "$repo" || fail "mkdir failed"
git clone --quiet --bare "$origin" "$repo/.git" || fail "clone failed"
git -C "$repo/.git" remote add upstream "$upstream" || fail "adding upstream failed"

# worktree add fires the shared worktree-init hooks, which add origin's fetch
# refspec, fetch, and point master at origin/master.
git -C "$repo/.git" worktree add --quiet "$repo/master" master ||
  fail "worktree add failed"
git -C "$repo/master" fetch --quiet upstream ||
  echo "git-fork: fetching upstream failed, run 'git fetch upstream' later" >&2

"$(dirname "$(realpath "$0")")/../../git/build-install.sh" "$repo/master" ||
  echo "git-fork: retry with '$(dirname "$(realpath "$0")")/../../git/build-install.sh $repo/master'" >&2
exit 0
