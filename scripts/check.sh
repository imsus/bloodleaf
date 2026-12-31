#!/bin/sh
# Everything CI checks. Run it before you push: sh scripts/check.sh
set -eu
cd "$(dirname "$0")/.."
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT

sh scripts/manual.sh | cmp -s - src/commands/manual.blood || { echo "src/commands/manual.blood is out of date: sh scripts/manual.sh > src/commands/manual.blood"; exit 1; }

sh scripts/changelog.sh | cmp -s - site/content/changelog.md || { echo "site/content/changelog.md is out of date: sh scripts/changelog.sh > site/content/changelog.md"; exit 1; }

blood check

# A folder in src/ only uses the ones before it in this list. Blood counts the uses, without those in tests.
folders="core content site render output checks review commands"
blood map src --deps --json --limit 10000 | tr '{' '\n' | sed -n 's/^"from":"src\/\([a-z]*\)","to":"src\/\([a-z]*\)".*/\1 \2/p' >"$logs/uses"
[ -s "$logs/uses" ] || { echo "blood map says nothing about the folders in src/"; exit 1; }
for folder in src/*/; do
  case " $folders " in *" $(basename "$folder") "*) ;; *) echo "$folder isn't in the list of folders in check.sh"; exit 1 ;; esac
done
while read -r from to; do
  case " ${folders#*"$from"} " in *" $to "*) echo "src/$from uses src/$to, which comes after it. Move what both need to src/$from or before: blood map src --deps"; exit 1 ;; esac
done <"$logs/uses"

blood lint >"$logs/lint" 2>&1 & lint=$!
blood test >"$logs/test" 2>&1 & tests=$!
failed=0
wait "$lint" || failed=1
wait "$tests" || failed=1
cat "$logs/lint" "$logs/test"
[ "$failed" = 0 ] || exit 1
blood build bloodleaf.main -o bloodleaf
sh scripts/smoke.sh ./bloodleaf
sh scripts/install_test.sh

# The examples on the homepage are what the program really says.
sh scripts/homepage.sh "$logs/homepage"
for part in demo speed write template; do
  cmp -s "$logs/homepage/$part.html" "site/templates/components/$part.html" || { echo "the homepage is out of date: sh scripts/homepage.sh site/templates/components"; exit 1; }
done

# The documentation builds, and has exactly the error codes that the program can give. `diff-tree` is a command of Git.
./bloodleaf check site
kinds='alias|bad|build|comment|config|content|diff|empty|evidence|feed|file|footnote|frontmatter|heading|hidden|html|language|leftover|link|missing|new|not|output|per|preview|promise|slug|static|tag|template|templates|toml|trace|unknown|word|wrong|yaml'
ls src/*/*.blood template/*.blood | grep -v _tests | xargs grep -ohE "\"($kinds)(-[a-z0-9]+)+\"" | tr -d '"' | grep -vx diff-tree | sort -u >"$logs/codes"
grep -oE '^\| `[a-z0-9-]+`' site/content/errors.md | tr -d '|` ' | sort >"$logs/documented"
diff "$logs/codes" "$logs/documented" || { echo "site/content/errors.md: < is missing, > doesn't exist"; exit 1; }

# The manual names every method of the template language, and everything that `page` has.
for name in $(sed -n '/^priv const METHODS/,/^]/p' template/methods.blood | grep -oE '"[A-Za-z]+"' | tr -d '"'); do
  grep -q "\`$name\`\|\`$name()\`" site/content/methods.md || { echo "site/content/methods.md: the method $name is missing"; exit 1; }
done
for name in $(sed -n '/^priv const PAGE_KEYS/s/.*= //p' src/site/site.blood | grep -oE '[a-z]+'); do
  grep -q "\`page.$name\`" site/content/data.md || { echo "site/content/data.md: page.$name is missing"; exit 1; }
done
