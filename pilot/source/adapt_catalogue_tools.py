from pathlib import Path
import bpy,json
from mathutils import Vector,Matrix
root=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
records=[]
sources=[('axe','assets/catalogue/quaternius/fantasypropsmegakit/glTF/Axe_Bronze.gltf',.65),('pick','assets/catalogue/quaternius/fantasypropsmegakit/glTF/Pickaxe_Bronze.gltf',.75),('rod','assets/catalogue/quaternius/cutefish/FishingRod_Lvl1.fbx',1.7)]
for family,relative,length in sources:
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    source=root/relative
    if source.suffix=='.fbx':bpy.ops.import_scene.fbx(filepath=str(source))
    else:bpy.ops.import_scene.gltf(filepath=str(source))
    meshes=[o for o in bpy.context.scene.objects if o.type=='MESH']
    for o in meshes:
        o.data.transform(o.matrix_world);o.matrix_world=Matrix.Identity(4)
    points=[v.co.copy() for o in meshes for v in o.data.vertices]
    low=Vector(tuple(min(v[i] for v in points) for i in range(3)));high=Vector(tuple(max(v[i] for v in points) for i in range(3)));size=high-low
    axis=max(range(3),key=lambda i:size[i])
    # Preserve source shape; orient the longest handle axis along Blender Z / Godot Y.
    rotation=Vector((0,0,1)).rotation_difference(Vector(tuple(1 if i==axis else 0 for i in range(3)))).inverted().to_matrix().to_4x4()
    for o in meshes:o.data.transform(rotation)
    points=[v.co.copy() for o in meshes for v in o.data.vertices]
    lo=Vector(tuple(min(v[i] for v in points) for i in range(3)));hi=Vector(tuple(max(v[i] for v in points) for i in range(3)))
    scale=length/(hi.z-lo.z);center=Vector(((lo.x+hi.x)*.5,(lo.y+hi.y)*.5,lo.z))
    for o in meshes:
        for v in o.data.vertices:v.co=(v.co-center)*scale-Vector((0,0,.12 if family!='rod' else .16))
    bpy.ops.object.select_all(action='DESELECT')
    for o in meshes:o.select_set(True)
    bpy.context.view_layer.objects.active=meshes[0]
    bpy.ops.wm.save_as_mainfile(filepath=str(root/f'source/catalogue_{family}_working.blend'))
    bpy.ops.export_scene.gltf(filepath=str(root/f'assets/adapted/catalogue_{family}_working.glb'),export_format='GLB',use_selection=True,export_yup=True)
    records.append({'family':family,'source':relative,'source_dimensions_xyz':list(size),'handle_axis_source':axis,'length_m':length,'grip_from_base_m':.12 if family!='rod' else .16,'triangles':sum(len(p.vertices)-2 for o in meshes for p in o.data.polygons)})
(root/'source/catalogue-tool-adaptation.json').write_text(json.dumps({'authorship':'Adapted Quaternius CC0 catalogue copies; originals unchanged. Runtime reskin retains UV textures and normal/roughness maps. Rod staged only, not a fishing-system implementation.','tools':records},indent=2),encoding='utf-8')
print(json.dumps(records))
