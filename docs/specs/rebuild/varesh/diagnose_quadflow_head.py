"""Read-only diagnosis of QuadriFlow rejection on the actual split head."""
import argparse
import hashlib
import json
import sys
from pathlib import Path
import bpy
import bmesh

p=argparse.ArgumentParser()
p.add_argument('--source',type=Path,required=True)
p.add_argument('--output',type=Path,required=True)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.source.resolve(strict=True); out=a.output.resolve()
if not bpy.app.background or out.exists(): raise RuntimeError('Require background and new output')
before=hashlib.sha256(source.read_bytes()).hexdigest()
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
obj=bpy.data.objects['SK_Varesh_ClosedBody']
dg=bpy.context.evaluated_depsgraph_get()
mesh=bpy.data.meshes.new_from_object(obj.evaluated_get(dg))
bm=bmesh.new();bm.from_mesh(mesh);bm.normal_update()
def metrics(label):
    boundaries=[e for e in bm.edges if e.is_boundary]
    noncontiguous=[e for e in bm.edges if e.is_manifold and not e.is_contiguous]
    unusual=[e for e in bm.edges if len(e.link_faces)>2 or len(e.link_faces)==0]
    tiny=[f for f in bm.faces if f.calc_area()<1e-12]
    spans=[max(abs(e.verts[0].co[i]-e.verts[1].co[i]) for i in range(3)) for e in bm.edges]
    near_zero=[e for e in bm.edges if max(abs(e.verts[0].co[i]-e.verts[1].co[i]) for i in range(3))<=1e-4]
    return {'label':label,'vertices':len(bm.verts),'faces':len(bm.faces),'edges':len(bm.edges),
            'boundary_edges':len(boundaries),'noncontiguous_two_face_edges':len(noncontiguous),
            'loose_or_three_plus_face_edges':len(unusual),'tiny_faces_below_1e-12_m2':len(tiny),
            'edges_with_all_axis_deltas_at_most_1e-4_m':len(near_zero),
            'smallest_max_axis_delta_m':min(spans),
            'example_noncontiguous_coordinates':[[list(e.verts[0].co),list(e.verts[1].co)] for e in noncontiguous[:3]]}
full=metrics('evaluated_full_body')
bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),
                      dist=1e-7,plane_co=(0,.48,0),plane_no=(0,1,0),
                      clear_inner=True,clear_outer=False)
bm.normal_update();head=metrics('open_head')
bm.free()
after=hashlib.sha256(source.read_bytes()).hexdigest()
if before!=after: raise RuntimeError('Source changed')
out.mkdir(parents=True)
result={'source':source.name,'source_hash_before':before,'source_hash_after':after,
        'full':full,'head':head,'note':'Counts do not establish absence of self-intersections or solver acceptance.'}
(out/'diagnostic.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
print('DONE HEAD_DIAGNOSTIC',json.dumps(result),flush=True)
