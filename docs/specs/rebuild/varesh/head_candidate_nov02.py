"""One source-grounded, unapproved primary-head topology candidate.

Run only in background from the repository root. The anatomically named strips
below are explicitly placed individual vertices, not primitive meshes, generated
cross sections, a donor, a lattice, or a deformation of the restored face.
Coordinates beyond the measured neck are provisional artist choices informed by
the saved Varesh views, Roussel's connected eye/mouth topology, Simonds' edge
flow and the DigiMorph hyena skull. They are NOT measured Varesh anatomy.

The neck-to-head density transition is a triangulated fan, and the candidate is
deliberately still a separate, unwelded head. This preserves the source, makes
the seam and any smoothing gap measurable, and does not claim production topology.
The narrow recessed mouth band is surface relief only, not an oral cavity.
"""
import hashlib
import json
import math
import struct
import time
from collections import Counter
from pathlib import Path

import bpy
import bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

START = time.perf_counter()
ROOT = Path.cwd()
OUT = ROOT / 'docs/specs/rebuild/varesh/evidence/2026-11-02/head-candidate-01'
INPUTS = {
    'correct_evaluated_working': ROOT / 'docs/specs/rebuild/varesh/evidence/2026-11-02/correct-head-baseline-01/varesh_correct_head_reference_working.blend',
    'original_restored': ROOT / 'docs/specs/rebuild/varesh/evidence/2026-10-31/face-restored-unapproved.blend',
    'earlier_open_neck_working': ROOT / 'docs/specs/rebuild/varesh/evidence/2026-11-02/head-working-01/varesh_head_rebuild_working.blend',
}
OUTPUT = OUT / 'varesh_primary_head_candidate_01.blend'
if not bpy.app.background or OUTPUT.exists() or not (OUT / 'inspection.json').is_file():
    raise RuntimeError('Require one new output, completed inspection, and background Blender')

def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda: f.read(1024 * 1024), b''):
            h.update(block)
    return h.hexdigest()

def mesh_fingerprint(mesh):
    h = hashlib.sha256()
    for v in mesh.vertices:
        h.update(struct.pack('<3f', *v.co))
    for p in mesh.polygons:
        h.update(struct.pack('<I', len(p.vertices)))
        for i in p.vertices:
            h.update(struct.pack('<I', i))
    return h.hexdigest()

before = {name: digest(path) for name, path in INPUTS.items()}
inspection = json.loads((OUT / 'inspection.json').read_text(encoding='utf-8'))
if before != inspection['input_sha256_before'] or before != inspection['input_sha256_after']:
    raise RuntimeError('An inspected input has changed')
bpy.ops.wm.open_mainfile(filepath=str(INPUTS['correct_evaluated_working']), load_ui=False, use_scripts=False)
source_scene = bpy.data.scenes['Scene']
work_scene = bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
original_body = bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
original_head = bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
source_object = bpy.data.objects['SK_Varesh_ClosedBody']
face_reference = bpy.data.objects['REF_FacialSurface']
if source_object.name not in source_scene.objects or face_reference.name not in source_scene.objects:
    raise RuntimeError('The original source or facial projection reference is missing')
if len(original_body.data.vertices) != 183905 or len(original_head.data.vertices) != 22629:
    raise RuntimeError('The saved correct working objects do not match the inspected baseline')
source_body_fp = mesh_fingerprint(original_body.data)
source_head_fp = mesh_fingerprint(original_head.data)

# Order the actual body boundary from its top, initially toward +X. This uses
# real seam coordinates rather than replacing the neck with a generated ring.
body_bm = bmesh.new()
body_bm.from_mesh(original_body.data)
boundary = [e for e in body_bm.edges if e.is_boundary and all(abs(v.co.y - .48) < 1e-5 for v in e.verts)]
adj = {}
for e in boundary:
    a, b = e.verts
    adj.setdefault(a, []).append(b)
    adj.setdefault(b, []).append(a)
if len(boundary) != 311 or len(adj) != 311 or any(len(ns) != 2 for ns in adj.values()):
    raise RuntimeError('Body seam is not the expected single 311-vertex loop')
top = max(adj, key=lambda v: v.co.z)
ordered = [top]
prev, curr = None, top
while True:
    choices = [v for v in adj[curr] if v is not prev]
    nxt = max(choices, key=lambda v: v.co.x) if prev is None else choices[0]
    if nxt is top:
        break
    if nxt in ordered or len(ordered) > 311:
        raise RuntimeError('Neck boundary does not form one simple loop')
    ordered.append(nxt)
    prev, curr = curr, nxt
