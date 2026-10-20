"""Woodland reskins of the original game's 'wacky trees' (v4.3 assets/flora/*.glb). Imports each source read-only,
adds box-projected UVs where a mesh has none, swaps flat colours for textured woodland materials by material-name
class, and exports a NEW file ENV_RS_<name>_Woodland.gltf. The originals are never modified.
blender -b --python gen_reskin.py -- <runtime_art_dir> <source_blend> [names] [raw_dir]
"""
import bpy, bmesh, sys, os, math, json
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art_lib as A
from mathutils import Vector

argv = sys.argv[sys.argv.index("--") + 1:]
OUT = argv[0]; SRC = argv[1]
ONLY = set(argv[2].split(",")) if len(argv) > 2 and argv[2] else None
RAW = argv[3] if len(argv) > 3 else os.path.join(os.path.dirname(SRC), "_icon_raw")
FLORA = os.path.join(OUT, "..", "flora")
SOURCES = ["tree_lantern_twist_a", "tree_lantern_twist_b", "tree_titan_buttress_a", "tree_titan_buttress_b", "tree_giant_mushroom_a",
           "tree_giant_mushroom_b", "tree_fan_palm_a", "tree_fan_palm_b", "tree_crystal_leaf", "tree_tube_coral",
           "shrub_jungle_green", "shrub_jungle_teal", "flower_spiral", "flower_orb", "rock_medium_outcrop"]
A.reset_scene()

def M(name):  # woodland material table (PROVISIONAL look choices)
    t = {
        "bark_dark": lambda: A.mat("M_RS_BarkDark", "T_Bark_Color", (0.62, 0.52, 0.56), 0.9),
        "bark_pale": lambda: A.mat("M_RS_BarkPale", "T_BarkLight_D", (0.56, 0.53, 0.46), 0.85, normal="T_BarkLight_N"),
        "bark_groove": lambda: A.mat("M_RS_BarkGroove", "T_BarkLight_D", (0.25, 0.22, 0.2), 0.9),
        "canopy_deep": lambda: A.mat("M_RS_CanopyDeep", "T_Moss2_Color", (0.42, 0.62, 0.4), 0.8, normal="T_Moss2_Normal"),
        "canopy_violet": lambda: A.mat("M_RS_CanopyViolet", "T_Moss2_Color", (0.62, 0.42, 0.85), 0.8, normal="T_Moss2_Normal"),
        "moss": lambda: A.mat("M_RS_Moss", "T_Moss2_Color", (1.0, 1.0, 1.0), 0.95, normal="T_Moss2_Normal"),
        "vine": lambda: A.mat("M_RS_Vine", "T_Vine2_Color", (1.0, 1.0, 1.0), 0.6),
        "glow_teal": lambda: A.mat("M_RS_GlowTeal", None, (0.2, 0.9, 0.8), 0.3, emit=(0.1, 0.85, 0.75), emit_strength=2.5),
        "glow_violet": lambda: A.mat("M_RS_GlowViolet", None, (0.6, 0.35, 1.0), 0.3, emit=(0.45, 0.2, 0.9), emit_strength=2.0),
        "cap": lambda: A.mat("M_RS_ShroomCap", "T_Organic_D", (0.42, 0.2, 0.5), 0.55),
        "stem": lambda: A.mat("M_RS_ShroomStem", "T_Organic_D", (0.6, 0.55, 0.62), 0.6),
        "under": lambda: A.mat("M_RS_ShroomUnder", "T_Organic_D", (0.18, 0.1, 0.22), 0.7),
        "coral": lambda: A.mat("M_RS_ReedTube", "T_BarkLight_D", (0.5, 0.56, 0.32), 0.7, normal="T_BarkLight_N"),
        "coral_band": lambda: A.mat("M_RS_ReedTubeBand", "T_BarkLight_D", (0.3, 0.34, 0.2), 0.8),
        "coral_lip": lambda: A.mat("M_RS_ReedTubeLip", "T_Organic_D", (0.85, 0.75, 0.5), 0.6),
        "crystal_a": lambda: A.mat("M_RS_CrystalAmber", "T_Crystal_D", (1.0, 0.55, 0.15), 0.12, metal=0.3, emit=(0.3, 0.12, 0.0), emit_strength=0.8),
        "crystal_b": lambda: A.mat("M_RS_CrystalTeal", "T_Crystal_D", (0.2, 0.75, 0.65), 0.12, metal=0.3, emit=(0.05, 0.3, 0.25), emit_strength=0.8),
        "rock": lambda: A.mat("M_RS_Rock", "T_Stone_D", (0.46, 0.46, 0.5), 0.9, normal="T_Stone_N"),
        "petal": lambda: A.mat("M_RS_Petal", "T_Organic_D", (0.72, 0.4, 0.9), 0.5, emit=(0.15, 0.05, 0.25), emit_strength=0.6),
        "stalk": lambda: A.mat("M_RS_Stalk", "T_BarkLight_D", (0.3, 0.5, 0.28), 0.7),
    }
    return t[name]()

