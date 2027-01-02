#!/bin/sh
# Writes src/commands/manual.blood: the documentation and the agent skill as text, because Blood can't put files in a program.
# Run it after you change site/content/ or skills/. check.sh compares: sh scripts/manual.sh > src/commands/manual.blood
set -eu
cd "$(dirname "$0")/.."

# A file as text in Blood.
text() { sed -e 's/\\/\\\\/g' -e 's/\$/$$/g' -e 's/"""/\\"\\"\\"/g'; }

echo '/// Made by manual.sh from site/content/ and skills/. Change those, and not this file.'
echo 'namespace bloodleaf'
echo
echo 'priv struct Manual { name: str, about: str, text: str }'
echo
pages='start settings agents migrate jekyll hugo pages markdown examples editor files lists tags authors feeds languages templates layouts components data methods review promises evidence deploy github cloudflare netlify vercel gitlab server commands errors'
echo "priv const MANUAL: [Manual; $(echo $pages skill | wc -w | tr -d ' ')] = ["
for p in $pages; do
  about=$(sed -n 's/^description = "\(.*\)"$/\1/p' "site/content/$p.md" | head -1 | text)
  echo "    Manual { name: \"$p\", about: \"$about\", text: MANUAL_$(echo "$p" | tr a-z A-Z) },"
done
echo '    Manual { name: "skill", about: "What AI agents need to know first. It goes in the SKILL.md of a site.", text: SKILL },'
echo ']'
for p in $pages; do
  echo
  echo "priv const MANUAL_$(echo "$p" | tr a-z A-Z): str = \"\"\""
  # The title instead of the settings, and no badges, because this is the manual of one version. No part about
  # installing either: it names the release before this one, and whoever reads this has the program.
  awk '
    /^\+\+\+$/ && marks < 2 { marks++; next }
    marks < 2 { if (/^title = /) { sub(/^title = "/, "# "); sub(/"$/, ""); print } next }
    /^```/ { code = !code }
    /^## / && !code { skip = ($0 ~ /^## Installing Bloodleaf/) }
    skip || /^\[Since v[0-9.]+\]: / { next }
    { gsub(/\[Since v[0-9.]+\] /, ""); print }
  ' "site/content/$p.md" | text
  echo
  echo '"""'
done
echo
echo '/// For AI agents. A new site has it.'
echo 'priv const SKILL: str = """'
text < skills/bloodleaf/SKILL.md
echo
echo '"""'