if len(ordered) != 311:
    raise RuntimeError('Neck boundary traversal omitted points')
seam_coords = [v.co.copy() for v in ordered]
body_bm.free()

# X = half-width, +Y = forward, Z = up, in the baseline's metres. The first
# point of each named strip deliberately describes the measured neck section;
# the remaining points are independent manually chosen candidate landmarks.
# The strips run along anatomical planes; no circular profile, loft or primitive
# is created. Roof and chin are midline. Opposite side is a reflected copy.
STRIPS = [
    # Midline skull roof: near-flat rear, then descend into muzzle bridge.
    [(0,.520,.528),(0,.558,.542),(0,.600,.542),(0,.635,.515),(0,.675,.464),(0,.709,.429)],
    # Crown-to-lateral-skull plane.
    [(.034,.520,.524),(.045,.557,.539),(.052,.600,.536),(.049,.636,.508),(.041,.676,.460),(.035,.710,.425)],
    # Brow/orbital upper border, not a separate brow plate.
    [(.061,.520,.495),(.069,.558,.506),(.073,.603,.503),(.069,.638,.482),(.055,.676,.444),(.043,.710,.412)],
    # Rear skull -> cheek bridge -> upper muzzle.
    [(.078,.520,.468),(.080,.558,.476),(.083,.600,.471),(.078,.637,.449),(.060,.676,.422),(.045,.710,.400)],
    # Upper muzzle into the upper lip.
    [(.080,.520,.426),(.081,.557,.431),(.083,.602,.417),(.072,.637,.400),(.057,.676,.386),(.047,.710,.379)],
    # Mouth corner and recessed closed-mouth contact band; no interior claimed.
    [(.079,.520,.408),(.080,.558,.414),(.078,.602,.403),(.067,.637,.385),(.050,.676,.370),(.041,.710,.365)],
    # Lower lip and rising rear mandibular attachment.
    [(.075,.520,.389),(.077,.558,.399),(.079,.601,.390),(.070,.638,.373),(.055,.677,.360),(.044,.710,.353)],
    # Outside of the substantial lower-jaw body.
    [(.057,.520,.365),(.069,.557,.371),(.075,.600,.365),(.071,.637,.350),(.056,.675,.340),(.041,.710,.335)],
    # Underside of jaw, turning into chin and throat.
    [(.028,.520,.339),(.043,.557,.344),(.048,.600,.334),(.047,.637,.325),(.039,.675,.319),(.027,.710,.319)],
    # Midline chin and throat.
    [(0,.520,.329),(0,.558,.327),(0,.600,.315),(0,.637,.307),(0,.675,.305),(0,.710,.310)],
]
# Explicit front-face centerline: these close the upper and lower masses, not a
# tube end cap. There is no separate floating muzzle, jaw pad, or eye object.
FRONT_CENTER = [(0,.731,.420),(0,.735,.414),(0,.737,.405),(0,.739,.395),
                (0,.740,.381),(0,.739,.367),(0,.738,.355),(0,.737,.338),
                (0,.733,.325),(0,.729,.314)]
# Local orbital contour inside one manually chosen skull/cheek patch. Four
# vertices surround a recessed four-vertex surface; no eyeball is implied.
ORBIT_RIM = [(.075,.575,.493),(.077,.595,.492),(.080,.596,.480),(.078,.575,.481)]
ORBIT_RECESS = [(.071,.576,.491),(.073,.594,.490),(.076,.595,.482),(.074,.576,.483)]

bm = bmesh.new()
seam = [bm.verts.new(co) for co in seam_coords]
midline = {}
halves = {}
for sign in (1, -1):
    grid = []
    for row, strip in enumerate(STRIPS):
        line = []
        for col, (x, y, z) in enumerate(strip):
            key = (row, col)
            if row in (0, 9):
                if key not in midline:
                    midline[key] = bm.verts.new((0, y, z))
                v = midline[key]
            else:
                v = bm.verts.new((sign*x, y, z))
            line.append(v)
        grid.append(line)
    halves[sign] = grid
tips = [bm.verts.new(co) for co in FRONT_CENTER]

all_new_faces = []
landmark_faces = []
def make_face(vertices):
    face = bm.faces.new(vertices)
    all_new_faces.append(face)
    return face

