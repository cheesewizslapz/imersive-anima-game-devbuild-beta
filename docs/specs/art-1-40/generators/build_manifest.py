"""Write the art track's manifest: <game>/data/campaign/art_manifest.json (owned by the art track; the build lead wires it).
Reads the generator reports beside the source .blend files. python -I build_manifest.py"""
import json, os, hashlib, datetime
SRC = r"C:\LocalStudio\Assets\original\art-1-40"
GAME = r"C:\LocalStudio\GameEngine\immersive-anima-v4.3"
ART = os.path.join(GAME, "assets", "art")
def rep(n):
    p = os.path.join(SRC, n)
    return json.load(open(p)) if os.path.exists(p) else {}
mats, tools, env, rs, blds = rep("report_materials.json"), rep("report_tools.json"), rep("report_env.json"), rep("report_reskin.json"), rep("report_buildings.json")
marks = json.load(open(os.path.join(ART, "tools", "item_markers_tools.json")))["items"]
mk = {m["item_id"]: m for m in marks}
LIC = "Studio original (art-track generator, 2026-10-20). Uses Tyler's own woodland textures (bark, fibre, leaf, moss, vine) extracted from a copy of his Anima_WoodlandSet_v9.blend; no third-party content."
rows = []
def row(id_, kind, runtime, source, tris, tex, markers, note, extra=None):
    r = {"id": id_, "kind": kind, "runtime_path": runtime, "source_path": source, "tri_count": tris, "texture_size": tex,
         "markers": markers, "licence": LIC, "accepted": False, "review_note": note}
    if extra: r.update(extra)
    rows.append(r)

for i, v in sorted(mats.items()):
    row(i, "material_item", f"res://assets/art/materials/PRP_{i}.gltf", "Assets/original/art-1-40/materials_1-40.blend (generators/gen_materials.py)",
        v["tris"], "256 shared (assets/art/_textures)", [],
        f"Built, not accepted. {v['name']} (band {v['band']}, {v['canon_category']}); pickup/world model, origin at feet, {v['dims_m']} m. Band variants are mostly tints of one shape. Untested in a live scene.",
        {"icon_path": f"res://assets/art/icons/T_ICON_{i}.png", "icon_size": 256})
for i, v in sorted(tools.items()):
    m = mk.get(i, {})
    row(i, "tool", f"res://assets/art/tools/PRP_{i}.gltf", "Assets/original/art-1-40/tools_1-40.blend (generators/gen_tools.py)",
        v["tris"], "256-512 shared", [x["name"] for x in m.get("markers", [])] + ([x["name"] for x in m["off_part"]["markers"]] if m.get("off_part") else []),
        f"Built, not accepted. {v['name']} ({v['family']}, hold {v['hold_class']}, skills {v['skills']}). Axis rule oq20-provisional-1 (origin Grip_Main, +Y up the haft, +Z edge). Marker positions in assets/art/tools/item_markers_tools.json. Grip/hold untested on the skeleton; no hold-validator run.",
        {"icon_path": f"res://assets/art/icons/T_ICON_{i}.png", "icon_size": 256, "marker_file": "res://assets/art/tools/item_markers_tools.json"})
ROLE_NOTE = {"kit": "Modular kit piece, origin at the grid corner; 4 m module, 3 m storey; wall runs +X, inside toward +Y (glTF: -Z)."}
for i, v in sorted(blds.items()):
    role = v["role"]
    row(role if role not in ("kit",) else i, "building" if i.startswith("BLD_") else "station_or_prop", f"res://assets/art/buildings/{i}.gltf",
        "Assets/original/art-1-40/buildings_1-40.blend (generators/gen_buildings.py)", v["tris"], "256 shared", [],
        f"Built, not accepted. {i}: {ROLE_NOTE.get(role, 'origin at feet')} dims {v['dims_m']} m. {v['collision_boxes']} '-colonly' collision boxes (Godot import makes static colliders). "
        + ("Upper floor at +3 m (bed at floor + 3 m, canon). Stair well: the upper floor module over the stair is not cut; open it when placing. " if i == "BLD_OCF_INN_DENA" else "")
        + ("No LOD yet; use visibility ranges or add LOD before placing many. " if v["tris"] > 15000 else ""),
        {"asset_name": i})
lodp = lambda i, v: f"res://assets/art/env/{i}_LOD1.gltf" if v.get("lod1_tris") else None
for i, v in sorted(env.items()):
    row(i, "set_dressing", f"res://assets/art/env/{i}.gltf", "Assets/original/art-1-40/env_woodland.blend (generators/gen_env.py)", v["tris"], "512 leaf atlas + 256 shared", [],
        f"Built, not accepted. {v['role']}, origin at the base, {v['dims_m']} m.", {"lod1_path": lodp(i, v), "lod1_tri_count": v.get("lod1_tris")})
for i, v in sorted(rs.items()):
    row(i, "set_dressing_reskin", f"res://assets/art/env/{i}.gltf", "Assets/original/art-1-40/env_reskin_woodland.blend (generators/gen_reskin.py)", v["tris"], "256 shared", [],
        f"Built, not accepted. Woodland reskin of {v['source']} (original untouched): flat colours -> textured bark/moss/vine/glow, box-projected UVs added to {v['uv_added_meshes']} meshes.",
        {"reskin_of": v["source"]})

