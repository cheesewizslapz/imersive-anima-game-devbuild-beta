"""Run with Blender -b buildings_1-40.blend --python this script; never saves source."""
import bpy
from pathlib import Path
from mathutils import Matrix
OUT = Path(__file__).resolve().parents[1] / 'assets' / 'adapted' / 'ford'
NAMES = ['BLD_OCF_INN_DENA','BLD_OCF_HOME_A','BLD_OCF_HOME_B','BLD_OCF_RIVER_STORE','BLD_OCF_WORKSHOP','PRP_MARKET_STALL_OCHRE','PRP_MARKET_STALL_RUST','PRP_MARKET_STALL_TEAL','PRP_WAGON_BARTLE','BUILD_01_BED','BUILD_01_TABLE','BUILD_01_CHAIR','BUILD_01_HEARTH','BUILD_01_LAMP','BUILD_01_STORAGE_CHEST','BUILD_01_WORKBENCH']
OUT.mkdir(parents=True, exist_ok=True)
for name in NAMES:
    root = bpy.data.objects[name]
    bpy.ops.object.select_all(action='DESELECT')
    copies = []
    for obj in [root] + list(root.children_recursive):
        if obj.type != 'MESH' or '-colonly' in obj.name.lower():
            continue
        copy = obj.copy(); copy.data = obj.data.copy()
        bpy.context.scene.collection.objects.link(copy)
        copy.parent = None
        copy.matrix_world = root.matrix_world.inverted() @ obj.matrix_world
        copy.hide_render = False; copy.hide_viewport = False; copy.hide_set(False)
        copy.select_set(True); copies.append(copy)
    bpy.context.view_layer.objects.active = copies[0]
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / (name.lower()+'.glb')), export_format='GLB', use_selection=True, export_apply=True)
    for obj in copies: bpy.data.objects.remove(obj, do_unlink=True)
