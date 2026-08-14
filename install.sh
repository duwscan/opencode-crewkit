#!/usr/bin/env bash
# Install the agent kit into ~/.config/opencode/ via per-file symlinks.
# Idempotent: existing symlinks are re-pointed to this repo.
# --force: replace conflicting regular files (after confirmation).

set -euo pipefail

KIT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SRC="$KIT_DIR/.opencode"
DEST="${HOME}/.config/opencode"
FORCE="${1:-}"

created=0
updated=0
conflicts=0
skipped=0

link_one() {
  local src="$1" dst="$2"
  local action=""
  if [[ -L "$dst" ]]; then
    action="update"
  elif [[ -e "$dst" ]]; then
    if [[ "$FORCE" == "--force" ]]; then
      rm "$dst"
      action="replace"
    else
      echo "CONFLICT: $dst exists (regular file). Use --force to replace."
      conflicts=$((conflicts + 1))
      return
    fi
  else
    action="create"
  fi
  ln -sfn "$src" "$dst"
  case "$action" in
    create)  created=$((created + 1));;
    update)  updated=$((updated + 1));;
    replace) created=$((created + 1));;
  esac
}

check_superpowers() {
  local cfg_found=0 cache_found=0 cfg
  for cfg in "$DEST/opencode.json" "$DEST/opencode.jsonc"; do
    if [[ -f "$cfg" ]] && grep -q "superpowers" "$cfg" 2>/dev/null; then
      cfg_found=1
      break
    fi
  done
  if ls -d "$HOME/.cache/opencode/packages/"superpowers@* >/dev/null 2>&1; then
    cache_found=1
  fi

  echo
  if [[ $cfg_found -eq 1 && $cache_found -eq 1 ]]; then
    echo "Superpowers: installed (plugin configured and package cached)."
  elif [[ $cfg_found -eq 1 ]]; then
    echo "Superpowers: configured in opencode.json(c) but not cached yet - downloads on next start."
  else
    echo "WARNING: Superpowers plugin not configured in $DEST/opencode.json(c)."
    echo "         BuildMate and PatchGuy depend on Superpowers process skills."
    echo "         Fix: add \"plugin\": [\"superpowers@git+https://github.com/obra/superpowers.git\"]"
  fi
}

mkdir -p "$DEST/agent" "$DEST/command" "$DEST/skill"

for f in "$SRC"/agent/*.md; do
  link_one "$f" "$DEST/agent/$(basename "$f")"
done

for f in "$SRC"/command/*.md; do
  link_one "$f" "$DEST/command/$(basename "$f")"
done

for d in "$SRC"/skill/*/; do
  name="$(basename "$d")"
  [[ -f "$d/SKILL.md" ]] || continue
  mkdir -p "$DEST/skill/$name"
  link_one "$d/SKILL.md" "$DEST/skill/$name/SKILL.md"
done

check_superpowers

echo
echo "Installed from: $KIT_DIR"
echo "  created/replaced: $created"
echo "  updated symlinks: $updated"
echo "  conflicts:        $conflicts"
[[ $skipped -gt 0 ]] && echo "  skipped:          $skipped"

if [[ $conflicts -gt 0 ]]; then
  echo "Resolve conflicts with: ./install.sh --force"
  exit 1
fi

echo "Done. Restart opencode for changes to take effect."
