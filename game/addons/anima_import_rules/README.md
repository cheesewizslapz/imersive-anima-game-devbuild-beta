# Anima import rules

A small Godot add-on (Claude, Oct 11, 2026). It runs on every 3D model as Godot imports it and applies the studio's tags. **A model with no tags imports exactly as before**, so kits of any style stay as they are (the game has no single style). That includes material names: a kit's `Toon_Skin` or `leafsDark` material is left alone (see *Material names* below).

## Where tags come from

In Blender: select the object > **Object Properties > Custom Properties > New**, set the name and value. When exporting the GLB, tick **Include > Custom Properties**. (The piece factory does both for you.) Tags on the mesh data work too; tags on the object win if both have one.

## The tags

| Tag | Example | What it does |
|---|---|---|
| `look` | `toon` | Gives the piece the anime toon look (banded light plus ink outline), keeping its colours and glow. See-through materials (glass, cut-outs) keep their own material, because the toon shader is solid. |
| `look` | `foliage` | Swaying cut-out leaves (the foliage shader): keeps the leaf picture and colour, the lowest point stays still and the top sways most (the rule reads the model's height). |
| `sway` | `hang` | With `look = foliage`: a hanging plant (vine, hanging basket). The top stays still and the bottom sways. |
| `outline` | `0` or `4` | `0` (or `false`) = no ink line; a number = line width in pixels. Default 3. |
| `outline_normals` | `centre` | For boxy pieces whose line breaks at the corners: `centre` pushes the line out from the middle. `smoothed` needs smoothed normals written into the model's vertex colour, which **nothing produces yet** (the piece factory does not); without them the line falls back to the normal one. |
| `group` | `plants, outdoor` | Adds the piece to Godot groups, so scripts can find all of them at once. |
| `view_distance` | `40` | Hides the piece beyond this many metres (with a small margin so it doesn't flicker). `view_fade` = `true` fades instead of popping (costs a little more). |
| `gi` | `off` | Bounce-light mode: `off` for moving things (robots, floating props), `static` for walls and floors (the default), `dynamic` for VoxelGI-lit movers. |
| `shadow` | `off` | Stops the piece casting shadows. |
| `react` | `glow` | Adds an invisible bubble (ReactZone) the player can walk into, for the proximity-trigger idea. `radius` sets its size in metres (default 2). It only listens for the player layer (layer 2), so walls never set it off. What it says or does is attached later. |
| `collision_layer` | `creatures` | Puts the piece's collision on a named layer: `world` (1), `player` (2), `creatures` (3), `reactors` (4), or a number. Works on a collision-only stand-in (`-colonly`, `-convcolonly`, what the piece factory makes) and on a `-col` mesh (the body Godot adds under it). |

## Material names (only in our own files)

In a file that carries at least one Anima tag (`look`, `outline`, `outline_normals`, `sway`, `react`, `view_distance`, `view_fade`, `collision_layer`, or the piece factory's `assembly_id` / `part_id`), material names work as shortcuts:

- `toon_...` (for example `toon_metal`): that material gets the toon look, like `look = toon`.
- `leaf_...` (for example `leaf_green`): that material becomes swaying foliage, like `look = foliage`. `leaf_hang_...` makes it a hanging plant.

The names must be lowercase with the underscore (`Toon_Skin`, `toonish` or `leafsDark` do nothing), and in a file with no Anima tags names are ignored completely, so outside kits never change. To toon a whole outside kit on purpose, use **Toon Whole File** below.

Collision itself still comes from Godot's name endings: `-col` (keep the mesh, add collision), `-colonly` (collision only), `-convcol`, `-noimp` (skip), `-navmesh`, `-occ`. Duplicates like `Wall-col.001` still work. The ending must be last: `Crate-col-lod0` does not work.

## Per file (Import dock)

- **Anima > Apply Rules**: untick to import a file with no rules at all.
- **Anima > Toon Whole File**: tick to give every piece in that file the toon look (for example a whole kit). See-through materials still keep their own material.

After changing a rule or a tag, re-import the file (select it in the FileSystem dock > Import dock > Reimport).
