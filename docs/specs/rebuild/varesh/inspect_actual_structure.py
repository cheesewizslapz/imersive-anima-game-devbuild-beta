"""Read-only evaluated-mesh inventory and disposable midline cutaway renders."""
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

start = time.perf_counter()
p = argparse.ArgumentParser()
p.add_argument('--source', type=Path, required=True)
p.add_argument('--output', type=Path, required=True)
args = p.parse_args(sys.argv[sys.argv.index('--')+1:])
args.output = args.output.resolve()
assert bpy.app.background, 'Separate background process required'
assert not args.output.exists(), 'Refuse existing evidence'
source = args.source.resolve(strict=True)
before = hashlib.sha256(source.read_bytes()).hexdigest()
bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
obj = bpy.data.objects['SK_Varesh_ClosedBody']
evaluated = obj.evaluated_get(bpy.context.evaluated_depsgraph_get())
mesh = bpy.data.meshes.new_from_object(evaluated)
bm = bmesh.new()
bm.from_mesh(mesh)
bm.verts.ensure_lookup_table()
parent = list(range(len(bm.verts)))
def root(i):
    while parent[i] != i:
        parent[i] = parent[parent[i]]
        i = parent[i]
    return i
for edge in bm.edges:
    a, b = (root(v.index) for v in edge.verts)
    if a != b:
        parent[b] = a
counts = {}
for i in range(len(parent)):
    r = root(i)
    counts[r] = counts.get(r, 0) + 1
report = {'source': source.name, 'object': obj.name,
          'base_vertices': len(obj.data.vertices), 'evaluated_vertices': len(mesh.vertices),
          'faces': len(mesh.polygons), 'edges': len(bm.edges),
          'connected_component_vertices': sorted(counts.values(), reverse=True),
          'boundary_edges': sum(e.is_boundary for e in bm.edges),
          'nonmanifold_edges': sum(not e.is_manifold for e in bm.edges),
          'modifiers': [{'name':m.name,'type':m.type,'viewport':m.show_viewport,'render':m.show_render}
                        for m in obj.modifiers],
          'source_sha256_before':before,
          'warning':'Manifoldness and connectivity do not establish mouth cavity, self-intersection freedom or art quality.'}
# Bisect only the detached diagnostic mesh; preserve the production file and mesh.
bmesh.ops.bisect_plane(bm, geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                      dist=1e-7, plane_co=(0,0,0), plane_no=(1,0,0),
                      clear_inner=False, clear_outer=True)
cut_edges = [e for e in bm.edges if e.is_boundary and all(abs(v.co.x)<1e-5 for v in e.verts)]
report['diagnostic_midline_boundary_edges'] = len(cut_edges)
scene = bpy.data.scenes.new('DIAGNOSTIC_CUTAWAY_ONLY')
bm.to_mesh(mesh)
cut = bpy.data.objects.new('DIAGNOSTIC_HALF',mesh)
cut.matrix_world = obj.matrix_world.copy()
scene.collection.objects.link(cut)
cut.color = (.6,.6,.6,1)
curve = bpy.data.curves.new('Diagnostic_cut_boundary','CURVE')
curve.dimensions='3D'
curve.bevel_depth=.00065
curve.bevel_resolution=0
for e in cut_edges:
    spline=curve.splines.new('POLY')
    spline.points.add(1)
    for point,v in zip(spline.points,e.verts):
        point.co=(*v.co,1)
bm.free()
outline=bpy.data.objects.new('DIAGNOSTIC_BOUNDARY_RED',curve)
outline.matrix_world=obj.matrix_world.copy()
outline.color=(.65,.035,.025,1)
scene.collection.objects.link(outline)
scene.render.engine='BLENDER_WORKBENCH'
scene.render.resolution_x=scene.render.resolution_y=1000
scene.render.resolution_percentage=100
scene.display.shading.light='STUDIO'
scene.display.shading.color_type='OBJECT'
scene.display.shading.show_cavity=False
scene.display.shading.show_shadows=False
scene.display.shading.background_type='WORLD'
scene.world=bpy.data.worlds.new('DIAGNOSTIC_WORLD')
scene.world.color=(.035,.035,.035)
data=bpy.data.cameras.new('DIAGNOSTIC_CAMERA')
camera=bpy.data.objects.new('DIAGNOSTIC_CAMERA',data)
scene.collection.objects.link(camera)
scene.camera=camera
data.type='ORTHO'
data.ortho_scale=.62
target=Vector((0,.53,.46))
args.output.mkdir(parents=True)
for name,delta in [('midline',(3,0,0)),('inside_oblique',(3,1,.5))]:
    camera.location=target+Vector(delta)
    camera.rotation_euler=(target-camera.location).to_track_quat('-Z','Y').to_euler()
    scene.render.filepath=str(args.output/(name+'.png'))
    bpy.ops.render.render(write_still=True,scene=scene.name)
after=hashlib.sha256(source.read_bytes()).hexdigest()
assert before==after, 'Source changed'
report['source_sha256_after']=after
report['elapsed_seconds']=round(time.perf_counter()-start,3)
if sys.platform=='win32':
    class PMC(ctypes.Structure):
        _fields_=[('cb',ctypes.c_ulong),('PageFaultCount',ctypes.c_ulong)]+[(n,ctypes.c_size_t) for n in
          ['PeakWorkingSetSize','WorkingSetSize','QuotaPeakPagedPoolUsage','QuotaPagedPoolUsage',
           'QuotaPeakNonPagedPoolUsage','QuotaNonPagedPoolUsage','PagefileUsage','PeakPagefileUsage']]
    info=PMC()
    info.cb=ctypes.sizeof(info)
    ctypes.windll.kernel32.GetCurrentProcess.restype=ctypes.c_void_p
    fn=ctypes.windll.psapi.GetProcessMemoryInfo
    fn.argtypes=[ctypes.c_void_p,ctypes.POINTER(PMC),ctypes.c_ulong]
    if fn(ctypes.windll.kernel32.GetCurrentProcess(),ctypes.byref(info),info.cb):
        report['peak_working_set_bytes']=info.PeakWorkingSetSize
        report['working_set_bytes']=info.WorkingSetSize
report['resource_scope']='This Blender process only; not whole PC RAM or GPU VRAM.'
(args.output/'structure.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('DONE ACTUAL_STRUCTURE',json.dumps(report),flush=True)
