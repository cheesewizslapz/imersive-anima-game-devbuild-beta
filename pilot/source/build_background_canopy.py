"""A lighter background variant, keeping the current editable hero source intact."""
import bpy,json
from pathlib import Path
root=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
bpy.ops.wm.open_mainfile(filepath=str(root/'source/thaelun_canopy.blend'))
before=0;after=0
for o in bpy.context.scene.objects:
    if o.type!='MESH':continue
    before+=sum(len(p.vertices)-2 for p in o.data.polygons)
    mod=o.modifiers.new('Background silhouette reduction','DECIMATE');mod.ratio=.16;mod.use_collapse_triangulate=True
    bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier=mod.name)
    after+=sum(len(p.vertices)-2 for p in o.data.polygons)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'source/thaelun_background.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'assets/adapted/thaelun_background.glb'),export_format='GLB',export_image_format='AUTO',export_yup=True)
(root/'source/background-canopy.json').write_text(json.dumps(dict(source='thaelun_canopy.blend',triangles_before=before,triangles_after=after,use='Background only; check silhouettes and distance transitions in game.'),indent=2))
print('BACKGROUND_CANOPY',before,after)
