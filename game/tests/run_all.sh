#!/bin/bash
# Runs every headless test of the project (Immersive Anima, assembly, Oct 11, 2026).
# usage: tests/run_all.sh <godot binary> [project folder] [results file]
# 1) imports, 2) main scene load test, 3) walk test, 4) life systems suite, 5) hub polish checks (polish, Oct 11),
# 6) travel (travel, Oct 11), 7) Sefarrun, region 2 (nile, Oct 11), 8) regions 3 and 4 (regions, Oct 11), 9) the M map and fast travel (map, Oct 11),
# 10) god mode, 11) the playable characters and combat test bed (avatar, Oct 11), 12) the Sparring Grounds
# (sparring, Oct 11), 13) fish, creatures, NPCs, monsters and flora across the region (life_v3, Oct 11),
# 14) the M map's planet view: every region pinned on the planet, travel from a pin (planet_map, Oct 11).
# 11b) the character picker grid (picker_grid, Oct 11).
# 15) settings, keys, saves, saved locations and the menu screens (menus_v1, Oct 11).
# 16) the Character screen: roster, saves v2, gear and the weapon swap, outfits, aura colour, the new bodies (charscreen, Oct 12).
# 17) Game Photos: photo files and their .json, the Game Bar clip toggle and copy (charscreen, Oct 12).
# 18) the Bag: stacks, drag and drop to gear, try on, saves, drops and pickups (charscreen, Oct 12).
# 16) the big gazebo (gazebo v2, Oct 12).
# 16) the holotable's hologram and holo mode (holo, Oct 12).
# 19) adventure skills (skills, Oct 12).
# 20) the start screen and the loading screen (start, Oct 12).
# 21) the save mirror and short ids (savemirror, Oct 12).
# 22) the 8 km home region's ground (terrain8k, Oct 12).
# 23) gear grip, stand-ins and the character clean-up (merge v3.4, Oct 12).
# 24) the void glass room, its hub door and the god-mode pull switch (voidroom, Oct 12).
# 25) v4.0 screens and keys, 26) the play-through (bugs40, Oct 13).
# Exit 0 = all passed.
G="${1:-godot}"
P="${2:-$(cd "$(dirname "$0")/.." && pwd)}"
OUT="${3:-$P/tests/test_results.txt}"
# v4.0 (bugs40): every run gets its own Godot user folder (a temp XDG_DATA_HOME), so two copies or two runs never
# share saves, settings or the mirror. Set ANIMA_KEEP_USERDATA=1 to keep it for a look afterwards.
if [ -z "$ANIMA_SHARED_USERDATA" ]; then
  export XDG_DATA_HOME="$(mktemp -d "${TMPDIR:-/tmp}/anima_userdata.XXXXXX")"
  [ -n "$ANIMA_KEEP_USERDATA" ] || trap 'rm -rf "$XDG_DATA_HOME"' EXIT
  echo "user data folder for this run: $XDG_DATA_HOME"
