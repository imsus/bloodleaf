#!/bin/sh
# Checks what only the built binary can show: exit status, output streams and version.
# Usage: sh scripts/smoke.sh ./bloodleaf
set -eu
bin=$1
dir=$(mktemp -d)
server=
trap '[ -z "$server" ] || kill "$server" 2>/dev/null; rm -rf "$dir"' EXIT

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

# The dev server: a real socket, real changes, a busy port and Ctrl-C.
until_has() { # until_has PATH TEXT: at most 10 seconds
  i=0
  until curl -s --max-time 2 "http://127.0.0.1:$port$1" | grep -qF "$2"; do
    i=$((i + 1))
    [ "$i" -lt 100 ] || { echo "$1 never had: $2"; cat "$dir/log"; exit 1; }
    sleep 0.1
  done
}
start() { # start ARGS...: port 0 takes a free one
  "$bin" "$@" --port 0 2>"$dir/log" &
  server=$!
  i=0
  until port=$(sed -n 's|^Serving http://127.0.0.1:\([0-9]*\)/.*|\1|p' "$dir/log") && [ -n "$port" ]; do
    i=$((i + 1))
    [ "$i" -lt 100 ] || { echo "no server"; cat "$dir/log"; exit 1; }
    sleep 0.1
  done
}
stop() { # stop SIGNAL
  got=0
  kill "-$1" "$server"
  wait "$server" || got=$?
  server=
  [ "$got" = 0 ] || { echo "exit $got after $1"; cat "$dir/log"; exit 1; }
}
rm -rf "$dir/fresh/public"
start dev "$dir/fresh"
until_has / "This is your new site"
until_has /style.css "color-scheme"
expect 1 dev "$dir/fresh" --port "$port"
grep -q "port $port is in use" "$dir/err"
printf '+++\ntitle = "Changed"\n+++\n' >"$dir/fresh/content/index.md"
until_has / ">Changed</span></h1>"
printf '+++\ntitle = \n+++\n' >"$dir/fresh/content/index.md"
until_has / 'role="alert"'
until_has / ">Changed</span></h1>"
printf '+++\ntitle = "Fixed"\n+++\n' >"$dir/fresh/content/index.md"
until_has / ">Fixed</span></h1>"
# The editor: the secret is in a page that somebody opened, and only the title changes.
key=$(curl -s -H "Sec-Fetch-Dest: document" "http://127.0.0.1:$port/" | sed -n 's/.*KEY = "\([0-9]*\)".*/\1/p')
edit() { # edit KEY: prints the status
  curl -s -o /dev/null -w '%{http_code}' -H "X-Bloodleaf: $1" -H "Origin: http://127.0.0.1:$port" \
    -d '{"part":"index.md title","was":"Fixed","text":"Edited"}' "http://127.0.0.1:$port/__bloodleaf/edit"
}
[ -n "$key" ] && [ "$(edit no)" = 403 ] && [ "$(edit "$key")" = 200 ] || { echo "the editor doesn't work"; exit 1; }
until_has / ">Edited</span></h1>"
printf '+++\ntitle = "Edited"\n+++\n' | cmp - "$dir/fresh/content/index.md"
printf '+++\ntitle = "Fixed"\n+++\n' >"$dir/fresh/content/index.md"
[ ! -e "$dir/fresh/public" ] || { echo "dev wrote to public"; exit 1; }
stop INT
expect 1 preview "$dir/fresh"
expect 0 build "$dir/fresh"
start preview "$dir/fresh"
until_has / "<h1>Fixed</h1>"
! curl -s "http://127.0.0.1:$port/" | grep -q location.reload || { echo "preview must not reload"; exit 1; }
stop TERM


# trace leads from a text to its line.
expect 0 trace /about/ --dir "$dir/fresh" --text "About"
grep -q 'content/about.md:2 ' "$dir/out"
expect 0 trace templates/page.html --dir "$dir/fresh" --json
expect 1 trace /nope/ --dir "$dir/fresh"
grep -q trace-no-page "$dir/err"

