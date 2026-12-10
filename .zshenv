: ${XDG_CACHE_HOME:=$HOME/.cache}
: ${XDG_CONFIG_HOME:=$HOME/.config}
: ${XDG_DATA_HOME:=$HOME/.local/share}
: ${XDG_STATE_HOME:=$HOME/.local/state}
: ${XDG_RUNTIME_DIR:=/run/user/$UID}

if [[ ! -d $XDG_RUNTIME_DIR || ! -w $XDG_RUNTIME_DIR ]]; then
  () {
    local dir
    if [[ $OSTYPE == darwin* ]]; then
      if [[ $TMPDIR == /var/folders/* && -d $TMPDIR ]]; then
        dir=$TMPDIR
      else
        dir=$(getconf DARWIN_USER_TEMP_DIR 2>/dev/null)
      fi
    fi
    if [[ -n $dir && -d $dir ]]; then
      XDG_RUNTIME_DIR=${dir%/}
    else
      XDG_RUNTIME_DIR=$XDG_CACHE_HOME/zsh-runtime
      mkdir -pm 700 $XDG_RUNTIME_DIR
    fi
  }
fi

export XDG_CACHE_HOME XDG_CONFIG_HOME XDG_DATA_HOME XDG_STATE_HOME XDG_RUNTIME_DIR

typeset -gx ZDOTDIR=$XDG_CONFIG_HOME/zsh
typeset -gx ZSH_CACHE=$XDG_CACHE_HOME/zsh
typeset -gx ZSH_STATE=$XDG_STATE_HOME/zsh

# Dedupe in every shell, not just login ones, so rc.d additions don't pile up
# in nested shells. -T (re-tying) is needed for -U to also apply to
# assignments through the scalar, e.g. `export PATH=$PATH:...`.
typeset -TU PATH path
typeset -TU FPATH fpath

# Make the XDG relocations visible to shells that never went through a login
# (cron, GUI-launched tools), but only once per environment: re-running it in
# child shells would clobber anything the parent exported or overrode.
if [[ -z $_ZSH_EXPORTS_LOADED ]]; then
  . "$ZDOTDIR/env.d/20-exports.zsh"
  export _ZSH_EXPORTS_LOADED=1
fi
