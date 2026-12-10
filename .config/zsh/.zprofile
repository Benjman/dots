# Tracked fragments first, machine-local ones last so they can override.
for f in {"$ZDOTDIR"/env.d,"$ZSH_STATE"/env}/*.zsh(N); do
  . "$f"
done
unset -v f
