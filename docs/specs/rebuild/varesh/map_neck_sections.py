"""Inspect actual mesh neck sections on evaluated copies; never save source changes."""
import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

import bpy
import bmesh
from mathutils import Vector

started = time.perf_counter()
p = argparse.ArgumentParser()
p.add_argument('--source', type=Path, required=True)
p.add_argument('--output', type=Path, required=True)
a = p.parse_args(sys.argv[sys.argv.index('--')+1:])
source = a.source.resolve(strict=True)
out = a.output.resolve()
if not bpy.app.background or out.exists():
    raise RuntimeError('Require background Blender and a new output directory')
before = hashlib.sha256(source.read_bytes()).hexdigest()
bpy.ops.wm.open_mainfile(filepath=str(source), load_ui=False, use_scripts=False)
src = bpy.data.objects['SK_Varesh_ClosedBody']
dg = bpy.context.evaluated_depsgraph_get()
evaluated = src.evaluated_get(dg)
mesh = bpy.data.meshes.new_from_object(evaluated)
# Values are diagnostic section locations in the source's established coordinates,
# not anatomy targets or an approved cutting boundary.
planes = [.32, .36, .40, .44, .48]
colors = [(.95,.10,.08,1),(.95,.65,.07,1),(.10,.85,.30,1),(.10,.65,.95,1),(.70,.20,.95,1)]
scene = bpy.data.scenes.new('DIAGNOSTIC_SECTIONS')
copy = bpy.data.objects.new('SOURCE_EVALUATED',mesh)
copy.matrix_world = src.matrix_world.copy()
copy.color = (.52,.52,.52,1)
scene.collection.objects.link(copy)
measurements = []
for y, color in zip(planes, colors):
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.bisect_plane(bm, geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                          dist=1e-7, plane_co=(0,y,0), plane_no=(0,1,0),
                          clear_inner=False, clear_outer=True)
    edges = [e for e in bm.edges if e.is_boundary and all(abs(v.co.y-y)<1e-5 for v in e.verts)]
    adjacency = {}
    for e in edges:
        u,v=e.verts
        adjacency.setdefault(u,[]).append(v)
        adjacency.setdefault(v,[]).append(u)
    unseen=set(adjacency)
    groups=[]
    while unseen:
        stack=[unseen.pop()]
        verts=[]
        while stack:
            v=stack.pop(); verts.append(v)
            for n in adjacency[v]:
                if n in unseen:
                    unseen.remove(n); stack.append(n)
        groups.append(verts)
    groups.sort(key=len,reverse=True)
    curve=bpy.data.curves.new('SECTION_LINE','CURVE')
    curve.dimensions='3D'; curve.bevel_depth=.0009; curve.bevel_resolution=0
    for e in edges:
        s=curve.splines.new('POLY'); s.points.add(1)
        for pt,v in zip(s.points,e.verts): pt.co=(*v.co,1)
    line=bpy.data.objects.new('SECTION_%03d'%round(y*1000),curve)
    line.matrix_world=src.matrix_world.copy(); line.color=color
    scene.collection.objects.link(line)
    data=[]
    for group in groups:
        if len(group)<5: continue
        data.append({'vertices':len(group),'closed':all(len(adjacency[v])==2 for v in group),
                     'bounds':[[min(v.co[i] for v in group),max(v.co[i] for v in group)] for i in range(3)]})
    measurements.append({'plane_y':y,'cut_edges':len(edges),'components':data,
                         'color_rgba':color})
    bm.free()
scene.render.engine='BLENDER_WORKBENCH'
scene.render.resolution_x=scene.render.resolution_y=1000
scene.render.resolution_percentage=100
sh=scene.display.shading; sh.light='STUDIO'; sh.color_type='OBJECT'; sh.show_cavity=False
sh.show_shadows=False; sh.background_type='WORLD'
scene.world=bpy.data.worlds.new('DIAGNOSTIC_WORLD'); scene.world.color=(.035,.035,.035)
cam_data=bpy.data.cameras.new('DIAGNOSTIC_CAMERA'); cam=bpy.data.objects.new('DIAGNOSTIC_CAMERA',cam_data)
scene.collection.objects.link(cam); scene.camera=cam; cam_data.type='ORTHO'; cam_data.ortho_scale=.62
center=Vector((0,.46,.46))
out.mkdir(parents=True)
for name,direction in [('side',(-3,0,0)),('front',(0,3,0)),('oblique',(-3,3,1.8))]:
    cam.location=center+Vector(direction)
    cam.rotation_euler=(center-cam.location).to_track_quat('-Z','Y').to_euler()
    scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True,scene=scene.name)
after=hashlib.sha256(source.read_bytes()).hexdigest()
if before!=after: raise RuntimeError('Source changed')
result={'source':source.name,'source_sha256_before':before,'source_sha256_after':after,
        'object':src.name,'matrix_world':[list(row) for row in src.matrix_world],
        'evaluated_vertices':len(mesh.vertices),'evaluated_faces':len(mesh.polygons),
        'section_note':'Colored curves are diagnostics, not an approved or edited attachment boundary.',
        'sections':measurements,'elapsed_seconds':round(time.perf_counter()-started,3)}
(out/'sections.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
print('DONE NECK_SECTIONS',json.dumps(result),flush=True)
