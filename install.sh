#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
TARGETS=(
  "$HOME/.agents/skills"
  "$HOME/.claude/skills"
  "$HOME/.copilot/skills"
  "$HOME/.cursor/skills"
)

for dir in "$ROOT"/*/; do
  [ -f "$dir/SKILL.md" ] || continue
  skill="$(basename "$dir")"
  for target_base in "${TARGETS[@]}"; do
    mkdir -p "$target_base"
    rm -rf "$target_base/$skill"
    ln -s "${dir%/}" "$target_base/$skill"
    echo "Linked $skill -> $target_base/$skill"
  done
done
