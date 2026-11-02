"""One reversible Laplacian/Hook experiment on the actual Varesh face.

Run headlessly with an isolated process temp directory. The input file is never
overwritten. A saved candidate is provisional and requires visual review.
"""
raise RuntimeError('EVIDENCE ONLY: first trial failed. Do not rerun until a reviewed multi-view mouth target and seam-safe correction exist.')

import argparse
import ctypes
import hashlib
import json
import math
import struct
import sys
import time
import traceback
from collections import Counter
from pathlib import Path

import bpy
from mathutils import Vector
from mathutils.kdtree import KDTree

started = time.perf_counter()
parser = argparse.ArgumentParser()
parser.add_argument('--source', type=Path, required=True)
parser.add_argument('--landmarks', type=Path, required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
source, landmark_path = args.source.resolve(strict=True), args.landmarks.resolve(strict=True)
out = args.output.resolve()
if not bpy.app.background or out.exists():
    raise RuntimeError('Require a background process and a new output directory')
if Path(bpy.data.filepath).resolve() != source:
    raise RuntimeError('Unexpected loaded source')
sha = lambda path: hashlib.sha256(path.read_bytes()).hexdigest()
source_hash = sha(source)
landmarks = json.loads(landmark_path.read_text(encoding='utf-8'))
if landmarks['source_hash_before'] != source_hash:
    raise RuntimeError('Landmarks do not match the input file')
pts = {p['label']: Vector(p['position']) for p in landmarks['landmarks'] if p['hit']}
out.mkdir(parents=True)
diagnostics = {}


def hash_body(body):
    h = hashlib.sha256()
    for vertex in body.data.vertices:
        h.update(bytes(vertex.co))
    for edge in body.data.edges:
        h.update(struct.pack('<II', *edge.vertices))
    return h.hexdigest()


def topology(mesh):
    h = hashlib.sha256()
    h.update(struct.pack('<III', len(mesh.vertices), len(mesh.edges), len(mesh.polygons)))
    for edge in mesh.edges:
        h.update(struct.pack('<II', *edge.vertices))
    for face in mesh.polygons:
        h.update(struct.pack('<I', len(face.vertices)))
        for vertex in face.vertices:
            h.update(struct.pack('<I', vertex))
    return h.hexdigest()


def find_neck_seam(mesh):
    counts = Counter(key for polygon in mesh.polygons for key in polygon.edge_keys)
    edges = [key for key, count in counts.items() if count == 1 and
             all(abs(mesh.vertices[i].co.y - .48) < .00001 for i in key)]
    vertices = {i for edge in edges for i in edge}
    if len(edges) != 311 or len(vertices) != 311:
        raise RuntimeError('Expected 311-point neck seam not found')
    return vertices


def peak_working_set():
    class Counters(ctypes.Structure):
        _fields_ = [('cb', ctypes.c_ulong), ('PageFaultCount', ctypes.c_ulong)] + [
            (name, ctypes.c_size_t) for name in ('PeakWorkingSetSize', 'WorkingSetSize',
                'QuotaPeakPagedPoolUsage', 'QuotaPagedPoolUsage', 'QuotaPeakNonPagedPoolUsage',
                'QuotaNonPagedPoolUsage', 'PagefileUsage', 'PeakPagefileUsage')]
    data = Counters()
    data.cb = ctypes.sizeof(data)
    ctypes.windll.kernel32.GetCurrentProcess.restype = ctypes.c_void_p
    fn = ctypes.windll.psapi.GetProcessMemoryInfo
    fn.argtypes = [ctypes.c_void_p, ctypes.POINTER(Counters), ctypes.c_ulong]
    return data.PeakWorkingSetSize if fn(ctypes.windll.kernel32.GetCurrentProcess(),
                                         ctypes.byref(data), data.cb) else None


def render(scene, prefix):
    camera, center = scene.camera, Vector((0, .46, .46))
    camera.data.type = 'ORTHO'
    camera.data.ortho_scale = .62
    scene.render.engine = 'BLENDER_WORKBENCH'
    scene.render.resolution_x = scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    shading = scene.display.shading
    shading.light, shading.color_type, shading.single_color = 'STUDIO', 'SINGLE', (.6, .6, .6)
    shading.show_cavity = shading.show_shadows = False
    shading.background_type = 'WORLD'
    for label, offset in [('side', (-3, 0, 0)), ('front', (0, 3, 0)),
                          ('oblique', (-3, 3, 1.8)), ('underside', (0, 0, -3))]:
        camera.location = center + Vector(offset)
        camera.rotation_euler = (center - camera.location).to_track_quat('-Z', 'Y').to_euler()
        scene.render.filepath = str(out / (prefix + '_' + label + '.png'))
        bpy.ops.render.render(write_still=True, scene=scene.name)


try:
    scene = bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
    if bpy.context.window:
        bpy.context.window.scene = scene
    bpy.context.view_layer.update()
    head = bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
    body = bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
    if head.name not in scene.objects or body.name not in scene.objects or len(head.modifiers):
        raise RuntimeError('Unexpected head, body or modifier context')
    if any(abs(head.matrix_world[i][j] - (1 if i == j else 0)) > 1e-7
           for i in range(4) for j in range(4)):
        raise RuntimeError('Unexpected head transform')
    original_head = head
    head = original_head.copy()
    head.data = original_head.data.copy()
    head.name = 'HEAD_LAPLACIAN_CANDIDATE_UNAPPROVED'
    scene.collection.objects.link(head)
    original_head.hide_render = True
    original_head.hide_set(True)
    before = [vertex.co.copy() for vertex in head.data.vertices]
    body_before, topo_before = hash_body(body), topology(head.data)
    seam = find_neck_seam(head.data)
    body_seam = find_neck_seam(body.data)
    body_tree = KDTree(len(body_seam))
    for i in body_seam:
        body_tree.insert(body.data.vertices[i].co, i)
    body_tree.balance()
    seam_body = {i: body_tree.find(before[i])[1] for i in seam}
    seam_initial_max = max((before[i] - body.data.vertices[j].co).length for i, j in seam_body.items())
    if seam_initial_max > 1e-7 or len(set(seam_body.values())) != 311:
        raise RuntimeError('Initial 311-to-311 head/body seam does not match uniquely')
    nostril_width = (pts['left_nostril_region'] - pts['right_nostril_region']).length
    eye_width = (pts['left_eye_region'] - pts['right_eye_region']).length
    muzzle_radius, eye_radius, step = nostril_width * 1.25, eye_width / 6, nostril_width * .5
    if not .02 < nostril_width < .05 or not .06 < eye_width < .13 or not .005 < step < .03:
        raise RuntimeError('Unexpected marker scale')
    muzzle = {i for i, co in enumerate(before) if (co - pts['nose_midline']).length <= muzzle_radius}
    eyes = {i for i, co in enumerate(before) if
            min((co - pts['left_eye_region']).length, (co - pts['right_eye_region']).length) <= eye_radius}
    if len(muzzle) < 10 or len(eyes) < 10 or muzzle & (eyes | seam):
        raise RuntimeError('Anchor neighborhoods overlap or are empty')
    anchors = seam | eyes | muzzle
    diagnostics.update(neck_anchor_count=len(seam), eye_anchor_count=len(eyes),
                       muzzle_anchor_count=len(muzzle), total_anchor_count=len(anchors),
                       nostril_marker_width_m=nostril_width, eye_marker_width_m=eye_width,
                       muzzle_radius_m=muzzle_radius, eye_radius_m=eye_radius,
                       proposed_forward_step_m=step, initial_head_body_seam_max_m=seam_initial_max)
    tree = KDTree(len(before))
    for i, co in enumerate(before):
        tree.insert(co, i)
    tree.balance()
    labels = ('left_eye_region', 'right_eye_region', 'left_nostril_region',
              'right_nostril_region', 'nose_midline', 'lower_lip_midline')
    tracked = {name: tree.find(pts[name])[1] for name in labels}
    if tracked['nose_midline'] not in muzzle:
        raise RuntimeError('Nose marker missing from movable anchor group')
    render(scene, 'before')
    for obj in bpy.context.selected_objects:
        obj.select_set(False)
    head.select_set(True)
    bpy.context.view_layer.objects.active = head
    group_anchors = head.vertex_groups.new(name='VARESH_LAPLACIAN_ANCHORS')
    group_anchors.add(sorted(anchors), 1.0, 'REPLACE')
    group_muzzle = head.vertex_groups.new(name='VARESH_MUZZLE_HOOK')
    group_muzzle.add(sorted(muzzle), 1.0, 'REPLACE')
    control = bpy.data.objects.new('VARESH_MUZZLE_CONTROL_UNAPPROVED', None)
    scene.collection.objects.link(control)
    hook = head.modifiers.new('VARESH_MUZZLE_HOOK', 'HOOK')
    hook.object = control
    hook.vertex_group = group_muzzle.name
    hook.falloff_type = 'NONE'
    hook.matrix_inverse = control.matrix_world.inverted() @ head.matrix_world
    bpy.context.view_layer.update()
    neutral_head = head.evaluated_get(bpy.context.evaluated_depsgraph_get())
    neutral_mesh = neutral_head.to_mesh()
    if len(neutral_mesh.vertices) != len(before):
        raise RuntimeError('Neutral Hook changed topology')
    neutral_max = max((v.co - old).length for v, old in zip(neutral_mesh.vertices, before))
    neutral_head.to_mesh_clear()
    diagnostics['neutral_hook_max_movement_m'] = neutral_max
    if neutral_max > 1e-6:
        raise RuntimeError('Hook moved the face before binding')
    deform = head.modifiers.new('VARESH_LAPLACIAN_UNAPPROVED', 'LAPLACIANDEFORM')
    deform.vertex_group = group_anchors.name
    deform.iterations = 1
    bpy.context.view_layer.update()
    bind_status = bpy.ops.object.laplaciandeform_bind(modifier=deform.name)
    if 'FINISHED' not in bind_status or not deform.is_bind:
        raise RuntimeError('Laplacian did not bind')
    control.location.y += step
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    depsgraph.update()
    evaluated_head = head.evaluated_get(depsgraph)
    evaluated_mesh = evaluated_head.to_mesh()
    after = [v.co.copy() for v in evaluated_mesh.vertices]
    if not all(math.isfinite(value) for co in after for value in co):
        evaluated_head.to_mesh_clear()
        raise RuntimeError('Laplacian produced non-finite coordinates')
    diagnostics['deformation_evaluated'] = True
    if len(evaluated_mesh.vertices) != len(before) or topology(evaluated_mesh) != topo_before:
        evaluated_head.to_mesh_clear()
        raise RuntimeError('Evaluated head topology changed')
    evaluated_head.to_mesh_clear()
    moved = [(a - b).length for a, b in zip(after, before)]
    free_moved = [moved[i] for i in range(len(moved)) if i not in anchors]
    seam_max = max(moved[i] for i in seam)
    eye_max = max(moved[i] for i in eyes)
    seam_body_max = max((after[i] - body.data.vertices[j].co).length for i, j in seam_body.items())
    nose_delta = after[tracked['nose_midline']] - before[tracked['nose_midline']]
    diagnostics.update(head_max_movement_m=max(moved),
                       head_vertices_moved_over_1e_6=sum(d > 1e-6 for d in moved),
                       free_vertices_moved_over_1e_6=sum(d > 1e-6 for d in free_moved),
                       free_vertices_max_movement_m=max(free_moved) if free_moved else 0,
                       seam_max_movement_m=seam_max, eye_anchor_max_movement_m=eye_max,
                       evaluated_head_body_seam_max_m=seam_body_max,
                       nose_marker_delta_m=list(nose_delta),
                       tracked_landmark_deltas_m={k: list(after[i] - before[i]) for k, i in tracked.items()},
                       body_unchanged=hash_body(body) == body_before,
                       input_unchanged=sha(source) == source_hash)
    if seam_max > 1e-6 or seam_body_max > 1e-6 or eye_max > .0001:
        raise RuntimeError('Protected seam moved over 0.001 mm or eye anchors over 0.1 mm')
    if not .001 < max(moved) < .05 or abs(nose_delta.y - step) > .002:
        raise RuntimeError('Movement outside guard or hook did not move nose as intended')
    if not free_moved or max(free_moved) <= 1e-6:
        raise RuntimeError('No free vertices moved; solver may have failed or only the Hook acted')
    if hash_body(body) != body_before or sha(source) != source_hash:
        raise RuntimeError('Body or input changed')
    render(scene, 'after')
    output = out / 'varesh_laplacian_face_unreviewed.blend'
    bpy.ops.wm.save_as_mainfile(filepath=str(output), compress=True, copy=True)
    diagnostics.update(status='UNREVIEWED CANDIDATE; NO ART OR GAME ACCEPTANCE',
                       candidate=output.name, source=source.name, source_hash=source_hash,
                       elapsed_seconds=round(time.perf_counter() - started, 3),
                       peak_process_working_set_bytes=peak_working_set())
    (out / 'result.json').write_text(json.dumps(diagnostics, indent=2), encoding='utf-8')
    print('DONE LAPLACIAN_FACE', json.dumps(diagnostics), flush=True)
except Exception as exc:
    traceback.print_exc()
    if diagnostics.get('deformation_evaluated') and sha(source) == source_hash:
        try:
            render(scene, 'failed')
            diagnostics['failed_images_retained'] = True
        except Exception as render_exc:
            diagnostics['failed_render_error'] = str(render_exc)
        try:
            failed_file = out / 'varesh_laplacian_FAILED_EVIDENCE_ONLY.blend'
            bpy.ops.wm.save_as_mainfile(filepath=str(failed_file), compress=True, copy=True)
            diagnostics['failed_candidate_evidence'] = failed_file.name
        except Exception as save_exc:
            diagnostics['failed_save_error'] = str(save_exc)
    diagnostics.update(status='FAILED - NO CANDIDATE ACCEPTED', error=str(exc),
                       source_unchanged=sha(source) == source_hash,
                       elapsed_seconds=round(time.perf_counter() - started, 3),
                       peak_process_working_set_bytes=peak_working_set())
    (out / 'result.json').write_text(json.dumps(diagnostics, indent=2), encoding='utf-8')
    print('FAILED LAPLACIAN_FACE', json.dumps(diagnostics), flush=True)
