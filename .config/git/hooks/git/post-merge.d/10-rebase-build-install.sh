#!/bin/sh
# After pulling new commits into master, rebase the local patch branch onto it,
# run the tests that cover the patch, and install the result into ~/.local.
# post-merge only fires when a pull/merge actually moves HEAD, so an up-to-date
# pull doesn't trigger a rebuild. Any failure leaves the installed git as it was.

patch_branch=worktree-stash
prefix="$HOME/.local"
tests="t1415-worktree-refs.sh t0060-path-utils.sh t3903-stash.sh t1410-reflog.sh"

[ "$(git rev-parse --abbrev-ref HEAD)" = master ] || exit 0

# Keep git's hook env vars from leaking into the rebase and the build's own
# git calls
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

say() { echo "git-patch: $*"; }
fail() {
  echo "git-patch: $*; installed git left unchanged" >&2
  exit 0 # the pull itself succeeded, so don't report the hook as failed
}

wt=$(git worktree list --porcelain | awk -v ref="refs/heads/$patch_branch" '
  /^worktree / { path = substr($0, 10) }
  $0 == "branch " ref { print path; exit }')
[ -n "$wt" ] || fail "no worktree has $patch_branch checked out"

[ -z "$(git -C "$wt" status --porcelain --untracked-files=no)" ] ||
  fail "$wt has uncommitted changes, commit them and re-run the rebase by hand"

[ -n "$(git rev-list -1 "master..$patch_branch")" ] ||
  fail "$patch_branch has no commits on top of master"

say "rebasing $patch_branch onto master ($(git describe --always master))"
git -C "$wt" rebase --quiet master || {
  git -C "$wt" rebase --abort
  fail "rebase of $patch_branch hit conflicts and was aborted, resolve with 'git -C $wt rebase master'"
}

jobs=$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4)
make_vars="prefix=$prefix NO_RUST=1"

say "building $(git -C "$wt" describe --always) (installed: $("$prefix/bin/git" --version 2>/dev/null || echo none))"
# shellcheck disable=SC2086 # make_vars is a list of words
(cd "$wt" && make -j"$jobs" $make_vars >/dev/null) || fail "build failed"

say "running tests: $tests"
# shellcheck disable=SC2086 # tests is a list of words
(cd "$wt/t" && make -j"$jobs" T="$tests" >/dev/null 2>&1) ||
  fail "tests failed, see 'cd $wt/t && ./<script> -v -i'"

# shellcheck disable=SC2086
(cd "$wt" && make $make_vars install >/dev/null) || fail "install failed"
say "installed $("$prefix/bin/git" --version)"
