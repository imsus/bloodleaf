#!/bin/sh
# Everything CI checks. Run it before you push: sh check.sh
set -eu
cd "$(dirname "$0")"
logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT

blood check
blood lint >"$logs/lint" 2>&1 & lint=$!
blood test >"$logs/test" 2>&1 & tests=$!
failed=0
wait "$lint" || failed=1
wait "$tests" || failed=1
cat "$logs/lint" "$logs/test"
[ "$failed" = 0 ] || exit 1
blood build bloodleaf.main -o bloodleaf
sh smoke.sh ./bloodleaf

# The documentation builds, and has exactly the error codes that the program can give.
./bloodleaf check site
kinds='alias|bad|build|comment|config|content|diff|empty|evidence|feed|file|footnote|frontmatter|heading|hidden|html|leftover|link|missing|new|not|output|per|preview|promise|slug|static|tag|template|templates|toml|trace|unknown|wrong|yaml'
ls *.blood template/*.blood | grep -v _tests | xargs grep -ohE "\"($kinds)(-[a-z0-9]+)+\"" | tr -d '"' | sort -u >"$logs/codes"
grep -oE '^\| `[a-z0-9-]+`' site/content/errors.md | tr -d '|` ' | sort >"$logs/documented"
diff "$logs/codes" "$logs/documented" || { echo "site/content/errors.md: < is missing, > doesn't exist"; exit 1; }
