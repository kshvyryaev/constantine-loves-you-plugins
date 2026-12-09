#!/usr/bin/env bash
# Copies the locally installed packs into .eval-packs next to evals/ so eval cases can load them.
# Eval runs load only plugins inside this plugin's directory, so links do not work;
# the copies are git-ignored and refreshed by re-running this script.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
packs="$here/../.eval-packs"
cache="$HOME/.claude/plugins/cache"
latest() { ls -d "$1"/*/ | sort -V | tail -1; }

rm -rf "$packs" && mkdir -p "$packs/bare/.claude-plugin" "$packs/bare/skills"
cp -RL "$(latest "$cache/claude-plugins-official/superpowers")" "$packs/superpowers"
cp -RL "$(latest "$cache/karpathy-skills/andrej-karpathy-skills")" "$packs/karpathy"
echo '{"name":"bare"}' > "$packs/bare/.claude-plugin/plugin.json"
for skill in ponytail ponytail-review lavish; do
  cp -RL "$HOME/.claude/skills/$skill" "$packs/bare/skills/$skill"
done
du -sh "$packs"/*
