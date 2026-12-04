#!/bin/sh
# Open a PR from gh-dash in a worktree of its local bare clone.
#
# Usage: pr-worktree.sh <repo-path> <owner/repo> <pr-number> <octo|review|lazygit>
#
# Repos live at $REPOS/<name>/.git (bare) with one worktree per branch, so
# gh-dash's {{.RepoPath}} is the container dir, not a work tree. This resolves
# the worktree that has the PR's head branch checked out, and otherwise:
#   octo     reuses any existing worktree (Octo only needs the remote)
#   review   creates <repo-path>/pr-<n> and `gh pr checkout`s the PR there,
#   lazygit  so Octo's use_local_fs and lazygit see the PR's files
# A reused pr-<n> worktree is fast-forwarded to the PR's latest push first.
# pr-worktree-prune.sh removes pr-<n> worktrees once their PRs are closed.

set -eu

if [ $# -ne 4 ]; then
  echo "usage: ${0##*/} <repo-path> <owner/repo> <pr-number> <octo|review|lazygit>" >&2
  exit 2
fi

repo_path=$1
repo=$2
pr=$3
action=$4

warn() {
  echo "${0##*/}: $*" >&2
  # gh-dash clears the screen on return; leave the message visible.
  printf 'Press enter to continue...' >&2
  read -r _
}

die() {
  warn "$@"
  exit 1
}

case $action in
octo | review | lazygit) ;;
*) die "unknown action: $action" ;;
esac

[ -d "$repo_path/.git" ] ||
  die "no local clone of $repo at $repo_path (clone it there, or map it in repoPaths in config.yml)"

worktrees() {
  git -C "$repo_path" worktree list --porcelain
}

# Fork PRs get a local branch named after the fork's branch, which can
# collide with ours (e.g. both "main"), so only match same-repo PRs by branch.
pr_info=$(gh pr view "$pr" -R "$repo" --json headRefName,isCrossRepository \
  -q '[.headRefName, .isCrossRepository] | @tsv') ||
  die "couldn't look up $repo#$pr"
branch=$(printf '%s' "$pr_info" | cut -f1)
cross=$(printf '%s' "$pr_info" | cut -f2)

wt=
if [ "$cross" = false ]; then
  wt=$(worktrees | awk -v ref="branch refs/heads/$branch" '
    /^worktree / { path = substr($0, 10) }
    $0 == ref { print path; exit }')
fi
[ -z "$wt" ] && [ -d "$repo_path/pr-$pr" ] && wt="$repo_path/pr-$pr"

if [ -z "$wt" ] && [ "$action" = octo ]; then
  wt=$(worktrees | awk '
    /^worktree / { path = substr($0, 10) }
    /^bare$/ { path = "" }
    /^$/ && path != "" { print path; exit }
    END { if (path != "") print path }' | head -n 1)
fi

if [ -z "$wt" ]; then
  wt="$repo_path/pr-$pr"
  git -C "$repo_path" worktree add --detach "$wt" ||
    die "couldn't create worktree $wt"
  (cd "$wt" && gh pr checkout "$pr") ||
    die "couldn't check out $repo#$pr in $wt"
elif [ "${wt##*/}" = "pr-$pr" ]; then
  # Pick up pushes made since the worktree was created. Without --force,
  # gh pr checkout only fast-forwards, so local edits and commits survive;
  # after a force-push or on conflict it fails and we open the stale copy.
  (cd "$wt" && gh pr checkout "$pr") ||
    warn "couldn't update $wt to the latest $repo#$pr; opening it as-is"
fi

cd "$wt"
case $action in
octo) exec nvim -c "silent Octo pr edit $pr" ;;
review) exec nvim -c "silent Octo review start" ;;
lazygit) exec lazygit ;;
esac
