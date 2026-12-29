#!/bin/sh
# Measures Bloodleaf and four other generators on the same blog. For a Mac with an Apple chip, with Python 3 and Node:
#   sh docs/benchmark/run.sh PROGRAM FOLDER [COUNT...]
# PROGRAM is a Bloodleaf made with --release. FOLDER is where the downloads and the blogs go. Nothing gets installed, so
# you can delete it afterwards. On another computer, get the generators yourself and use compare.py.
set -eu
[ $# -ge 2 ] || { sed -n '2,6s/^# //p' "$0"; exit 1; }
[ "$(uname -sm)" = "Darwin arm64" ] || { echo "run.sh only knows the downloads for a Mac with an Apple chip. Use compare.py."; exit 1; }
here=$(cd "$(dirname "$0")" && pwd)
bloodleaf=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
mkdir -p "$2"
cd "$2"
folder=$PWD
shift 2
[ $# -gt 0 ] || set -- 1000 5000

# get ADDRESS FILE SHA256
get() {
  [ -f "$2" ] || curl -fsSL -o "$2" "$1/$2"
  echo "$3  $2" | shasum -a 256 -c - >/dev/null || { echo "$2 isn't the file it should be"; exit 1; }
}
get https://github.com/gohugoio/hugo/releases/download/v0.173.2 hugo_0.173.2_darwin-universal.pkg \
  c822d34d40f5bb0c81e47aff7d720d12824a4df3245689312f50be4eb135103a
get https://github.com/getzola/zola/releases/download/v0.23.6 zola-v0.23.6-aarch64-apple-darwin.tar.gz \
  cbffbd29b3f59c3f52633507c8cb945a7a02d8b1399b43b235f5932912297aa3
[ -d hugo ] || pkgutil --expand-full hugo_0.173.2_darwin-universal.pkg hugo
tar xzf zola-v0.23.6-aarch64-apple-darwin.tar.gz zola
for name in eleventy astro; do
  [ -f "$name/node_modules/.package-lock.json" ] && continue
  mkdir -p "$name"
  cp "$here/sites/$name/package.json" "$here/sites/$name/package-lock.json" "$name/"
  (cd "$name" && npm ci --silent --no-audit --no-fund)
done

rm -rf blogs
python3 "$here/sites.py" blogs "$@"
python3 "$here/compare.py" blogs bloodleaf="$bloodleaf" hugo=hugo/Payload/hugo zola=zola eleventy=eleventy astro=astro
