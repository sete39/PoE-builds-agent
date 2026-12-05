#!/usr/bin/env bash
# Install the poe-builds skill into an agent's skills directory (symlink by default).
#   scripts/install_skill.sh claude   -> ~/.claude/skills/poe-builds
#   scripts/install_skill.sh codex    -> ~/.codex/skills/poe-builds   (repo-local .agents/skills is already linked)
#   scripts/install_skill.sh hermes   -> ~/.hermes/skills/poe-builds
#   scripts/install_skill.sh /path/to/skills [--copy]
# Skill directory conventions change; check your agent's docs if it doesn't pick the skill up.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SRC="$ROOT/skills/poe-builds"
target="${1:?usage: install_skill.sh claude|codex|hermes|<dir> [--copy]}"
mode="${2:-}"
case "$target" in
  claude) dir="$HOME/.claude/skills" ;;
  codex)  dir="$HOME/.codex/skills" ;;
  hermes) dir="$HOME/.hermes/skills" ;;
  *)      dir="$target" ;;
esac
mkdir -p "$dir"
dest="$dir/poe-builds"
if [[ -e "$dest" || -L "$dest" ]]; then
  echo "exists: $dest (remove it first to reinstall)" >&2; exit 1
fi
if [[ "$mode" == "--copy" ]]; then cp -R "$SRC" "$dest"; else ln -s "$SRC" "$dest"; fi
echo "installed: $dest"
command -v poe-agent >/dev/null || echo "note: poe-agent is not on PATH; the skill will look in $ROOT/engine/target or \$POE_AGENT_BIN"
