# Notes from the stood-down A1 copy (2026-10-19 ~23:50)
The copy outside the workflow (accidentally resumed) applied no garage edits. Its one live change: moved `scripts/dungeon/dungeon_runner.gd` (+ .uid) to `_to_delete/scripts/dungeon/`. Its drafts were never applied and are untested: `%TEMP%\claude\...\scratchpad\a1\`.

## Garage couplings to check (grep findings; for the A1 reviewer and the next stage)
- `scripts/skills/adventure_skills.gd:582` adds the hub GatherNodes only when the scene has a "Garage" node. Without the garage, gathering nodes vanish unless hub_main triggers it; test_adventure_skills checks for GatherNodes.
- Still reference the garage, guarded with get_node_or_null: `player_combat.gd:582` (WAKE_HUB), `avatar_controller.gd:260` (_in_garage), `stage_backdrop.gd:242`, `interior_cull.gd`. Keep interior_cull.gd: stage_backdrop uses it.
- Do not move `scripts/sparring/*.gd` except `sparring_grounds.gd` and `wild_brawler.gd`. test_bag uses sparring_target, economy_runner uses crystal_construct, and wo_kit_check/trial_shot use trial_of_flame.
- Do not move `echo_follower.gd`: `start_screen.gd:30` preloads it.
- Holo files move only together with `tools/bake_holo_minis.gd` and `scenes/tools/capture_travel.gd/.tscn`.
- `planet_view/travel_points.gd` SIDE_PLACES "voidroom" points at `scenes/dungeon/void_room_test.tscn`.
- Stale data: `data/map/hub_places.json` (garage, loft, gazebo, sparring), the travel_points hub spawn_points (garage_floor, void_door, gazebo_holotable), and `data/ui/tips.json` line 6 (holo table tip).
- D4 follow-up: `tests/campaign/test_canon_dungeons.gd` RUNNER_PATH points at the moved dungeon_runner.gd.
- Pre-existing: UNTYPED_DECLARATION warnings in `scripts/world/world_tree_v4_prop.gd` lines 50/228/229/230 fail several --debug jobs (walk, travel, regions, map, gazebo).
