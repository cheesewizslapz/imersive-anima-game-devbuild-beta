"""Shadow-only stand-in for the canopy tree (v5 speed pass, 2026-10-28).
Research: docs/research/2026-10-28-foliage-lod-trees.md (rank 2 shadow proxy + rank 3 SpeedTree-style card thinning).
Keeps every non-leaf surface (trunk, branches), keeps a seeded random fraction of the leaf cards (connected leaf islands)
and scales each kept card about its own centre so the shade still covers about the same ground. Never seen directly:
the game shows only its shadow (cast_shadow = SHADOWS_ONLY), the real tree stops casting.
Run: blender -b --factory-startup --python source/build_canopy_shadow_proxy.py -- <in.glb> <out.glb> [keep=0.25] [scale=1.8]
Prints PROXY DONE with triangle counts. Numbers (keep, scale) are INFERRED starting values; judged by same-camera shots.
"""
import random
import sys

import bmesh
import bpy

args = sys.argv[sys.argv.index("--") + 1:]
src, out = args[0], args[1]
KEEP = float(next((a.split("=")[1] for a in args[2:] if a.startswith("keep=")), 0.25))
SCALE = float(next((a.split("=")[1] for a in args[2:] if a.startswith("scale=")), 1.8))
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=src)
objs = [o for o in bpy.context.scene.objects if o.type == "MESH"]
assert len(objs) == 1, f"expected one mesh object, found {len(objs)}"
ob = objs[0]
leaf_slots = {i for i, s in enumerate(ob.material_slots) if s.material and "leaves" in s.material.name.lower()}
assert leaf_slots, "no leaves material"
me = ob.data
bm = bmesh.new()
bm.from_mesh(me)
bm.faces.ensure_lookup_table()
tris_before = sum(len(f.verts) - 2 for f in bm.faces)
leaf_tris_before = sum(len(f.verts) - 2 for f in bm.faces if f.material_index in leaf_slots)
# connected leaf islands (cards)
seen = set()
islands = []
for f in bm.faces:
    if f.material_index not in leaf_slots or f.index in seen:
        continue
    stack, isl = [f], []
    seen.add(f.index)
    while stack:
        cur = stack.pop()
        isl.append(cur)
        for e in cur.edges:
            for nf in e.link_faces:
                if nf.material_index in leaf_slots and nf.index not in seen:
                    seen.add(nf.index)
                    stack.append(nf)
    islands.append(isl)
rng = random.Random(20261028)
drop_faces = []
kept = 0
for isl in islands:
    if rng.random() < KEEP:
        kept += 1
        verts = {v for f in isl for v in f.verts}
        c = sum((v.co for v in verts), verts.__iter__().__next__().co * 0) / len(verts)
        for v in verts:
            v.co = c + (v.co - c) * SCALE
    else:
        drop_faces.extend(isl)
bmesh.ops.delete(bm, geom=drop_faces, context="FACES")
loose = [v for v in bm.verts if not v.link_faces]
bmesh.ops.delete(bm, geom=loose, context="VERTS")
tris_after = sum(len(f.verts) - 2 for f in bm.faces)
leaf_tris_after = sum(len(f.verts) - 2 for f in bm.faces if f.material_index in leaf_slots)
bm.to_mesh(me)
bm.free()
me.update()
bpy.ops.object.select_all(action="DESELECT")
ob.select_set(True)
bpy.ops.export_scene.gltf(filepath=out, export_format="GLB", use_selection=True, export_yup=True, export_image_format="NONE")  # textures unused: the game reuses the real tree materials
print(f"PROXY DONE islands={len(islands)} kept={kept} keep={KEEP} scale={SCALE} tris {tris_before}->{tris_after} "
      f"leaf tris {leaf_tris_before}->{leaf_tris_after} out={out}")
