# Heads-up for the model / world-build chat: what changed on the PC (Oct 12, 2026)

From the Mother Sentinel session, about 1:30 pm Saskatchewan time. Read this before touching files in `C:\LocalStudio\GameEngine\immersive-anima-v3.1\`.

## What moved (on Tyler's yes)
- **9 Blender auto-backups (`.blend1`)** from `tools\sparring\src\` were moved to `C:\LocalStudio\_to_delete\2026-10-12-v3.1-tidy\` (same sub-path, with a `MOVED.txt`):
  - bench, crystal_construct, crystal_post, sign_board, standing_stone_a, standing_stone_b, torch, training_dummy, weapon_rack.
- **The `.blend` originals were not touched** and are all still in `tools\sparring\src\`.
  - `make_models.py` names the `.blend` files, not the backups, so it is unaffected.
  - Blender writes a fresh `.blend1` the next time a `.blend` is saved.
- **Nothing else in the game folder changed.** Mother Sentinel only reads it.

## Needs your call
- **`scenes\travel\stand_in_beacon.tscn`** (made Oct 11, 8:48 pm): nothing in the game uses it, and its name appears in no other file. It looks like a stand-in for a future beacon model, so it was left in place.
  - If it's still wanted, wire it in or keep it.
  - If it's dead, say so and it moves to `_to_delete`.

## New things you can use
- **A project map of v3.1:** `C:\LocalStudio\Sentinel-Data\map\studio__GameEngine__immersive-anima-v3.1\MAP.md`.
  - It lists every file, the main scene, the autoloads, the most-linked files and the loose ends.
  - It counts 57 links to files that weren't found, which are worth a look.
- **Before renaming, moving or deleting any model, scene or script, check who uses it**, from `C:\LocalStudio\Tools\mother-sentinel`:
  ```
  py sentinel.py map C:\LocalStudio\GameEngine\immersive-anima-v3.1
  py sentinel.py refs bazaar_gate.glb
  ```
  It covers direct links (scenes, uids, `.import` settings), names inside data files (for example `data\nile\city_manifest.json`), paths built in code (`"res://assets/x/%s.glb"`) and whole-folder loads.
- **The to-delete list:** `py sentinel.py tidy <folder>` writes `TO-DELETE.md`. Only files that pass two separate scans go on it.
  - Tool scripts run by hand (`extends SceneTree`, `@tool`) and source art (`.blend`, `.psd` and similar) are never listed.
  - She deletes nothing.
- **Project docs mirror (read-only copy, the Project stays master):** `C:\LocalStudio\Docs\anima-hub\`.
- **GitHub backups:** `C:\LocalStudio\Backups\github\` (anima-hub and garage-p0, full history, nothing pushed).
- **Her old v1 files and install packages** are now in `C:\LocalStudio\Sentinel-Archive\`.

## Paste message (for that chat)
> Heads-up from the Mother Sentinel session: read handoffs/2026-10-12-heads-up-for-model-chat.md. 9 .blend1 auto-backups in v3.1 tools\sparring\src moved to _to_delete (the .blend originals are untouched); stand_in_beacon.tscn needs your call; and before renaming or deleting any model, run `py sentinel.py refs <file>` to see who uses it.
