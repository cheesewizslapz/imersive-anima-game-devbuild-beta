# Gear placement: weapons that sit right on every body and swap when you pick a new one (rattach, Oct 12, 2026)

**Tyler's ask (7:45 pm):** "The weapon is sideways on all characters and bugged to not change when you pick a new weapon or item. We'll have to id assets for gear slots and mounts; everything needs a label and id and information on the item."
**Status:** research and proposals only. No game files were edited. Nothing here is adopted until Tyler says yes.
**Tags:** **[S]** = a page I read (link given). **[S-snippet]** = from a search summary, page not opened. **[measured]** = I ran Godot headless on `wk_char/proj` and printed numbers. **[inference]** = my own reasoning.

---

## 0. The short answer

1. **Sideways is a numbers problem, not a mystery.** **[measured]** In the Idle pose, on every 65-bone body, the weapon's handle-to-head direction points *forward* (0.86 forward, 0.50 up) and its edge faces *the side* (0.98 sideways). The same constant rotation (`[0,0,-90]`, set in the hand's T-pose frame) is used for all bodies, so all bodies look the same kind of wrong. The rotation was chosen against the arm's rest pose; nobody checked it against the pose the character actually stands in.
2. **One different rotation fixes all four bodies.** **[measured]** Solving for "blade up (tilted 20° forward), edge forward" gives right hand `[-49.7, 83.7, -165.9]` and left hand `[-47.9, -116.6, 177.4]` (degrees, Godot's own order). With that, on korvax_card, gorran_card, s09_drak and s19_valka: Idle blade up 0.94, edge forward 0.94; Walk blade up 0.97; Sprint blade up 0.97. (Details in §4.) This was done in a throwaway script; the game was not changed.
3. **The "doesn't change when I pick a new weapon" bug is mostly data, not code.** 27 of 30 items in `data/gear/items.json` have `"model": ""`. `Gear.apply()` treats "no 3D file" as "empty hand" and puts the *body's own weapon* back (`gear.gd:112-116`). So picking `g01_kingbreaker` swaps the body's axe for... the body's axe. Only three items (two axes, one maul) have a 3D file. The state ownership itself (roster outfit → `apply_gear()`) is sound; there is one real hole (K-cycling bodies; §4.2).
4. **Even after you wire in the ten freshly fitted weapons, they would be 90° off.** **[measured]** The `hy_fit --rig off` output has its origin at the *butt* of the item and its flat faces toward ±Z; the existing armoury weapons have the origin at the grip and the edge toward +Z. The orient step in `hy_fit` matches *pictures of a body*; it never learns where the handle or edge is. `weapons_fit/weapon_fit.py` already does the weapon version; the two tools should be joined (§2).
5. **Proposed system in one line:** every item is authored to one axis rule, carries a named grip point, sits on the body through a named socket whose rotation is *solved from the pose* and baked into data per body plan, and the roster is the only owner of "what is equipped"; a check at import time rejects any item whose axes don't match.

---

## 1. What I found in our own files (checked, not assumed)

| Thing | What is really there |
|---|---|
| `scripts/avatar/avatar.gd:159-189` `_attach_weapon` | Makes a `BoneAttachment3D` on the hand bone, adds a `grip` Node3D under it with `position = offset / model_scale`, `rotation_degrees = rotation`, `scale = scale / model_scale`, and instances the weapon `.glb` under `grip`. |
| `avatar.gd:194-213` `set_hand_weapon` | Removes every attachment for that hand, then either attaches the new one or (for `{}`) re-attaches the body's own weapon from `record.weapons`. Sound. |
| `scripts/character/gear.gd:99-117` `apply` | For each slot with a `hand`: if the item exists **and** `has_3d(id)` → swap; **else** → `set_hand_weapon(side, {})` (body's own weapon). `has_3d` is `model != "" and the file exists`. |
| `gear.gd:84-96` `weapon_spec` | Rotation comes from the body's `weapon_grip.rotation_right/left`, else the item's `grip.rotation_right/left`. Offset from the body's `weapon_grip.offset`, else the item's offset × (body height / `made_for_height_m`). |
| `data/characters/*_card.json, s09_drak, s19_valka` | `weapon_grip`: `finger_m`, `offset`, `rotation_right [0,0,-90]`, `rotation_left [0,0,90]`. The offset is exactly 0.38 × finger_m along the finger axis and 0.13 × finger_m toward the palm (0.38 × 0.1316 = 0.0500; 0.13 × 0.1316 = 0.0171) **[measured from the JSON]**, so the fist point is already derived from hand size, not hand-tuned. |
| Hand bone frame **[measured]** | Same on every body: in the rest (T) pose the hand's +Y runs along the fingers (out sideways), +X along the knuckles, +Z toward the palm. In Idle the fingers point down and slightly forward (`(0.16, -0.85, -0.50)` in world for korvax_card). |
| 65-bone skeleton **[measured]** | Bones: Root, Hips, Spine, Chest, UpperChest, Neck, Head, Left/Right Shoulder, UpperArm, LowerArm, Hand, finger chains, UpperLeg, LowerLeg, Foot, Toes (+ tails and cloth chains on some). So back, hip and head sockets can hang off UpperChest, Hips and Head. |
| The three weapon files **[measured from the .glb headers]** | `korvax_axe_large`, `korvax_axe_medium`, `gorran_maul`: handle along +Y, origin at the grip (min Y about -0.3 to -1.8, max about +0.6 to +4.1), head's reach toward +Z, flats on ±X. This is the armoury / `weapon_fit.py` convention (README: "origin at the main grip, haft along Blender +Z (head up), edge toward -Y"; exported to glTF that is +Y up, edge +Z). |
| The ten fitted pieces in `gear_hy/*/out/*.glb` (nine weapons/gadgets and one gauntlet) **[measured]** | Origin at the **bottom** (min Y = 0); lengths 0.9-2.0 m up +Y; thin axis on Z for blades (kingbreaker 0.40 × 1.70 × 0.07), head of riftreaper reaches toward +X (x from -0.36 to +0.70). Not in `items.json` yet (`model: ""`). |
| Who calls what | The roster (`character_roster.gd:279-296 equip`) writes `outfits[].gear`, then `apply_gear()` (`:413-421`) calls `Gear.apply` on the *world* avatar, and `roster_changed` makes the Character screen refresh its stage avatar (`turntable.gd:96`). One owner, one signal, a rebuild: the right shape. |

---

## 2. Findings from engines and games

**Sockets are named points offset from a bone; the item is the thing that moves in the socket's frame.**
- Godot: a `BoneAttachment3D` "selects a bone in a Skeleton3D and attaches to it", follows the bone's transform unless `override_pose` is set, and can use an external skeleton [S: [Godot BoneAttachment3D](https://docs.godotengine.org/en/stable/classes/class_boneattachment3d.html)]. The docs warn that `override_pose` can misbehave with `SkeletonModifier3D`, so for gear use follow-only (we do) [S, same page]. Godot 4.7 also has the newer modifier route (`SkeletonModifier3D`), which matters for IK later (two-handed grips) [S, same page; **[inference]** on use].
- Unreal: sockets "are offset from a bone within the Skeletal Mesh", made in the skeleton tree, and the content person gives the programmer the socket names [S: [Epic 4.26 socket docs, via search](https://docs.unrealengine.com/4.26/WorkingWithContent/Types/SkeletalMeshes/Sockets)]. The usual way to tune it: add the weapon as a *preview asset* on the socket and adjust the socket (not the mesh) until it looks right [S-snippet: [UE forum answer](https://answers.unrealengine.com/questions/565378/view.html)]. Forum advice is to keep one socket per grip style: "a socket for one-handed weapons, two-handed weapons, rocket launchers" [S-snippet: [UE answers](https://answers.unrealengine.com/questions/178870/view.html)]. **Principle:** the grip pose is authored *in motion-context with the item visible*, not computed from the bone's rest axes.
- Skyrim: every weapon file carries a text tag saying which body node it goes on when put away (`WeaponSword`, `WeaponBack`, `WeaponDagger`, `WeaponBow`); without the tag it "will likely show up at your feet" [S: [Beyond Skyrim wiki, Nifskope Weapons Setup](https://wiki.beyondskyrim.org/wiki/Arcane_University:Nifskope_Weapons_Setup)]. Where each node sits is set by the *skeleton*, so one weapon works on every race, and mods add more sheath nodes without touching the weapon files [S-snippet: [Nexus thread](https://forums.nexusmods.com/topic/820804-custom-races-weapon-positioning)]. **Principle:** the item says *which kind of mount it uses*; the body says *where that mount is*. Items never carry body positions.
- Hands that must hold two places (two-handed weapons) are solved with IK targets placed as empties on the weapon, not by parenting alone [S-snippet: [Unity/Spine/Unreal threads](https://fr.esotericsoftware.com/blog/Holding-a-two-handed-weapon)]. **Principle:** a second grip is a second named marker on the item.

**One axis rule for all items.**
- Godot says glTF assets face with "the +Z axis is the direction of the front" and recommends applying object transforms before export [S: [Godot model export considerations](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html)]. So "item front = +Z" is already the engine's rule for any asset, and ours matches it.
- Godot's importer reads name hints on nodes (`-col`, `-noimp` and so on) and can run an `EditorScenePostImport` script right after import; glTF "extras" from Blender custom properties can be turned into node metadata via a document extension [S: [node type customization](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.html), [import configuration](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html)]. So the automatic check can live in an import script that looks at the file the moment it is imported.
- **Watch out:** Blender empties used as socket markers have been reported to lose their *rotation* on Godot import [S-snippet: [Godot forum thread](https://forum.godotengine.org/t/rotations-for-empty-nodes-are-not-imported-from-glb-or-gltf-files/68273)]. Safer for us: keep the grip rule in the **data record**, and use the file origin as the grip point (what the armoury already does), with named empties only as an extra for the second hand.

**Different sizes.**
- Scale on attach bites: a bone's scale leaks into the child (reported for Babylon and Spine), so keep the item's scale separate from the bone's [S-snippet: [Babylon forum](https://forum.babylonjs.com/t/how-weapon-is-attached-to-a-rigged-animation/17603)]. In Unreal, the advice is to size the weapon to the right scale and attach with "keep world scale" [S-snippet: [UE forum](https://forums.unrealengine.com/t/weapon-holster-works-but-something-wrong-with-the-size/2735273)]. We already do this correctly by dividing by `model_scale` in `_attach_weapon`.
- I found **no source for a giant-versus-small recipe**. What our data already does (offset = fraction of hand length, item scale = body height / made-for height) is the practical answer **[inference]**; the sources only say per-size or per-character offsets are needed because one offset cannot fit every size [S-snippet: [Factorio modder note](https://mods.factorio.com/mod/minime/discussion/68680025e8df7b8b1fee7d49)].

**One owner of "equipped".**
- The well-worn Godot pattern is: data in resources, one manager owns the state, the manager emits one change signal, the view rebuilds from it, and save files hold ids only [S: [Godot inventory design note](https://uhiyama-lab.com/en/notes/godot/inventory-system/)]. Emit once after a batch, not once per item [S-snippet, same family of guides]. I found no source that names the specific "equip → rebuild the held mesh" step; it is the same pattern applied to the view **[inference]**.
- Common bug **[inference]**: two copies of "what is held" (a record that lists a weapon at build time, and a separate equipped list), where only one is updated. Ours has exactly this shape in a mild form (§4.2).

**Item records and ids.**
- Minecraft-style games keep three things apart: a stable registry id (`namespace:name`), a language key derived from it, and the display text in a language file; docs say translation keys are for text only and logic should "use registry names instead" [S: [NeoForge i18n](https://docs.neoforged.net/docs/1.21.10/resources/client/i18n), [Forge i18n](https://docs.minecraftforge.net/en/1.17.x/concepts/internationalization/)]. A missing translation falls back to English, then to the raw key [S, same pages].
- Counter-example: using the **file path as the id** "breaks old saves" when the file moves [S: [Godot inventory design note](https://uhiyama-lab.com/en/notes/godot/inventory-system/)]. Our manual already has the rule "separate item id from appearance id".
- Team Fortress 2 keeps every item in one text schema keyed by a numeric item id, with a name, a prefab (shared defaults an item inherits) and attributes; the client copy adds equip regions and body groups [S-snippet: [TF Wiki: Item schema](https://wiki.teamfortress.com/wiki/Schema), [Valve dev wiki](https://developer.valvesoftware.com/wiki/Adding_a_New_Weapon_to_Your_TF2_Mod)]. **Principle:** shared defaults live in a "prefab" (our `kind`), the item only lists what differs. I did not verify the other field names I had expected (`item_slot`, `model_player`, `image_inventory`); do not rely on them.

**Mounts you ride (later).**
- Epic's docs: a socket is a bone offset; community advice is a *seat socket on the mount* and a relative-offset attach rule (not "keep world"), with the sit pose coming from an animation. You cannot animate a socket, but you can animate the bone it hangs on [S-snippet: [UE answers](https://answers.unrealengine.com/questions/804853/view.html), [bugnet note](https://bugnet.io/blog/fix-unreal-character-mesh-not-following-on-mount)]. Our equivalent: the rideable has a `seat` socket; the rider's `pelvis_seat` sits on it.

---

## 3. Our attach system, proposed

### 3.1 The item axis rule (keep what the armoury already uses)

One page, one drawing. **In the item's own file (glTF / Godot axes):**

| Axis | Meaning |
|---|---|
| **Origin** | The grip point. For a two-handed item, the *main* hand (the lower one for a polearm). |
| **+Y** | From the grip toward the business end (up the haft). |
| **+Z** | The front: the cutting edge, the muzzle, the face of a shield. |
| **±X** | The flats (the broad side of the blade). |
| **Units** | Metres, real size for the body it was made for (`made_for_height_m`); scale applied; no rotation left on the root node. |
| **Second grip** | Optional empty child named `grip_2` (position only). Everything else (trail base/tip, muzzle) is a named empty too: `trail_base`, `trail_tip`, `muzzle`. Their positions are *also* copied into the record so nothing depends on empties surviving import. |
| **Non-held gear** | Shield: origin on the back face, +Z away from the arm. Helm: origin at the neck, +Z face. Boots: origin at the ankle, +Z toes. Back piece: origin where it meets the spine, +Z away from the back. |

Why this rule: it is already how the three working weapons were built, and it equals Godot's "front is +Z" **[S, §2]**. The cost of the rule is zero for existing items; the cost lands on the ten new fitted weapons (§3.6).

### 3.2 The `grip` block per item (replaces today's offset/rotation pair)

The item no longer carries a rotation or an offset for a body. It says how it wants to be held:

```json
"grip": {
  "socket": "hand",                  // which family of socket: hand | back | hip | head | forearm | ...
  "hold": "one_hand",                // one_hand | two_hand | shield | bow | wand | none   (picks the pose recipe)
  "carry": "blade_up",               // how it points when relaxed: blade_up | blade_forward | blade_down | flat
  "grip_2": [0, -0.35, 0],           // optional second hand, item space, metres (two_hand only)
  "made_for_height_m": 2.05,         // body the file's real size matches
  "scale_rule": "height",            // height | none | fixed:<x>     (see 3.4)
  "trail": { "base": [0, 0.15, 0], "tip": [0, 0.17, 0.42] },
  "sheath": { "mount": "back_diag", "offset": [0,0,0] }     // where it sits when not drawn
}
```

`rotation_right` and `rotation_left` disappear from items. Today they hold `[0,0,-90]` and `[0,0,90]`, which are the *wrong* body-frame numbers copied into every item. Their job moves to the body's socket (§3.3), where the correct values are the same for all four 65-bone bodies.

### 3.3 The `sockets` block per body, with defaults per body plan

Every body (record in `data/characters/*.json`) gets:

```json
"sockets": {
  "hand_r":  { "bone": "RightHand",  "by": "hand",  "carry": {"blade_up":   {"rotation": [-49.7, 83.7, -165.9]}} },
  "hand_l":  { "bone": "LeftHand",   "by": "hand",  "carry": {"blade_up":   {"rotation": [-47.9, -116.6, 177.4]}} },
  "back":    { "bone": "UpperChest", "by": "height", "offset": [0, 0.10, -0.12], "rotation": [0, 0, 135] },
  "hip_l":   { "bone": "Hips",       "by": "height", "offset": [-0.17, -0.05, 0.0], "rotation": [0, 0, 100] },
  "hip_r":   { "bone": "Hips",       "by": "height", "offset": [ 0.17, -0.05, 0.0], "rotation": [0, 0, -100] },
  "head":    { "bone": "Head",       "by": "height", "offset": [0, 0.0, 0], "rotation": [0,0,0] },
  "forearm_l": { "bone": "LeftLowerArm", "by": "height" }
}
```

- `by: "hand"` offsets are **fractions of `finger_m`** (already in `weapon_grip`; fist point = 0.38 along the fingers and 0.13 toward the palm); `by: "height"` offsets are **fractions of body height**. Numbers in the file are authored once per *body plan* and multiplied out when the record is built, so a new body that declares its plan and its `finger_m` gets working sockets with no hand tuning.
- The `[...]` numbers for the back and hips above are **placeholders to be tuned by eye in the test chunk (§7)**; only the two hand rotations are measured.
- **Defaults per body plan** go in `data/gear/body_plans.json`, using the same `body_plan` names as the fit research (`slim_biped`, `heavy_biped`, `tailed_digitigrade`, `squat`, `giant`) so the two systems share one field **[compatible with r_fit REPORT §3.2]**:
  - All plans on the shared 65-bone skeleton share the *hand rotations* (§4 shows the same numbers worked on a 2 m, a 1.9 m and an 8 m body).
  - `giant` just multiplies height-based offsets by its height; hand-based ones follow its bigger `finger_m` automatically.
  - `tailed_digitigrade`: hip sockets move forward of the tail root (a `hip_*` offset override, tune by eye).
  - `squat` (frog, crab, moth): hands may not exist or be tiny; list `hand_r` and `back` only and let items that need a socket the body lacks show "can't carry yet" (same kind message as the fit rules).
- **How the hand rotation is made (so new rigs work):** a small bake tool plays the body's Idle, reads the hand bone's real direction, and solves the rotation that puts the item's +Y up (tilted by the `carry` recipe) with its +Z forward. That is the exact calculation I ran (§4). The baked numbers go into the body record; the game reads numbers, not the solver. Re-run the tool when the rig or the Idle pose changes. If a body ever needs a hand-tweak, `"adjust": [dx,dy,dz,rx,ry,rz]` sits on the socket and survives a re-bake.
- Per-hold recipes: `blade_up` (tilt 20° forward), `blade_forward` (spears, tilt 80°), `two_hand` (main hand `hand_r`, second hand goes to `grip_2` later by IK), `shield` (forearm), `bow` (left hand, limb vertical). Idle/Walk/Sprint are all checked (§4); *attack* clips will move the weapon whatever you do, which is the point.

### 3.4 Size rule (`scale_rule`)

Today: offset and scale = body height / `made_for_height_m` when the body has no `weapon_grip`; bodies with `weapon_grip` use the hand-size offset, and the scale is still `grip.scale × (h / made_for_height_m)`. Keep it, but name it:
- `height` (default for weapons): item scale = body height ÷ `made_for_height_m` (a 2.05 m axe on the 8 m giant becomes 3.9× — big, like his maul; the fist point is hand-size-based, so it stays in his hand).
- `none` (rings, coins, held props that should stay human-sized).
- `fixed:1.5` (a named exception).
This keeps the weapon's *grip thickness* about right for the hand, which the manual already notes ("hands about 35% smaller on 65-bone bodies") **[inference: the check in §7 measures it]**.

### 3.5 The one owner of "equipped", and the signal path

Today (good): roster `outfits[outfit].gear` is the only record of what is worn; `equip()` writes it and calls `apply_gear()`; the screen refreshes on `roster_changed`. Make it formal:
1. **Owner:** `character_roster.gd` only. The bag/inventory screen asks it; nothing else keeps a "currently held" copy. The avatar's `record.weapons` is the *body's default* only (the fallback for an empty hand).
2. **Signal:** add `gear_changed(uid, slot_id, item_id)` on the roster, emitted by `equip()`. `Gear.apply` runs from that one signal for the world avatar **and** for any avatar that is built later (see 4.2). The turntable keeps using `roster_changed`.
3. **Rebuild rule:** an equip rebuilds only the attachment for the changed slot (as `set_hand_weapon` does now), never the whole avatar.
4. **Re-apply on build:** `avatar_controller.switch_to` (or `avatar.build`) asks the roster to apply the active gear after every build. Today only `roster.apply_active` does.
5. **Honest empty and missing:** an item with no 3D file shows a **stand-in** in the hand (the code already has `_standin_weapon`), never the body's old weapon. "Empty hand" is a different, explicit state.
6. **Test (the one that would have caught it):** equip each of the 30 items in main/off hand on each body; assert `avatar.weapons[i].get_parent().name == "hold_" + item_id` (or its stand-in) and that it differs from the previous one.

### 3.6 The import-time check that catches sideways items

A small check, in two layers, run whenever a gear `.glb` is added or changed (an `EditorScenePostImport` script, plus the same code as a headless test over `data/gear/items.json`):

| Check | Pass rule | Today's results **[measured]** |
|---|---|---|
| Grip at origin | The origin lies within the haft, i.e. bbox min.y < 0 < max.y and the origin is within 10% of the length of the thinnest part of the haft (the slice with the smallest cross-section around the middle). | The 10 `hy_fit` files fail (min.y = 0). The 3 armoury files pass. |
| Long axis = Y | The bbox's largest extent is on Y (for `hold` weapons). | 12 of 13 pass; sneezecannon (a gadget) is longest on Z (2.07 m). |
| Edge on +Z | The head's reach beyond the haft line is greater on +Z than −Z, and thin axis is X (flats ±X). | The 3 armoury files pass; kingbreaker/thunderjaw/worldsplitter fail (thin axis Z); riftreaper's head reaches toward +X (fail). |
| Scale | Length within 0.5× to 2× of `made_for_height_m × 0.5 ± ...` (a sanity band by kind). | to be set per kind in the test chunk. |
| Record agrees | `grip.socket` exists in the body-plan defaults; `id` matches the file name (§5.3). | n/a |

**How the tools fit:** add a `--kind weapon` branch to `hy_fit --rig off` that calls the orient/grip code in `weapons_fit/src/weapon_fit.py` (handle straightening, `--grip` fraction, edge toward −Y in Blender = +Z in Godot), so a weapon leaves the fit tool already obeying the rule. Armour/gear kinds keep their own origin rules from the table in 3.1. **Not verified:** that `weapon_fit.py` works on the Hunyuan shapes (it was only tested on a re-oriented copy of the large axe).

---

## 4. Why the current weapon is sideways, and doesn't swap

### 4.1 Sideways (the numbers)

`avatar.gd:171-174` sets `grip.rotation_degrees = rotation` from `weapon_grip.rotation_right = [0,0,-90]`. A −90° turn about Z sends the item's +Y (handle → head) onto the hand's +X, the knuckle line. In the T-pose rest frame the hand's +X points **forward**; so the blade points forward. The item's +Z (edge) lands on the hand's +Z (palm direction), which in the hanging Idle arm points sideways.

I measured the grip node in the world on the five bodies (`axis_probe.gd`, headless, Godot 4.7.2; "fwd" is the avatar's facing):

| Pose | Item +Y (handle→head) | Item +Z (edge) |
|---|---|---|
| Idle, **today**, all five bodies | forward 0.87 / up 0.49 | forward 0.01 / **side −0.98** |
| Idle, **proposed rotation** | forward 0.34 / up **0.94** | forward **0.94** / side 0.00 |
| Walk, proposed | forward −0.25 / up **0.97** | forward 0.93 / side −0.28 |
| Sprint, proposed | forward −0.24 / up **0.97** | forward 0.84 / side −0.52 |

(Same numbers on korvax_card, gorran_card, s09_drak, s19_valka for the right hand; the left hand of korvax_card was solved the same way and gives up 0.94 / forward 0.94 in Idle.) So "knuckle line along the handle" is a fine *fist* but it is the wrong *world direction*: the item should be authored against what the hand does in the pose the character spends its time in, then the same rotation holds for walk and sprint because they share the arm swing's mean pose.

- The same rotation on all four tested 65-bone bodies means a single constant is right for the family; `weapon_grip.rotation_right/left` only needs changing in four JSON files (or once in the future `body_plans.json`).
- The pre-65-bone `korvax` and `gorran` records were not retested: their hand bones have the same rest frame **[measured]**, but I did not solve them.
- **Not checked:** how it *looks* (I ran no render; the numbers are from the scene tree). Attack clips were not measured. The fist position (the offset) was not re-measured after changing the rotation: the offset sits in the bone frame, so it is unchanged, but the handle runs through the fist in a different direction now, which a screenshot at the stage (`tools/hand_shots.gd`) must confirm.

### 4.2 Doesn't swap

| # | Cause | Where | Fix |
|---|---|---|---|
| A | **27 of 30 items have no 3D file**, so an equip changes nothing on the body. The bag shows a "3D later" mark (`bag_tab.gd:125`, `character_screen.gd:649`), but the player doesn't read it as "this item has no model". | `items.json` (`model: ""`), `gear.gd:112-116` | Stand-in weapon for any item without a file (§3.5.5), and wire the ten fitted weapons in (after the axis fix). |
| B | The empty-hand fallback and the "no model" fallback are the same code path, so they look identical. | `gear.gd:116` | Separate them: `""` item = body's weapon; unmodelled item = stand-in. |
| C | **K-cycling / the card picker switch bodies without re-applying gear.** `avatar_controller.switch_to` builds a new avatar (body's own weapons) and emits `character_changed`. The roster listens (`_on_body_changed`, `character_roster.gd:547-556`) and calls `apply_gear()`. **Gap:** `picker_grid.gd:454` and `card_picker.gd:63` also call `switch_to`; they work only if the roster is connected. The roster connects only after `apply_active` runs once the player exists (`:534-539`). If a body switch happens before that, or the roster's `_ctl` is stale after a scene change, gear is not applied. | `avatar_controller.gd:171-194`, `character_roster.gd:520-540` | Re-apply from the build (§3.5.4). Add the test in §3.5.6. **Not proven to fail today; I read it, I did not trigger it.** |
| D | The saved/loaded game and the combat node hold the avatar by reference (`player_combat.gd:68`); `apply_gear` re-sets it, fine for swaps, but a body change must also refresh `weapon_ribbon` (it reads `avatar.weapons` each frame, so it follows). | `weapon_ribbon.gd:20,51` | No change. |

**Cause A explains the report "bugged to not change when you pick a new weapon or item" for the thirty items shown**; cause C is a second, rarer way to lose a swap; I did not reproduce C.

### 4.3 The smallest fix vs the proper build

| | Smallest fix (about 1-2 hours) | Proper build (about 1-2 days) |
|---|---|---|
| Sideways | Change `rotation_right` and `rotation_left` in the four `weapon_grip` blocks to the measured numbers; screenshot the 4 bodies in Idle and Walk. | Sockets block + bake tool + body plans file (§3.3); items carry `carry`/`hold`; the check (§3.6). |
| Swap | In `Gear.apply`, if the item exists but has no 3D → call `set_hand_weapon` with a stand-in spec (`file: ""` already triggers `_standin_weapon`). Keep length from the item (`grip.length_m`). | `gear_changed` signal; re-apply on every build; stand-ins; the 30-item test. |
| New weapons | Hand-rotate each of the 10 files' root once in Blender (apply rotation, move origin to the grip). | Join `hy_fit` and `weapon_fit` so fitted weapons come out right. |
| Result | Fixes the three existing weapons and makes all 30 picks visible. New models need hand work. | New bodies and new weapons need no hand work. |

---

## 5. Item record v2

### 5.1 Fields

```json
{
  "id": "wpn_kingbreaker",             // stable forever; never shown; never changes when the name does
  "legacy_ids": ["g01_kingbreaker"],   // old ids still accepted by the save loader
  "kind": "weapon.sword",              // picks shared defaults (the "prefab"); 'weapon.axe', 'armour.chest', 'trinket'
  "name_key": "item.wpn_kingbreaker.name",     // display text lives in data/text/en.json; fallback shows the id
  "desc_key": "item.wpn_kingbreaker.desc",     // one or two lines for the bag
  "lore_key": "item.wpn_kingbreaker.lore",     // placeholder; empty today ("We can create lore later")
  "slot": "main_hand",                 // paper-doll slot it fills (accepts-list in slots.json)
  "mount": "hand_r",                   // where it is worn/held: a socket id from the body plan (hand_r, hand_l, back, hip_l, hip_r, head, forearm_l...)
  "sheath": "back_diag",               // where it sits when not drawn (optional)
  "rarity": "common",                  // common | fine | rare | epic | unique   (dial in rules.json)
  "tags": ["blade", "two_hand", "heavy"],
  "icon": "res://assets/gear/wpn_kingbreaker/wpn_kingbreaker_icon.png",
  "model": "res://assets/gear/wpn_kingbreaker/wpn_kingbreaker.glb",
  "appearance_id": "app_kingbreaker_base",    // looks, separate from item id (manual rule)
  "grip": { ... },                     // §3.2
  "fit": { ... },                      // r_fit REPORT §3.3 unchanged: layer, cuts, plans, species, class, exclusive_to, needs, avoids, hides, weight
  "source": { "sheet": "g01", "artist": "", "made": "2026-10-12" }   // old g01_ prefix moves here; a record of origin, not part of the id
}
```

- **Everything else about fit stays as proposed in r_fit §3.3** (`fit.layer/cuts/plans/...`): the two blocks do not overlap (`fit` = who can wear it, `grip`/`mount` = where it goes). **[compatible]**
- **Required for every item:** `id`, `kind`, `slot`, `mount` (or `none` for pure inventory goods), `icon`, `name_key`. `model` may be empty (stand-in). A test fails if any of the required ones is empty.
- **"Info on the item"** = `name_key` + `desc_key` + `tags` + `rarity`. The text lives in one file (`data/text/en.json`: `{"item.wpn_kingbreaker.name": "Kingbreaker", ...}`), so renaming never touches ids and a second language is one more file. Missing text shows the id, never blank [S: [NeoForge i18n](https://docs.neoforged.net/docs/1.21.10/resources/client/i18n)].
- **`mount` vs `slot` words:** `slot` = which box on the paper doll. `mount` = which socket on the body. They differ for a weapon (slot `main_hand`, mount `hand_r`, sheath `back_diag`). For things you **ride**, use the word `ride` and the socket name `seat` so the two never collide (§6).

### 5.2 The id rule

`<three-letter-kind>_<snake_name>`, lowercase: `wpn_kingbreaker`, `arm_wardmantle`, `trk_echo_decoy`, `mov_dune_skimmer`, `bck_ash_shroud`. Rules:
- The id is **permanent**. If the display name changes (Tyler renames "Kingbreaker"), only `en.json` changes. A *different* item gets a *different* id; a remade version of the same item keeps its id and gets a new `appearance_id`.
- Short: under 24 characters, so the secret scanner and the save-id rule from the manual both stay quiet (`wpn_` + up to 20).
- The old `g01_`/`g02_` prefix is the **art sheet number**, not a property of the item; if a sheet is redrawn the id would lie. It moves to `source.sheet`.
- Files take the id: `assets/gear/<id>/<id>.glb`, `<id>_icon.png`, `<id>_albedo.png`. A test checks that a record's `model` and `icon` paths contain its `id`, and that no `.glb` in `assets/gear/` is unreferenced.

### 5.3 Migration from today's `items.json`

1. Add `data/gear/id_aliases.json`: `{"g01_kingbreaker": "wpn_kingbreaker", ...}` for all 30 (mechanical rename; the three `w_*` items map to `wpn_korvax_axe_large` etc.).
2. Add the new fields with defaults per `kind` from `data/gear/kinds.json` (slot, mount, rarity "common", `hold`, `carry`); so the first pass only needs: kind, name, icon.
3. `Gear.item(id)` resolves aliases first; saves load through the alias table, then rewrite themselves on the next save. Keep `legacy_ids` in the record until a release has passed.
4. Move picture files with `git mv`-style renames (the app is not in git here: keep a copy, rename, run `--import`, run `tests/run_all.sh`).
5. Names: the 30 items currently have *no names on purpose* ("pictures and slot only"). Tyler or a helper writes `en.json` lines; until then the bag shows the id (readable: `wpn_kingbreaker`).
6. Do the file renames and the id change in **one** commit with the alias table, so no save breaks.

Slots: `slots.json` has no shoulder, waist or wrist slot (r_fit noted this). Adding slots later is a data change; sockets for them (`shoulder_l`, `belt`) are body-plan data, so nothing here blocks them.

---

## 6. Mounts and props (for later)

- Gear mounts (items on a body): `hand_r`, `hand_l`, `back`, `hip_l`, `hip_r`, `head`, `forearm_l`.
- Ride mounts (a body on a creature): the rideable has a `seat` socket (on a spine bone of the creature) and the rider uses its own `pelvis_seat` socket. Attach with relative offset (never "keep world"), and let a `ride` pose clip place the legs; animate the bone the seat hangs on if the seat must move [S-snippet: [UE answers](https://answers.unrealengine.com/questions/804853/view.html)]. Add a `ride_height_m` and a `saddle` socket to the creature record when this is built.
- Props held as tools (lantern, torch, fishing rod): same item record, `kind: "prop"`, `mount: hand_l`.
- Sheathed items: draw/sheathe is a swap of `mount` between `hand_r` and `sheath`; the trail and hit logic read `avatar.weapons` only for held ones.

---

## 7. The smallest test (chunk)

**Chunk A1 (no GPU, about 2 hours):** prove the rotation and the swap with what exists.
1. Edit (in a copy) the four `weapon_grip` blocks to the measured rotations. Run `tools/hand_shots.gd` for each body in Idle and Walk. **Pass:** the blade is within 25° of vertical in Idle and Walk, the edge faces forward within 30°, the handle line is within 6 cm of the hand bone (the existing weapon-grip test in `test_character_screen.gd` keeps passing).
2. Make `Gear.apply` show a stand-in for any item without a 3D file. **Pass:** equip each of the 30 items on korvax_card; 30 different `hold_*` names; the previous weapon is gone each time; `weapons.size()` never exceeds the number of hands.
3. Call `switch_to` on all bodies (K cycle, card picker). **Pass:** after each switch the worn items are still held.

**Chunk A2 (about 1 day, one tool run per weapon, no new GPU shape):** put the ten fitted weapons into the game correctly.
1. Run `weapon_fit.py` (or the new `--kind weapon` in `hy_fit`) over the ten shapes. **Pass:** each file passes the §3.6 table; each is in `items.json` with `model` set.
2. Check on 4 bodies in Idle, Walk and an attack clip. **Pass:** blade up in Idle, handle within 6 cm of the fist, the giant's weapon scaled by height.
3. Time and VRAM: the fitting step is CPU Blender; it should not need the GPU (the shapes already exist) **[inference]**.

**Chunk A3 (about 1-2 days):** the proper build (§3.3, §3.5, §3.6, §5): `body_plans.json`, bake tool, `gear_changed` signal, item record v2 with aliases, `en.json`, import check, `back` and `hip` sockets, sheathe/draw swap. Tune the placeholder back/hip numbers by eye on three bodies with a `Marker3D`-style debug axis item.

---

## 8. Costs and lock-ins

| Choice | Cost now | Cost later | Forces a rebuild if wrong? |
|---|---|---|---|
| Item axis rule (§3.1) | Zero for the 3 working weapons; one fix per fitted weapon | None; every future tool targets it | The files; an axis change later means re-exporting every item. **Pick it now; it matches the engine's +Z front rule.** |
| Id rule `kind_name`, never changed (§5.2) | One alias table and one rename pass | Prevents save breaks | Renaming ids later breaks saves unless the alias table stays forever. **Keep the alias table permanently.** |
| Text in `en.json`, not in records | Small | Language, lore and renames free | Low |
| Grip rule in data, file origin = grip | Small | Does not rely on Blender empties' rotations surviving import (reported problem) | Low |
| Hand rotation baked per body by a tool | One tool (about 100 lines of GDScript, the solver I already wrote) | New rigs work; a new Idle pose needs a re-bake | If the Idle clip changes a lot, re-bake; wrong numbers show up in the §3.6 test |
| `mount` word vs `ride` word | None | Avoids a name clash | Low |

---

## 9. What I couldn't verify

- **How it looks.** I measured directions in the scene tree, headless; I rendered nothing. The stage screenshots (`tools/hand_shots.gd`) have to confirm the fist and the blade.
- **Attack clips** (the weapon will swing; whether it stays sensible mid-swing was not measured).
- **The old Korvax/Gorran records** (non-card, 99/71 bones): same hand rest frame, rotation not solved for them.
- **Cause C** (a lost swap after a body switch) is from reading code, not from reproducing it.
- **Whether `weapon_fit.py` works on the Hunyuan shapes** (only tested on a re-oriented axe).
- Source weaknesses: the Unreal/Unity/Babylon/Spine claims are forum threads or search summaries; Skyrim's tag table comes from one modding wiki page; there is no source for the giant/small recipe (my inference, from our own data). The glTF-empty-rotation bug is one forum post and may be fixed in 4.7.
- **Not looked at:** whether picking up a weapon in the world (loot) uses the same path; `inventory.gd` has its own bag list (the *bag* is separate state from the *worn* gear, and the move between them is in `equip_from_bag`; it looked right but I did not step through it).

---

## What to build first

**Chunk A1, in this order, about 2 hours, no GPU, nothing downloaded.**
1. Put the measured rotations into the four `weapon_grip` blocks and look at the stage shots (fixes "sideways" for the three working weapons).
2. Make unmodelled items show a stand-in instead of the body's weapon (fixes "doesn't change" for the 27 items), plus the equip-every-item test.
3. Re-apply gear after every body switch.

**Lock-ins to watch:** (a) agree the axis rule (§3.1) *before* any more weapons are fitted, because every file depends on it; (b) pick the id rule (§5.2) before the first save with new ids; (c) keep the alias table forever. After A1, do A2 so the ten fitted weapons arrive correct, then A3.

*Decisions for Tyler:* (1) Is "handle at origin, +Y up the haft, +Z edge" the axis rule? (2) Is `wpn_kingbreaker`-style (kind prefix + name) the id rule? (3) Should an item with no model show a placeholder weapon in hand (my recommendation) or stay as is?

---
## Decisions (Tyler, Oct 12, 7:55 pm)
- **Id rule:** typed readable ids (`wpn_kingbreaker`, `arm_leaf_pauldron`, `drop_scale`, `mnt_dune_skimmer`) for code and file names, **plus** a separate `catalogue_id` field holding the Studio Library's own stable number. Neither is derived from the other. Old `g01_` ids live in an alias table.
- **No model yet:** the character holds a stand-in of the same kind (plain sword, axe, bow, staff, shield) so a swap is always visible.
- **Order:** the small fix (grip rotations, the fit tool's orient step, stand-ins) ships in v3.4; the full attach system (sockets per body plan, item records v2, the import check) is its own chunk after the bug pass.
- **Lore:** not now. Every asset record (drops, gear, weapons, mounts) carries id, catalogue_id, name, short description, slot or mount, rarity, icon, model, grip, tags.
