#!/bin/sh
# Remove pr-<n> worktrees (made by pr-worktree.sh) whose PRs are closed or
# merged, along with the local branch `gh pr checkout` made for each.
#
# Usage: pr-worktree-prune.sh [repos-dir]   (default: $XDG_DATA_HOME/repos)
#
# Lists what it would remove and asks first. Worktrees with uncommitted
# changes are skipped, and a branch is kept if it has commits its upstream
# doesn't (or has no upstream to compare against).

set -eu

repos=${1:-${XDG_DATA_HOME:-$HOME/.local/share}/repos}
candidates=$(mktemp)
trap 'rm -f "$candidates"' EXIT

for repo_path in "$repos"/*/; do
  repo_path=${repo_path%/}
  [ -d "$repo_path/.git" ] || continue

  git -C "$repo_path" worktree list --porcelain | awk '
    /^worktree / { path = substr($0, 10); branch = "" }
    /^branch refs\/heads\// { branch = substr($0, 19) }
    /^$/ { if (path ~ /\/pr-[0-9]+$/) print path "\t" branch; path = "" }
    END { if (path ~ /\/pr-[0-9]+$/) print path "\t" branch }' |
    while IFS="$(printf '\t')" read -r wt branch; do
      [ -d "$wt" ] || continue
      pr=${wt##*/pr-}
      # gh resolves the GitHub repo from the worktree's remotes.
      if ! state=$(cd "$wt" && gh pr view "$pr" --json state -q .state 2>/dev/null); then
        echo "skip $wt: couldn't look up PR #$pr" >&2
        continue
      fi
      [ "$state" = OPEN ] && continue
      if [ -n "$(git -C "$wt" status --porcelain)" ]; then
        echo "skip $wt: PR #$pr is $state but has uncommitted changes" >&2
        continue
      fi
      printf '%s\t%s\t%s\t%s\n' "$repo_path" "$wt" "$branch" "$state" >>"$candidates"
    done
done

if [ ! -s "$candidates" ]; then
  echo "No closed or merged PR worktrees under $repos."
  exit 0
fi

echo "PR worktrees to remove:"
while IFS="$(printf '\t')" read -r _ wt branch state; do
  echo "  $wt ($state${branch:+, branch $branch})"
done <"$candidates"
printf 'Remove them? [y/N] '
read -r answer
case $answer in
[yY]*) ;;
*) exit 0 ;;
esac

while IFS="$(printf '\t')" read -r repo_path wt branch _; do
  git -C "$repo_path" worktree remove "$wt" || continue
  [ -n "$branch" ] || continue
  # Squash/rebase merges leave the branch "unmerged" as far as git can tell,
  # so judge it by its upstream: delete only if it has nothing unpushed.
  if ahead=$(git -C "$repo_path" rev-list --count "$branch@{upstream}..$branch" 2>/dev/null) &&
    [ "$ahead" -eq 0 ]; then
    git -C "$repo_path" branch -D "$branch"
  else
    echo "kept branch $branch: unpushed commits or no upstream" >&2
  fi
done <"$candidates"