for sign in (1, -1):
    grid = halves[sign]
    for row in range(9):
        for col in range(5):
            outside = [grid[row][col], grid[row][col+1], grid[row+1][col+1], grid[row+1][col]]
            if row == 2 and col == 1:
                rim = [bm.verts.new((sign*x, y, z)) for x, y, z in ORBIT_RIM]
                recess = [bm.verts.new((sign*x, y, z)) for x, y, z in ORBIT_RECESS]
                for k in range(4):
                    n = (k+1) % 4
                    make_face([outside[k], outside[n], rim[n], rim[k]])
                    make_face([rim[k], rim[n], recess[n], recess[k]])
                make_face(recess)
            else:
                face = make_face(outside)
                if sign == 1 and row == 3 and col == 2:
                    landmark_faces.append(face)
    for row in range(9):
        make_face([grid[row][5], tips[row], tips[row+1], grid[row+1][5]])

# Dense actual neck -> authored rear edge. The fan is a known provisional
# transition; do not call it animation-ready or a fully validated weld.
rim = [halves[1][row][0] for row in range(10)] + [halves[-1][row][0] for row in range(8, 0, -1)]
anchors = [0]
for j in range(1, len(rim)):
    last_possible = len(seam) - (len(rim)-j)
    candidates = range(anchors[-1]+1, last_possible+1)
    anchor = min(candidates, key=lambda i: (seam[i].co.x-rim[j].co.x)**2 + (seam[i].co.z-rim[j].co.z)**2)
    anchors.append(anchor)
for j in range(len(rim)):
    start = anchors[j]
    stop = anchors[j+1] if j+1 < len(rim) else len(seam)
    for i in range(start, stop):
        make_face([seam[i % len(seam)], seam[(i+1) % len(seam)], rim[j]])
    make_face([seam[stop % len(seam)], rim[(j+1) % len(rim)], rim[j]])

bmesh.ops.recalc_face_normals(bm, faces=all_new_faces)
bm.normal_update()
if landmark_faces[0].normal.x < 0:
    bmesh.ops.reverse_faces(bm, faces=all_new_faces)
    bm.normal_update()
if landmark_faces[0].normal.x <= 0:
    raise RuntimeError('Cannot establish outward orientation of the cheek surface')
base_info = {
    'vertices': len(bm.verts), 'edges': len(bm.edges), 'faces': len(bm.faces),
    'boundary_edges': sum(e.is_boundary for e in bm.edges),
    'loose_edges': sum(e.is_wire for e in bm.edges),
    'edges_with_more_than_two_faces': sum(len(e.link_faces) > 2 for e in bm.edges),
    'faces_area_at_most_1e-12': sum(f.calc_area() <= 1e-12 for f in bm.faces),
    'smallest_face_area_m2': min(f.calc_area() for f in bm.faces),
}
if base_info['boundary_edges'] != 311 or base_info['loose_edges'] or base_info['edges_with_more_than_two_faces'] or base_info['faces_area_at_most_1e-12']:
    raise RuntimeError('Authored head failed basic topology preconditions')
mesh = bpy.data.meshes.new('VA_RESH_PRIMARY_HEAD_CANDIDATE_CAGE')
bm.to_mesh(mesh)
bm.free()
for polygon in mesh.polygons:
    polygon.use_smooth = True

# Exact edge creases keep the high-density source seam fixed while preview
# subdivision rounds the sparse form. It is still a separate unwelded object.
uses = Counter()
for face in mesh.polygons:
    for key in face.edge_keys:
        uses[tuple(sorted(key))] += 1
crease = mesh.attributes.new(name='crease_edge', type='FLOAT', domain='EDGE')
for edge in mesh.edges:
    if uses[tuple(sorted(edge.vertices))] == 1:
        crease.data[edge.index].value = 1.0
head = bpy.data.objects.new('HEAD_CANDIDATE_01_UNWELDED', mesh)
head.color = (.6, .6, .6, 1)
sub = head.modifiers.new('Primary_form_preview_subdivision', 'SUBSURF')
sub.levels = 2
sub.render_levels = 2

scene = bpy.data.scenes.new('VARESH_PRIMARY_HEAD_CANDIDATE_01')
scene.world = work_scene.world
body = original_body.copy()
body.data = original_body.data.copy()
body.name = 'BODY_CANDIDATE_DUPLICATE_OPEN_NECK'
body.color = (.6, .6, .6, 1)
scene.collection.objects.link(body)
scene.collection.objects.link(head)
camera = work_scene.camera.copy()
camera.data = work_scene.camera.data.copy()
camera.name = 'CANDIDATE_REVIEW_CAMERA'
scene.collection.objects.link(camera)
scene.camera = camera
scene.render.engine = 'BLENDER_WORKBENCH'
scene.render.resolution_x = scene.render.resolution_y = 900
scene.render.resolution_percentage = 100
sh = scene.display.shading
sh.light = 'STUDIO'; sh.color_type = 'SINGLE'; sh.single_color = (.6, .6, .6)
sh.show_cavity = False; sh.show_shadows = False; sh.background_type = 'WORLD'
if bpy.context.window is None:
    raise RuntimeError('Cannot select candidate scene for dependency-graph evaluation')
