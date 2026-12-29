#!/bin/sh
# Tests site/static/install.sh without a network: `curl` and `uname` are small stand-ins. Usage: sh scripts/install_test.sh
set -eu
cd "$(dirname "$0")/.."
script=$PWD/site/static/install.sh
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/fake" "$dir/files" "$dir/home"

# A release 1.2.3 for each system. Its program only knows its version.
for target in macos-arm64 linux-x86_64 linux-arm64; do
  name=bloodleaf-1.2.3-$target
  mkdir "$dir/files/$name"
  printf '#!/bin/sh\necho "bloodleaf 1.2.3 %s"\n' "$target" >"$dir/files/$name/bloodleaf"
  chmod 755 "$dir/files/$name/bloodleaf"
  tar -czf "$dir/files/$name.tar.gz" -C "$dir/files" "$name"
done
(cd "$dir/files" && if command -v sha256sum >/dev/null; then sha256sum ./*.tar.gz; else shasum -a 256 ./*.tar.gz; fi | sed 's|\./||' >SHA256SUMS.txt)

cat >"$dir/fake/curl" <<'F'
#!/bin/sh
for last in "$@"; do :; done
case "$last" in
  */releases/latest) printf 'https://github.com/imsus/bloodleaf/releases/tag/v1.2.3' ;;
  */releases/download/v1.2.3/*)
    while [ "$1" != -o ]; do shift; done
    cp "$FILES/${last##*/}" "$2" ;;
  *) exit 22 ;;
esac
F
cat >"$dir/fake/uname" <<'F'
#!/bin/sh
if [ "$1" = -s ]; then echo "$SYSTEM"; else echo "$MACHINE"; fi
F
printf '#!/bin/sh\nexit 1\n' >"$dir/fake/sysctl"
chmod 755 "$dir"/fake/*

run() { # run STATUS TEXT [NAME=VALUE...]: the script ends with STATUS and says TEXT
  want=$1; text=$2; shift 2
  got=0
  env -u BLOODLEAF_VERSION -u BLOODLEAF_DIR PATH="$dir/fake:/usr/bin:/bin" HOME="$dir/home" FILES="$dir/files" SYSTEM=Linux MACHINE=x86_64 "$@" \
    sh <"$script" >"$dir/out" 2>&1 || got=$?
  { [ "$got" = "$want" ] && grep -qF "$text" "$dir/out"; } || { echo "install.sh ($*): exit $got, expected $want with: $text"; cat "$dir/out"; exit 1; }
}
bin=$dir/home/.local/bin

run 0 "export PATH=\"$bin:\$PATH\""
[ "$("$bin/bloodleaf")" = "bloodleaf 1.2.3 linux-x86_64" ]
# Again, over the old one, for each system.
run 0 "bloodleaf new my-site" PATH="$dir/fake:$bin:/usr/bin:/bin" MACHINE=aarch64
[ "$("$bin/bloodleaf")" = "bloodleaf 1.2.3 linux-arm64" ]
run 0 "Installed" SYSTEM=Darwin MACHINE=arm64
[ "$("$bin/bloodleaf")" = "bloodleaf 1.2.3 macos-arm64" ]
run 0 "still starts another Bloodleaf, $bin/bloodleaf" BLOODLEAF_DIR="$dir/with space" BLOODLEAF_VERSION=v1.2.3 PATH="$dir/fake:$bin:/usr/bin:/bin"
[ -x "$dir/with space/bloodleaf" ]

# When it can't go on, it leaves the old program alone.
run 1 "no Bloodleaf for Darwin on x86_64" SYSTEM=Darwin
run 1 "isn't a version" BLOODLEAF_VERSION=newest
run 1 "Is 9.9.9 a version" BLOODLEAF_VERSION=9.9.9
run 1 "can't make the folder" BLOODLEAF_DIR=/dev/null/bin
echo changed >>"$dir/files/bloodleaf-1.2.3-linux-x86_64.tar.gz"
run 1 "doesn't match its checksum"
[ "$("$bin/bloodleaf")" = "bloodleaf 1.2.3 macos-arm64" ]
[ "$(ls -A "$bin")" = bloodleaf ] || { echo "something was left behind"; ls -A "$bin"; exit 1; }
echo "install test passed"
