"""Test native quad remesh of actual Varesh head on a separate working copy.

No source or working input is overwritten. The original head is saved as a
hidden comparison object. Output is still the old shape and is NOT game-ready.
"""
raise RuntimeError('REJECTED EVIDENCE ONLY: two attempts exhausted and input scene was wrong. Do not rerun this route.')

import argparse
import ctypes
import hashlib
import json
import sys
import time
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector
from mathutils.kdtree import KDTree

started=time.perf_counter()
p=argparse.ArgumentParser()
p.add_argument('--source',required=True,type=Path)
p.add_argument('--working',required=True,type=Path)
p.add_argument('--output',required=True,type=Path)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.source.resolve(strict=True); working=a.working.resolve(strict=True); out=a.output.resolve()
if not bpy.app.background or out.exists(): raise RuntimeError('Require background mode and new output')
digest=lambda path:hashlib.sha256(path.read_bytes()).hexdigest()
source_before=digest(source); working_before=digest(working)
bpy.ops.wm.open_mainfile(filepath=str(working),load_ui=False,use_scripts=False)
scene=bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
if bpy.context.window is not None: bpy.context.window.scene=scene
body=bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
original=bpy.data.objects['SK_Varesh_ClosedBody']
dg=bpy.context.evaluated_depsgraph_get()
original_mesh=bpy.data.meshes.new_from_object(original.evaluated_get(dg),preserve_all_data_layers=True,depsgraph=dg)
bm=bmesh.new(); bm.from_mesh(original_mesh)
plane=.48; eps=1e-5
bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                      dist=1e-7,plane_co=(0,plane,0),plane_no=(0,1,0),
                      clear_inner=True,clear_outer=False)
seam_edges=[e for e in bm.edges if e.is_boundary and all(abs(v.co.y-plane)<eps for v in e.verts)]
seam_verts={v for e in seam_edges for v in e.verts}
if len(seam_edges)!=311 or len(seam_verts)!=311:
    raise RuntimeError('Head boundary differs from mapped body seam; no remesh')
reference_coords=[tuple(v.co) for v in seam_verts]
head_mesh=bpy.data.meshes.new('HEAD_SOURCE_EVALUATED'); bm.to_mesh(head_mesh); bm.free()
head=bpy.data.objects.new('HEAD_RETOPO_CANDIDATE',head_mesh); scene.collection.objects.link(head)
comparison=head.copy(); comparison.data=head.data.copy(); comparison.name='HEAD_SOURCE_REFERENCE_HIDDEN'
scene.collection.objects.link(comparison); comparison.hide_render=True; comparison.hide_set(True)
for poly in head.data.polygons: poly.use_smooth=True
body_snapshot=hashlib.sha256()
for v in body.data.vertices: body_snapshot.update(bytes(v.co))
before_body=body_snapshot.hexdigest()
old_head_counts={'vertices':len(head.data.vertices),'faces':len(head.data.polygons),'seam_vertices':len(seam_verts)}
scene.render.engine='BLENDER_WORKBENCH'; scene.render.resolution_x=scene.render.resolution_y=900
scene.render.resolution_percentage=100
sh=scene.display.shading; sh.light='STUDIO'; sh.color_type='SINGLE'; sh.single_color=(.6,.6,.6)
sh.show_cavity=False; sh.show_shadows=False; sh.background_type='WORLD'
if scene.camera is None: raise RuntimeError('Working camera missing')
out.mkdir(parents=True)
center=Vector((0,.46,.46)); scene.camera.data.type='ORTHO'; scene.camera.data.ortho_scale=.62
views=[('side',(-3,0,0)),('front',(0,3,0)),('oblique',(-3,3,1.8))]
def render(prefix):
    for name,offset in views:
        scene.camera.location=center+Vector(offset)
        scene.camera.rotation_euler=(center-scene.camera.location).to_track_quat('-Z','Y').to_euler()
        scene.render.filepath=str(out/(prefix+'_'+name+'.png'))
        bpy.ops.render.render(write_still=True,scene=scene.name)
render('before')
bpy.ops.object.select_all(action='DESELECT')
head.select_set(True); bpy.context.view_layer.objects.active=head
if not bpy.ops.object.quadriflow_remesh.poll(): raise RuntimeError('QuadriFlow unavailable in this context')
# Blender 5.2.2 checks edge coordinates against an absolute 1e-4 threshold.
# The measured cut creates edges as short as 1.061e-5 m by that test. Scale only
# the copied head into the solver and restore coordinates afterward; never scale
# the body or mutate the original reference.
solver_scale=20.0
for v in head.data.vertices: v.co*=solver_scale
head.data.update()
probe=bmesh.new(); probe.from_mesh(head.data)
too_short=sum(max(abs(e.verts[0].co[i]-e.verts[1].co[i]) for i in range(3))<=1e-4 for e in probe.edges)
probe.free()
if too_short: raise RuntimeError('Scaled head still has edges below solver tolerance')
status=bpy.ops.object.quadriflow_remesh(use_mesh_symmetry=False,use_preserve_sharp=False,
     use_preserve_boundary=True,preserve_attributes=False,smooth_normals=True,
     mode='FACES',target_faces=4000,seed=0)
