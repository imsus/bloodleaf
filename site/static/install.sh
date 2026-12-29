#!/bin/sh
# Installs Bloodleaf on macOS or Linux, or updates it:
#
#   curl -fsSL https://imsus.github.io/bloodleaf/install.sh | sh
#
# BLOODLEAF_VERSION=0.9.0   installs that version, and not the newest
# BLOODLEAF_DIR=/some/bin   puts the program there, and not in ~/.local/bin
#
# It downloads one file from GitHub, compares it with the published checksum, and puts one program in that folder.
# It never asks for a password and changes no other files.
set -eu

releases=https://github.com/imsus/bloodleaf/releases

say() { printf '%s\n' "$*"; }
stop() { printf 'install.sh: %s\n' "$*" >&2; exit 1; }

find_target() {
  system=$(uname -s)
  machine=$(uname -m)
  # A terminal that runs under Rosetta says x86_64 on a Mac with Apple silicon.
  if [ "$system" = Darwin ] && [ "$(sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ]; then machine=arm64; fi
  case "$system-$machine" in
    Darwin-arm64) target=macos-arm64 ;;
    Linux-x86_64 | Linux-amd64) target=linux-x86_64 ;;
    Linux-aarch64 | Linux-arm64) target=linux-arm64 ;;
    *) stop "there is no Bloodleaf for $system on $machine yet. You can build it yourself: https://imsus.github.io/bloodleaf/start/" ;;
  esac
}

find_version() {
  version=${BLOODLEAF_VERSION:-}
  version=${version#v}
  if [ -z "$version" ]; then
    # This address leads to the newest release, such as .../releases/tag/v0.9.0
    newest=$(curl -fsSL -o /dev/null -w '%{url_effective}' "$releases/latest") || stop "can't reach GitHub to find the newest version"
    version=${newest##*/v}
  fi
  case "$version" in
    [0-9]*.[0-9]*.[0-9]*) ;;
    *) stop "\`$version\` isn't a version. Write it like 0.9.0" ;;
  esac
}

checksum() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d ' ' -f 1
}

# Everything is in here, so that half a download of this script does nothing.
main() {
  command -v curl >/dev/null 2>&1 || stop "this needs curl"
  find_target
  find_version
  folder=${BLOODLEAF_DIR:-$HOME/.local/bin}
  name=bloodleaf-$version-$target

  work=$(mktemp -d)
  trap 'rm -rf "$work"' EXIT
  trap 'exit 1' HUP INT TERM

  say "Downloading Bloodleaf $version for $target"
  curl -fsSL -o "$work/$name.tar.gz" "$releases/download/v$version/$name.tar.gz" || stop "can't download $name.tar.gz. Is $version a version on $releases?"
  curl -fsSL -o "$work/sums" "$releases/download/v$version/SHA256SUMS.txt" || stop "can't download the checksums"
  expected=$(awk -v file="$name.tar.gz" '$2 == file || $2 == "*" file { print $1 }' "$work/sums")
  [ -n "$expected" ] || stop "there is no checksum for $name.tar.gz"
  [ "$(checksum "$work/$name.tar.gz")" = "$expected" ] || stop "the download doesn't match its checksum, so nothing is installed. Try again"

  tar -xzf "$work/$name.tar.gz" -C "$work"
  "$work/$name/bloodleaf" --version >/dev/null || stop "this system can't run it. On Linux, it needs glibc 2.34 or newer"

  mkdir -p "$folder" 2>/dev/null || stop "can't make the folder $folder. Name another one with BLOODLEAF_DIR"
  # Beside the old program first, so that there is never half a program under its name.
  new=$folder/.bloodleaf-new-$$
  cp "$work/$name/bloodleaf" "$new" 2>/dev/null || stop "can't write to $folder. Name another one with BLOODLEAF_DIR"
  chmod 755 "$new"
  mv -f "$new" "$folder/bloodleaf"
  say "Installed $folder/bloodleaf"

  # What a terminal would start now: this one, another one, or nothing.
  found=$(command -v bloodleaf || true)
  if [ -z "$found" ]; then
    say ""
    say "Your terminal doesn't look in $folder yet. Add this line to ~/.zshrc or ~/.bashrc, then open a new terminal:"
    say "  export PATH=\"$folder:\$PATH\""
  elif [ "$found" != "$folder/bloodleaf" ]; then
    say ""
    say "Note: your terminal still starts another Bloodleaf, $found. Remove that one to use this one."
  else
    say "Start with: bloodleaf new my-site"
  fi
}

main
