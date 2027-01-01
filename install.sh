#!/usr/bin/env bash
set -euo pipefail

REPO="sodharaj369/agent-skills"
BRANCH="main"
CATALOG_URL="https://raw.githubusercontent.com/$REPO/$BRANCH/skills-catalog.json"

SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

ACTION=""
SKILLS_ARG=""
TOOL="all"
PROJECT_DIR="$PWD"

while [ $# -gt 0 ]; do
  case "$1" in
    --list|-l) ACTION="list"; shift ;;
    --all|-a) ACTION="all"; shift ;;
    --skill|-s) SKILLS_ARG="${2:-}"; shift 2 ;;
    --tool|-t) TOOL="${2:?Missing tool}"; shift 2 ;;
    --dir|-d) PROJECT_DIR="${2:-$PWD}"; shift 2 ;;
    --help|-h)
      echo "Usage: install.sh [--list] [--all] [--skill name1,name2] [--tool all|claude|copilot|cursor|agents|project] [--dir path]"
      exit 0
      ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

load_catalog() {
  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/skills-catalog.json" ]; then
    cat "$SCRIPT_DIR/skills-catalog.json"
  else
    curl -fsSL "$CATALOG_URL"
  fi
}

CATALOG_JSON="$(load_catalog)"

parse_with_python() {
  local py_cmd=""
  if command -v python3 >/dev/null 2>&1; then py_cmd="python3"
  elif command -v python >/dev/null 2>&1; then py_cmd="python"
  fi
  if [ -z "$py_cmd" ]; then
    echo "Error: python3/python required." >&2
    exit 1
  fi
  "$py_cmd" -c "$1"
}

if [ "$ACTION" = "list" ]; then
  CATALOG_JSON="$CATALOG_JSON" parse_with_python "
import json, os
cat = json.loads(os.environ['CATALOG_JSON'])
print('\nAvailable Agent Skills (' + cat.get('repo','') + '):')
print('-' * 50)
for i, s in enumerate(cat.get('skills', []), 1):
    print(f'[{i}] {s[\"name\"]} ({s.get(\"category\",\"General\")})')
    print(f'    {s.get(\"description\",\"\")}')
print('\nInstall via npx: npx skills add ' + cat.get('repo','') + ' --skill <name>')
print('Install script:  bash install.sh --skill <name> [--tool all|claude|copilot|cursor|project]')
"
  exit 0
fi

SELECTED_SKILLS=""
if [ "$ACTION" = "all" ]; then
  SELECTED_SKILLS="$(CATALOG_JSON="$CATALOG_JSON" parse_with_python "import json,os; print(' '.join(s['name'] for s in json.loads(os.environ['CATALOG_JSON'])['skills']))")"
elif [ -n "$SKILLS_ARG" ]; then
  SELECTED_SKILLS="$(echo "$SKILLS_ARG" | tr ',' ' ')"
else
  CATALOG_JSON="$CATALOG_JSON" parse_with_python "
import json, os
cat = json.loads(os.environ['CATALOG_JSON'])
print('\nAvailable Agent Skills (' + cat.get('repo','') + '):')
for i, s in enumerate(cat.get('skills', []), 1):
    print(f'  [{i}] {s[\"name\"]} ({s.get(\"category\",\"General\")})')
    print(f'      {s.get(\"description\",\"\")}')
"
  printf "\nEnter skill number(s) or name(s) separated by comma, or 'all' (default: all): "
  read -r PICK </dev/tty || PICK="all"
  [ -z "$PICK" ] && PICK="all"
  SELECTED_SKILLS="$(PICK="$PICK" CATALOG_JSON="$CATALOG_JSON" parse_with_python "
import json, os
skills = json.loads(os.environ['CATALOG_JSON'])['skills']
pick = os.environ['PICK'].strip()
if pick.lower() == 'all':
    print(' '.join(s['name'] for s in skills))
