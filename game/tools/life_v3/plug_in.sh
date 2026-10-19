#!/bin/bash
# Plug in fauna_v3 models that landed late (life_v3, Claude, Oct 11, 2026): copies every GLB from fauna_v3/out
# into res://assets/creatures_v3/ and imports them. The spawner takes the first model of each list in
# data/life/ambient_kinds.json / monsters.json that exists, so a model already listed there is used at once;
# a model with a new name needs its path added at the front of the matching "models" list.
# usage: tools/life_v3/plug_in.sh [fauna out folder] [godot binary]
P="$(cd "$(dirname "$0")/../.." && pwd)"
SRC="${1:-$P/../../fauna_v3/out}"
G="${2:-$P/../../../godot/Godot_v4.7.1-stable_linux.x86_64}"
mkdir -p "$P/assets/creatures_v3"
cp -v "$SRC"/*.glb "$P/assets/creatures_v3/"
"$G" --headless --path "$P" --import >/dev/null 2>&1
ls "$P/assets/creatures_v3/"*.glb | wc -l
