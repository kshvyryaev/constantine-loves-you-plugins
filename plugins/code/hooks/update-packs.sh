#!/usr/bin/env bash
# Once a day: update global skills (npx skills) and a global lavish-axi, if one is installed.
# Plugin packs update themselves through marketplace autoUpdate, which code:setup turns on.
dir="$HOME/.agents"
stamp="$dir/.code-packs-update"
log="$dir/.code-packs-update.log"
mkdir -p "$dir"
[ -n "$(find "$stamp" -mmin -1440 2>/dev/null)" ] && exit 0
touch "$stamp"
{
  npx -y skills update -g -y
  if npm ls -g lavish-axi >/dev/null 2>&1; then
    npm install -g lavish-axi@latest
  fi
} > "$log" 2>&1
