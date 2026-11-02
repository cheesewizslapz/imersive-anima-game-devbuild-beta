"""Prepare actual evaluated face + protected body on a new working copy.

This is an accurate modeling baseline, not an art improvement. The neck remains
two coincident but unwelded boundaries, and the original input files are untouched.
"""
import argparse
import hashlib
import json
import math
import sys
import time
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector
from mathutils.kdtree import KDTree

begin=time.perf_counter()
p=argparse.ArgumentParser()
p.add_argument('--source',required=True,type=Path)
p.add_argument('--working',required=True,type=Path)
p.add_argument('--output',required=True,type=Path)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.source.resolve(strict=True); working=a.working.resolve(strict=True); out=a.output.resolve()
if not bpy.app.background or out.exists():raise RuntimeError('Require new output and background mode')
digest=lambda f:hashlib.sha256(f.read_bytes()).hexdigest()
hashes={'source':digest(source),'working':digest(working)}
bpy.ops.wm.open_mainfile(filepath=str(working),load_ui=False,use_scripts=False)
original=bpy.data.objects['SK_Varesh_ClosedBody']
reference=bpy.data.objects['REF_FacialSurface']
original_scene=bpy.data.scenes['Scene']
if original.name not in original_scene.objects or reference.name not in original_scene.objects:
    raise RuntimeError('Original or facial reference not linked in source scene')
if bpy.context.window is None:raise RuntimeError('Scene selection unavailable')
bpy.context.window.scene=original_scene
bpy.context.view_layer.update()
dg=bpy.context.evaluated_depsgraph_get()
evaluated=bpy.data.meshes.new_from_object(original.evaluated_get(dg),preserve_all_data_layers=True,depsgraph=dg)
if len(evaluated.vertices)!=len(original.data.vertices):raise RuntimeError('Source topology mismatch')
movement=[(v.co-original.data.vertices[v.index].co).length for v in evaluated.vertices]
moved=sum(d>1e-6 for d in movement); maximum=max(movement)
if moved!=11488 or abs(maximum-0.0083411426)>1e-7:
    raise RuntimeError('Facial projection differs from audited source; refuse baseline')
bm=bmesh.new();bm.from_mesh(evaluated)
plane=.48;eps=1e-5
bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
    dist=1e-7,plane_co=(0,plane,0),plane_no=(0,1,0),clear_inner=True,clear_outer=False)
head_edges=[e for e in bm.edges if e.is_boundary and all(abs(v.co.y-plane)<eps for v in e.verts)]
head_coords=[tuple(v.co) for v in {v for e in head_edges for v in e.verts}]
if len(head_edges)!=311 or len(head_coords)!=311: raise RuntimeError('Unexpected head seam')
head_mesh=bpy.data.meshes.new('HEAD_CORRECT_EVALUATED_MESH'); bm.to_mesh(head_mesh); bm.free()
work_scene=bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
body=bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
bb=bmesh.new();bb.from_mesh(body.data)
body_edges=[e for e in bb.edges if e.is_boundary and all(abs(v.co.y-plane)<eps for v in e.verts)]
body_coords=[tuple(v.co) for v in {v for e in body_edges for v in e.verts}]
bb.free()
if len(body_edges)!=311 or len(body_coords)!=311:raise RuntimeError('Unexpected body seam')
def nearest(src,dst):
    k=KDTree(len(dst))
    for i,co in enumerate(dst):k.insert(Vector(co),i)
    k.balance()
    return max(k.find(Vector(co))[2] for co in src)
head_to_body=nearest(head_coords,body_coords);body_to_head=nearest(body_coords,head_coords)
if max(head_to_body,body_to_head)>1e-6:raise RuntimeError('Seam no longer matches evaluated source')
head=bpy.data.objects.new('HEAD_CORRECT_EVALUATED_UNWELDED',head_mesh)
work_scene.collection.objects.link(head)
for poly in head.data.polygons:poly.use_smooth=True
bpy.context.window.scene=work_scene
work_scene.render.engine='BLENDER_WORKBENCH';work_scene.render.resolution_x=work_scene.render.resolution_y=900
work_scene.render.resolution_percentage=100
sh=work_scene.display.shading;sh.light='STUDIO';sh.color_type='SINGLE';sh.single_color=(.6,.6,.6)
sh.show_cavity=False;sh.show_shadows=False;sh.background_type='WORLD'
if work_scene.camera is None:raise RuntimeError('Working camera missing')
center=Vector((0,.46,.46));work_scene.camera.data.type='ORTHO';work_scene.camera.data.ortho_scale=.62
out.mkdir(parents=True)
for name,offset in [('side',(-3,0,0)),('front',(0,3,0)),('oblique',(-3,3,1.8))]:
    camera=work_scene.camera;camera.location=center+Vector(offset)
    camera.rotation_euler=(center-camera.location).to_track_quat('-Z','Y').to_euler()
    work_scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True,scene=work_scene.name)
output=out/'varesh_correct_head_reference_working.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(output),compress=True,copy=True)
if digest(source)!=hashes['source'] or digest(working)!=hashes['working']:
    raise RuntimeError('Original inputs changed')
report={'source_hash':hashes['source'],'working_input_hash':hashes['working'],
        'evaluated_scene':original_scene.name,'working_scene':work_scene.name,
        'facial_projection_vertices_moved':moved,'facial_projection_max_m':maximum,
        'head_vertices':len(head.data.vertices),'head_faces':len(head.data.polygons),
        'head_seam_vertices':len(head_coords),'body_seam_vertices':len(body_coords),
        'head_to_body_nearest_max_m':head_to_body,'body_to_head_nearest_max_m':body_to_head,
        'output_filename':output.name,'elapsed_seconds':round(time.perf_counter()-begin,3),
        'status':'Correct restored-face modeling baseline; two unwelded pieces; no artistic improvement'}
(out/'baseline.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('DONE CORRECT_HEAD_BASELINE',json.dumps(report),flush=True)
