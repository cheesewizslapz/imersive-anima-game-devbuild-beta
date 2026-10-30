import bpy,bmesh
from mathutils import Vector
from pathlib import Path
root=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(root/'assets/adapted/thaelun_young_01.glb'))
for o in list(bpy.context.scene.objects):
 if o.type!='MESH' or 'Bark' not in o.name: bpy.data.objects.remove(o,do_unlink=True)
o=next(o for o in bpy.context.scene.objects if o.type=='MESH')
bm=bmesh.new();bm.from_mesh(o.data)
seen=set(); comps=[]
for v in bm.verts:
 if v in seen: continue
 stack=[v]; seen.add(v); comp=[]
 while stack:
  a=stack.pop();comp.append(a)
  for edge in a.link_edges:
   b=edge.other_vert(a)
   if b not in seen: seen.add(b); stack.append(b)
 comps.append(comp)
trunk=max(comps,key=lambda c:max(v.co.z for v in c))
for comp in comps:
 if comp is not trunk: bmesh.ops.delete(bm,geom=comp,context='VERTS')
for z,outer,inner in [(1.0,False,True),(2.5,True,False)]:
 geom=list(bm.verts)+list(bm.edges)+list(bm.faces)
 bmesh.ops.bisect_plane(bm,geom=geom,dist=1e-5,plane_co=(0,0,z),plane_no=(0,0,1),clear_outer=outer,clear_inner=inner)
 edges=[e for e in bm.edges if e.is_boundary and all(abs(v.co.z-z)<1e-4 for v in e.verts)]
 if edges:
  res=bmesh.ops.holes_fill(bm,edges=edges,sides=0)
  for f in res['faces']: f.material_index=1
bm.to_mesh(o.data);bm.free()
mat=bpy.data.materials.new('CutWood');mat.diffuse_color=(.36,.22,.12,1);o.data.materials.append(mat)
# Trunk lies along X, with its lowest point on the floor.
for v in o.data.vertices:
 p=v.co.copy();v.co=Vector((p.z-1.75,p.y,p.x))
lo=min(v.co.z for v in o.data.vertices)
for v in o.data.vertices:v.co.z-=lo
bpy.ops.object.select_all(action='DESELECT');o.select_set(True);bpy.context.view_layer.objects.active=o
bpy.ops.export_scene.gltf(filepath=str(root/'assets/adapted/camp_kit/native_sitting_log.glb'),export_format='GLB',use_selection=True)
