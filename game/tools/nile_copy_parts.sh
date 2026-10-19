#!/bin/bash
# nile (Oct 11): copies region 2's parts (Sefarrun) from the helpers' folders into this project.
# usage: tools/nile_copy_parts.sh [build folder]   (default: the Oct 11 build folder)
# Copies only; never changes the helpers' folders. Then run the importer and tools/build_nile.gd.
B="${1:-/tmp/claude-0/-home-claude-anima-hub/34fa1130-0b7f-5ff9-884a-94a70e995f3e/scratchpad/build}"
P="$(cd "$(dirname "$0")/.." && pwd)"
set -e
mkdir -p "$P/assets/nile/city" "$P/assets/nile/landmarks" "$P/assets/nile/flora" "$P/assets/nile/creatures" \
         "$P/assets/nile/people" "$P/data/nile/flora_src" "$P/world_backdrop/materials" "$P/world_backdrop/meshes"
cp "$B"/nile_city/out/models/*.glb "$P/assets/nile/city/"
cp "$B"/nile_landmarks/out/models/*.glb "$P/assets/nile/landmarks/"
cp "$B"/nile_flora/out/*.glb "$P/assets/nile/flora/"
cp "$B"/nile_creatures/out/*.glb "$P/assets/nile/creatures/"
cp "$B"/nile_people/out/*.glb "$P/assets/nile/people/"
cp "$B/nile_city/out/placements.json" "$P/data/nile/city_placements.json"
cp "$B/nile_city/out/manifest.json" "$P/data/nile/city_manifest.json"
cp "$B/nile_landmarks/out/placements.json" "$P/data/nile/landmarks_placements_v2.json"
cp "$B/nile_landmarks/out/manifest.json" "$P/data/nile/landmarks_manifest.json"
cp "$B"/nile_flora/out/placements/*.json "$P/data/nile/flora_src/"
cp "$B/nile_flora/out/manifest.json" "$P/data/nile/flora_manifest.json"
cp "$B/nile_creatures/out/spawns.json" "$P/data/nile/spawns.json"
cp "$B/nile_creatures/out/manifest.json" "$P/data/nile/creatures_manifest.json"
cp "$B/nile_people/out/routines.json" "$P/data/nile/routines.json"
cp "$B/nile_people/out/manifest.json" "$P/data/nile/people_manifest.json"
cp "$B/nile_people/out/sayings_nile.json" "$P/data/nile/sayings_nile.json"
cp "$B/region_nile/out/maps/region_meta.json" "$P/data/nile/region_meta.json"
W="$B/world_backdrop/out/godot/world_backdrop"
cp "$W/world_backdrop.gd" "$W/backdrop_far.gdshader" "$W/backdrop_nile.tscn" "$P/world_backdrop/"
cp "$W/materials/backdrop_nile.tres" "$P/world_backdrop/materials/"
cp "$W/meshes/backdrop_nile.res" "$P/world_backdrop/meshes/"
mkdir -p "$P/scripts/nile"
cp "$B/nile_people/out/src/godot/nile_tint.gd" "$P/scripts/nile/nile_tint.gd"
echo "nile parts copied into $P"
