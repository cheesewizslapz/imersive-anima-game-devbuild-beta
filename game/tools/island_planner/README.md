# Island Atlas

Open `C:/LocalStudio/Island Atlas.cmd` or, while the local server is running, http://127.0.0.1:8765 .

The map uses heights sampled from the active Godot Terrain3D map after the root-clearing edits. It contains all 31 island groups, their main/satellite rock footprints, two major river centrelines and 197 source points. North is negative world Z. Island Y is the cluster centre altitude, not its top or lowest hanging vine. Terrain below a centre is interpolated from the 193 × 193 sampled grid; it is planning resolution, not collision resolution. Missing height samples are marked as unmapped.

Drag numbered islands; drag empty map to pan; scroll to zoom. Select a precise island from the dropdown if footprints overlap. Edit centre altitude in the panel. Undo/redo and reset for one island are available. Browser recovery keeps unsaved edits on this browser; **Save to PC** writes `island-layout-draft.json` beside this file, retaining one previous saved draft. Export/import JSON provides a portable backup. The editor does not rebuild or modify live game geometry.

The tree ring is a configurable clearance guide, not a measured canopy boundary. Warnings flag overlap, tree intrusion, unmapped/out-of-bounds centres and potential ground intersections. They do not veto intentional placements. Vine preview creates a connected proposal between islands with both natural and anima growth. Orange links cross the tree clearance and need relocation or a curved detour. These preview lines are connectivity intent, not geometry or tested traversable paths.

After Tyler saves and confirms the arrangement, build from **all 31 stable IDs and world XYZ positions**. Convert world placement through the tree yaw/translation and island export elevation; do not translate old baked meshes alone, because their vines and waterfalls already contain destinations. Rebuild rock, flora, collision, hanging vines, waterfall destinations and inter-island links together. Recheck headwater delivery after moving a waterfall island. Recheck existing saved player platforms against changed support. No new city layout while story planning is on hold.

Export refresh (read-only game snapshot) uses `export_scene.gd` with isolated APPDATA under `_terrain_work/codex-tree-check/userdata`. Do not run it against real player saves. Updating the snapshot does not replace an existing draft. Validate its snapshot timestamp before rebuilding a later pass.

Local server: Python standard library, bound only to 127.0.0.1. `server.py --port 8765`. No external service is used.
