"""Read-only inspection of the saved evaluated-face baseline; no geometry edits."""
import hashlib
import json
import time
from collections import Counter
from pathlib import Path

import bpy
from mathutils import Vector

START = time.perf_counter()
ROOT = Path.cwd()
OUT = ROOT / 'docs/specs/rebuild/varesh/evidence/2026-11-02/head-candidate-01'
INPUTS = {
    'correct_evaluated_working': ROOT / 'docs/specs/rebuild/varesh/evidence/2026-11-02/correct-head-baseline-01/varesh_correct_head_reference_working.blend',
    'original_restored': ROOT / 'docs/specs/rebuild/varesh/evidence/2026-10-31/face-restored-unapproved.blend',
    'earlier_open_neck_working': ROOT / 'docs/specs/rebuild/varesh/evidence/2026-11-02/head-working-01/varesh_head_rebuild_working.blend',
}

def digest(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for block in iter(lambda: f.read(1024 * 1024), b''):
            h.update(block)
    return h.hexdigest()

if not bpy.app.background or not OUT.is_dir():
    raise RuntimeError('Use background Blender and the task evidence directory')
before = {name: digest(path) for name, path in INPUTS.items()}
bpy.ops.wm.open_mainfile(filepath=str(INPUTS['correct_evaluated_working']), load_ui=False, use_scripts=False)
scene = bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
body = bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
head = bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
original = bpy.data.objects['SK_Varesh_ClosedBody']
reference = bpy.data.objects['REF_FacialSurface']
if bpy.context.window is not None:
    bpy.context.window.scene = scene

def mesh_info(obj):
    mesh = obj.data
    uses = Counter()
    for face in mesh.polygons:
        for key in face.edge_keys:
            uses[tuple(sorted(key))] += 1
    boundary = [e for e in mesh.edges if uses[tuple(sorted(e.vertices))] == 1]
    return {
        'vertices': len(mesh.vertices), 'edges': len(mesh.edges), 'faces': len(mesh.polygons),
        'boundary_edges': len(boundary),
        'nonmanifold_edges_over_two_faces': sum(v > 2 for v in uses.values()),
        'loose_edges': sum(uses[tuple(sorted(e.vertices))] == 0 for e in mesh.edges),
        'matrix_world': [list(row) for row in obj.matrix_world],
        'bounds': [[min(v.co[i] for v in mesh.vertices), max(v.co[i] for v in mesh.vertices)] for i in range(3)],
        'modifiers': [m.name for m in obj.modifiers],
    }

def section(y):
    points = []
    vertices = head.data.vertices
    for edge in head.data.edges:
        a, b = (vertices[i].co for i in edge.vertices)
        if (a.y <= y <= b.y or b.y <= y <= a.y) and abs(a.y - b.y) > 1e-10:
            u = (y - a.y) / (b.y - a.y)
            points.append(a.lerp(b, u))
    if not points:
        return {'y': y, 'intersections': 0}
    def sample_for_z(fraction):
        low = min(p.z for p in points)
        high = max(p.z for p in points)
        target = low + fraction * (high-low)
        near = sorted(points, key=lambda p: abs(p.z-target))[:max(4, len(points)//20)]
        return {'z': target, 'left_x': min(p.x for p in near), 'right_x': max(p.x for p in near)}
    return {'y': y, 'intersections': len(points),
            'bounds_x': [min(p.x for p in points), max(p.x for p in points)],
            'bounds_z': [min(p.z for p in points), max(p.z for p in points)],
            'transverse_samples_at_relative_height': [sample_for_z(f) for f in (0.2, 0.4, 0.6, 0.8)]}

scene.render.engine = 'BLENDER_WORKBENCH'
scene.render.resolution_x = scene.render.resolution_y = 900
scene.render.resolution_percentage = 100
sh = scene.display.shading
sh.light = 'STUDIO'; sh.color_type = 'SINGLE'; sh.single_color = (.6, .6, .6)
sh.show_cavity = False; sh.show_shadows = False; sh.background_type = 'WORLD'
camera = scene.camera
camera.data.type = 'ORTHO'; camera.data.ortho_scale = .62
center = Vector((0, .46, .46))
views = [('side', (-3, 0, 0)), ('front', (0, 3, 0)),
         ('oblique', (-3, 3, 1.8)), ('underside', (0, 0, -3))]
camera_data = {}
for name, offset in views:
    camera.location = center + Vector(offset)
    camera.rotation_euler = (center-camera.location).to_track_quat('-Z', 'Y').to_euler()
    bpy.context.view_layer.update()
    camera_data[name] = {'matrix_world': [list(row) for row in camera.matrix_world],
                         'ortho_scale': camera.data.ortho_scale}
    scene.render.filepath = str(OUT / ('before_' + name + '.png'))
    bpy.ops.render.render(write_still=True, scene=scene.name)

after = {name: digest(path) for name, path in INPUTS.items()}
report = {
    'purpose': 'Read-only identity, head cross-sections and cavity-off before views; no authored geometry.',
    'blender_version': bpy.app.version_string,
    'input_sha256_before': before, 'input_sha256_after': after,
    'inputs_unchanged': before == after,
    'working_scene': scene.name, 'scene_objects': [o.name for o in scene.objects],
    'reference_retained': reference.name, 'source_object_retained': original.name,
    'body': mesh_info(body), 'evaluated_face': mesh_info(head),
    'head_sections': [section(y) for y in (.481, .50, .52, .54, .56, .58, .60, .62, .64, .66, .68, .70, .72, .74)],
    'views': camera_data, 'elapsed_seconds': round(time.perf_counter() - START, 3),
}
(OUT / 'inspection.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
if before != after:
    raise RuntimeError('An input hash changed')
print('DONE WORKING_INSPECTION', json.dumps({'body': report['body'], 'head': report['evaluated_face'],
                                              'seconds': report['elapsed_seconds']}), flush=True)
