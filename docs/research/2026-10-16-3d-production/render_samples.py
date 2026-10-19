"""Isolated Blender source-material views, not claims about Godot rendering."""
import bpy, math
from pathlib import Path
from mathutils import Vector

ROOT=Path(r'C:\LocalStudio\GameEngine\immersive-anima-v4.3')
OUT=Path(__file__).parent/'source-material-previews'
OUT.mkdir(exist_ok=True)
FILES=['assets/creatures_v4/world_boss_dragon.glb',
       'assets/creatures_v4/world_boss_demon.glb',
       'assets/creatures_v4/ember_gator.glb',
       'assets/characters/korvax/korvax.glb']
for rel in FILES:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(ROOT/rel))
    scene=bpy.context.scene
    scene.frame_set(1)
    meshes=[o for o in scene.objects if o.type=='MESH']
    if not meshes:
        raise RuntimeError(rel)
    deps=bpy.context.evaluated_depsgraph_get()
    points=[o.matrix_world@Vector(c) for o in meshes for c in o.evaluated_get(deps).bound_box]
    low=Vector(tuple(min(p[i] for p in points) for i in range(3)))
    high=Vector(tuple(max(p[i] for p in points) for i in range(3)))
    center=(low+high)/2
    span=max(high-low)
    bpy.ops.object.camera_add(location=center+Vector((0.95,-1.55,0.65))*span)
    cam=bpy.context.object
    cam.rotation_euler=(center-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.type='ORTHO'; cam.data.ortho_scale=span*1.25
    cam.data.clip_start=max(0.001,span/10000); cam.data.clip_end=span*20
    scene.camera=cam
    for offset,power,size in [((1,-2,3),350,2.0),((-2,-1,1),150,2.0),((0,2,2),250,1.5)]:
        bpy.ops.object.light_add(type='AREA',location=center+Vector(offset)*span)
        lamp=bpy.context.object
        lamp.data.energy=power*span*span
        lamp.data.shape='DISK'; lamp.data.size=size*span
        lamp.rotation_euler=(center-lamp.location).to_track_quat('-Z','Y').to_euler()
    world=bpy.data.worlds.new('AuditNeutral')
    world.use_nodes=True
    world.node_tree.nodes['Background'].inputs['Color'].default_value=(0.13,0.15,0.18,1)
    world.node_tree.nodes['Background'].inputs['Strength'].default_value=0.4
    scene.world=world
    scene.render.engine='CYCLES'
    scene.cycles.samples=12
    scene.cycles.use_denoising=True
    scene.render.resolution_x=900; scene.render.resolution_y=900; scene.render.resolution_percentage=100
    scene.render.image_settings.file_format='PNG'
    scene.render.filepath=str(OUT/(Path(rel).stem+'.png'))
    scene.view_settings.view_transform='AgX'
    bpy.ops.render.render(write_still=True)
    print('AUDIT_RENDER',scene.render.filepath,flush=True)
