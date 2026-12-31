#!/bin/sh
# Writes site/content/changelog.md from CHANGELOG.md, so that the versions are only written once.
# Run it after you change CHANGELOG.md. check.sh compares: sh scripts/changelog.sh > site/content/changelog.md
set -eu
cd "$(dirname "$0")/.."

cat <<'X'
+++
title = "Changelog"

# Made by changelog.sh from CHANGELOG.md. Change that, and not this file.
[extra]
description = "What is new in each version of Bloodleaf."
+++

To get the newest version, [run the install command again](start.md#updating-bloodleaf). Where a version needs something from
you, it says **When you update**. For news in a feed reader, follow [the releases on GitHub](https://github.com/imsus/bloodleaf/releases.atom).

X

awk '
  BEGIN { split("January February March April May June July August September October November December", month, " ") }
  # The newest version decides which one comes next: 0.11.0 after 0.10.0.
  NR == FNR { if (!next_version && /^## [0-9]/) { split($2, n, "."); next_version = n[1] "." n[2] + 1 ".0" } next }
  # Unless it says so itself, as in "## Unreleased 1.0.0".
  /^## Unreleased/ { on = 1; if ($3) next_version = $3; print "## " next_version " {#v" next_version "}\n\nNot released yet"; next }
  /^## / {
    on = 1
    day = $3; gsub(/[()]/, "", day); split(day, d, "-")
    print "## " $2 " {#v" $2 "}\n\n" d[3] + 0 " " month[d[2] + 0] " " d[1] " · [Download](https://github.com/imsus/bloodleaf/releases/tag/v" $2 ")"
    next
  }
  # Links to our own pages become links to files, so that the build checks them.
  on { print }
' CHANGELOG.md CHANGELOG.md | sed -E 's#https://bloodleaf\.imsus\.dev/([a-z]+)/#\1.md#g'
