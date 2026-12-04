#!/bin/sh
# Build the git fork, run the tests that cover its patches, and install it into
# ~/.local. Shared by post-merge.d/10-build-install.sh (rebuild after pulls)
# and the dots bootstrap (dots/post-checkout.d/30-git-fork.sh, first install).
#
# Usage: build-install.sh <worktree>
#   Exits non-zero on any failure, leaving the installed git as it was.
#
# Not in a <hook>.d/ dir, so dispatch.sh never runs it directly.

wt=${1:?usage: build-install.sh <worktree>}
prefix="$HOME/.local"
tests="t1415-worktree-refs.sh t0060-path-utils.sh t3903-stash.sh t1410-reflog.sh"
jobs=$(sysctl -n hw.ncpu 2>/dev/null || nproc 2>/dev/null || echo 4)
make_vars="prefix=$prefix NO_RUST=1"

say() { echo "git-fork: $*"; }
fail() {
  echo "git-fork: $*; installed git left unchanged" >&2
  exit 1
}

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
