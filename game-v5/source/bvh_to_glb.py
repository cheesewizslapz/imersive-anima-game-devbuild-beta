"""Blender (background) script: BVH -> GLB with a skinned stub, so Godot imports a real Skeleton3D + animation.
Usage: blender -b --factory-startup --python source/bvh_to_glb.py -- <in.bvh> <out.glb> <action_name>
2026-10-29, CMU jump retarget. The stub mesh is a 1 cm cube weighted to the root joint (never shown in game).
"""
import sys
import bpy

argv = sys.argv[sys.argv.index('--') + 1:]
src, dst, name = argv[0], argv[1], argv[2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_anim.bvh(filepath=src, axis_forward='-Z', axis_up='Y', global_scale=1.0, frame_start=1,
                        use_fps_scale=False, update_scene_fps=True, update_scene_duration=True, rotate_mode='NATIVE')
arm = next(o for o in bpy.context.scene.objects if o.type == 'ARMATURE')
arm.name = 'cmu'
if arm.animation_data and arm.animation_data.action:
    arm.animation_data.action.name = name
bpy.ops.mesh.primitive_cube_add(size=0.01)
stub = bpy.context.active_object
stub.name = 'stub'
vg = stub.vertex_groups.new(name='root')
vg.add([v.index for v in stub.data.vertices], 1.0, 'REPLACE')
mod = stub.modifiers.new('Armature', 'ARMATURE')
mod.object = arm
stub.parent = arm
bpy.ops.export_scene.gltf(filepath=dst, export_format='GLB', export_animations=True, export_skins=True,
                          export_apply=False, export_yup=True)
print('GLB written', dst, 'frames', bpy.context.scene.frame_start, bpy.context.scene.frame_end)