if 'FINISHED' not in status: raise RuntimeError('QuadriFlow returned '+str(status))
for v in head.data.vertices: v.co/=solver_scale
head.data.update()
bm=bmesh.new(); bm.from_mesh(head.data)
new_boundary=[v for v in bm.verts if v.is_boundary]
boundary_edges=[e for e in bm.edges if e.is_boundary]
if not new_boundary: raise RuntimeError('QuadriFlow removed neck boundary')
def distances(src,dst):
    tree=KDTree(len(dst))
    for i,co in enumerate(dst): tree.insert(Vector(co),i)
    tree.balance()
    return [tree.find(Vector(co))[2] for co in src]
new_coords=[tuple(v.co) for v in new_boundary]
forward=distances(reference_coords,new_coords); reverse=distances(new_coords,reference_coords)
components=0; unseen=set(new_boundary)
while unseen:
    components+=1; stack=[unseen.pop()]
    while stack:
        v=stack.pop()
        for edge in v.link_edges:
            if not edge.is_boundary: continue
            other=edge.other_vert(v)
            if other in unseen: unseen.remove(other); stack.append(other)
new_stats={'vertices':len(bm.verts),'faces':len(bm.faces),'boundary_vertices':len(new_boundary),
           'boundary_edges':len(boundary_edges),'boundary_components':components,
           'nonmanifold_edges_including_boundary':sum(not e.is_manifold for e in bm.edges),
           'boundary_reference_to_retopo_max_m':max(forward),
           'boundary_retopo_to_reference_max_m':max(reverse),
           'boundary_reference_to_retopo_mean_m':sum(forward)/len(forward),
           'boundary_retopo_to_reference_mean_m':sum(reverse)/len(reverse)}
bm.free()
body_hash=hashlib.sha256()
for v in body.data.vertices: body_hash.update(bytes(v.co))
if body_hash.hexdigest()!=before_body: raise RuntimeError('Protected body vertices changed')
render('after')
output_blend=out/'varesh_retopo_head_working.blend'
bpy.ops.wm.save_as_mainfile(filepath=str(output_blend),compress=True,copy=True)
if digest(source)!=source_before or digest(working)!=working_before:
    raise RuntimeError('A source file changed')
report={'source_filename':source.name,'source_hash_before':source_before,'source_hash_after':digest(source),
        'working_filename':working.name,'working_hash_before':working_before,'working_hash_after':digest(working),
        'output_filename':output_blend.name,'target_faces_default_fixture':4000,
        'temporary_solver_scale':solver_scale,'scaled_edges_below_absolute_threshold':too_short,
        'original_head':old_head_counts,'retopologized_head':new_stats,
        'protected_body_vertex_hash_unchanged':True,'elapsed_seconds':round(time.perf_counter()-started,3),
        'status':'UNAPPROVED OLD HEAD SHAPE; SEAM IS NOT WELDED; NO ART IMPROVEMENT CLAIMED'}
if sys.platform=='win32':
    class PMC(ctypes.Structure):
        _fields_=[('cb',ctypes.c_ulong),('PageFaultCount',ctypes.c_ulong)]+[(n,ctypes.c_size_t) for n in
         ['PeakWorkingSetSize','WorkingSetSize','QuotaPeakPagedPoolUsage','QuotaPagedPoolUsage',
          'QuotaPeakNonPagedPoolUsage','QuotaNonPagedPoolUsage','PagefileUsage','PeakPagefileUsage']]
    info=PMC(); info.cb=ctypes.sizeof(info)
    ctypes.windll.kernel32.GetCurrentProcess.restype=ctypes.c_void_p
    fn=ctypes.windll.psapi.GetProcessMemoryInfo; fn.argtypes=[ctypes.c_void_p,ctypes.POINTER(PMC),ctypes.c_ulong]
    if fn(ctypes.windll.kernel32.GetCurrentProcess(),ctypes.byref(info),info.cb):
        report['peak_process_working_set_bytes']=info.PeakWorkingSetSize
(out/'retopology.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('DONE HEAD_RETOPOLOGY',json.dumps(report),flush=True)
