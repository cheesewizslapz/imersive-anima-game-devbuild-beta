"""Restricted Shrinkwrap test on the saved aligned copies; never changes inputs."""
import bpy
import bmesh
import json
import sys
from pathlib import Path
import numpy as np
from mathutils import Vector

out = Path(sys.argv[sys.argv.index('--')+1])
if out.exists():
    raise RuntimeError('Review checkpoint already exists')
out.mkdir(parents=True)
body = bpy.data.objects['SK_Varesh_ClosedBody']
target = bpy.data.objects['REF_FacialSurface']

# The first review exposed an ear-root projection: receiver masks do not
# restrict which target anatomy is hit. Use a facial patch as the reference.
patch = bmesh.new()
patch.from_mesh(target.data)
outside = [v for v in patch.verts if v.co.y < .535 or v.co.z > .498]
bmesh.ops.delete(patch, geom=outside, context='VERTS')
patch.to_mesh(target.data)
patch.free()
target.data.update()

def ss(v, a, b):
    t = max(0, min(1, (v-a)/(b-a)))
    return t*t*(3-2*t)

group = body.vertex_groups.new(name='Face_only_protect_neck_ears')
counts = {}
for v in body.data.vertices:
    x, y, z = v.co
    w = ss(y, .54, .582)*(1-ss(z, .463, .488))
    bucket = round(w*100)
    if bucket:
        counts.setdefault(bucket, []).append(v.index)
for bucket, indices in counts.items():
    group.add(indices, bucket/100, 'REPLACE')

mod = body.modifiers.new('Restore_licensed_facial_anatomy', 'SHRINKWRAP')
mod.target = target
mod.vertex_group = group.name
mod.wrap_method = 'TARGET_PROJECT'
mod.wrap_mode = 'ON_SURFACE'
mod.offset = 0
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()
evaluated = body.evaluated_get(dg)
mesh = evaluated.to_mesh()
d = np.array([(a.co-b.co).length for a,b in zip(mesh.vertices, body.data.vertices)])
protected = [v.index for v in body.data.vertices
             if not any(g.group == group.index and g.weight > 0 for g in v.groups)]
protected_motion = float(d[protected].max()) if protected else 0
bm = bmesh.new(); bm.from_mesh(mesh)
metrics = {'vertices':len(mesh.vertices), 'faces':len(mesh.polygons),
           'moved_vertices':int((d>1e-6).sum()), 'max_displacement_m':float(d.max()),
           'protected_max_m':protected_motion,
           'nonmanifold_edges':sum(not e.is_manifold for e in bm.edges)}
bm.free()
if len(mesh.vertices) != len(body.data.vertices) or len(mesh.polygons) != len(body.data.polygons):
    raise RuntimeError('Projection changed element counts')
if protected_motion > 1e-7 or d.max() > .04 or metrics['nonmanifold_edges'] != 0:
    raise RuntimeError('Projection exceeds movement guard: '+json.dumps(metrics))
evaluated.to_mesh_clear()

scene = bpy.context.scene
cam = scene.camera
for name, pos, aim, scale in [
    ('face',(-1.6,2.4,1.0),(0,.53,.46),.58),
    ('side',(-3,.52,.46),(0,.52,.46),.62),
    ('front',(0,3,.46),(0,.53,.46),.45),
    ('whole',(-1.7,2.4,1.2),(0,.02,.34),1.8)]:
    cam.location = pos
    cam.rotation_euler = (Vector(aim)-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale = scale
    scene.render.filepath = str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
with (out/'metrics.json').open('w') as f:
    json.dump(metrics,f,indent=2)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'face_restored.blend'),compress=True)
print('DONE FACE PROJECTION',json.dumps(metrics),flush=True)
