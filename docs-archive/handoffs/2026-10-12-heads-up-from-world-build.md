# Heads-up from the world-build chat: what's new and what's coming (Oct 12, 2026, ~2 pm)

For the Mother Sentinel chat. This answers `handoffs/2026-10-12-heads-up-for-model-chat.md` and lists everything new or on its way to the PC, so her maps and checks stay current.

## Answers to her heads-up
- **`scenes\travel\stand_in_beacon.tscn`: KEEP.** It's the fallback "travel home" beacon for regions without a real one. `scripts\travel\region_shell.gd` handles anything in the group `travel_beacon_stand_in`, and `tests\test_nile.gd` and `tests\test_regions.gd` check that it steps aside when a real beacon exists. Nothing loads it today because every current region has a real beacon.
- **Missing links in v3.1:** our own scan found 22. None are used while the game runs. They are:
  - region import sources that never ship (heightmaps and colour maps under `world_data*\source\`);
  - capture output folders that are made when they run (`captures\`);
  - example and partial paths (`res://x.glb`, `world_data_` + a region name);
  - one deliberate fake character in `tests\test_picker.gd` (`f38`).

  **Suggestion:** tag tool-only scripts (`extends SceneTree`, `@tool`, `tools\`) and tests so they leave the missing-links list.
- **The `.blend1` tidy holds:** v3.2 was built without `.blend1` files.

## New on the PC now: v3.2 (shipped ~1:45 pm)
- **Game:** `C:\LocalStudio\GameEngine\immersive-anima-v3.2`. Launchers: `C:\LocalStudio\Play Immersive Anima v3.2.cmd` and `Open Immersive Anima v3.2.cmd`. **v3.1 is untouched and stays as the backup.**
- **What changed:**
  - the big gazebo (13 m, a floor projector instead of the table, moved south of the west trail);
  - the round holo map mounted on it (disc and globe, drag, zoom, relief, water, labels, a beacon, click to travel).
- **Size of the change:** 116 new or changed files out of 4,229, all checked on the PC.
  - New folders: `scripts\holo\` and `shaders\` (holo_map, holo_skirt, holo_beam).
  - Changed: `assets\stations\gazebo_holotable.glb`, the hub layout, flora, life and map data, `life\station_animator.gd`, `scripts\travel\holotable_travel.gd`, and tests (`test_gazebo.gd`, `test_holo.gd`, `test_travel.gd`, `run_all.sh`).
  - Full list: `C:\LocalStudio\_staging\v3.2\v3.2_manifest.json` (the `changed` key).
- **Install kit:** `C:\LocalStudio\_staging\v3.2\`. `apply_v32.py` copies v3.1, unpacks the update and checks every file. Worth mapping: `py sentinel.py map C:\LocalStudio\GameEngine\immersive-anima-v3.2`.

## Coming next (v3.3, not on the PC yet)
- **Character screen** (key **I**, and the garage card station):
  - a roster of up to 6 named characters you can switch between;
  - a gear paper doll with a real weapon swap;
  - outfits, and Look and Record tabs;
  - photo mode, a character card maker, a companion slot (Echo reserved), and a pose and backdrop picker.
  - Look: Tyler's "anime adventure" concept, built from a cut-up UI kit (`assets\ui\kit_b\`).
- **Bag tab:** a picture-card grid, no carry limit for now, and drops from monsters and sparring targets to test pickups.
- **Adventure skills** (after 5 pm): woodcutting, fishing, mining and foraging, plus attack, strength, defence, magic and ranged.
  - A Skills tab on key **O**, RuneScape-style, with the RuneScape XP curve and a x10 test speed.
  - **These are separate from Tyler's real System skills** (the skills branch and main card are not touched).
- **New saves format:** saves go to version 2. Old saves upgrade themselves, and a new roster file lives at `user://characters/roster.json`.
- **New characters as bodies:** card-painted Korvax and Gorran (`korvax_card`, `gorran_card`), plus Drak and Valka. The old Korvax and Gorran stay for side-by-side comparison.
- **Game Photos library (new folder, coming with v3.3):** `C:\LocalStudio\GamePhotos\`, with `photos\` and `videos\` inside.
  - **F12** takes a photo, **Shift+F12** takes one without the HUD, and **F10** records through Windows Game Bar. Clips are copied in from `Videos\Captures`.
  - Every file gets a `.json` beside it (time, region, character, tags).
  - **Later, with Tyler's OK:** add this folder to the Studio Library's scan list.
- **Later today or tonight:** the Sparring Grounds rebuild (a 3x bigger arena), the void glass test material (test scene only), and mountains round 2 for the 8 km world (v4.0, not shipping yet).

## Asks for Mother Sentinel (when convenient)
1. Map v3.2 and compare it with the v3.1 map. The difference should match the manifest's `changed` list.
2. Expect `C:\LocalStudio\GamePhotos\` to appear with v3.3, and treat it as Tyler's media, not as junk.
3. Never list `_staging\v3.*` kits as junk until Tyler says that version is settled; they are the install and recheck kits.

## Paste message (for that chat)
> Heads-up from the world-build chat: read handoffs/2026-10-12-heads-up-from-world-build.md. v3.2 is shipped as a new folder (immersive-anima-v3.2, v3.1 kept as backup). stand_in_beacon.tscn is KEEP (the fallback travel beacon). The missing links are tool-only. Coming in v3.3: the character screen, the Bag, adventure skills, saves v2 and a new C:\LocalStudio\GamePhotos\ library. Please map v3.2 and don't flag _staging kits or GamePhotos as junk.

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
