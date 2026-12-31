#!/bin/sh
# Writes the parts of the homepage that show what Bloodleaf does. It makes a small site, tries three edits on it with the
# real program, and takes the times from docs/BENCHMARK.md. check.sh compares:
#   sh scripts/homepage.sh site/templates/components
set -eu
cd "$(dirname "$0")/.."
bloodleaf=$PWD/bloodleaf
mkdir -p "$1"
out=$(cd "$1" && pwd)
times=$PWD/docs/BENCHMARK.md
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT

mkdir "$dir/content" "$dir/templates"
cd "$dir"
printf 'title = "Heron Café"\n\n[extra]\ncoffee = "€3"\n' >site.toml
printf '+++\ntitle = "Welcome"\n+++\n\nBreakfast by the pond, every day from eight.\n' >content/index.md
printf '+++\ntitle = "Menu"\n+++\n\nBread, soup and cake.\n' >content/menu.md
printf '+++\ntitle = "Visit us"\n+++\n\nBehind the old mill.\n' >content/visit.md
cat >templates/page.html <<'X'
<header>
  <a href="/">{{ site.title }}</a>
  <a href="/menu/">Menu</a>
  <a href="/visit/">Visit us</a>
</header>
<h1>{{ page.title }}</h1>
{{ page.content }}
<footer>Fresh coffee {{ site.extra.coffee }}</footer>
X
printf 'public/\n' >.gitignore

# The dates are fixed, so that the commit always has the same name.
export GIT_AUTHOR_DATE='2026-01-01T00:00:00Z' GIT_COMMITTER_DATE='2026-01-01T00:00:00Z' GIT_CONFIG_GLOBAL=/dev/null
g() { git -c user.name=t -c user.email=t@example.com -c commit.gpgsign=false -c core.hooksPath=/dev/null "$@"; }
g init -q -b main
g add -A
g commit -qm site
"$bloodleaf" build >/dev/null

html() { sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }
# The page as visitors see it, without links that would lead out of the example.
shown() { sed -E 's#<a href="[^"]*">([^<]*)</a>#<span>\1</span>#g; s#<(/?)header>#<\1div>#g; s#<h1>(.*)</h1>#<b>\1</b>#; s#<(/?)footer>#<\1small>#g' public/index.html; }

# What the program says, with the lines that matter in colour.
said() {
  html <said | sed -E \
    -e 's#^    - .*#<del>&</del>#; s#^    \+ .*#<ins>&</ins>#' \
    -e 's#^Look at these first$#<b>&</b>#; s#^  fix: .*#<ins>&</ins>#' \
    -e 's#/visit/ is gone#<mark>&</mark>#; s#there is no `titel`#<mark>&</mark>#'
}

# browser CLASS NOTE
browser() {
  echo "<div class=\"browser\"><p class=\"$1\">$2</p><div class=\"mini\">$(shown | sed 's#€4#<mark>€4</mark>#')</div></div>"
}

# edit NAME FILE FAILS NOTE COMMAND, with the edit already made
edit() {
  if "$bloodleaf" build >build.log 2>&1; then failed=no; else failed=yes; fi
  [ "$failed" = "$3" ] || { echo "homepage.sh: the build of \`$1\` went the other way" >&2; exit 1; }
  if [ "$5" = build ]; then cp build.log said; else "$bloodleaf" $5 >said; fi
  echo "<div class=\"panel try-$1\">"
  echo "<p class=\"file\">$2</p>"
  echo "<pre class=\"edit\"><code>$(g diff -U0 | sed -n '/^@@/,$p' | grep '^[-+]' | grep -v '^[-+][-+]\|^-$' | head -3 | html | sed -E 's#^-(.*)#<del>- \1</del>#; s#^\+(.*)#<ins>+ \1</ins>#')</code></pre>"
  echo "<pre class=\"said\" tabindex=\"0\" aria-label=\"What Bloodleaf says\"><code><span class=\"typed\">bloodleaf $5</span>"
  said
  echo "</code></pre>"
  browser "$([ "$3" = yes ] && echo old || echo new)" "$4"
  echo "</div>"
  g checkout -q .
  "$bloodleaf" build >/dev/null
}

