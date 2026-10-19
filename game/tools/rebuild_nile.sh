#!/bin/bash
# nile (Oct 11): rebuild region 2 (Sefarrun) from its data, like tools/rebuild.sh does for the hub.
# usage: tools/rebuild_nile.sh <godot binary> [project folder]
#   1) python3 tools/nile_landmarks_v3.py  -> data/nile/landmarks.json (the plateau plan with the bigger tombs)
#   2) godot --headless --import            -> imports new or changed models and scripts
#   3) godot --headless --script res://tools/build_nile.gd -> scenes/regions/sefarrun_world.scn + nile_main.tscn
#   4) godot --headless --import            -> imports what the builder wrote
# To pick up new versions of the parts first: tools/nile_copy_parts.sh (copies from the helpers' folders).
G="${1:-godot}"
P="${2:-$(cd "$(dirname "$0")/.." && pwd)}"
set -e
python3 -I "$P/tools/nile_landmarks_v3.py"
"$G" --headless --path "$P" --import >/dev/null 2>&1 || true
"$G" --headless --path "$P" --script res://tools/build_nile.gd 2>&1 | grep -E "^BUILD|ERROR" || true
"$G" --headless --path "$P" --import >/dev/null 2>&1 || true
echo "Rebuilt: $P/scenes/regions/nile_main.tscn"