def classify(src, mname):
    n = mname.lower()
    if n.startswith("glow"):
        return "glow_violet" if "violet" in n else "glow_teal"
    if n.startswith("leaf_"):
        return None  # textured leaf cards: keep their alpha texture, retint below
    if "groove" in n or n in ("palm_ring", "pod_cap"):
        return "bark_groove"
    if "bark" in n or n in ("palm_petiole",):
        return "bark_pale" if ("titan" in src or "crystal" in src or "palm" in src) else "bark_dark"
    if n == "palm_crownshaft": return "canopy_violet"
    if n.startswith("canopy") or n.startswith("cluster"):
        return "canopy_violet" if "light" in n else "canopy_deep"
    if n.startswith("moss"): return "moss"
    if n.startswith("vine") or n == "pod_stalk": return "vine"
    if n == "shroom_cap": return "cap"
    if n == "shroom_stem": return "stem"
    if n == "shroom_under": return "under"
    if n == "shroom_spot": return "glow_teal"
    if n == "coral_body": return "coral"
    if n == "coral_band": return "coral_band"
    if n == "coral_lip": return "coral_lip"
    if n == "crystal_magenta": return "crystal_a"
    if n == "crystal_teal": return "crystal_b"
    if "fungus" in n: return "coral_lip"
    if n.startswith("shrub_wood"): return "bark_dark"
    if n.startswith("shrub_"): return "canopy_violet" if n.endswith(("3e", "76")) else "canopy_deep"
    if n.startswith("orb_blade"): return "canopy_deep"
    if n.startswith("orb_cup"): return "petal"
    if "rock" in n or "stone" in n: return "rock"
    if "petal" in n or "flower" in n or "bloom" in n: return "petal"
    if "stem" in n or "stalk" in n: return "stalk"
    return "unknown"

def ensure_uv(ob, scale=0.7):
    me = ob.data
    if me.uv_layers: return False
    me.uv_layers.new(name="UVMap")
    bm = bmesh.new(); bm.from_mesh(me)
    uv = bm.loops.layers.uv.active
    mw = ob.matrix_world
    for f in bm.faces:
        n = f.normal; ax = max(range(3), key=lambda i: abs(n[i]))
        for l in f.loops:
            c = mw @ l.vert.co
            u, v = ((c.y, c.z), (c.x, c.z), (c.x, c.y))[ax]
            l[uv].uv = (u * scale, v * scale)
    bm.to_mesh(me); bm.free()
    return True

cam = A.icon_setup(512)
os.makedirs(RAW, exist_ok=True)
REPORT = {}
for src in SOURCES:
    if ONLY and src not in ONLY: continue
    path = os.path.join(FLORA, src + ".glb")
    if not os.path.exists(path):
        print("WARN missing", src); continue
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    meshes = [o for o in new if o.type == "MESH"]
    unknown = set(); uv_added = 0; tris = 0
    for o in meshes:
        uv_added += ensure_uv(o)
        default = ("stem" if "mushroom" in src else "rock" if "rock" in src else "coral" if "coral" in src else "stalk" if "flower" in src
                   else "bark_dark" if ("lantern" in src or "shrub" in src) else "bark_pale")
        if not o.material_slots:
            o.data.materials.append(M(default)); uv_added += 0
        for slot in o.material_slots:
            if not slot.material:
                slot.material = M(default); continue
            c = classify(src, slot.material.name.split(".")[0])
            if c is None:  # leaf card: keep texture, shift tint toward woodland greens/violets
                m = slot.material.copy(); m.name = "M_RS_" + slot.material.name.split(".")[0]
                b = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
                tex = next((n for n in m.node_tree.nodes if n.type == "TEX_IMAGE"), None)
                if tex:
                    mix = m.node_tree.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"
                    ins = {s.identifier: s for s in mix.inputs}; outs = {s.identifier: s for s in mix.outputs}
                    ins["Factor_Float"].default_value = 1.0
                    m.node_tree.links.new(tex.outputs["Color"], ins["A_Color"])
                    ins["B_Color"].default_value = (0.62, 0.8, 0.55, 1) if "teal" in m.name or "moss" in m.name else (0.7, 0.62, 0.85, 1) if "fan" in m.name else (0.6, 0.85, 0.55, 1)
                    m.node_tree.links.new(outs["Result_Color"], b.inputs["Base Color"])
                slot.material = m
            elif c == "unknown":
                unknown.add(slot.material.name)
            else:
                slot.material = M(c)
        o.data.calc_loop_triangles(); tris += len(o.data.loop_triangles)
    # one root for export
    root = bpy.data.objects.new("ENV_RS_" + src + "_Woodland", None); bpy.context.scene.collection.objects.link(root)
    for o in new:
        if o.parent is None: o.parent = root
    pid = "ENV_RS_" + src + "_Woodland"
    bpy.ops.object.select_all(action="DESELECT")
    for o in new + [root]: o.select_set(True)
    bpy.context.view_layer.objects.active = root
    os.makedirs(os.path.join(OUT, "env"), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=os.path.join(OUT, "env", pid + ".gltf"), export_format="GLTF_SEPARATE", export_texture_dir="../_textures",
                              use_selection=True, export_apply=True, export_yup=True, export_cameras=False, export_lights=False, export_animations=False)
    # preview: frame the root's meshes
    anchor = meshes[0]
    sc = bpy.context.scene
    for o in sc.objects:
        if o.type == "MESH": o.hide_render = o not in meshes
    A.icon_render(anchor, cam, os.path.join(RAW, pid + ".png"), az=-30, el=10, margin=1.05, obs=meshes)
    for o in meshes: o.hide_render = True
    REPORT[pid] = {"source": "res://assets/flora/" + src + ".glb", "tris": tris, "uv_added_meshes": uv_added, "unmapped_materials": sorted(unknown)}
    print("ITEM", pid, tris, "uv_added", uv_added, "unknown", sorted(unknown))
bpy.ops.wm.save_as_mainfile(filepath=SRC, relative_remap=True)
rp = os.path.join(os.path.dirname(SRC), "report_reskin.json")
json.dump(REPORT, open(rp, "w"), indent=1)
print("GEN_RESKIN_DONE", len(REPORT))
