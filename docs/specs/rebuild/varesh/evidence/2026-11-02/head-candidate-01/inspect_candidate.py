"""Read-only topology/attachment diagnosis of the one saved candidate."""
import hashlib
import json
import math
import struct
import time
from pathlib import Path

import bpy
import bmesh

start = time.perf_counter()
root = Path.cwd()
out = root / 'docs/specs/rebuild/varesh/evidence/2026-11-02/head-candidate-01'
candidate = out / 'varesh_primary_head_candidate_01.blend'
baseline = root / 'docs/specs/rebuild/varesh/evidence/2026-11-02/correct-head-baseline-01/varesh_correct_head_reference_working.blend'
source = root / 'docs/specs/rebuild/varesh/evidence/2026-10-31/face-restored-unapproved.blend'
working = root / 'docs/specs/rebuild/varesh/evidence/2026-11-02/head-working-01/varesh_head_rebuild_working.blend'

def sha(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for data in iter(lambda: f.read(1024*1024), b''):
            h.update(data)
    return h.hexdigest()

if not bpy.app.background or not candidate.is_file():
    raise RuntimeError('Require the saved candidate and background Blender')
paths = {'candidate': candidate, 'correct_evaluated_working': baseline,
         'original_restored': source, 'earlier_open_neck_working': working}
before = {name: sha(path) for name, path in paths.items()}
bpy.ops.wm.open_mainfile(filepath=str(candidate), load_ui=False, use_scripts=False)
scene = bpy.data.scenes['VARESH_PRIMARY_HEAD_CANDIDATE_01']
head = bpy.data.objects['HEAD_CANDIDATE_01_UNWELDED']
body = bpy.data.objects['BODY_CANDIDATE_DUPLICATE_OPEN_NECK']
reference = bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']

def make_bm(obj):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bm.verts.index_update(); bm.edges.index_update(); bm.faces.index_update()
    bm.normal_update()
    return bm

hb, bb = make_bm(head), make_bm(body)
unseen = set(hb.verts)
component_sizes = []
while unseen:
    frontier = [unseen.pop()]
    size = 0
    while frontier:
        v = frontier.pop(); size += 1
        for e in v.link_edges:
            other = e.other_vert(v)
            if other in unseen:
                unseen.remove(other); frontier.append(other)
    component_sizes.append(size)

# At a manifold surface vertex, incident faces form one connected fan, and the
# number of boundary edges touching it is zero or two.
bad_fan, bad_boundary_degree = 0, 0
for v in hb.verts:
    faces = set(v.link_faces)
    if not faces:
        bad_fan += 1
        continue
    todo = [faces.pop()]
    while todo:
        face = todo.pop()
        for edge in face.edges:
            if v not in edge.verts:
                continue
            for neighbor in edge.link_faces:
                if neighbor in faces:
                    faces.remove(neighbor); todo.append(neighbor)
    bad_fan += bool(faces)
    bad_boundary_degree += sum(e.is_boundary for e in v.link_edges) not in (0, 2)

def vkey(v):
    return struct.pack('<3f', *v.co)

def edge_key(e):
    return tuple(sorted(vkey(v) for v in e.verts))

def directed(e):
    face = e.link_faces[0]
    loop = next(loop for loop in face.loops if loop.edge is e)
    return (vkey(loop.vert), vkey(loop.link_loop_next.vert))

body_boundary = {edge_key(e): e for e in bb.edges if e.is_boundary}
head_boundary = {edge_key(e): e for e in hb.edges if e.is_boundary}
common = set(body_boundary).intersection(head_boundary)
same_winding = 0
angles = []
for key in common:
    a, b = body_boundary[key], head_boundary[key]
    same_winding += directed(a) == directed(b)
    if a.link_faces[0].normal.length > 0 and b.link_faces[0].normal.length > 0:
        angles.append(math.degrees(a.link_faces[0].normal.angle(b.link_faces[0].normal)))
angles.sort()
def quantile(q):
    return angles[round(q*(len(angles)-1))] if angles else None

valences = sorted((len(v.link_edges) for v in hb.verts), reverse=True)
if bpy.context.window:
    bpy.context.window.scene = scene
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()
evaluated = bpy.data.meshes.new_from_object(head.evaluated_get(dg), depsgraph=dg)
def bounds(mesh):
    return [[min(v.co[i] for v in mesh.vertices), max(v.co[i] for v in mesh.vertices)] for i in range(3)]

report = {
    'read_only': True, 'sha256_before': before,
    'candidate_head_components': sorted(component_sizes, reverse=True),
    'vertices_with_disconnected_face_fans': bad_fan,
    'vertices_with_invalid_boundary_degree': bad_boundary_degree,
    'body_boundary_edges': len(body_boundary), 'head_boundary_edges': len(head_boundary),
    'exact_matching_boundary_edges': len(common),
    'shared_edges_with_same_face_winding': same_winding,
    'matched_base_face_normal_angle_degrees': {
        'minimum': angles[0] if angles else None, 'median': quantile(.50),
        'p90': quantile(.90), 'p95': quantile(.95), 'maximum': angles[-1] if angles else None,
        'over_30_degrees': sum(a > 30 for a in angles),
        'over_60_degrees': sum(a > 60 for a in angles),
        'note': 'Angles compare immediately adjacent raw base faces; they are diagnostic, not a smooth-surface continuity measurement.'},
    'head_vertex_edge_valence': {'max': valences[0], 'at_least_8': sum(v >= 8 for v in valences),
                                 'at_least_16': sum(v >= 16 for v in valences),
                                 'highest_12': valences[:12]},
    'baseline_correct_head_bounds_xyz': bounds(reference.data),
    'candidate_base_bounds_xyz': bounds(head.data),
    'candidate_evaluated_bounds_xyz': bounds(evaluated),
    'limits': ['No complete adjacent-face fold or coplanar-intersection test',
               'A valid vertex fan does not establish a good or animated surface',
               'Corresponding boundary edges are separate and not welded'],
}
hb.free(); bb.free()
after = {name: sha(path) for name, path in paths.items()}
report['sha256_after'] = after
report['files_unchanged'] = before == after
report['elapsed_seconds'] = round(time.perf_counter()-start, 3)
(out / 'topology_diagnosis.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
if before != after:
    raise RuntimeError('A read-only input changed')
print('DONE CANDIDATE_TOPOLOGY_DIAGNOSIS', json.dumps({k: report[k] for k in (
    'candidate_head_components', 'vertices_with_disconnected_face_fans',
    'exact_matching_boundary_edges', 'shared_edges_with_same_face_winding',
    'matched_base_face_normal_angle_degrees', 'head_vertex_edge_valence', 'elapsed_seconds')}), flush=True)
