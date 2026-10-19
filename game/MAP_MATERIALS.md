# Map material candidates from Studio Library

October 16, 2026. Tyler requested use of the existing catalogue for map texturing. These are locally verified candidates, not final visual selections or newly applied materials.

Library: `C:/LocalStudio/Catalogue/data/catalogue.db`. Launcher: `C:/LocalStudio/Catalogue/Start-Library.cmd`. Search by title below. The catalogue holds 16,732 records and 2,880 texture records; all 2,880 main texture files resolved locally on October 16 after mapping the database prefix `Assets/third_party/` to the actual disk folder `Assets/THIRDPARTY/`. The database paths are not literal disk paths. Do not mistake the older Garage Catalogue or Creative Atlas exports for the current library.

| Surface to review | Library title | Record ID | Local asset folder under C:/LocalStudio/Assets/THIRDPARTY/ |
|---|---|---|---|
| Island tops and forest soil | Forest Floor | 30246608de87 | polyhaven/textures/forest_floor |
| Root/stone transitions | Mossy Rock | d8a34e6d7d1f | polyhaven/textures/mossy_rock |
| Island undersides and cliffs | Rock Face | d4856bad807d | polyhaven/textures/rock_face |
| Rocky shore and slopes | Rocky Terrain | 3f246df5098f | polyhaven/textures/rocky_terrain |
| Riverbed stones | Dry River Pebbles | 0c50b338ae10 | polyhaven/textures/dry_river_pebbles |
| Riverbed rock | Dry Riverbed Rock | e8ac1ffef897 | polyhaven/textures/dry_riverbed_rock |
| Bark comparison | Bark Brown 01 | 2896e8f2b973 | polyhaven/textures/bark_brown_01 |
| Bark comparison | Bark Willow | 05030b2e600d | polyhaven/textures/bark_willow |
| Moss coverage | Moss 001 | 555eba483123 | ambientcg/material/Moss001 |

Inspect the actual maps and library previews before choosing. Preserve each record's source, license metadata and existing pack license files when adopting it. Match normal-map convention, roughness/packed-channel usage and physical repeat size to Godot; verify close-up, distant and repeated surfaces in the game. A file being in the catalogue does not prove it already looks right on this map.

Apply a small representative terrain/root/island sample first. Keep the successful pass 9 bark until a measured comparison justifies a replacement. Coordinate the material pass with the lower island layout and island-fed water routes in [WORLD_TREE_PLAN.md](WORLD_TREE_PLAN.md).

## Applied in the October 16 polish pass

Forest Floor record `30246608de87` is now copied to `assets/world_tree_v4/ground/forest_floor_diff_2k.jpg` and blended locally around the World Tree by the existing Terrain3D shader. No extra surface/decal mesh is used. The catalogue identifies its source as Poly Haven, source URL `https://polyhaven.com/a/forest_floor`, licence `CC0 1.0`. The existing mossy-rock island maps remain in use.

The title uses `Kenney Future Narrow.ttf` from `Assets/THIRDPARTY/kenney/ui-pack-sci-fi/Font/`. It is bundled in `assets/ui/fonts/`, with the pack's original `License.txt` copied as `Kenney-License.txt` (CC0). Tyler rejected the old ornate Anima crest; it is removed from the active start-screen UI.
