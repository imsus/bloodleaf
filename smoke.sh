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
expect 1 check "$dir/site"
mkdir "$dir/site/templates" "$dir/site/static"
echo '<h1>{{ page.title }}</h1>{{ page.content }}' >"$dir/site/templates/page.html"
echo 'a{}' >"$dir/site/static/a.css"
printf '+++\ntitle = "Old"\n+++\n' >"$dir/site/content/old.md"
chmod 600 "$dir/site/static/a.css"
expect 0 check "$dir/site"
[ ! -e "$dir/site/public" ] || { echo "check wrote something"; exit 1; }

# On a real disk: the swap, file modes, and files that go away.
umask 022
expect 0 build "$dir/site"
[ -f "$dir/site/public/old/index.html" ]
rm "$dir/site/content/old.md"
expect 0 build "$dir/site"
[ "$(cd "$dir/site/public" && find . -type f | sort | tr '\n' ' ')" = "./.bloodleaf ./a.css ./index.html " ] || { echo "wrong files"; find "$dir/site/public"; exit 1; }
[ -z "$(find "$dir/site/public" -type f ! -perm 644)" ] || { echo "files must be 0644"; ls -lR "$dir/site/public"; exit 1; }
[ "$(ls -A "$dir/site" | tr '\n' ' ')" = "content public site.toml static templates " ] || { echo "something was left behind"; ls -A "$dir/site"; exit 1; }
cp -R "$dir/site/public" "$dir/before"
echo '{{ page.titel }}' >"$dir/site/templates/page.html"
expect 1 build "$dir/site"
diff -r "$dir/before" "$dir/site/public"
echo '{{ page.title }}' >"$dir/site/templates/page.html"
echo mine >"$dir/site/public/CNAME"
expect 1 build "$dir/site"
grep -q output-foreign "$dir/err"
[ "$(cat "$dir/site/public/CNAME")" = mine ]

# A new site builds, and is never made over something else.
expect 0 new "$dir/fresh"
expect 0 build "$dir/fresh"
[ -f "$dir/fresh/public/blog/hello/index.html" ]
[ -z "$(find "$dir/fresh" -type f ! -perm 644)" ] || { echo "files must be 0644"; ls -lR "$dir/fresh"; exit 1; }
expect 1 new "$dir/fresh"
expect 2 new
expect 0 new "$dir/a \"b\" \\ c"
expect 0 build "$dir/a \"b\" \\ c"
grep -qF '<title>A &quot;b&quot; \ c</title>' "$dir/a \"b\" \\ c/public/index.html"
echo "smoke test passed"
