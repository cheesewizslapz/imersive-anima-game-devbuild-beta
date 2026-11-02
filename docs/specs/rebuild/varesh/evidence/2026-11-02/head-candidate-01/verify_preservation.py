"""Compare saved original/reference objects against the input; read-only."""
import hashlib
import json
import struct
import time
from pathlib import Path

import bpy

started = time.perf_counter()
root = Path.cwd()
out = root / 'docs/specs/rebuild/varesh/evidence/2026-11-02/head-candidate-01'
baseline = root / 'docs/specs/rebuild/varesh/evidence/2026-11-02/correct-head-baseline-01/varesh_correct_head_reference_working.blend'
candidate = out / 'varesh_primary_head_candidate_01.blend'
names = ['SK_Varesh_ClosedBody', 'REF_FacialSurface', 'WORKING_VARESH_BODY_OPEN_NECK', 'HEAD_CORRECT_EVALUATED_UNWELDED']

def sha(path):
    h = hashlib.sha256()
    with path.open('rb') as f:
        for data in iter(lambda: f.read(1024*1024), b''):
            h.update(data)
    return h.hexdigest()

def geometry(mesh):
    h = hashlib.sha256()
    for v in mesh.vertices:
        h.update(struct.pack('<3f', *v.co))
    for p in mesh.polygons:
        h.update(struct.pack('<I', len(p.vertices)))
        for index in p.vertices:
            h.update(struct.pack('<I', index))
    return h.hexdigest()

def snapshot(path):
    bpy.ops.wm.open_mainfile(filepath=str(path), load_ui=False, use_scripts=False)
    result = {}
    for name in names:
        obj = bpy.data.objects[name]
        mods = []
        for mod in obj.modifiers:
            target = getattr(mod, 'target', None)
            mods.append({'name': mod.name, 'type': mod.type, 'viewport': mod.show_viewport,
                         'render': mod.show_render, 'target': target.name if target else None})
        result[name] = {
            'type': obj.type, 'mesh_name': obj.data.name,
            'mesh_vertices': len(obj.data.vertices), 'mesh_edges': len(obj.data.edges),
            'mesh_faces': len(obj.data.polygons), 'coordinate_and_face_hash': geometry(obj.data),
            'matrix_world': [list(row) for row in obj.matrix_world], 'modifiers': mods,
            'vertex_groups': [group.name for group in obj.vertex_groups],
            'material_slots': [mat.name if mat else None for mat in obj.data.materials],
            'scenes': sorted(scene.name for scene in bpy.data.scenes if obj.name in scene.objects),
        }
    return result

if not bpy.app.background:
    raise RuntimeError('Require background Blender')
before = {'baseline': sha(baseline), 'candidate': sha(candidate)}
source_objects = snapshot(baseline)
saved_objects = snapshot(candidate)
matches = {name: source_objects[name] == saved_objects[name] for name in names}
after = {'baseline': sha(baseline), 'candidate': sha(candidate)}
result = {'before_sha256': before, 'after_sha256': after, 'files_unchanged': before == after,
          'original_object_comparisons': matches, 'baseline_snapshots': source_objects,
          'limitations': 'Hashes cover positions and face indices, not every mesh attribute; transforms, scene links, modifier names/types/targets, vertex-group names and material slots are also compared.',
          'elapsed_seconds': round(time.perf_counter()-started, 3)}
(out / 'preservation_verification.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
if before != after or not all(matches.values()):
    raise RuntimeError('A file or retained object did not match')
print('DONE REFERENCE_PRESERVATION', json.dumps({'matches': matches, 'seconds': result['elapsed_seconds']}), flush=True)
