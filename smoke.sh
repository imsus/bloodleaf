#!/bin/sh
# Checks what only the built binary can show: exit status, output streams and version.
# Usage: sh smoke.sh ./bloodleaf
set -eu
bin=$1
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT

expect() { # expect STATUS ARGS...
  want=$1; shift
  got=0
  "$bin" "$@" >"$dir/out" 2>"$dir/err" || got=$?
  [ "$got" = "$want" ] || { echo "bloodleaf $*: exit $got, expected $want"; cat "$dir/out" "$dir/err"; exit 1; }
}

mkdir "$dir/site"
expect 0 --help
expect 0 --version
grep -qF "$(sed -n 's/^ *version: "\(.*\)"$/\1/p' package.blood)" "$dir/out" || { echo "version differs from package.blood"; exit 1; }
expect 2 check --nope
expect 2 nope
expect 1 check "$dir/site"
[ ! -s "$dir/out" ] || { echo "text problems belong on stderr"; exit 1; }
expect 1 check "$dir/site" --json
grep -q '"code":"config-missing"' "$dir/out"
mkdir "$dir/site/content"
echo 'title = "S"' >"$dir/site/site.toml"
printf '+++\ntitle = "Home"\n+++\nHi\n' >"$dir/site/content/index.md"
expect 0 check "$dir/site"
echo "smoke test passed"
