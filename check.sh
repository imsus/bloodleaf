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
