# Weapon and tool marker + socket table format (Route A groundwork)
Date 2026-10-19. Queue item 4 of `studio/NONSTOP-RUN.md`. Format version 0.1.0 (draft, revised the same day after review; nothing reads it yet).

**Status: UNTESTED.** Nothing here was run in Godot or Blender. No item, asset, scene, script or checkpoint was changed. The schema, the sample and the examples below were checked with Python `jsonschema` only, and the pilot GLBs were parsed read-only with Python (see "What was run").

Files:
- This spec.
- `docs/specs/data/weapon-socket-format.schema.json`: JSON Schema (draft 2020-12) for all three document types.
- `docs/specs/data/sample-item-pilot-axe.json`: the real pilot axe (and pick) described in this format.

Sources: `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (terms; "Data plus a headless validator"; "Five choices lock in early"; Card 3 Twin Blades; Card 9 Warhammer; profession tools table), `OPEN-QUESTIONS.md` items 7-31, `docs/research/2026-10-15-weapons-and-grips-queued.md`, `studio/PLAYBOOK.md` section 16, and read-only pilot code and assets (listed in the sample).

Labels used below:
- PROVISIONAL (OQ n): the default OPEN-QUESTIONS.md gives for item n, used until Tyler rules.
- Report starting value: from the report's validator table or a card's field 9; not in any OQ.
- ASSUMED: this format's own choice, not covered by an OQ. Listed in section 14 for Tyler.

## 1. What the format is for
Route A in the report: one axis rule, named marker empties on every item, and one baked socket per hand per hold class. Three document types:
- **Item marker file** (`"format": "anima.item_markers"`): per item, the markers, size, scale and the checks to run.
- **Socket table** (`"format": "anima.socket_table"`): per skeleton, one transform per hand per hold class, plus the rest hash and import settings it was baked against.
- **Validator config** (`"format": "anima.validator_config"`): the shared thresholds, one key per check.

Route B (the headless validator) is meant to read these files. **It does not yet.** Queue item 5's pilot validator (`scripts/validate_holds.gd` in the pilot, written 2026-10-19, untested) works in the pilot's legacy frame: tool +X is the edge and the tool-local origin is taken as the grip. It can read this format once the rule-frame correction exists (section 11, option 1). Its check names map to these ids in section 9.

## 2. Axis rule: PROVISIONAL (OQ 20)
- Origin = the main-hand grip centre (the centre of the handle where the hand closes). The marker `Grip_Main` is always at (0, 0, 0).
- +Y runs up the haft toward the business end.
- +Z points toward the edge or working face. Tools with no edge use the working face (report tools table). Hammers: the striking face (beak at -Z, Card 9).
- Blender: stand the item upright, edge facing you in Front view, grip centre on the world origin. The glTF exporter maps Blender (x, y, z) to glTF (x, z, -y), so Blender +Z up becomes Godot +Y and Blender -Y (toward you in Front view) becomes Godot +Z.
- Godot nodes use -Z as forward, but imported assets face +Z (`Vector3.MODEL_FRONT`). Never aim an item's +Z with `look_at()` without a flip.
- Bow and crossbow aim: code reads the `Muzzle` and `ArrowRest` markers, never raw axes. PROVISIONAL (OQ 10).
- A legacy asset whose origin is not the grip carries a `mesh_correction` with a translation as well as a rotation. The pilot axe's GLB origin is 4.08 cm from its handle centre (section 11).
- Every file states `axis_rule.id`. Today that is `oq20-provisional-1`. When Tyler rules, the id becomes `oq20-confirmed-1` (if the numbers stay) and the validator warns on any file still carrying the provisional id.

## 3. Marker empties
**Names.** A fixed list (the schema's `markerName` enum). Adding a name is a minor version bump. Names are capitalised words joined by underscores (`Grip_Main`, `Head_Top`), except `ArrowRest`, which keeps the OQ 10 spelling: PROVISIONAL (OQ 10). The Blender empty name and the imported Godot `Node3D` name are the same string.

Names to avoid when the list grows:
- Dots (Blender adds `.001` to duplicates), hyphens and spaces.
- Any ending Godot reads as an import hint. Godot 4.7's scene importer (`_teststr` / `_fixstr` in `editor/import/3d/resource_importer_scene.cpp`, 4.7 branch, read 2026-10-19) first drops trailing digits, spaces and dots, then looks for these words after `-`, `_` or `$`, in any case: `noimp`, `col`, `convcol`, `colonly`, `convcolonly`, `occ`, `occonly`, `navmesh`, `rigid`, `vehicle`, `wheel`, `alpha`, `vcol` (and `loop`, `cycle` on animation names). A match is stripped from the name and can turn the node into a collider or remove it (`noimp`). So `Rim_Col` or `Rim_Col2` would break. None of the names below match.

Each marker has a role: `grip`, `contact`, `aim`, `trail`, `anchor` or `carry`.

Markers:
- `Grip_Main` (grip, exactly one per item or child): the origin.
- `Grip_Off` (grip): off-hand target on two-handers, staffs, and the crossbow support hand. Never seated by a socket row; it is a validator point and, later, an IK target (Route C, only if the validator shows misses, PROVISIONAL (OQ 24)).
- `Tip` (contact): far point of a pointed end: sword point, pick point, spear point.
- `Edge` (contact): strike point on a cutting edge, such as the centre of an axe bit. Direction = edge normal (+Z).
- `Impact_Face`, `Beak_Tip` (contact): hammer face (normal +Z) and beak (-Z), Card 9.
- `Muzzle`, `ArrowRest` (aim): shot origin and direction, PROVISIONAL (OQ 10).
- `Trail_Start`, `Trail_End` (trail): ends of the swing trail effect.
- `Butt`, `Head_Top` (anchor): ends of the item, used for the body-intersection samples and the floor check.
- Shield: `Face_Centre`, `Boss`, `Rim_Top`, `Rim_Bottom`, `Rim_Leading`, `Forearm_Strap` (Card 10).
- Tools (report tools table): `Cut_Point`, `Nib`, `Spark_Point`, `Bristle_Tip`, `Reel_Handle`, `Edge_Mid`.

Each marker in the item file stores `position_m` in the item frame, an optional unit `direction`, and a `source`: `code`, `data`, `runtime_log`, `derived`, `assumed` or `authored`. Positions come from the empties; directions live only in the JSON, so nobody has to read empty rotations across the Blender-to-Godot axis swap.

Source of truth: for an item exported under the rule, the GLB empties; the JSON copy must match them within 2 mm (check `markers_match`). For a legacy item (exported before the rule), the JSON is the only copy until it is re-exported.

**Blender export contract** (untested; to be proven on the first re-exported item, which becomes the golden asset for weapons and tools, Playbook 16):
1. One item per export. The item root sits at the Blender world origin with no rotation or scale, and the grip centre is on that origin.
2. Apply rotation and scale on the mesh before export (Playbook 16). 1 Blender unit = 1 m.
3. Marker empties are parented directly to the item root, with no other parent in between. Their locations are then read in GLB scene-root space, which equals the item frame.
4. glTF export with "+Y Up" on (the default) and the empties included in what is exported. "Custom Properties" stays off (the default); nothing here depends on glTF extras.
5. The JSON copy of the positions is written by an export script that reads the empty locations after the axis swap. That script does not exist yet; it belongs to the Route A build (`blender-asset` skill). Until then the JSON is edited by hand and `markers_match` catches drift. Directions, sources and notes are always hand-written.

## 4. Item marker file fields
Top level: `format`, `format_version`, `status`, `axis_rule`, `units`, `items[]`, optional `notes[]`.

Per item:
- `item_id` (snake case), `kind` (`weapon`, `tool`, `off_hand`), `form` (canon weapon form or tool family), `hold_class`, `hand` (`main`, `off`, `both`; lookup in section 5), `revision` (date), `status`.
- `asset`: `path` (res:// path), `frame` (`rule` or `legacy`) and, for legacy, `mesh_correction`: rule point = mesh_correction x asset point, rotation plus translation. The schema requires it for legacy and requires identity for `rule`.
- `dimensions`: `length_m` (required), `grip_from_butt_m`, `handle_radius_m`, `mass_kg`, each as value + source.
- `display_scale` (section 8).
- `markers[]`: the schema requires exactly one `Grip_Main`, with role `grip`, at the origin. Unique names for the other markers are a validator pre-check (section 9).
- `children[]` (optional, two or more): separately held parts of one inventory item, such as each blade of Twin Blades. Each child has `child_id`, `node_name`, `hand` (`main` or `off`) and its own `markers[]` with its own `Grip_Main` at its own origin (Card 3: `Blade_R` and `Blade_L`, each with its origin at its own fist). PROVISIONAL (OQ 22).
- `contact` (optional): the marker where feedback (shards, sound) is emitted, the surface type, and `sound`: one res:// path, a variant pool (array of paths played at random), or `null` when no sound exists. `as_read` dates a value read from a file that is still changing.
- `carry` (optional): carry slot.
- `validator` (section 9).
- `legacy_frame` (optional, for people): how the item is set up today.
- `provenance`: which values came from code, data, runtime logs, derivation or assumption.

## 5. Socket table: PROVISIONAL (OQ 21, OQ 22)
- One socket per hand per hold class (OQ 22). A per-item row is added only if the validator shows the shared row misses for that item (OQ 22's own escape hatch). The pilot data already hints at one: axe and pick share `one_hand` but have 1.71 cm and 2.57 cm handles, and the pilot solves a separate placement per tool.
- Authored in Godot on the imported skeleton (OQ 21), so `authored_in` is always `godot_imported_skeleton`. This avoids converting offsets across the BoneMap rename and the rest fixer.
- Baked from a one-frame `grip_ref` clip per hold class (fingers closed), not from the rest or T-pose. The project's sideways-weapon bug came from a constant rotation chosen against the T-pose.
- Formula: socket = hand_global_pose^-1 x item_grip_global. Read final poses after modifiers (`modification_processed` or `skeleton_updated`); `get_bone_global_pose` is skeleton-relative, not world.
- Stored as a full transform (basis columns `x`, `y`, `z` + `origin`, metres). Never Euler angles. No scale. The schema only checks the shape; the validator fails any transform that is not orthonormal with determinant +1. Left hand: its own baked row, mirrored by rotation, never by negative scale.
- Carry slots (`carry_back` on UpperChest, `carry_hip_l` / `carry_hip_r` on Hips, `carry_belt`) are rows of kind `carry`. Draw and stow reparent the item at keyed `draw_at` / `stow_at` frames: instant swap, PROVISIONAL (OQ 25).
- Shield and bracer rows use the forearm bone, not the hand. Bracer on the left forearm, PROVISIONAL (OQ 27).

**Lookup rule, PROVISIONAL (OQ 22).** Given an item and its `hold_class`:
- `hand: main`: the dominant hand's row, R by default. Left-handed setups are out of scope for 0.1.0.
- `hand: off`: the L row, seating that item's own `Grip_Main`.
- `hand: both`: the R row seats `Grip_Main`. The off hand reaches `Grip_Off` as an IK and validator target; there is no L parenting row.
- Items with `children`: each child is looked up by its own `hand` with the item's `hold_class`, and the row seats that child's `Grip_Main`. Twin Blades: the `twin` R row seats the main blade, the `twin` L row the off blade.
- A row whose `item_id` equals the item's id wins over the shared row (`item_id` null or absent).
- Uniqueness key: (`kind`, `hold_class` or `carry_slot`, `hand`, `item_id`). The schema cannot check it; the validator does.

Row fields: `socket_id`, `kind` (`hold` or `carry`), `hold_class` or `carry_slot`, `hand` (`R` or `L`), `item_id` (optional, null = shared), `bone`, `node_name`, `seats_marker` (always `Grip_Main` in 0.1.0), `transform` (null until baked), `authored_in`, `authored_from` (clip + time, required once baked), `status` (`not_baked`, `baked_untested`, `validated`), `note`.

Table fields: `skeleton` (id, bone count, bone map path), `rest_hash`, `import_settings`, `sockets[]`.

**Import settings snapshot.** Keys are the option paths exactly as written in the skeleton subresource of the model's `.import` file; a `Resource("res://...")` value is stored as its res:// path string. Snapshot at least `retarget/bone_map`, `retarget/bone_renamer/rename_bones`, `retarget/bone_renamer/unique_node/skeleton_name`, `retarget/rest_fixer/apply_node_transforms`, `retarget/rest_fixer/normalize_position_tracks`, `retarget/rest_fixer/reset_all_bone_poses_after_import`, `retarget/rest_fixer/retarget_method` and `retarget/rest_fixer/fix_silhouette/enable` (plus its `filter` and other sub-options when it is on). In Godot 4.7, "Overwrite Axis" is a value of `retarget_method`, not its own key.

**Rest hash** (`sha256-rest-v1`, untested recipe): first line `sha256-rest-v1|<bone_count>`. Then one line per bone in skeleton order: `name|ox|oy|oz|xx|xy|xz|yx|yy|yz|zx|zy|zz` from `get_bone_rest(i)` (local rest: origin, then basis columns), each number written with 5 decimals and `-0.00000` written as `0.00000`. Lines joined with `\n`; the hash is SHA-256 hex of the UTF-8 text. Any change of import settings or rests changes the hash and invalidates every socket. The first Godot implementation should be checked against a Python copy of the recipe. Queue item 5's pilot validator records an MD5 rest hash (`rest_hash_md5`) instead; the two must agree on one recipe before the check is used.

Example (validated against the schema; nothing baked). The import values are copied from the pilot's `assets/character/standin_body.glb.import`; the game project's own import may differ. Skeleton id and bone count follow the report (65 bones).
```json
{
  "format": "anima.socket_table", "format_version": "0.1.0", "status": "untested",
  "axis_rule": {"id": "oq20-provisional-1", "origin": "Grip_Main", "up_axis": "+Y", "edge_axis": "+Z", "status": "PROVISIONAL (OQ 20)"},
  "units": {"length": "m", "angle": "deg"},
  "skeleton": {"id": "ual_humanoid_65", "bone_count": 65, "bone_map": "res://assets/character/ual_bone_map.tres"},
  "rest_hash": {"algorithm": "sha256-rest-v1", "value": null},
  "import_settings": {
    "retarget/bone_map": "res://assets/character/ual_bone_map.tres",
    "retarget/bone_renamer/rename_bones": true,
    "retarget/bone_renamer/unique_node/skeleton_name": "GeneralSkeleton",
    "retarget/rest_fixer/apply_node_transforms": true,
    "retarget/rest_fixer/normalize_position_tracks": true,
    "retarget/rest_fixer/reset_all_bone_poses_after_import": true,
    "retarget/rest_fixer/retarget_method": 1,
    "retarget/rest_fixer/fix_silhouette/enable": false
  },
  "sockets": [
    {"socket_id": "one_hand_r", "kind": "hold", "hold_class": "one_hand", "hand": "R", "item_id": null, "bone": "RightHand",
     "node_name": "socket_one_hand", "seats_marker": "Grip_Main", "transform": null,
     "authored_in": "godot_imported_skeleton", "status": "not_baked"}
  ]
}
```

## 6. Hold classes and carry slots: PROVISIONAL (OQ 22, OQ 26)
`one_hand`, `two_hand`, `twin`, `shield`, `bow`, `crossbow`, `staff`, `focus`, `bracer`. Carry: `carry_back`, `carry_hip_l`, `carry_hip_r`, `carry_belt`.
- Longsword and Warhammer share `one_hand`: one socket per hold class, PROVISIONAL (OQ 22). (OQ 19 lets them share 1H clips; it does not cover sockets.)
- One-hand tools (axe, pick) also use `one_hand`. ASSUMED: no OQ covers tools. Listed in section 14.
- Living Focus uses `staff`, from the bough-staff default, PROVISIONAL (OQ 9).
- Twin Blades: one item with two `children`, one per hand, no IK (Card 3). PROVISIONAL (OQ 22).
- A class with no clip set falls back to plain idle, PROVISIONAL (OQ 26). Adding a class is a minor version bump.
- Shared kits (cooking, field knife, fire) get one hold variant per skill served, PROVISIONAL (OQ 30).
- Two-piece kits (fire: ferro rod + striker; cooking: pan + utensil; lapidary: loupe + dop) are an **open choice**, not covered by OQ 30. The report says only that they "need off-hand markers". Options: (a) two items, the second seated by a `one_hand` L row with `hand: off` (no IK, one more item record per kit); (b) one item with `Grip_Off` on the second piece and off-hand IK (Route C work, PROVISIONAL (OQ 24) says IK only where the validator shows misses). This format can describe both. Listed in section 14; it should go into OPEN-QUESTIONS.md.

## 7. Units
Metres and degrees. 1 Blender unit = 1 m = 1 Godot unit (Playbook 16). Transforms in the item frame or bone space.

## 8. Tool scale as data: PROVISIONAL (OQ 29)
- `display_scale.value`: one uniform scale about `Grip_Main`. Sockets never carry scale, so the grip stays seated.
- Marker positions and dimensions are stored at scale 1.
- Pose checks (grip seat, floor, body intersection, edge, tool contact) use marker positions multiplied by `display_scale.value` (`applied_before_validation: true`).
- The `length` check compares the **unscaled** asset with `dimensions.length_m`, the canon or real size. A 1.1-1.25 display scale therefore never fails the 10% length band by itself. PROVISIONAL (OQ 29).
- `candidate_range` holds the report's 1.1-1.25 suggestion for profession props. Untested in-engine.
- Scaling also scales the handle radius, which changes the fitted finger curl in the pilot's grip solver.

## 9. Validator (Route B)
**Thresholds** live in the validator config document (`anima.validator_config`). An item overrides one value for itself through its check's `params`; the item value wins. Starting values:
- `grip_seat.max_distance_m` 0.01: socket to `Grip_Main`. Report starting value. (Queue item 5 uses 0.015 m from Card 1 field 9 for its own palm-seat check.)
- `palm_side`: no params. Grip centre on the palm side of the hand (item 5's sanity check).
- `handle_axis.max_angle_deg` 15: item +Y against the fist axis. Report starting value (Card 1 field 9).
- `offhand_on_grip.max_distance_before_ik_m` 0.04: PROVISIONAL (OQ 23). `max_distance_after_ik_m` 0.01: report starting value.
- `edge_facing.max_angle_to_swing_deg` 35: PROVISIONAL (OQ 23). `max_angle_to_front_deg` 60 (within 60 deg of the character front at impact): report starting value.
- `carry_up.min_up_dot` 0.5 (item +Y within 60 deg of world up in carry): PROVISIONAL (OQ 23).
- `tip_above_floor.min_clearance_m` 0.02: report starting value.
- `body_intersection.sample_count` 5: report starting value. An item's `body_samples.count` overrides it.
- `sheath_swap.max_distance_m` 0.08: report starting value.
- `rest_hash`: no params.
- `tool_contact.max_distance_m`: no shared value; each item sets it in `params` from the report's tools table. The pilot tools use 0.03 m, ASSUMED.
- `length.tolerance_pct` 10: canon's rule for weapon forms; using it for tools is ASSUMED.
- `markers_match.max_distance_m` 0.002: format default.

Allowed `params` keys per check are the ones named above; the schema rejects others.

Example config (validated against the schema):
```json
{
  "format": "anima.validator_config", "format_version": "0.1.0", "status": "untested",
  "axis_rule": {"id": "oq20-provisional-1", "origin": "Grip_Main", "up_axis": "+Y", "edge_axis": "+Z", "status": "PROVISIONAL (OQ 20)"},
  "units": {"length": "m", "angle": "deg"},
  "thresholds": {
    "grip_seat": {"max_distance_m": {"value": 0.01, "label": "report starting value", "source": "report validator table"}},
    "palm_side": {},
    "handle_axis": {"max_angle_deg": {"value": 15, "label": "report starting value", "source": "report Card 1 field 9 (b)"}},
    "offhand_on_grip": {"max_distance_before_ik_m": {"value": 0.04, "label": "PROVISIONAL (OQ 23)"},
                        "max_distance_after_ik_m": {"value": 0.01, "label": "report starting value"}},
    "edge_facing": {"max_angle_to_swing_deg": {"value": 35, "label": "PROVISIONAL (OQ 23)"},
                    "max_angle_to_front_deg": {"value": 60, "label": "report starting value"}},
    "carry_up": {"min_up_dot": {"value": 0.5, "label": "PROVISIONAL (OQ 23)", "source": "blade 60 deg of up in carry"}},
    "tip_above_floor": {"min_clearance_m": {"value": 0.02, "label": "report starting value"}},
    "body_intersection": {"sample_count": {"value": 5, "label": "report starting value"}},
    "sheath_swap": {"max_distance_m": {"value": 0.08, "label": "report starting value"}},
    "rest_hash": {},
    "tool_contact": {"max_distance_m": {"value": null, "label": "per item", "source": "report tools table, per tool"}},
    "length": {"tolerance_pct": {"value": 10, "label": "canon", "source": "canon weapon-form rule; ASSUMED for tools"}},
    "markers_match": {"max_distance_m": {"value": 0.002, "label": "format default"}}
  }
}
```

**Pre-checks.** The schema checks shape only. Before any pose check the validator must confirm, and fail the item otherwise:
1. Marker names are unique within each item and each child; `item_id`, `child_id` and `socket_id` values are unique in their files.
2. Exactly one `Grip_Main` per item and per child, role `grip`, at the origin (the schema also checks this).
3. Every marker reference resolves to a marker on that item: `contact.marker`, `validator.contact_marker`, `body_samples.from` / `to`, `floor_markers[]`.
4. `validator.contact_marker` is present when `edge_facing` or `tool_contact` is listed (the schema also checks this).
5. Every transform (`mesh_correction`, socket `transform`) has orthonormal basis columns (within 1e-4) and determinant +1.
6. `mesh_correction` is identity when `asset.frame` is `rule` (the schema also checks this).
7. Every `direction` has unit length (within 1e-3).
8. Socket rows are unique on (`kind`, `hold_class` or `carry_slot`, `hand`, `item_id`), and every item finds a row by the lookup rule in section 5.
9. `axis_rule.id` matches across the item file, the socket table and the config; warn while it is provisional.
10. The socket table's `rest_hash` and `import_settings` match the imported skeleton (that is the `rest_hash` check).

**Which copy wins.** Expected length = `dimensions.length_m` (no `expected_m` param). `contact.marker` is where feedback plays and `validator.contact_marker` is what the validator measures; they may differ, and both must resolve. Item `params` override config values for that item only.

**Clip tags** (`clip_tags` on a check: `contact`, `two_hand`, `carry`, strike frames) come from a clip-tag side table like `moves.json`.

**Queue item 5 mapping.** The pilot's `validate_holds.gd` check names, and what they become here:
- `grip_seat` (tool-local origin to the palm seat, lateral, 0.015 m) -> `grip_seat`, but measured from `Grip_Main`. On the pilot axe the tool-local origin is 4.08 cm from the handle centre the pilot seats, so item 5's grip seat measures the wrong point on the axe (5.7 mm on the pick).
- `grip_palm_side` -> `palm_side`.
- `handle_axis` -> `handle_axis`.
- `tip_floor` -> `tip_above_floor`.
- `edge_strike` (tool +X against the strike direction) -> `edge_facing` swing part (+Z after correction).
- `edge_front` (tool +X against the character front) -> `edge_facing` front part.
- Skipped there: `offhand_grip` -> `offhand_on_grip`; `carry_blade_up` -> `carry_up`; `socket_seat` -> `grip_seat`; `rest_hash_compare` (MD5) -> `rest_hash` (`sha256-rest-v1`); `body_intersection`, `sheath_swap` -> same ids; `per_item_rules` -> `length`, `tool_contact`, `markers_match`.

## 10. Versioning
- `format_version` uses major.minor.patch. Major: a field changes meaning or the axis rule changes. Minor: a new optional field, hold class, check id or marker name. Patch: wording only. The validator refuses a file whose major version it does not know.
- `axis_rule.id` ties every file to one rule (section 2).
- Items carry `revision` (date). Socket tables carry `rest_hash` and `import_settings`.
- 0.1.0 is a draft and was revised in place after review on 2026-10-19, before anything read it. Expect breaking changes until Route A has been built once.

## 11. Sample: the pilot axe (and pick)
Read-only facts from the pilot project (anima-visual-pilot). Full detail and per-value sources are in `sample-item-pilot-axe.json`.
- Asset: adapted CC0 catalogue axe `res://assets/adapted/catalogue_axe_working.glb`. Length 0.65 m, grip 0.12 m above the butt (`source/catalogue-tool-adaptation.json`). Pick: 0.75 m, grip 0.12 m.
- **GLB origin is not the grip.** `source/adapt_catalogue_tools.py` centres each tool on the bounding box of the whole tool (head included) across the shaft, 0.12 m above the butt. The pilot's `fit()` seats the measured handle centre (`centre_tool` from `measure_handle()`), not the origin: `root.position = centre - root.basis * centre_tool`. A read-only Python parse of the GLBs, using the same vertex window, gives handle centres of asset x = +0.0408 (axe; -0.0408 in the flipped tool frame) and x = -0.0057 (pick), and reproduces the pilot's logged radii. So the axe's `Grip_Main` is 4.08 cm from the GLB origin; the pick's is 5.7 mm.
- Handle radius: axe 1.71 cm, pick 2.57 cm, measured at load by `measure_handle()` and recorded in the pilot notes. The axe value is a window-clipped bounding box: the window (`-0.11 < y < 0.22`, `|x| < 0.06`) cuts the curved handle, so it mixes heights. Per height slice at grip height the axe handle is about 1.5-1.6 cm in half-width, and its centre sits 1.6-1.8 cm further from the edge than the pilot's centre. That may mean the pilot's fitted fingers and the real handle disagree by up to that much on the axe; not looked at.
- Strike point in tool space (`gathering_contact_modifier.gd`, named `tip`): axe (0.115, 0.44, 0), pick (0.254, 0.50, 0), measured from the GLB origin.
- Current tool frame: +X toward the blade, +Y up the shaft, +Z = X cross Y. The arc and impact code builds `Basis(blade, shaft, blade x shaft)`.
- Facing fix: the catalogue axe's edge sits on model -X. Since checkpoint 29 the code turns the axe mesh children 180 deg about Y so the edge is on tool +X (`-- --axe-facing-legacy` restores the old facing). The pick has no flip.
- Attachment: `BoneAttachment3D` "ProfessionRightHand" on RightHand. The item root basis comes from the hand-local rest offsets of three finger bones (`_align_grip`); `fit()` then samples the work clip for the palm side and solves the handle position per tool.

