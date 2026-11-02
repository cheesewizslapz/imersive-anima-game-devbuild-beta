"""Measure source modifier evaluation in each scene; never modifies saved inputs."""
import argparse
import hashlib
import json
import math
import sys
from pathlib import Path
import bpy

p=argparse.ArgumentParser()
p.add_argument('--working',type=Path,required=True)
p.add_argument('--output',type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.working.resolve(strict=True); out=a.output.resolve()
if not bpy.app.background or out.exists(): raise RuntimeError('Require new output and background mode')
before=hashlib.sha256(source.read_bytes()).hexdigest()
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
obj=bpy.data.objects['SK_Varesh_ClosedBody']
base=[tuple(v.co) for v in obj.data.vertices]
results={}; snapshots={}
for name in ('Scene','WORKING_VARESH_HEAD_REBUILD'):
    scene=bpy.data.scenes[name]
    if bpy.context.window is None: raise RuntimeError('Background context lacks a scene window')
    bpy.context.window.scene=scene
    bpy.context.view_layer.update()
    dg=bpy.context.evaluated_depsgraph_get()
    evaluated=obj.evaluated_get(dg)
    mesh=bpy.data.meshes.new_from_object(evaluated,depsgraph=dg)
    if len(mesh.vertices)!=len(base): raise RuntimeError('Vertex correspondence changed')
    coords=[tuple(v.co) for v in mesh.vertices]
    differences=[math.dist(p,q) for p,q in zip(base,coords)]
    results[name]={'object_linked':obj.name in scene.objects,'vertices':len(coords),
       'moved_from_base_over_1e-6_m':sum(x>1e-6 for x in differences),
       'max_movement_from_base_m':max(differences),
       'reference_linked':'REF_FacialSurface' in scene.objects}
    snapshots[name]=coords
cross=[math.dist(p,q) for p,q in zip(snapshots['Scene'],snapshots['WORKING_VARESH_HEAD_REBUILD'])]
after=hashlib.sha256(source.read_bytes()).hexdigest()
if before!=after:raise RuntimeError('Input changed')
report={'input':source.name,'hash_before':before,'hash_after':after,'scenes':results,
        'scene_evaluation_difference_count_over_1e-6_m':sum(x>1e-6 for x in cross),
        'scene_evaluation_max_difference_m':max(cross)}
out.mkdir(parents=True)
(out/'evaluation.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('DONE EVALUATION_AUDIT',json.dumps(report),flush=True)