bpy.context.window.scene = scene
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()
evaluated = bpy.data.meshes.new_from_object(head.evaluated_get(dg), depsgraph=dg)
eval_bm = bmesh.new()
eval_bm.from_mesh(evaluated)
eval_boundary = [e for e in eval_bm.edges if e.is_boundary]
eval_verts = {v for e in eval_boundary for v in e.verts}

def distance_to_segment(p, a, b):
    d = b-a
    t = max(0.0, min(1.0, (p-a).dot(d) / d.length_squared)) if d.length_squared else 0.0
    return (p - (a + d*t)).length

body_segments = [(seam_coords[i], seam_coords[(i+1) % len(seam_coords)]) for i in range(len(seam_coords))]
eval_segments = [(e.verts[0].co.copy(), e.verts[1].co.copy()) for e in eval_boundary]
head_to_body = max(min(distance_to_segment(v.co, a, b) for a, b in body_segments) for v in eval_verts)
body_to_head = max(min(distance_to_segment(v, a, b) for a, b in eval_segments) for v in seam_coords)
eval_info = {'vertices': len(eval_bm.verts), 'edges': len(eval_bm.edges), 'faces': len(eval_bm.faces),
             'boundary_edges': len(eval_boundary), 'loose_edges': sum(e.is_wire for e in eval_bm.edges),
             'edges_with_more_than_two_faces': sum(len(e.link_faces) > 2 for e in eval_bm.edges),
             'faces_area_at_most_1e-12': sum(f.calc_area() <= 1e-12 for f in eval_bm.faces)}
eval_bm.free()

# Blender's BVH overlap is a broad diagnostic, not complete intersection proof.
# Exclude shared vertices to suppress expected neighboring-face contacts; folded
# adjacent faces and coplanar/near contacts remain unverified.
coords = [v.co.copy() for v in evaluated.vertices]
polygons = [tuple(p.vertices) for p in evaluated.polygons]
tree = BVHTree.FromPolygons(coords, polygons, all_triangles=False, epsilon=0.0)
overlaps = tree.overlap(tree)
nonadjacent = [(a,b) for a,b in overlaps if a < b and not set(polygons[a]).intersection(polygons[b])]
del tree, coords, polygons, overlaps

camera.matrix_world = Matrix(inspection['views']['oblique']['matrix_world'])
camera.data.ortho_scale = inspection['views']['oblique']['ortho_scale']
scene.render.filepath = str(OUT / 'after_oblique.png')
bpy.context.view_layer.update()
if mesh_fingerprint(body.data) != source_body_fp or mesh_fingerprint(original_head.data) != source_head_fp:
    raise RuntimeError('The protected body or restored head changed during construction')

# Save once before rendering: even a failed artistic attempt remains inspectable.
bpy.ops.wm.save_as_mainfile(filepath=str(OUTPUT), compress=True, copy=True)
if not OUTPUT.is_file() or OUTPUT.stat().st_size >= 50 * 1024 * 1024:
    raise RuntimeError('Candidate blend missing or exceeds the 50 MiB limit')
camera_checks = {}
for name in ('side', 'front', 'oblique', 'underside'):
    target = Matrix(inspection['views'][name]['matrix_world'])
    camera.matrix_world = target
    camera.data.ortho_scale = inspection['views'][name]['ortho_scale']
    bpy.context.view_layer.update()
    camera_checks[name] = max(abs(camera.matrix_world[i][j]-target[i][j]) for i in range(4) for j in range(4))
    scene.render.filepath = str(OUT / ('after_' + name + '.png'))
    bpy.ops.render.render(write_still=True, scene=scene.name)

# Separate, labeled wire-over-solid diagnostic; never part of the saved candidate.
wire = head.copy()
wire.name = 'TEMPORARY_TOPOLOGY_DISPLAY'
wire.color = (.025, .025, .025, 1)
wireframe = wire.modifiers.new('Diagnostic_wire', 'WIREFRAME')
wireframe.thickness = .00045
wireframe.use_replace = True
scene.collection.objects.link(wire)
sh.color_type = 'OBJECT'
camera.matrix_world = Matrix(inspection['views']['oblique']['matrix_world'])
camera.data.ortho_scale = .44
scene.render.filepath = str(OUT / 'after_topology_oblique.png')
bpy.ops.render.render(write_still=True, scene=scene.name)

