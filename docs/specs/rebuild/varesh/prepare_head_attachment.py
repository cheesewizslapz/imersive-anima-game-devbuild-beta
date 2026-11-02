"""Create a versioned actual-Varesh body with a measured open neck for head rebuilding.

The existing full creature and reference objects remain inside the new .blend; the
input file is never saved. This is preparation, not a finished or improved head.
"""
import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector

begin = time.perf_counter()
p=argparse.ArgumentParser()
p.add_argument('--source',required=True,type=Path)
p.add_argument('--output',required=True,type=Path)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.source.resolve(strict=True)
out=a.output.resolve()
if not bpy.app.background or out.exists():
    raise RuntimeError('Only separate background Blender with new output directory')
sha=lambda path: hashlib.sha256(path.read_bytes()).hexdigest()
before_hash=sha(source)
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
original=bpy.data.objects['SK_Varesh_ClosedBody']
if any(abs(original.matrix_world[i][j]-(1.0 if i==j else 0.0))>1e-7 for i in range(4) for j in range(4)):
    raise RuntimeError('Unexpected source transform; choose plane in correct coordinates')
evaluated=original.evaluated_get(bpy.context.evaluated_depsgraph_get())
evaluated_mesh=bpy.data.meshes.new_from_object(evaluated,preserve_all_data_layers=True,depsgraph=bpy.context.evaluated_depsgraph_get())
bm=bmesh.new(); bm.from_mesh(evaluated_mesh)
bm.verts.ensure_lookup_table(); bm.verts.index_update()
identity=bm.verts.layers.int.get('source_vertex_id') or bm.verts.layers.int.new('source_vertex_id')
plane_y=.48
epsilon=1e-5
positions={}
for v in bm.verts:
    v[identity]=v.index+1
    if v.co.y < plane_y-epsilon:
        positions[v.index+1]=tuple(v.co)
old_edges=set()
for e in bm.edges:
    u,v=e.verts
    if u[identity] in positions and v[identity] in positions:
        old_edges.add(tuple(sorted((u[identity],v[identity]))))
bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                      dist=1e-7,plane_co=(0,plane_y,0),plane_no=(0,1,0),
                      clear_inner=False,clear_outer=True)
present={}
for v in bm.verts:
    if v.co.y < plane_y-epsilon:
        idx=v[identity]
        if idx not in positions or idx in present:
            raise RuntimeError('Protected vertex identity lost or duplicated')
        present[idx]=tuple(v.co)
if set(present)!=set(positions):
    raise RuntimeError('Protected vertex set changed')
max_movement=max((Vector(present[i])-Vector(positions[i])).length for i in positions)
if max_movement>1e-9: raise RuntimeError('Protected vertices moved')
new_edges=set()
for e in bm.edges:
    u,v=e.verts
    if u.co.y < plane_y-epsilon and v.co.y < plane_y-epsilon:
        new_edges.add(tuple(sorted((u[identity],v[identity]))))
if old_edges!=new_edges: raise RuntimeError('Protected connectivity changed')
ring_edges=[e for e in bm.edges if e.is_boundary and all(abs(v.co.y-plane_y)<epsilon for v in e.verts)]
adj={}
for e in ring_edges:
    u,v=e.verts; adj.setdefault(u,[]).append(v); adj.setdefault(v,[]).append(u)
if len(ring_edges)!=311 or len(adj)!=311 or any(len(neighbours)!=2 for neighbours in adj.values()):
    raise RuntimeError('Unexpected neck boundary; do not build on unverified seam')
top=max(adj,key=lambda v:v.co.z)
ordered=[top]; prev=None; curr=top
while True:
    options=[v for v in adj[curr] if v is not prev]
    nxt=options[0]
    if prev is None and len(options)==2:
        nxt=max(options,key=lambda v:v.co.x)
    if nxt is top: break
    if nxt in ordered or len(ordered)>len(adj): raise RuntimeError('Ring traversal failed')
    ordered.append(nxt); prev,curr=curr,nxt
if len(ordered)!=len(adj): raise RuntimeError('Multiple boundary components')
ring=[list(v.co) for v in ordered]
mesh=bpy.data.meshes.new('WORKING_BODY_OPEN_NECK_MESH'); bm.to_mesh(mesh); bm.free()
working=bpy.data.objects.new('WORKING_VARESH_BODY_OPEN_NECK',mesh)
scene=bpy.data.scenes.new('WORKING_VARESH_HEAD_REBUILD')
scene.collection.objects.link(working)
for poly in mesh.polygons: poly.use_smooth=True
scene.render.engine='BLENDER_WORKBENCH'; scene.render.resolution_x=scene.render.resolution_y=900
scene.render.resolution_percentage=100
sh=scene.display.shading; sh.light='STUDIO'; sh.color_type='SINGLE'; sh.single_color=(.6,.6,.6)
sh.show_cavity=False; sh.show_shadows=False; sh.background_type='WORLD'
scene.world=bpy.data.worlds.new('WORKING_REVIEW_WORLD'); scene.world.color=(.035,.035,.035)
cd=bpy.data.cameras.new('WORKING_CAMERA'); cam=bpy.data.objects.new('WORKING_CAMERA',cd)
scene.collection.objects.link(cam); scene.camera=cam; cd.type='ORTHO'; cd.ortho_scale=.62
out.mkdir(parents=True)
center=Vector((0,.46,.46))
for name,offset in [('side',(-3,0,0)),('front',(0,3,0)),('oblique',(-3,3,1.8))]:
    cam.location=center+Vector(offset); cam.rotation_euler=(center-cam.location).to_track_quat('-Z','Y').to_euler()
    scene.render.filepath=str(out/('working_body_'+name+'.png'))
    bpy.ops.render.render(write_still=True,scene=scene.name)
copy_file=out/'varesh_head_rebuild_working.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(copy_file),compress=True,copy=True)
if not copy_file.is_file() or sha(source)!=before_hash:
    raise RuntimeError('Working copy missing or source changed')
report={'source_filename':source.name,'source_sha256_before':before_hash,'source_sha256_after':sha(source),
        'working_filename':copy_file.name,'scene':scene.name,'working_object':working.name,
        'cut_plane_local_y':plane_y,'seam_vertices':len(ring),'ordered_seam_local_coordinates':ring,
        'protected_vertices_compared':len(positions),'protected_edges_compared':len(old_edges),
        'protected_max_movement_m':max_movement,'protected_connectivity_unchanged':True,
        'source_retained_in_working_copy':original.name,'elapsed_seconds':round(time.perf_counter()-begin,3),
        'status':'WORKING BODY WITH OPEN NECK; NO NEW HEAD, NOT GAME READY'}
(out/'attachment.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('DONE HEAD_ATTACHMENT',json.dumps({k:v for k,v in report.items() if k!='ordered_seam_local_coordinates'}),flush=True)
