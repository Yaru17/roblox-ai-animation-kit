#!/usr/bin/env bash
# Copies every skill in this kit into Claude Code (macOS, Linux, Git Bash).   bash install.sh
# A skill you already have with the same name is moved to a backup folder first.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"; BACK="$HOME/.claude/skills-backup-$(date +%Y%m%d-%H%M%S)"
mkdir -p "$DEST"
for d in "$HERE"/skills/*/; do
  n="$(basename "$d")"
  if [ -e "$DEST/$n" ]; then mkdir -p "$BACK"; mv "$DEST/$n" "$BACK/$n"; echo "backed up $n"; fi
  cp -R "${d%/}" "$DEST/$n"
  [ -f "$BACK/$n/LOCAL.md" ] && cp "$BACK/$n/LOCAL.md" "$DEST/$n/LOCAL.md"
  echo "installed $n"
done
echo; echo "Done. Restart Claude Code and say: make a Roblox animation"