# Reopen the saved candidate once, read-only, to check the original objects and
# original working scene are actually retained on disk.
bpy.ops.wm.open_mainfile(filepath=str(OUTPUT), load_ui=False, use_scripts=False)
reopened = {
    'source_scene': bpy.data.scenes.get('Scene') is not None,
    'original_working_scene': bpy.data.scenes.get('WORKING_VARESH_HEAD_REBUILD') is not None,
    'candidate_scene': bpy.data.scenes.get('VARESH_PRIMARY_HEAD_CANDIDATE_01') is not None,
    'original_source_object': bpy.data.objects.get('SK_Varesh_ClosedBody') is not None,
    'original_facial_reference': bpy.data.objects.get('REF_FacialSurface') is not None,
    'original_correct_head': bpy.data.objects.get('HEAD_CORRECT_EVALUATED_UNWELDED') is not None,
    'candidate_head': bpy.data.objects.get('HEAD_CANDIDATE_01_UNWELDED') is not None,
    'candidate_body': bpy.data.objects.get('BODY_CANDIDATE_DUPLICATE_OPEN_NECK') is not None,
}
if not all(reopened.values()):
    raise RuntimeError('Saved candidate did not retain its required source objects')
saved_body_equal = mesh_fingerprint(bpy.data.objects['BODY_CANDIDATE_DUPLICATE_OPEN_NECK'].data) == source_body_fp
saved_original_head_equal = mesh_fingerprint(bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED'].data) == source_head_fp
after = {name: digest(path) for name, path in INPUTS.items()}
report = {
    'status': 'ONE EARLY ARTISTIC CANDIDATE; UNAPPROVED; NO FUNCTIONAL MOUTH CLAIM',
    'blender_version': bpy.app.version_string,
    'methods': 'Individually authored symmetric longitudinal skull, cheek, muzzle, lip and jaw strips; inset orbital patch; actual 311-point seam; dense-to-sparse triangle fan; level-2 preview subdivision with boundary crease.',
    'references': ['HEAD-TARGET.md', 'manual_sculpt.md',
                   'https://digimorph.geo.utexas.edu/specimens/Crocuta_crocuta/female/',
                   'https://docs.daz3d.com/public/software/hexagon/2/userguide/modeling_figures/dinosaur/start#creating_the_head_s_details',
                   'https://nostarch.com/download/samples/Blender_ch5.pdf'],
    'design_landmarks_are_provisional': True,
    'input_sha256_before': before, 'input_sha256_after': after, 'inputs_unchanged': before == after,
    'original_body_mesh_fingerprint': source_body_fp, 'original_evaluated_head_mesh_fingerprint': source_head_fp,
    'saved_duplicate_body_matches_baseline': saved_body_equal,
    'saved_original_head_matches_baseline': saved_original_head_equal,
    'saved_objects_reopened': reopened,
    'candidate_filename': OUTPUT.name, 'candidate_bytes': OUTPUT.stat().st_size, 'candidate_sha256': digest(OUTPUT),
    'base_head_topology': base_info, 'evaluated_head_topology': eval_info,
    'seam': {'body_base_vertices': 311, 'candidate_base_vertices': 311,
             'transition_sparse_vertices': len(rim), 'transition_body_indices': anchors,
             'welded': False, 'evaluated_head_to_body_segment_max_m': head_to_body,
             'body_to_evaluated_head_segment_max_m': body_to_head},
    'self_overlap_nonadjacent_pairs': len(nonadjacent), 'self_overlap_sample': nonadjacent[:20],
    'intersection_limit': 'BVH broad diagnostic excludes all face pairs sharing a vertex; coplanar, near and adjacent-fold cases remain unverified.',
    'body_candidate_intersection_limit': 'Body and head occupy opposite sides of the y=0.48 plane, except their intentionally coincident open boundaries; seam is not welded.',
    'same_camera_matrix_max_abs_error': camera_checks,
    'not_tested': ['oral lining and opening', 'rigging and animation', 'UVs and materials', 'Godot and gameplay', 'GPU budget', 'complete self intersection and vertex-fan validation'],
    'elapsed_seconds': round(time.perf_counter() - START, 3),
}
(OUT / 'candidate_report.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
if before != after or not saved_body_equal or not saved_original_head_equal:
    raise RuntimeError('An input or saved protected mesh changed')
print('DONE HEAD_CANDIDATE_01', json.dumps({'file_bytes': report['candidate_bytes'],
      'base_head_topology': base_info, 'evaluated_head_topology': eval_info,
      'seam': report['seam'], 'nonadjacent_overlaps': len(nonadjacent),
      'elapsed_seconds': report['elapsed_seconds']}), flush=True)
