#!/bin/sh
# Run shellcheck against staged shell scripts (.sh, dialect from the shebang)
# and zsh files (.zsh, linted as bash since shellcheck has no zsh dialect; this
# still catches quoting, word-splitting, and unset-variable classes of bugs).
# CI and pre-push.d/10-lint.sh only run `zsh -n` on .zsh, so this is stricter.

command -v shellcheck >/dev/null 2>&1 || exit 0

files=$(git diff --cached --name-only --diff-filter=ACM | grep -E '\.(sh|zsh)$')

[ -z "$files" ] && exit 0

# Lint what's staged, not the working tree: export the staged versions, plus
# every .shellcheckrc so per-directory settings still apply, to a scratch tree.
staged=$(mktemp -d)
trap 'rm -rf "$staged"' EXIT
{
  echo "$files"
  git ls-files | grep -E '(^|/)\.shellcheckrc$'
} | git checkout-index --stdin --prefix="$staged/" || exit 1

cd "$staged" || exit 1

failed=0
while IFS= read -r f; do
  [ -f "$f" ] || continue
  case $f in
  # Let the shebang pick the dialect, as CI does: forcing one hides SC2148
  # (missing shebang) and lints sh scripts against bash rules.
  *.sh) shellcheck --exclude=SC1090,SC1091 "$f" || failed=1 ;;
  *.zsh) shellcheck --shell=bash --exclude=SC1090,SC1091 "$f" || failed=1 ;;
  esac
done <<EOF_FILES
$files
EOF_FILES

[ "$failed" -eq 0 ] && exit 0

echo "pre-commit: shellcheck reported issues above. Fix them or commit with --no-verify to bypass." >&2
exit 1
