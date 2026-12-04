#!/bin/sh
# Rebuild and install the git fork into ~/.local when master moves. The patches
# live directly on master (tracking origin, the fork), with upstream as a
# second remote. Symlinked into post-rewrite.d so both ways master moves are
# covered (pull.rebase=true):
#   git pull                    fast-forward from origin -> post-merge
#   git pull upstream master    rebases the patches      -> post-rewrite rebase
# Neither hook fires when nothing changed, so up-to-date pulls don't rebuild.
# Any failure leaves the installed git as it was.

# post-rewrite also fires for `commit --amend`; only rebuild after a rebase.
# (post-merge's $1 is the squash flag, 0 or 1, so it never matches.)
[ "$1" = amend ] && exit 0

[ "$(git rev-parse --abbrev-ref HEAD)" = master ] || exit 0

# Keep git's hook env vars from leaking into the build's own git calls
# shellcheck disable=SC2046
unset $(git rev-parse --local-env-vars)

# The pull/rebase itself succeeded, so don't report the hook as failed
"$(dirname "$(realpath "$0")")/../build-install.sh" "$PWD" || exit 0