{
  echo "{{-- Made by homepage.sh with the real program. Change that, and not this file. --}}"
  echo "@verbatim"
  cat <<'X'
<fieldset class="try">
<legend>Break this site</legend>
<p>A café has a small site. Make an edit, and see what happens.</p>
<div class="window">
<div class="choices">
<label><input type="radio" name="try" value="typo" checked>Make a typo</label>
<label><input type="radio" name="try" value="gone">Delete a page</label>
<label><input type="radio" name="try" value="price">Raise a price</label>
</div>
<div class="panels">
X
  old='The build stopped. Visitors <strong>still see the old page</strong>.'
  sed 's/page\.title/page.titel/' templates/page.html >t && mv t templates/page.html
  edit typo templates/page.html yes "$old" build
  rm content/visit.md
  edit gone "content/visit.md, deleted" yes 'Not published yet. Visitors <strong>still see the old page</strong>.' "diff main"
  sed 's/€3/€4/' site.toml >t && mv t site.toml
  edit price site.toml no 'After you publish, visitors <strong>see the new price</strong>.' "diff main"
  printf '</div>\n</div>\n</fieldset>\n@endverbatim\n'
} >"$out/demo.html"

{
  echo "{{-- Made by homepage.sh. Change that, and not this file. --}}"
  echo "@verbatim"
  echo "<div class=\"window\"><p class=\"file\">templates/page.html</p>"
  echo "<pre class=\"edit\" tabindex=\"0\" aria-label=\"templates/page.html\"><code>$(html <templates/page.html | sed -E 's#\{\{[^}]*\}\}#<b>&</b>#g')</code></pre>"
  browser made "The page it makes"
  echo "</div>"
  echo "@endverbatim"
} >"$out/template.html"

# The editor in `dev`: the page, the Markdown of its text, and what is in the file after saving.
step() { # NAME NOTE FILE
  echo "<div class=\"panel try-$1\">"
  echo "<div class=\"browser\"><p>$2</p><div class=\"mini\">$(cat)</div></div>"
  echo "<p class=\"file\">content/index.md</p>"
  echo "<pre class=\"edit\"><code>$3</code></pre>"
  echo "</div>"
}
text='Breakfast by the pond, every day from'
line=$(grep -n "$text" content/index.md | cut -d: -f1)
{
  echo "{{-- Made by homepage.sh with the real program. Change that, and not this file. --}}"
  echo "@verbatim"
  cat <<'X'
<fieldset class="try write">
<legend>Change this page</legend>
<p>The café opens an hour earlier. This is how you change it.</p>
<div class="window">
<div class="choices">
<label><input type="radio" name="write" value="look" id="write-look">Your page</label>
<label><input type="radio" name="write" value="click" id="write-click" checked>Click on a text</label>
<label><input type="radio" name="write" value="save" id="write-save">Save it</label>
</div>
<div class="panels">
X
  before=$(shown)
  echo "$before" | sed "s#<p>\\(.*\\)</p>#<p class=\"can\"><label for=\"write-click\">\\1</label></p>#" |
    step look 'A dashed line shows what you can change.' "$text eight."
  { echo "$before"; echo "<span class=\"editor\"><code><span>$line</span>$text seven.</code><em>content/index.md <label for=\"write-save\">Save</label></em></span>"; } |
    step click 'Its Markdown opens on the page itself.' "$text eight."
  sed 's/eight/seven/' content/index.md >t && mv t content/index.md
  "$bloodleaf" build >/dev/null
  shown | sed 's#seven#<mark>seven</mark>#' |
    step save 'You see it at once, and it is in your file.' "$(g diff -U0 | grep '^[-+][^-+]' | sed -E 's#^-(.*)#<del>- \1</del>#; s#^\+(.*)#<ins>+ \1</ins>#')"
  g checkout -q .
  printf '</div>\n</div>\n</fieldset>\n@endverbatim\n'
} >"$out/write.html"

# The last column of the first table: one text edited, with 1,000 posts.
awk -F ' *[|] *' '
  /^\| 1,000 posts/ { on = 1; next }
  on && !/^\|/ { exit }
  on && !/---/ { name[++n] = $2; time[n] = $5; if ($5 > most) most = $5 }
  END {
    print "{{-- Made by homepage.sh from docs/BENCHMARK.md. Change that, and not this file. --}}"
    print "<table class=\"speed\"><thead><tr><th>Generator</th><th>After one edit</th></tr></thead><tbody>"
    # The quickest first.
    for (i = 1; i <= n; i++) for (k = i + 1; k <= n; k++) if (time[k] + 0 < time[i] + 0) { t = time[i]; time[i] = time[k]; time[k] = t; t = name[i]; name[i] = name[k]; name[k] = t }
    for (i = 1; i <= n; i++) printf "<tr><td>%s</td><td style=\"--part: %d%%\">%s s</td></tr>\n", name[i], time[i] / most * 100, time[i]
    print "</tbody></table>"
  }' "$times" >"$out/speed.html"
