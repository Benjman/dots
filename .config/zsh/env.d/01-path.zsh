# User bin dirs ahead of the system ones path_helper set up. Later env.d
# fragments (Homebrew, toolchains) prepend in front of these.
#
# Each loop prepends, so entries are listed lowest priority first. Plain -d
# tests rather than (N-/) qualifiers, which shellcheck can't parse.
for d in "$XDG_DATA_HOME/npm/bin" "$GOPATH/bin" "$CARGO_HOME/bin"; do
  [[ -d $d ]] && path=("$d" "${path[@]}")
done
for d in "$XDG_DATA_HOME"/gem/ruby/*(N-/); do
  [[ -d $d/bin ]] && path=("$d/bin" "${path[@]}")
done
for d in /usr/local/sbin /usr/local/bin "$HOME/.local/bin"; do
  [[ -d $d ]] && path=("$d" "${path[@]}")
done
unset -v d
