"""Read-only comparison of a private failed-stroke recovery with its input."""
import argparse
import hashlib
import json
import sys
from pathlib import Path
import bpy

p=argparse.ArgumentParser()
p.add_argument('--source',required=True,type=Path)
p.add_argument('--recovery',required=True,type=Path)
p.add_argument('--output',required=True,type=Path)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.source.resolve(strict=True);recovery=a.recovery.resolve(strict=True);out=a.output.resolve()
if not bpy.app.background or out.exists():raise RuntimeError('Require background and new output')
sha=lambda path:hashlib.sha256(path.read_bytes()).hexdigest()
before_source=sha(source);before_recovery=sha(recovery)
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
source_head=bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
source_body=bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
head_coords=[v.co.copy() for v in source_head.data.vertices]
body_coords=[v.co.copy() for v in source_body.data.vertices]
with bpy.data.libraries.load(str(recovery),link=False) as (available,wanted):
    required=['HEAD_CORRECT_EVALUATED_UNWELDED','WORKING_VARESH_BODY_OPEN_NECK']
    if not all(name in available.objects for name in required):raise RuntimeError('Recovery objects missing')
    wanted.objects=required
head,body=wanted.objects
if len(head.data.vertices)!=len(head_coords) or len(body.data.vertices)!=len(body_coords):
    raise RuntimeError('Topology differs; vertex-index comparison invalid')
head_delta=[(v.co-before).length for v,before in zip(head.data.vertices,head_coords)]
body_delta=[(v.co-before).length for v,before in zip(body.data.vertices,body_coords)]
protected=[head_delta[i] for i,v in enumerate(head_coords) if v.y<=.50]
mask=head.data.attributes.get('.sculpt_mask')
report={'source':source.name,'source_hash_before':before_source,'source_hash_after':sha(source),
        'recovery':recovery.name,'recovery_hash_before':before_recovery,'recovery_hash_after':sha(recovery),
        'head_vertices':len(head_delta),'head_vertices_moved_over_1e-6':sum(d>1e-6 for d in head_delta),
        'head_max_movement_m':max(head_delta),'head_protected_vertices':len(protected),
        'head_protected_max_movement_m':max(protected) if protected else None,
        'body_vertices':len(body_delta),'body_max_movement_m':max(body_delta),
        'recovery_head_mode':head.mode,'mask_present':mask is not None,
        'warning':'Position comparison only; does not prove topology/connectivity, visual quality or rigging.'}
if report['source_hash_before']!=report['source_hash_after'] or report['recovery_hash_before']!=report['recovery_hash_after']:
    raise RuntimeError('An input file changed')
out.mkdir(parents=True)
(out/'diagnostic.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('DONE POSE_RECOVERY_DIAGNOSTIC',json.dumps(report),flush=True)
