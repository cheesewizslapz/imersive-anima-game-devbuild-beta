import bpy,bmesh
from mathutils import Vector
from pathlib import Path
out=Path(r'C:\LocalStudio\GameEngine\immersive-anima-v5\assets\adapted\camp')
for name,file in [('BLD_KIT_Roof_4x4','homestead_roof_half.glb'),('BLD_KIT_CornerPost_3m','homestead_post.glb')]:
 src=bpy.data.objects[name]; obj=src.copy(); obj.data=src.data.copy(); bpy.context.scene.collection.objects.link(obj); obj.matrix_world=src.matrix_world.copy()
 bpy.ops.object.select_all(action='DESELECT'); obj.select_set(True); bpy.context.view_layer.objects.active=obj
 bpy.ops.object.transform_apply(location=False,rotation=True,scale=True)
 if 'Roof' in name:
  bm=bmesh.new(); bm.from_mesh(obj.data)
  lo=min(v.co.y for v in bm.verts); hi=max(v.co.y for v in bm.verts)
  bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),dist=0.0001,plane_co=(0,(lo+hi)/2,0),plane_no=(0,1,0),clear_inner=True)
  bm.to_mesh(obj.data);bm.free()
 verts=obj.data.vertices; low=min(v.co.z for v in verts); cx=(min(v.co.x for v in verts)+max(v.co.x for v in verts))/2; cy=(min(v.co.y for v in verts)+max(v.co.y for v in verts))/2
 for v in verts: v.co-=Vector((cx,cy,low))
 obj.location=(0,0,0)
 bpy.ops.export_scene.gltf(filepath=str(out/file),export_format='GLB',use_selection=True)
 print('EXPORTED',file,tuple(obj.dimensions))
 bpy.data.objects.remove(obj,do_unlink=True)
