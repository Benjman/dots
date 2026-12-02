#!/bin/sh
# Run the same lint as CI against each commit being pushed, so a push that
# would fail the Lint workflow is caught locally first.
#
# Lints an export of the pushed commit, not the working tree: the $HOME
# worktree is sparse (no .github/ etc.) and may have uncommitted changes.

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

lint_rel=.config/git/hooks/dots/lint.sh
# Absolute, since the lint runs after a cd into the export.
fallback_lint=$(cd "$(dirname "$0")/.." && pwd)/lint.sh
seen=

while IFS=' ' read -r _ local_sha _ _; do
  # Branch deletion: nothing is being sent
  case $local_sha in *[!0]*) ;; *) continue ;; esac

  # Several refs can point at the same commit; lint it once.
  case " $seen " in *" $local_sha "*) continue ;; esac
  seen="$seen $local_sha"

  dir="$tmp/$local_sha"
  mkdir -p "$dir"
  git archive "$local_sha" | tar -x -C "$dir" || exit 1

  # Prefer the pushed commit's own lint.sh, as CI uses; fall back to this
  # hook's copy for commits that predate it.
  lint="$dir/$lint_rel"
  [ -f "$lint" ] || lint=$fallback_lint

  if ! git ls-tree -r --name-only "$local_sha" | (cd "$dir" && sh "$lint"); then
    echo "pre-push: lint failed for $(git rev-parse --short "$local_sha"); CI's Lint workflow would fail too." >&2
    echo "Fix the issues above, or push with --no-verify to bypass." >&2
    exit 1
  fi
done
