#!/bin/sh
# Repo-wide lint, shared by CI (.github/workflows/lint.yml) and the pre-push
# hook (pre-push.d/10-lint.sh) so the two can't drift apart.
#
# Usage: <file list> | lint.sh [--strict]
#   Reads newline-separated repo-relative paths on stdin and lints them from
#   the current directory, which must be the root of a checkout (or export) of
#   the tree. --strict fails when a linter isn't installed; without it, that
#   check is skipped with a warning.
#
# Not in a <hook>.d/ dir, so dispatch.sh never runs it directly.

strict=0
[ "$1" = --strict ] && strict=1

files=$(cat)
status=0

# Usage: have <tool>. True if installed; otherwise warns, or fails under --strict.
have() {
  command -v "$1" >/dev/null 2>&1 && return 0
  if [ "$strict" -eq 1 ]; then
    echo "lint: $1 not installed" >&2
    status=1
  else
    echo "lint: $1 not installed, skipping its check" >&2
  fi
  return 1
}

# Usage: matching <case pattern>. Prints the listed files that exist and match.
matching() {
  printf '%s\n' "$files" | while IFS= read -r f; do
    # shellcheck disable=SC2254 # the pattern is meant to glob
    case $f in $1) [ -f "$f" ] && printf '%s\n' "$f" ;; esac
  done
}

# Reads paths on stdin and runs "$@" <path> on each; returns 1 if any failed.
each() {
  rc=0
  while IFS= read -r f; do
    "$@" "$f" || rc=1
  done
  return $rc
}

# .sh: the shebang picks the dialect (.shellcheckrc files can set a default).
if have shellcheck; then
  matching '*.sh' | each shellcheck --exclude=SC1090,SC1091 || status=1
fi

# .zsh: shellcheck has no zsh dialect, so syntax-check with zsh itself.
if have zsh; then
  matching '*.zsh' | each zsh -n || status=1
fi

if have stylua; then
  lua=$(matching '.config/nvim/*.lua')
  if [ -n "$lua" ]; then
    # shellcheck disable=SC2086 # one path per word; repo paths have no spaces
    stylua --check --config-path .config/nvim/stylua.toml $lua || status=1
  fi
fi

# Strict .json only; .jsonc allows comments.
if have jq; then
  matching '*.json' | each jq empty || status=1
fi

exit $status
