HISTFILE="$ZSH_STATE/history"
HISTSIZE=10000
# shellcheck disable=SC2034 # zsh special parameter, read by the shell
SAVEHIST=10000

setopt EXTENDED_HISTORY       # save timestamp + duration per entry
setopt HIST_EXPIRE_DUPS_FIRST # when trimming, remove duplicates first
setopt HIST_FIND_NO_DUPS      # when searching history (↑ / Ctrl-R), skip duplicates
setopt HIST_IGNORE_ALL_DUPS   # never store duplicates at all
setopt HIST_IGNORE_SPACE      # don’t store commands starting with space
setopt HIST_REDUCE_BLANKS     # remove superfluous blanks before saving
setopt HIST_SAVE_NO_DUPS      # don’t write duplicates when saving
setopt HIST_VERIFY            # when using !! or !123, show the command before executing
setopt SHARE_HISTORY          # share history across all live zsh sessions

# Noisy commands not worth recalling. Each entry is a zsh pattern matched
# against the whole command line, so compound lines (`reset && ll`) are kept.
# The entries are joined with `|`: a literal multi-line string would bake the
# newlines and indentation into every alternative. `##` and `[^ ]` need
# EXTENDED_GLOB (03-options.zsh), which is on by the time the pattern is used.
_history_ignore() {
  local -a ignore=(
    .. ... .... .....
    '(|\\)rm *' # also keeps deletes out of ↑ reach
    bg
    'cd( *|)'
    clear
    'date( *|)'
    dflg
    'echo [$][A-Za-z_{}]##'
    exit
    fg
    jobs
    '(l|la|ll|ls)( *|)'
    lazydocker
    lazygit lg
    make
    '(man|where|which|whence|type|alias|tldr) [^ ]##'
    'open *'
    pwd
    reset
    scratch
    tmp
    top btop htop
    'docker ps'
    'git status'
    'git diff'
    'git diff --cached'
    'git log --oneline'
    'git log --graph --oneline'
  )
  # "${arr[*]}" joins on the first char of IFS in zsh and bash alike, which
  # keeps this parseable by shellcheck (unlike ${(j:|:)ignore} or `() {}`).
  local IFS='|'
  # shellcheck disable=SC2034 # zsh special parameter, read by the shell
  HISTORY_IGNORE="(${ignore[*]})"
}
_history_ignore
unset -f _history_ignore

# HISTORY_IGNORE alone only filters what is written to $HISTFILE. This hook
# also keeps those lines out of the live session's history, and drops typos by
# skipping any line whose command word isn't a known command. Leading env
# assignments (`FOO=1 cmd …`) are skipped to find the command word, so those
# lines are kept, but a bare assignment like `FOO=bar` is still dropped.
# Assignment values containing whitespace (`FOO="a b" cmd`) aren't handled.
zshaddhistory() {
  # GLOB_SUBST makes the unquoted $HISTORY_IGNORE below a pattern, as ${~…}
  # would, but in syntax shellcheck can parse.
  emulate -L zsh -o extendedglob -o globsubst
  local line=${1%%$'\n'}
  # shellcheck disable=SC2053 # matching against the pattern is the point
  [[ $line != $HISTORY_IGNORE ]] || return 1
  local rest=$line
  while [[ $rest == [[:alpha:]_][[:alnum:]_]#=[^[:space:]]#[[:space:]]##* ]]; do
    rest=${rest#*[[:space:]]}
    rest=${rest##[[:space:]]#}
  done
  local cmd=${rest%%[[:space:]]*}
  [[ $cmd != *=* ]] && whence -- "$cmd" >/dev/null
}
