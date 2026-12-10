autoload -Uz compinit

# Completions installed under ~/.local (CMAKE_INSTALL_PREFIX) land here.
[[ -d $XDG_DATA_HOME/zsh/site-functions ]] && fpath=("$XDG_DATA_HOME/zsh/site-functions" "${fpath[@]}")

# Full compinit (with compaudit) only if the dump is missing or older than 24h;
# otherwise -C skips the audit, which is the bulk of startup cost.
_zsh_compinit() {
  zmodload zsh/datetime
  zmodload -F zsh/stat b:zstat
  local zcompdump="$ZSH_CACHE/zcompdump"
  local -a mtime
  if zstat -A mtime +mtime -- "$zcompdump" 2>/dev/null && (( EPOCHSECONDS - mtime[1] < 86400 )); then
    compinit -C -d "$zcompdump"
  else
    compinit -d "$zcompdump"
    # Compile the dump into .zwc for faster loading next time
    zcompile "$zcompdump" 2>/dev/null
  fi
}
_zsh_compinit
unset -f _zsh_compinit

zstyle ':completion:*' menu select                     # arrow-key driven menu
# shellcheck disable=SC2296 # zsh (s) flag: split on :
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}" # colored completion lists
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*' # case-insensitive + partial
zstyle ':completion:*' completer _expand _complete _match _correct _approximate
zstyle ':completion:*' expand prefix suffix
zstyle ':completion:*' squeeze-slashes true            # cd /u/lo/b<tab> → /usr/local/bin
zstyle ':completion:*' special-dirs false              # don't show . or .. in completion
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'
zstyle ':completion:*:corrections' format '%F{magenta}-- %d (errors: %e) --%f'
zstyle ':completion:*:warnings' format '%F{red}-- no matches --%f'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' verbose true

# Show dots while completing (feels snappier)
zstyle ':completion:*' show-completer true
zstyle ':completion:*:approximate:*' max-errors 1 numeric

# Better process listing (kill, pgrep, etc.)
# `command` bypasses the ps→procs alias, since completion evals this string.
# BSD ps (macOS) has no --forest; GNU ps gets the process tree.
if [[ $OSTYPE == linux* ]]; then
  zstyle ':completion:*:processes' command 'command ps -A -ww -o pid,user,args --forest'
else
  zstyle ':completion:*:processes' command 'command ps -A -ww -o pid,user,command'
fi
zstyle ':completion:*:*:kill:*' menu yes select
zstyle ':completion:*:kill:*' force-list always
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'

# Cache expensive completions (e.g. brew, nix, apt)
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$ZSH_CACHE/completion"

# Don’t complete already-typed words twice
zstyle ':completion:*:(commands|builtins|aliases)' ignored-patterns '_*'