**Mapping to the PROVISIONAL rule (OQ 20).** +Y already matches. The rule's +Z is the pilot's +X, and the rule's origin is the handle centre. So rule = T(0, 0, c) x R_y(-90 deg) x pilot, which turns a point (x, y, z) into (-z, y, x + c), with c = 0.0408 m for the axe and 0.0057 m for the pick. The axe strike point becomes `Edge` (0, 0.44, 0.1558) and the pick point becomes `Tip` (0, 0.50, 0.2597), both facing +Z. From the GLB as stored on disk: axe mesh_correction = +90 deg about Y, then +0.0408 m along Z; pick = -90 deg about Y (point direction inferred from code, not looked at), then +0.0057 m along Z. The socket converts as socket_rule = socket_pilot x T(handle centre in the pilot tool frame) x R_y(+90 deg): its basis is `Basis(shaft x forward, shaft, forward)` and its origin is the pilot's fitted handle centre.

**Option 1: data-only correction (recommended first).** The pilot stays exactly as it is. The item file carries `mesh_correction`, and the validator (and later Route A code) applies it when it reads a legacy item. What changes: only files in this repo, plus a conversion step in whichever validator reads them (item 5's validator would need it). Cost: small, reversible, no Blender work, no pilot gate rerun because nothing in the pilot changes. Risk: the pilot and the format describe the same tool in two frames until a later step.

**Option 1b: apply the correction inside the pilot.** Put `mesh_correction` on the mesh node under the item root, replace the 180 deg flip, and move the code's `tip` vectors and impact basis to rule-frame values (`Basis(shaft x blade, shaft, blade)`). This is not harmless: with the mesh turned, `measure_handle()`'s `|x| < 0.06` window no longer clips the curved axe handle. The parse gives 146 vertices instead of 107 and a radius of about 2.09 cm instead of 1.71 cm, and the centre moves. The fitted grip and the checkpoint pictures change. Cost: a code change plus a full pilot gate rerun, the same as option 2. The window would also need to follow the new axes.

**Option 2: re-export the axe to the rule.** In Blender, from the catalogue orientation, rotate the axe +90 deg about Blender Z (the same angle as about glTF Y), then move it so the handle centre sits on the world origin (about 4.08 cm toward Blender -Y after the turn), apply transforms, add the `Grip_Main`, `Edge`, `Butt` and `Head_Top` empties, and export a new GLB (back up the old one). What changes in the pilot: remove the 180 deg flip for the new file and convert the code's +X convention as well (the `tip` vectors, `Basis(blade, shaft, ...)` in the arc and impact code, and the `measure_handle()` window axis). Removing the flip alone still leaves the edge sideways, because the code would keep treating +X as the blade. Cost: Blender time plus a full pilot gate rerun.

Recommendation for Tyler: option 1 first. It keeps the rule as data, touches nothing in the pilot, and lets the validator read both frames. Choose between 1b and 2 only once OQ 20 is confirmed and Route A is built; both cost a full pilot gate rerun. Nothing in any option was done.

## 12. Differences found between the report and the pilot code
1. Axis: the pilot uses +X as the blade; the report's rule uses +Z. A validator written to the rule would read the wrong axis on today's pilot tools unless the correction is applied.
2. Origin: the report's rule puts the origin at the grip. The pilot GLB origin is the bounding-box centre of the whole tool, 4.08 cm from the axe handle centre (5.7 mm on the pick). The pilot code seats the handle centre correctly; queue item 5's validator takes the origin as the grip.
3. Sockets: the report wants one baked socket per hold class from a `grip_ref` pose, stored with a rest hash. The pilot derives the hand transform geometrically each load (hand-local knuckle rest offsets, which do not change with pose in hand space, plus a per-tool fit sampled on the work clip). It has no stored transform, no `grip_ref` clip and no rest hash. This is not the T-pose rotation pattern the report warns about.
4. Facing: the report assumes "edge facing you in Front view". The catalogue axe came with its edge on -X and was fixed in code, not in the asset.
5. Tools table gap: the report's profession tools table has no axe or pick rows, though canon routes Axe to Woodcutting and Pick to Mining. The sample fills them from pilot code.
6. Names: the report mixes `grip_off`, `tip`, `trail_start` with `ImpactFace`, `Muzzle`, `ArrowRest`, and names the socket `hand_r/WeaponGrip_R`. The pilot calls the strike point `tip` and the node "ProfessionRightHand". This format uses one list (section 3).
7. Grip height: the pilot's 0.12 m grip above the butt sits at the top of Card 9's 0.08-0.12 m band, and the 0.65 m axe sits inside Card 9's 0.60 m +/-10% hammer band. Consistent, but by coincidence: the axe is a tool, not a canon weapon form.
8. Scale: the pilot tools run at scale 1.0; the report suggests 1.1-1.25 for profession props (OQ 29). Untested either way.
9. Handle measure: the report's validator assumes a known grip point; the pilot measures a window-clipped bounding box that, on the curved axe, mixes heights (section 11).
10. Sound (as read 2026-10-19, about 21:34): the pilot job has added a wood pool for the axe and a stone pool of Kenney impactMining clips for the pick, plus an impact-audio gate (`scripts/check_impact_audio.gd`). Earlier the same day the pick had no contact sound. Not run here. The sample records both pools with an `as_read` stamp; the main session should re-read the script before committing.

## 13. Untested
- The whole format. Nothing was loaded in Godot or Blender.
- The Blender export contract and the export script (not written).
- The rest-hash recipe (and its mismatch with item 5's MD5 hash).
- All three correction options, the axe re-export angle and offset, and the claim that the pick's working point is on asset +X.
- That the pilot fit and the real axe handle disagree by up to 1.6-1.8 cm at grip height (derived from the GLB, not looked at in a picture).
- `Butt` and `Head_Top` positions: measured from the GLB vertices, never seen in-engine.
- The 0.03 m tool-contact threshold (ASSUMED).
- The new axe and pick sound pools (read from code, not run here).
- Whether 1.1-1.25 display scale looks right, and its effect on the finger fit.

## 14. Needs Tyler (and the main session)
For Tyler:
- OQ 20 (axis rule): everything here depends on it.
- OQ 21 / OQ 22 (socket authoring and count), including the lookup rule, per-item rows and twin children in section 5. OQ 29 (tool scale) and the unscaled length check.
- Pick a correction route for the pilot tools: option 1 (data-only, recommended), 1b or 2.
- ASSUMED, no OQ: one-hand tools share the `one_hand` socket with Longsword and Warhammer, or get their own class.
- Open choice, should be added to OPEN-QUESTIONS.md: two-piece kits as two items (L socket) or one item with `Grip_Off` plus IK (section 6).
- Small: keep OQ 10's `ArrowRest` or rename to `Arrow_Rest` for one naming rule.
- Whether the axe's `Grip_Main` should be the pilot's seat point (used here) or the true handle centre at grip height, 1.6-1.8 cm away.

For the main session:
- Queue item 5's validator takes the tool-local origin as the grip; on the axe that is 4.08 cm off the handle centre the pilot seats. It also uses +X as the edge and an MD5 rest hash.
- The mining sound is being added by the pilot job (stone pool + gate script, section 12 item 10). Check with that job rather than scheduling it again.
- `studio/ASSET-LICENCES.md` covers the new clips only through the "Pilot `assets/audio` / to check" row. The Kenney Impact Sounds pack (its folder ships a CC0 licence file) and `wood_chop_cc0.ogg` each need their own line.

## What was run
- `python -I` with `jsonschema` 4.26.0 (scratch scripts in the session scratchpad only): schema self-check; the sample, the socket-table example and the validator-config example in this spec each validated with 0 errors. 27 deliberately broken copies all failed as intended: no `Grip_Main`, `Grip_Main` off the origin, a second `Grip_Main`, `Grip_Main` with role contact, legacy without correction, `rule` frame with a non-identity correction, marker names `Edge.001`, `Rim_Col`, `Arrow_Rest` and `Edge-colonly`, edge axis +X, scale pivot not at the grip, `edge_facing` without `contact_marker`, an unknown params key, params on `rest_hash`, the removed `length_tolerance_pct` field, a numeric or empty sound, a single child, a baked socket with a null transform, a Blender-authored socket, a carry row with no slot, a row seating `Grip_Off`, an import key with spaces, and a config with a missing check, a bad label or an extra key. Five valid variants passed: sound null, sound as one string, twin children, a per-item socket row, `rule` frame with identity.
- The schema still accepts some bad files on purpose (duplicate non-grip marker names, references that do not resolve, non-orthonormal transforms, non-unit directions, duplicate socket rows): those are the validator pre-checks in section 9.
- A read-only Python parse of the two pilot GLBs, repeating `measure_handle()`'s vertex window: axe centre asset x = +0.0408, radius 1.71 cm (107 vertices); pick x = -0.0057, radius 2.56-2.57 cm. With the axe turned into the rule frame: radius 2.09 cm (146 vertices). Per-height slices, butt and head-top points as in the sample.
- Numeric checks of the conversions (strike points to markers, edge to +Z, determinant +1).
- Godot and Blender were not run. Nothing in the pilot was written.
