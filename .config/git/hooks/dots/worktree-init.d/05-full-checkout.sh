#!/bin/sh
# `git worktree add` copies the sparse-checkout of the worktree it runs from.
# From the bare dir that's $HOME's, which hides repo plumbing (.github,
# readme.md, ...). Linked worktrees are for working on the repo itself, so check
# out everything.
[ "$PWD" = "$HOME" ] && exit 0
git sparse-checkout disable
