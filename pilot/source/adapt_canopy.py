"""An editable adapted canopy source; preserve the scanned source and UVs."""
import bpy,json
from pathlib import Path
root=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=str(root/'assets/catalogue/island_tree_02/island_tree_02_2k.gltf'))
objects=[o for o in bpy.context.scene.objects if o.type=='MESH']
before=0;after=0
for o in objects:
    before+=sum(len(p.vertices)-2 for p in o.data.polygons)
    # Broader canopy with a gently changed trunk lean, independent of material palette.
    for v in o.data.vertices:
        t=max(0,min(1,v.co.z/3.4));v.co.x*=1.0+.12*t;v.co.y*=1.0+.10*t
        v.co.x+=.065*t*t
    mod=o.modifiers.new('Pilot retained silhouette reduction','DECIMATE');mod.ratio=.22;mod.use_collapse_triangulate=True
    bpy.context.view_layer.objects.active=o;bpy.ops.object.modifier_apply(modifier=mod.name)
    for p in o.data.polygons:p.use_smooth=True
    after+=sum(len(p.vertices)-2 for p in o.data.polygons)
bpy.ops.file.pack_all()
(root/'assets/adapted').mkdir(exist_ok=True)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'source/thaelun_canopy.blend'))
bpy.ops.export_scene.gltf(filepath=str(root/'assets/adapted/thaelun_canopy.glb'),export_format='GLB',export_image_format='AUTO',export_yup=True)
(root/'source/canopy-adaptation.json').write_text(json.dumps(dict(source='Poly Haven island_tree_02 / CC0',changes=['canopy width and gentle lean','0.22 mesh reduction preserving UVs/material slots','native material and buttress/vine wrappers in pilot.gd'],triangles_before=before,triangles_after=after,editable_source='source/thaelun_canopy.blend',quality='Unaccepted pilot derivative'),indent=2))
print('CANOPY_ADAPTED',before,after)
