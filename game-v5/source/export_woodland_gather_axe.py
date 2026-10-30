"""Export Tyler's woodland gather axe (Documents/Anima_WoodlandSet_v9.blend, collection Anima_Woodland_GatherAxe)
to assets/adapted/woodland_gather_axe.glb for the two-handed chop (DECISION-LOG 2026-10-20 line 26: his set
replaces the catalogue axe on the gathering belt; 2026-10-29: two-handed chop on mannequin v5).
The .blend is opened read-only (never saved). Prints the handle extent so grips can be placed.
Run: blender -b "%USERPROFILE%\\Documents\\Anima_WoodlandSet_v9.blend" --python source/export_woodland_gather_axe.py
"""
import bpy
from mathutils import Vector
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / "assets" / "adapted" / "woodland_gather_axe.glb"
root = bpy.data.objects["GatherAxe_Woodland_ROOT"]
parts = [o for o in bpy.data.objects if o.parent == root]
bpy.ops.object.select_all(action="DESELECT")
for o in [root] + parts:
    o.hide_set(False)
    o.select_set(True)
bpy.context.view_layer.objects.active = root

lo = Vector((1e9,) * 3); hi = Vector((-1e9,) * 3)
for o in parts:
    for c in o.bound_box:
        w = o.matrix_world @ Vector(c)
        lo = Vector(map(min, lo, w)); hi = Vector(map(max, hi, w))
print("ROOT at", tuple(round(v, 3) for v in root.matrix_world.translation))
print("BOUNDS lo", tuple(round(v, 3) for v in lo), "hi", tuple(round(v, 3) for v in hi))
blade = bpy.data.objects["GA_Blade"]
bc = sum((blade.matrix_world @ Vector(c) for c in blade.bound_box), Vector()) / 8
print("BLADE centre", tuple(round(v, 3) for v in bc))

bpy.ops.export_scene.gltf(filepath=str(OUT), use_selection=True, export_format="GLB", export_apply=True)
print("EXPORTED", OUT, OUT.stat().st_size)