fi
"$G" --headless --path "$P" --import >/dev/null 2>&1
: > "$OUT"
FAIL=0
echo "== main scene load (--debug: warnings count too) ==" | tee -a "$OUT"
"$G" --headless --debug --path "$P" --script res://tests/test_scene_load.gd </dev/null 2>&1 | grep "^TEST" | tee -a "$OUT"
grep -q "TEST .*RESULT PASS" "$OUT" || FAIL=1
echo "== walk test ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 120 --path "$P" --script res://tests/test_walk.gd </dev/null 2>&1 | grep "^WALK" | tee -a "$OUT"
grep -q "WALK .*RESULT PASS" "$OUT" || FAIL=1
echo "== life systems ==" | tee -a "$OUT"
"$G" --headless --debug --path "$P" --script res://life/tests/run_tests.gd </dev/null 2>&1 | grep "^LIFE" | tee -a "$OUT"
grep -q "LIFE .*RESULT PASS" "$OUT" || FAIL=1
echo "== hub polish ==" | tee -a "$OUT"   # polish (Oct 11): dock, bots, culling, polish plants, waterfall, clearing stone
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_polish.gd </dev/null 2>&1 | grep "^POLISH" | tee -a "$OUT"
grep -q "POLISH .*RESULT PASS" "$OUT" || FAIL=1
# travel (Oct 11): hub -> region 2 -> hub through the holotable, the portal and the beacon
echo "== travel ==" | tee -a "$OUT"
"$G" --headless --debug --path "$P" --script res://tests/test_travel.gd </dev/null 2>&1 | grep "^TRAVEL" | tee -a "$OUT"
grep -q "TRAVEL .*RESULT PASS" "$OUT" || FAIL=1
# nile (Oct 11): region 2, Sefarrun: loads, arrival, beacon, city, tombs, plants, creatures and townsfolk by day and night
echo "== sefarrun (region 2) ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 120 --path "$P" --script res://tests/test_nile.gd </dev/null 2>&1 | grep "^NILE" | tee -a "$OUT"
grep -q "NILE .*RESULT PASS" "$OUT" || FAIL=1
# regions (Oct 11): hub -> Skyspine -> hub and hub -> Hollowmaw -> hub, trail walks, beacons, plants, creatures, backdrops
echo "== regions ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_regions.gd </dev/null 2>&1 | grep "^REGIONS" | tee -a "$OUT"
grep -q "REGIONS .*RESULT PASS" "$OUT" || FAIL=1
# map (Oct 11): M opens the hub map, every fast-travel place lands on the ground
echo "== map ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_map.gd </dev/null 2>&1 | grep "^MAP" | tee -a "$OUT"
grep -q "MAP .*RESULT PASS" "$OUT" || FAIL=1
# god mode (Oct 11): G flies, G lands on the ground
echo "== god mode ==" | tee -a "$OUT"
"$G" --headless --fixed-fps 60 --path "$P" --script res://tests/test_god_mode.gd </dev/null 2>&1 | grep "^GOD" | tee -a "$OUT"
grep -q "GOD RESULT PASS" "$OUT" || FAIL=1
# avatar (Oct 11): Korvax and Gorran, animation states, combat hits, health and knockout, K switching, the picker.
# Any script error or warning that points at the avatar/combat files fails it too.
echo "== avatar ==" | tee -a "$OUT"
ALOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_avatar.gd </dev/null >"$ALOG" 2>&1
grep "^AVATAR" "$ALOG" | tee -a "$OUT"
OWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(scripts/avatar/|scripts/combat/|tests/test_avatar)" "$ALOG" | wc -l)
echo "AVATAR script errors and warnings from our files: $OWN" | tee -a "$OUT"
rm -f "$ALOG"
grep -q "AVATAR RESULT PASS" "$OUT" && [ "$OWN" -eq 0 ] || FAIL=1
# picker (picker_grid, Oct 11): 40 fake records in the card station grid, filter, keys, pick by id, stand-in fallback,
# K cycles only playable, the importer writes a default record for a new GLB. Script errors/warnings from its files fail it.
echo "== character picker ==" | tee -a "$OUT"
PLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_picker.gd </dev/null >"$PLOG" 2>&1
grep "^PICKER" "$PLOG" | tee -a "$OUT"
POWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(scripts/avatar/|tests/test_picker)" "$PLOG" | wc -l)
echo "PICKER script errors and warnings from our files: $POWN" | tee -a "$OUT"
rm -f "$PLOG"
grep -q "PICKER RESULT PASS" "$OUT" && [ "$POWN" -eq 0 ] || FAIL=1
# sparring (Oct 11): the Sparring Grounds: dummies, crystal constructs, wild brawlers, hits on the player, the grounds in the hub
echo "== sparring grounds ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_sparring.gd </dev/null 2>&1 | grep "^SPARRING" | tee -a "$OUT"
grep -q "SPARRING RESULT PASS" "$OUT" || FAIL=1
# life_v3 (Oct 11): ambient fish, creatures, NPCs, monsters and flora across the region; caps; a monster fight
echo "== ambient life (life_v3) ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_life_v3.gd </dev/null 2>&1 | grep "^LIFE3" | tee -a "$OUT"
grep -q "LIFE3 RESULT PASS" "$OUT" || FAIL=1
# planet_map (Oct 11): zoom out past the region map to the planet: a pin per region, routes, a closer look, travel
echo "== planet view ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_planet.gd </dev/null 2>&1 | grep "^PLANET" | tee -a "$OUT"
grep -q "PLANET .*RESULT PASS" "$OUT" || FAIL=1
# menus_v1 (Oct 11): settings registry, keybinds, saves with the .bak fallback, autosave rotation, saved locations, the screens
echo "== menus (menus_v1) ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_menus.gd </dev/null 2>&1 | grep "^MENUS" | tee -a "$OUT"
grep -q "MENUS .*RESULT PASS" "$OUT" || FAIL=1
# charscreen (Oct 12): the Character screen. Script errors or warnings from its files fail it too.
echo "== character screen (charscreen) ==" | tee -a "$OUT"
CLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_character_screen.gd </dev/null >"$CLOG" 2>&1
grep "^CHARSCREEN" "$CLOG" | tee -a "$OUT"
COWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(scripts/character/|scenes/ui/character_screen|tests/test_character_screen|tests/charscreen_target)" "$CLOG" | wc -l)
echo "CHARSCREEN script errors and warnings from our files: $COWN" | tee -a "$OUT"
rm -f "$CLOG"
grep -q "CHARSCREEN RESULT PASS" "$OUT" && [ "$COWN" -eq 0 ] || FAIL=1
# charscreen (Oct 12): Game Photos (F12 / Shift+F12 photos, F10 Game Bar clips, the library folder)
echo "== game photos (charscreen) ==" | tee -a "$OUT"
"$G" --headless --debug --path "$P" --script res://tests/test_game_photos.gd </dev/null 2>&1 | grep "^PHOTOS" | tee -a "$OUT"
grep -q "PHOTOS RESULT PASS" "$OUT" || FAIL=1
# charscreen (Oct 12): the Bag (Inventory): stacks, drag to a gear slot and back, try on, saves, drops and pickups
echo "== bag (charscreen) ==" | tee -a "$OUT"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_bag.gd </dev/null 2>&1 | grep "^BAG" | tee -a "$OUT"
grep -q "BAG RESULT PASS" "$OUT" || FAIL=1
# gazebo v2 (Oct 12): the big gazebo stands on the ground, clear of the trail and plants, 4 m headroom over the table,
# the table nodes, the triangle budget, the walk up the front stair to the table and E opening travel
echo "== gazebo (gazebo v2) ==" | tee -a "$OUT"
GLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_gazebo.gd </dev/null >"$GLOG" 2>&1
grep "^GAZEBO" "$GLOG" | tee -a "$OUT"
GOWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(tests/test_gazebo|gazebo_holotable)" "$GLOG" | wc -l)
echo "GAZEBO script errors and warnings from its files: $GOWN" | tee -a "$OUT"
rm -f "$GLOG"
grep -q "GAZEBO .*RESULT PASS" "$OUT" && [ "$GOWN" -eq 0 ] || FAIL=1
# holo (Oct 12): the holotable's hologram and holo mode: builds from the hub's real data and from an 8 km record,
# markers, E in and out, turn / tilt / zoom limits, disc <-> globe morph, cards and TRAVEL (stub), the travel list,
# Esc. Script errors or warnings from the holo files fail it too.
echo "== holo map (holo) ==" | tee -a "$OUT"
HLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_holo.gd </dev/null >"$HLOG" 2>&1
grep "^HOLO" "$HLOG" | tee -a "$OUT"
HOWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(scripts/holo/|holo_map.gdshader|holo_beam.gdshader|tests/test_holo)" "$HLOG" | wc -l)
echo "HOLO script errors and warnings from our files: $HOWN" | tee -a "$OUT"
rm -f "$HLOG"
grep -q "HOLO .*RESULT PASS" "$OUT" && [ "$HOWN" -eq 0 ] || FAIL=1
# start (Oct 12): the start screen and the loading screen: the entry scene, Continue / Characters / New / Load / Settings / Quit / Esc, the Loader's progress,
# 0.6 s minimum, threaded-load fallback, play a save (character, spot, player held and unhurt while it shows), travel through the Loader, --skip-start.
# Script errors or warnings from the start, loader and loading files fail it too.
echo "== start screen and loading screen (start) ==" | tee -a "$OUT"
SLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_start_screen.gd </dev/null >"$SLOG" 2>&1
grep "^START" "$SLOG" | tee -a "$OUT"
SOWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(scripts/ui/(loader|loading_screen|start_screen|start_body_source)|tests/test_start_screen|travel_portal)" "$SLOG" | wc -l)
echo "START script errors and warnings from our files: $SOWN" | tee -a "$OUT"
rm -f "$SLOG"
grep -q "START RESULT PASS" "$OUT" && [ "$SOWN" -eq 0 ] || FAIL=1
echo "== void glass (voidglass, Oct 12) ==" | tee -a "$OUT"; VLOG="$("$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_void_glass.gd </dev/null 2>&1)"; echo "$VLOG" | grep "^VOID" | tee -a "$OUT"; { echo "$VLOG" | grep -q "VOID RESULT PASS" && ! echo "$VLOG" | grep -qE "SHADER (ERROR|WARNING)|SCRIPT ERROR|at: .*(void_glass|void_pull)"; } || FAIL=1
echo "== void room (voidroom, Oct 12) ==" | tee -a "$OUT"; RLOG="$("$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_void_room.gd </dev/null 2>&1)"; echo "$RLOG" | grep "^VROOM" | tee -a "$OUT"; { echo "$RLOG" | grep -q "VROOM RESULT PASS" && ! echo "$RLOG" | grep -qE "SHADER (ERROR|WARNING)|SCRIPT ERROR"; } || FAIL=1
# skills (Oct 12): adventure skills: Notify lanes, the XP curve, gathering in the hub, targeting, projectiles, the ability
# bar and bar sets, the skill book, grab by target, the boss chest, saves per character. Script errors or warnings from
# its files fail it too.
echo "== adventure skills (skills) ==" | tee -a "$OUT"
SLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_adventure_skills.gd </dev/null >"$SLOG" 2>&1
grep "^ADVSKILLS" "$SLOG" | grep -v "ADVSKILLS debug" | tee -a "$OUT"
SOWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(scripts/skills/|scripts/ui/notify|tests/test_adventure_skills)" "$SLOG" | wc -l)
echo "ADVSKILLS script errors and warnings from our files: $SOWN" | tee -a "$OUT"
rm -f "$SLOG"
grep -q "ADVSKILLS RESULT PASS" "$OUT" && [ "$SOWN" -eq 0 ] || FAIL=1
echo "== save mirror and short ids (savemirror, Oct 12) =="  | tee -a "$OUT"; "$G" --headless --debug --path "$P" --script res://tests/test_save_mirror.gd </dev/null 2>&1 | grep "^MIRROR" | tee -a "$OUT"; grep -q "MIRROR RESULT PASS" "$OUT" || FAIL=1
# terrain8k (Oct 12): the 8 km home region's ground: shipped region files byte-identical, 64 regions, known heights,
# the seam, no wall at the old edge, walks across it, god-mode flights to the corners and the peak, a far-corner save.
# Any script error or warning that points at its files fails it too.
echo "== 8 km terrain ==" | tee -a "$OUT"
TLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_terrain8k.gd </dev/null >"$TLOG" 2>&1
grep "^T8K" "$TLOG" | tee -a "$OUT"
TOWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(tools/terrain8k/|tests/test_terrain8k|world_backdrop/|scripts/hub_main)" "$TLOG" | wc -l)
echo "T8K script errors and warnings from its files: $TOWN" | tee -a "$OUT"
rm -f "$TLOG"
grep -q "T8K RESULT PASS" "$OUT" && [ "$TOWN" -eq 0 ] || FAIL=1
# merge v3.4 (Oct 12): the solved weapon grip (blade up, edge forward in Idle on the four card bodies), stand-ins by kind,
# gear kept over a body switch, old body ids -> card bodies (picker, roster, saves v1/v2/v3), turntable-only bodies,
# portraits, SaveManager.skip_next_autosave. Script errors or warnings from its files fail it too.
echo "== gear grip and character clean-up (merge v3.4) ==" | tee -a "$OUT"
GLOG="$(mktemp)"
"$G" --headless --debug --fixed-fps 60 --path "$P" --script res://tests/test_gear_grip.gd </dev/null >"$GLOG" 2>&1
grep "^GEARGRIP" "$GLOG" | tee -a "$OUT"
GOWN=$(grep -E "(SCRIPT ERROR|ERROR|WARNING|at: ).*(scripts/character/(gear|body_alias)|tests/test_gear_grip|assets/gear/standins)" "$GLOG" | wc -l)
echo "GEARGRIP script errors and warnings from its files: $GOWN" | tee -a "$OUT"
rm -f "$GLOG"
grep -q "GEARGRIP RESULT PASS" "$OUT" && [ "$GOWN" -eq 0 ] || FAIL=1
# v4.0 (bugs40, Oct 13): the character screen at five window sizes (tab bar, Play, slot labels in their frames), the live
# backdrop's clear view, the stage weapon in the hand, look B on the picker and menus, Return to title, key clashes, test
# bodies hidden by default.
echo "== v4.0 screens and keys (bugs40) ==" | tee -a "$OUT"
"$G" --headless --debug --path "$P" --script res://tests/test_v40_ui.gd </dev/null 2>&1 | grep "^UI40" | tee -a "$OUT"
grep -q "UI40 RESULT PASS" "$OUT" || FAIL=1
# v4.0 (bugs40, Oct 13): the play-through: start screen (fresh and with a save), create, every playable body, every
# screen by its key, three weapons, chop / fish / mine / forage, the dummy (melee, bolt, shot), the boss chest and a drop,
# F5 / F9, Sefarrun and back, the void hall in and out, Return to title and Continue.
echo "== play-through (bugs40) ==" | tee -a "$OUT"
"$G" --headless --path "$P" --script res://tests/test_playthrough.gd </dev/null 2>&1 | grep "^PLAY" | tee -a "$OUT"
grep -q "PLAY RESULT PASS" "$OUT" || FAIL=1
if [ $FAIL -eq 0 ]; then echo "ALL TESTS PASSED" | tee -a "$OUT"; else echo "SOME TESTS FAILED" | tee -a "$OUT"; fi
exit $FAIL
