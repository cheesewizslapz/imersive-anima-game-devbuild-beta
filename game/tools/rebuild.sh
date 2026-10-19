#!/bin/bash
# Rebuild the hub scene from the data (Immersive Anima, assembly, Oct 11, 2026).
# usage: tools/rebuild.sh <godot binary> [project folder]
#   1) python3 tools/make_placements.py   -> data/*.json (placements; needs numpy + Pillow)
#   2) godot --headless --import           -> imports any new or changed models
#   3) godot --headless --script res://tools/build_hub.gd -> scenes/hub/hub_main.tscn + generated assets
# Step 1 is optional: skip it (SKIP_PLACEMENTS=1) to rebuild the scene from the data files as they are.
G="${1:-godot}"
P="${2:-$(cd "$(dirname "$0")/.." && pwd)}"
set -e
if [ "${SKIP_PLACEMENTS:-0}" != "1" ]; then
  python3 -I "$P/tools/make_placements.py"
fi
"$G" --headless --path "$P" --import >/dev/null 2>&1 || true
"$G" --headless --path "$P" --script res://tools/build_hub.gd 2>&1 | grep -E "^BUILD|ERROR" || true
"$G" --headless --path "$P" --import >/dev/null 2>&1 || true
echo "Rebuilt: $P/scenes/hub/hub_main.tscn"