# diff reads Git by itself, so real git makes the repository: branches, packed files, a subfolder
# and a linked worktree.
if command -v git >/dev/null; then
  repo=$dir/repo
  g() { git -C "$repo" -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@" >/dev/null 2>&1; }
  expect 1 diff --dir "$dir/fresh"
  grep -q diff-no-git "$dir/err"
  mkdir "$repo"; g init -b main
  expect 0 new "$repo/docs"
  printf 'PNG\000\377' >"$repo/docs/static/a.png"
  g add -A; g commit -m one
  expect 0 diff --dir "$repo/docs"
  grep -q "same as in HEAD" "$dir/out"
  g gc
  g checkout -b work
  sed 's|<article>|<article><p>Updated</p>|' "$repo/docs/templates/post.html" >"$dir/t"; cp "$dir/t" "$repo/docs/templates/post.html"
  g commit -am two
  # What happens on main later isn't ours.
  g checkout main; printf '+++\ntitle = "Other"\n+++\n' >"$repo/docs/content/other.md"; g add -A; g commit -m three; g checkout work
  rm "$repo/docs/content/about.md"
  expect 0 diff main --dir "$repo/docs"
  grep -q "1 changed, 0 added, 1 removed" "$dir/out" || { cat "$dir/out"; exit 1; }
  grep -q "/about/ is gone, but 3 pages still link to it" "$dir/out"
  grep -q "^templates/post.html:" "$dir/out"
  grep -q "+ <p> Updated </p>" "$dir/out"
  expect 0 diff main --dir "$repo/docs" --json
  grep -q '"changed":1' "$dir/out"
  g worktree add "$dir/linked" main
  expect 0 diff work --dir "$dir/linked/docs"
  grep -q "/other/" "$dir/out"
  expect 1 diff nope --dir "$repo/docs"
  grep -q "no commit called .nope" "$dir/err"
  cp -R "$dir/fresh" "$repo/later"
  expect 1 diff main --dir "$repo/later"
  grep -q diff-no-site "$dir/err"
  printf '+++\ntitle = \n+++\n' >"$repo/docs/content/index.md"; g add -A; g commit -m broken
  expect 1 diff --dir "$repo/docs"
  grep -q "^HEAD:content/index.md:2:" "$dir/err" || { cat "$dir/err"; exit 1; }

  # Publishing from the editor: a real push, to a repository next to it. `preview` plays the website.
  work=$dir/publish
  w() { git -C "$work" "$@" >/dev/null 2>&1; }
  git init -q --bare -b main "$dir/host.git"; git clone -q "$dir/host.git" "$work" 2>/dev/null
  w config user.name t; w config user.email t@example.com; w config commit.gpgsign false; w config core.hooksPath "$dir/no-hooks"
  expect 0 new "$work/docs"
  w add -A; w commit -m one; w push origin HEAD:main; w branch --set-upstream-to=origin/main
  start dev "$work/docs"
  until_has / "This is your new site"
  key=$(curl -s -H "Sec-Fetch-Dest: document" "http://127.0.0.1:$port/" | sed -n 's/.*KEY = "\([0-9]*\)".*/\1/p')
  ask() { # ask TEXT: the answer goes to $dir/out, and the status is printed
    curl -s -o "$dir/out" -w '%{http_code}' -H "X-Bloodleaf: $key" -H "Origin: http://127.0.0.1:$port" --data-raw "$1" "http://127.0.0.1:$port/__bloodleaf/publish"
  }
  look() { ask look >/dev/null; sed 's/.*"key":"\([^"]*\)".*/\1/' "$dir/out"; }
  says() { grep -qF "$1" "$dir/out" || { echo "publish never said: $1"; cat "$dir/out"; exit 1; }; }
  old=$(look); says '"files":[]'
  printf '\n![A cat](/cat.png)\n' >>"$work/docs/content/about.md"; printf x >"$work/docs/static/cat.png"
  [ "$(ask "$old")" = 409 ] || { echo "published something that nobody saw"; exit 1; }
  # The picture is on this computer, and not in Git.
  new=$(look); says link-missing; says '"left_out":["static/cat.png"]'
  [ "$(ask "$new")" = 422 ] || { echo "published a site with a mistake"; exit 1; }
  w checkout docs/content/about.md; printf '\nWe moved.\n' >>"$work/docs/content/about.md"
  new=$(look); says "We moved."
  [ "$(ask "$new")" = 200 ] || { echo "not published"; cat "$dir/out"; exit 1; }
  [ "$(git -C "$dir/host.git" show --format=%s --name-only main | tr '\n' ' ')" = "Change content/about.md  docs/content/about.md " ] || { echo "something else was pushed"; exit 1; }
  # Somebody else was first. Nothing is forced, and there is no commit.
  git clone -q "$dir/host.git" "$dir/other"; git -C "$dir/other" -c user.name=o -c user.email=o@example.com -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -q --allow-empty -m other; git -C "$dir/other" push -q
  printf '\nAgain.\n' >>"$work/docs/content/about.md"
  [ "$(ask "$(look)")" = 409 ] || { echo "published over somebody else's work"; exit 1; }
  says "somebody else changed origin/main"
  [ "$(git -C "$work" log -1 --format=%s)" = "Change content/about.md" ] || { echo "a commit was left behind"; exit 1; }
  stop INT
fi


# The example is what people copy from.
cp -R "$(dirname "$0")/../examples/blog" "$dir/example"
expect 0 build "$dir/example"
grep -q '"headline":"Winter birds"' "$dir/example/public/blog/winter-birds/index.html"
[ ! -e "$dir/example/public/blog/spring-plans" ] || { echo "a draft was published"; exit 1; }

# So is the one in two languages. The guide shows what these two commands say about it.
cp -R "$(dirname "$0")/../examples/languages" "$dir/languages"
expect 0 check "$dir/languages"
grep -q '^Bahasa Indonesia: 4 of 5 pages translated$' "$dir/out" || { cat "$dir/out"; exit 1; }
grep -q '^  not yet: content/news/new-oven.md$' "$dir/out"
expect 0 build "$dir/languages"
grep -q '>17 Agustus 2026<' "$dir/languages/public/id/news/teras-kedua/index.html"
grep -q '<a href="/news/second-terrace/" lang="en"' "$dir/languages/public/id/news/teras-kedua/index.html"

# A new site also has its pages as Markdown.
grep -q '^# ' "$dir/fresh/public/about/index.md"
[ ! -e "$dir/fresh/public/index.md" ] || { echo "a page without text must have no copy"; exit 1; }

# In a folder of its host, links lead there, and preview serves it there.
sed 's|https://example.com|https://example.com/notes|' "$dir/example/site.toml" >"$dir/t"; cp "$dir/t" "$dir/example/site.toml"
expect 0 build "$dir/example"
grep -q '<loc>https://example.com/notes/blog/winter-birds/</loc>' "$dir/example/public/sitemap.xml"
! grep -q '404\|spring-plans' "$dir/example/public/sitemap.xml" || { echo "the sitemap lists too much"; exit 1; }
grep -q 'href="/notes/style.css?v=[0-9a-f]\{8\}"' "$dir/example/public/404.html"
grep -q 'href="https://example.com/notes/blog/"' "$dir/example/public/blog/index.html"
start preview "$dir/example"
curl -s "http://127.0.0.1:$port/notes/blog/" | grep -q 'href="/notes/blog/winter-birds/"'
[ "$(curl -s -o /dev/null -w '%{http_code}' "http://127.0.0.1:$port/blog/")" = 404 ] || { echo "preview must stay in its folder"; exit 1; }
stop INT

# A link to a file becomes an address, and one that leads nowhere stops the build.
grep -q 'href="/notes/blog/first-frost/"' "$dir/example/public/blog/winter-birds/index.html"
printf '\n[x](nope.md)\n' >>"$dir/example/content/about.md"
expect 1 build "$dir/example"
grep -q "content/about.md:.*nope.md. leads nowhere" "$dir/err"

echo "smoke test passed"