SD = [
 {"area": "OPEN_HOME (homestead yard, ~40 m around the house)", "adds_to": "pilot Thaelun forest core and homestead (kept)",
  "assets": ["ENV_WL_PathEdgeStones", "ENV_WL_GlowcapCluster", "ENV_WL_BellFlower", "ENV_WL_GiantHeartLeaf", "BUILD_01_PLANTER", "BUILD_01_LAMP"],
  "density": "path edges every 1.2-1.6 m along both sides of yard paths; 3-5 bell-flower and glowcap clumps per 10 m of path; 2-4 giant heart leaves at the house corners and the well",
  "rules": "keep 2.5 m clear on paths and 4 m around doors and the yard table (OPEN_HOME_TABLE); no shadows on ground details (cast_shadow off); glowcaps on the shaded side of rocks/roots",
  "budget": "ground details < 700 tris each; MultiMesh the path stones and glowcaps"},
 {"area": "OPEN_FOREST (woodland around the homestead, the enclosed first forest)", "adds_to": "existing Thaelun forest; replaces open flat gaps",
  "assets": ["ENV_WL_TallVinePillar", "ENV_WL_MidUmbrella", "ENV_WL_FiddleFern", "ENV_WL_GiantHeartLeaf", "ENV_WL_RootArch", "ENV_WL_FallenLog", "ENV_WL_RockOutcrop",
             "ENV_RS_tree_titan_buttress_a_Woodland", "ENV_RS_tree_titan_buttress_b_Woodland", "ENV_RS_tree_lantern_twist_a_Woodland", "ENV_RS_tree_giant_mushroom_a_Woodland"],
  "density": "three layers per 30 x 30 m cell: 1-2 tall canopy trees (TallVinePillar or reskinned titan buttress), 3-5 mid trees (MidUmbrella, lantern twist), 12-20 understory clumps (fiddle fern, giant heart leaf); one root arch or fallen log per 40 m of trail as a sightline break; rock outcrops on slopes > 15 degrees",
  "rules": "trail stays 3 m wide; every 25-40 m of trail turn the view with a root arch, outcrop or tall trunk so the forest stays enclosed (canon ch31: the World Tree stays hidden until the earned reveal); giant mushrooms only in damp hollows (max 1 per 60 m); never on the reveal sightline",
  "budget": "tall trees cast shadows, mid trees and understory do not; LOD1 files provided for trees/rocks/roots/logs: switch at 45-60 m; understory visibility range 60 m; total shadow casters per 30 m cell <= 4"},
 {"area": "R01 woodland road to Old Crown Ford", "adds_to": "road verges",
  "assets": ["ENV_WL_PathEdgeStones", "ENV_WL_RockOutcrop", "ENV_RS_shrub_jungle_green_Woodland", "ENV_RS_shrub_jungle_teal_Woodland", "ENV_RS_flower_orb_Woodland", "ENV_RS_flower_spiral_Woodland", "ENV_WL_FallenLog"],
  "density": "verge shrubs every 6-10 m alternating sides; one outcrop or fallen log per 50 m on the outer side of bends",
  "rules": "keep the cart width (3.5 m) clear for Bartle's wagon; flowers only in sunny gaps",
  "budget": "shrubs no shadows beyond 25 m"},
 {"area": "P01 Old Crown Ford (roadside ford town)", "adds_to": "replaces KayKit stand-in buildings (asset_bindings BLD_OCF_*) and Kenney stalls",
  "assets": ["BLD_OCF_INN_DENA", "BLD_OCF_CIVIC_ROOM", "BLD_OCF_WORKSHOP", "BLD_OCF_HOME_A", "BLD_OCF_HOME_B", "BLD_OCF_RIVER_STORE", "PRP_MARKET_STALL_OCHRE", "PRP_MARKET_STALL_TEAL", "PRP_MARKET_STALL_RUST", "ENV_RS_tree_titan_buttress_a_Woodland"],
  "density": "canon ch46: offset garden lanes and uneven plots with giant trees between them (one reskinned titan buttress tree per 2-3 plots); stalls in groups of 2-4 on the road frontage",
  "rules": "door fronts 4 m clear; kit modules snap to a 4 m grid but rotate plots 5-20 degrees off the road so lanes are not a ring or grid (canon ch57: no ring/grid template)",
  "budget": "assemblies are 19k-56k tris with no LOD yet: use visibility ranges (150 m) or the build lead's HLOD until LODs exist"},
 {"area": "OPEN_HOME (homestead house)", "adds_to": "replaces asset_bindings OPEN_ASSET_HOME stand-in",
  "assets": ["BLD_HOMESTEAD_HOUSE_A", "BLD_HOMESTEAD_HOUSE_B", "BUILD_01_WORKBENCH", "BUILD_01_HEARTH", "BUILD_01_STORAGE_CHEST", "BUILD_01_BED", "BUILD_01_TABLE", "BUILD_01_CHAIR"],
  "density": "one house; family workbench beside it under the porch (canon ch33: family bench supplies the station)",
  "rules": "match the pilot homestead footprint; keep the pilot's existing yard layout and gathering nodes",
  "budget": "~27k tris house"},
]
out = {"about": "Art-track manifest (levels 1-40). One row per built asset; nothing here is accepted until Tyler says so. Rows: id = a role in data/campaign/asset_bindings.json or an item id in data/campaign/catalog/items_campaign.json where one exists; set-dressing pieces use their own ENV_* ids. All runtime files are glTF (separate) sharing one texture folder res://assets/art/_textures. Generated by Assets/original/art-1-40/generators/build_manifest.py.",
       "version": 1, "generated": datetime.date.today().isoformat(), "provisional": True,
       "rows": rows, "set_dressing": SD,
       "counts": {"material_items": len(mats), "tools": len(tools), "buildings_kit_stations": len(blds), "env_original": len(env), "env_reskins": len(rs)}}
p = os.path.join(GAME, "data", "campaign", "art_manifest.json")
json.dump(out, open(p, "w", encoding="utf-8"), indent=1)
print("MANIFEST_DONE", len(rows), out["counts"])
