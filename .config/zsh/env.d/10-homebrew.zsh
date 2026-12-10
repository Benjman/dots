if [[ $OSTYPE == darwin* ]]; then
  if (( ! ${+HOMEBREW_PREFIX} )); then
    if [[ -x /opt/homebrew/bin/brew ]]; then
      eval "$(/opt/homebrew/bin/brew shellenv)"
    elif [[ -x /usr/local/bin/brew ]]; then
      eval "$(/usr/local/bin/brew shellenv)"
    fi
  fi
  # In nested login shells HOMEBREW_PREFIX is inherited, but path_helper has
  # moved /etc/paths (/usr/bin etc.) back in front of it. Re-prepend; with
  # path deduped this just moves the existing entries forward.
  [[ -n $HOMEBREW_PREFIX ]] && path=("$HOMEBREW_PREFIX/bin" "$HOMEBREW_PREFIX/sbin" "${path[@]}")
fi
