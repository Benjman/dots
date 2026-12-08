#!/bin/sh
# Install the Hyprland cursor theme (HYPRCURSOR_THEME in hypr/hyprland/env.lua)
# into $XDG_DATA_HOME/icons from a pinned, checksummed upstream release instead
# of vendoring its ~60 binary files in this repo. Linux only, since that's
# where Hyprland runs. Symlinked into post-merge.d and post-rewrite.d so a pull
# that moves HEAD (including the one that untracked the old copy) reinstalls it.
#
# A no-op once the pinned version is installed; bump version and sha256
# together to update. Never fails the checkout: on error it says why and
# exits 0.

[ "$(uname -s)" = Linux ] || exit 0

: "${XDG_DATA_HOME:=$HOME/.local/share}"

theme=Bibata-Modern-Ice
version=1.0
sha256=dedb46e879ebf533edbc88886d0aec4a876ee62655e18eb6c5a2af42691d2cf8
url="https://github.com/LOSEARDES77/Bibata-Cursor-hyprcursor/releases/download/$version/hypr_$theme.tar.gz"

dest="$XDG_DATA_HOME/icons/$theme"
stamp="$dest/.dots-version"

[ -f "$dest/manifest.hl" ] && [ "$(cat "$stamp" 2>/dev/null)" = "$version" ] && exit 0

fail() {
  echo "cursors: $*; re-run 'dots checkout' to retry" >&2
  exit 0
}

tmp=$(mktemp -d) || fail "mktemp failed"
trap 'rm -rf "$tmp"' EXIT

echo "cursors: installing $theme $version..."
if command -v curl >/dev/null 2>&1; then
  curl -fsSL -o "$tmp/theme.tar.gz" "$url" || fail "download failed"
elif command -v wget >/dev/null 2>&1; then
  wget -q -O "$tmp/theme.tar.gz" "$url" || fail "download failed"
else
  fail "neither curl nor wget is installed"
fi

if command -v sha256sum >/dev/null 2>&1; then
  actual=$(sha256sum "$tmp/theme.tar.gz" | cut -d' ' -f1)
else
  actual=$(shasum -a 256 "$tmp/theme.tar.gz" | cut -d' ' -f1)
fi
[ "$actual" = "$sha256" ] || fail "checksum mismatch for $url (got $actual)"

mkdir "$tmp/theme" || fail "mkdir failed"
tar xzf "$tmp/theme.tar.gz" -C "$tmp/theme" || fail "extract failed"
[ -f "$tmp/theme/manifest.hl" ] || fail "archive has no manifest.hl"
echo "$version" >"$tmp/theme/.dots-version"

# Swap in the new copy whole, so a failure never leaves a half-written theme
mkdir -p "${dest%/*}" || fail "mkdir failed"
rm -rf "$dest.old"
[ -e "$dest" ] && { mv "$dest" "$dest.old" || fail "could not move old theme aside"; }
mv "$tmp/theme" "$dest" || { [ -e "$dest.old" ] && mv "$dest.old" "$dest"; fail "install failed"; }
rm -rf "$dest.old"
exit 0
