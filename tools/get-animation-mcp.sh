#!/usr/bin/env bash
# Downloads the motion engine animation-mcp from its own page. It is made by ThatGuyTHD and is not part of this kit,
# because its license does not allow others to hand out copies. Free to use for your own videos and games; do not resell it.
#   bash tools/get-animation-mcp.sh [folder]
set -euo pipefail
DEST="${1:-$HOME/animation-mcp}"
[ -d "$DEST" ] && { echo "Already there: $DEST"; exit 0; }
git clone --depth 1 https://github.com/ThatGuyTHD/animation-mcp.git "$DEST"
python3 -m venv "$DEST/.venv" && "$DEST/.venv/bin/pip" install -q "mcp>=1.2,<2" pillow numpy
echo "Done. Read $DEST/LICENSE, then:"
echo "  $DEST/.venv/bin/python skills/roblox-ai-animation/scripts/bake_moves.py skills/roblox-ai-animation/examples/duel.charts.json -o duel.anim.json --engine $DEST"