else:
    out = []
    for tok in pick.split(','):
        t = tok.strip()
        if t.isdigit():
            idx = int(t) - 1
            if 0 <= idx < len(skills): out.append(skills[idx]['name'])
        else:
            for s in skills:
                if s['name'] == t: out.append(t)
    print(' '.join(out))
")"
  printf "Target tool [all | claude | copilot | cursor | agents | project] (default: all): "
  read -r TOOL_PICK </dev/tty || TOOL_PICK=""
  [ -n "$TOOL_PICK" ] && TOOL="$TOOL_PICK"
fi

case "$TOOL" in
  agents)  TARGETS=("$HOME/.agents/skills") ;;
  claude)  TARGETS=("$HOME/.claude/skills") ;;
  copilot) TARGETS=("$HOME/.copilot/skills") ;;
  cursor)  TARGETS=("$HOME/.cursor/skills") ;;
  project) TARGETS=("$PROJECT_DIR/.agents/skills" "$PROJECT_DIR/.claude/skills" "$PROJECT_DIR/.github/skills") ;;
  all)     TARGETS=("$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.copilot/skills" "$HOME/.cursor/skills") ;;
  *) echo "Unknown tool: $TOOL" >&2; exit 2 ;;
esac

install_target() (
  base="$1"
  dest="$base/$skill"
  mkdir -p "$base"
  work="$(mktemp -d "$base/.install-$skill.XXXXXXXX")"
  stage="$work/new"
  cleanup() {
    if [ -e "$work/old" ] || [ -L "$work/old" ]; then
      if [ -e "$dest" ] || [ -L "$dest" ] || ! mv "$work/old" "$dest"; then
        echo "Previous installation preserved at $work/old" >&2
        return
      fi
    fi
    rm -rf "$work"
  }
  trap cleanup EXIT
  if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/$SKILL_REL_PATH/SKILL.md" ]; then
    if [ "$TOOL" = project ]; then
      cp -R "$SCRIPT_DIR/$SKILL_REL_PATH" "$stage"
    else
      ln -s "$SCRIPT_DIR/$SKILL_REL_PATH" "$stage"
    fi
  else
    mkdir "$stage"
    while IFS= read -r rel; do
      [[ "$rel" == "$SKILL_REL_PATH/"* && "/$rel/" != */../* ]] || exit 1
      sub="${rel#"$SKILL_REL_PATH/"}"
      mkdir -p "$stage/$(dirname "$sub")"
      curl -fsSL "https://raw.githubusercontent.com/$REPO/$BRANCH/$rel" -o "$stage/$sub"
    done <<< "$FILES_LIST"
  fi
  if [ ! -s "$stage/SKILL.md" ]; then
    echo "Missing or empty SKILL.md for $skill" >&2
    exit 1
  fi
  if [ -e "$dest" ] || [ -L "$dest" ]; then
    mv "$dest" "$work/old"
  fi
  mv "$stage" "$dest"
  echo "Installed $skill -> $dest"
  trap - EXIT
  rm -rf "$work"
)

for skill in $SELECTED_SKILLS; do
  SKILL_META="$(SKILL_NAME="$skill" CATALOG_JSON="$CATALOG_JSON" parse_with_python "
import json, os, sys
skills = json.loads(os.environ['CATALOG_JSON'])['skills']
name = os.environ['SKILL_NAME']
for s in skills:
    if s['name'] == name:
        print(s.get('path', f'skills/{name}'))
        for f in s.get('files', []):
            print(f)
        sys.exit(0)
sys.exit(1)
")" || { echo "Skill '$skill' not found in catalog." >&2; exit 1; }

  SKILL_REL_PATH="$(echo "$SKILL_META" | head -n 1)"
  FILES_LIST="$(echo "$SKILL_META" | tail -n +2)"

  for target_base in "${TARGETS[@]}"; do
    install_target "$target_base"
  done
done
