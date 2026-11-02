"""One protected, reference-guided Elastic Grab trial on the actual Varesh face.

Requires a task-owned hidden Blender window with its TEMP/TMP isolated by the
caller. The input is never saved over. Output remains an unreviewed candidate.
"""
raise RuntimeError('EVIDENCE ONLY: two Elastic Grab attempts were spent; no candidate. Do not rerun this route.')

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
from bpy_extras.view3d_utils import (
    location_3d_to_region_2d,
    region_2d_to_origin_3d,
    region_2d_to_vector_3d,
)
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

START = time.perf_counter()
parser = argparse.ArgumentParser()
parser.add_argument('--source', type=Path, required=True)
parser.add_argument('--landmarks', type=Path, required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
source = args.source.resolve(strict=True)
landmarks_path = args.landmarks.resolve(strict=True)
out = args.output.resolve()
if bpy.app.background or out.exists():
    raise RuntimeError('Require a hidden windowed process and a new output path')
if Path(bpy.data.filepath).resolve() != source:
    raise RuntimeError('Unexpected loaded source')
source_hash = hashlib.sha256(source.read_bytes()).hexdigest()
landmarks = json.loads(landmarks_path.read_text(encoding='utf-8'))
if landmarks['source_hash_before'] != source_hash:
    raise RuntimeError('Landmarks do not match this input')
points = {item['label']: Vector(item['position']) for item in landmarks['landmarks'] if item['hit']}
eye = (points['left_eye_region'] + points['right_eye_region']) * 0.5
nose = points['nose_midline']
dy, dz = nose.y - eye.y, nose.z - eye.z
angle = math.atan2(-dz, dy)
reference_angle = math.atan2(560 - 432, 440 - 288)
turn = angle - reference_angle
# Half the measured gap is a deliberately limited provisional edit, not canon.
delta = 0.5 * Vector((0, math.cos(turn) * dy - math.sin(turn) * dz - dy,
                      math.sin(turn) * dy + math.cos(turn) * dz - dz))
if dy <= 0 or dz >= 0 or not 0.005 < delta.length < 0.04:
    raise RuntimeError('Unexpected landmark geometry; no sculpt')
out.mkdir(parents=True)
state = {}


def digest_body(body):
    h = hashlib.sha256()
    for v in body.data.vertices:
        h.update(bytes(v.co))
    for edge in body.data.edges:
        h.update(struct.pack('<II', *edge.vertices))
    return h.hexdigest()


def digest_topology(mesh):
    h = hashlib.sha256()
    h.update(struct.pack('<III', len(mesh.vertices), len(mesh.edges), len(mesh.polygons)))
    for edge in mesh.edges:
        h.update(struct.pack('<II', *edge.vertices))
    for face in mesh.polygons:
        h.update(struct.pack('<I', len(face.vertices)))
        for vertex_index in face.vertices:
            h.update(struct.pack('<I', vertex_index))
    return h.hexdigest()


def seam_vertices(mesh):
    counts = Counter(key for face in mesh.polygons for key in face.edge_keys)
    boundary = [key for key, count in counts.items() if count == 1 and
                all(abs(mesh.vertices[i].co.y - .48) < .00001 for i in key)]
    ids = {i for key in boundary for i in key}
    if len(boundary) != 311 or len(ids) != 311:
        raise RuntimeError('Correct 311-edge neck seam not found')
    return sorted(ids)


def peak_working_set():
    class Counters(ctypes.Structure):
        _fields_ = [('cb', ctypes.c_ulong), ('PageFaultCount', ctypes.c_ulong)] + [
            (name, ctypes.c_size_t) for name in ('PeakWorkingSetSize', 'WorkingSetSize',
                'QuotaPeakPagedPoolUsage', 'QuotaPagedPoolUsage', 'QuotaPeakNonPagedPoolUsage',
                'QuotaNonPagedPoolUsage', 'PagefileUsage', 'PeakPagefileUsage')]
    value = Counters()
    value.cb = ctypes.sizeof(value)
    ctypes.windll.kernel32.GetCurrentProcess.restype = ctypes.c_void_p
    fn = ctypes.windll.psapi.GetProcessMemoryInfo
    fn.argtypes = [ctypes.c_void_p, ctypes.POINTER(Counters), ctypes.c_ulong]
    return value.PeakWorkingSetSize if fn(ctypes.windll.kernel32.GetCurrentProcess(),
                                          ctypes.byref(value), value.cb) else None


def render_views(prefix):
    scene = state['scene']
    camera = scene.camera
    center = Vector((0, .46, .46))
    camera.data.type = 'ORTHO'
    camera.data.ortho_scale = .62
    scene.render.engine = 'BLENDER_WORKBENCH'
    scene.render.resolution_x = scene.render.resolution_y = 900
    scene.render.resolution_percentage = 100
    sh = scene.display.shading
    sh.light = 'STUDIO'
    sh.color_type = 'SINGLE'
    sh.single_color = (.6, .6, .6)
    sh.show_cavity = sh.show_shadows = False
    sh.background_type = 'WORLD'
    for name, offset in [('side', (-3, 0, 0)), ('front', (0, 3, 0)),
                         ('oblique', (-3, 3, 1.8)), ('underside', (0, 0, -3))]:
        camera.location = center + Vector(offset)
        camera.rotation_euler = (center - camera.location).to_track_quat('-Z', 'Y').to_euler()
        scene.render.filepath = str(out / (prefix + '_' + name + '.png'))
        bpy.ops.render.render(write_still=True, scene=scene.name)


def fail(exc):
    traceback.print_exc()
    result = {'status': 'FAILED - NO CANDIDATE ACCEPTED', 'error': str(exc),
              'source_unchanged': hashlib.sha256(source.read_bytes()).hexdigest() == source_hash,
              'elapsed_seconds': round(time.perf_counter() - START, 3)}
    result.update(state.get('measurements', {}))
    (out / 'result.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
    print('FAILED ELASTIC_FACE', json.dumps(result), flush=True)
    bpy.ops.wm.quit_blender()


def setup():
    try:
        scene = bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
        bpy.context.window.scene = scene
        bpy.context.view_layer.update()
        head = bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
        body = bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
        if head.name not in scene.objects or body.name not in scene.objects:
            raise RuntimeError('Head or protected body absent from working scene')
        if any(abs(head.matrix_world[i][j] - (1 if i == j else 0)) > 1e-7
               for i in range(4) for j in range(4)):
            raise RuntimeError('Head transform is not identity; abort to avoid incorrect coordinates')
        state.update(scene=scene, head=head, body=body,
                     before=[v.co.copy() for v in head.data.vertices], body_hash=digest_body(body),
                     topology_hash=digest_topology(head.data), seam=seam_vertices(head.data))
        render_views('before')
        for obj in bpy.context.selected_objects:
            obj.select_set(False)
        head.select_set(True)
        bpy.context.view_layer.objects.active = head
        area = next(a for a in bpy.context.screen.areas if a.type == 'VIEW_3D')
        region = next(r for r in area.regions if r.type == 'WINDOW')
        view = area.spaces.active.region_3d
        view.view_perspective = 'ORTHO'
        view.view_location = (0, .59, .43)
        view.view_distance = .8
        view.view_rotation = Vector((1, 0, 0)).to_track_quat('-Z', 'Y')
        state.update(area=area, region=region, view=view)
        # Let the hidden viewport update its projection matrices before ray checks.
        bpy.app.timers.register(stroke, first_interval=2.0)
    except Exception as exc:
        fail(exc)
    return None


def stroke():
    try:
        head, body = state['head'], state['body']
        area, region, view = state['area'], state['region'], state['view']
        with bpy.context.temp_override(window=bpy.context.window, area=area, region=region):
            bpy.ops.wm.redraw_timer(type='DRAW_WIN_SWAP', iterations=1)
        bvh = BVHTree.FromObject(head, bpy.context.evaluated_depsgraph_get())
        hit, _, _, _ = bvh.ray_cast(Vector((-1, nose.y, nose.z)), Vector((1, 0, 0)))
        if hit is None:
            raise RuntimeError('No side surface at the nose landmark')
        end = hit + delta
        start_xy = location_3d_to_region_2d(region, view, hit)
        end_xy = location_3d_to_region_2d(region, view, end)
        span_xy = location_3d_to_region_2d(region, view, hit + Vector((0, math.hypot(dy, dz) * 1.5, 0)))
        if any(p is None for p in (start_xy, end_xy, span_xy)):
            raise RuntimeError('Viewport projection failed')
        if not (0 <= start_xy.x < region.width and 0 <= start_xy.y < region.height):
            raise RuntimeError('Stroke starts outside viewport')
        origin = region_2d_to_origin_3d(region, view, start_xy)
        direction = region_2d_to_vector_3d(region, view, start_xy)
        screen_hit, _, _, _ = bvh.ray_cast(origin, direction)
        if screen_hit is None or (screen_hit - hit).length > .002:
            raise RuntimeError('Projected cursor misses intended surface; no stroke')
        size = max(25, min(400, round((span_xy - start_xy).length)))
        screen_hits = []
        rounded_start_hit = None
        for i in range(16):
            sample_xy = start_xy.lerp(end_xy, i / 15)
            sample_event = Vector((int(sample_xy.x), int(sample_xy.y)))
            sample_origin = region_2d_to_origin_3d(region, view, sample_event)
            sample_direction = region_2d_to_vector_3d(region, view, sample_event)
            sample_hit, _, _, _ = bvh.ray_cast(sample_origin, sample_direction)
            screen_hits.append(sample_hit is not None)
            if i == 0:
                rounded_start_hit = sample_hit
        state['measurements'] = {'screen_sample_hit_count': sum(screen_hits),
                                 'screen_sample_hits': screen_hits,
                                 'screen_hit_error_m': (screen_hit - hit).length,
                                 'requested_drag_yz_m': [delta.y, delta.z]}
        if rounded_start_hit is None or (rounded_start_hit - hit).length > .002:
            raise RuntimeError('Rounded initial event misses the intended head point; no stroke')
        state['measurements']['rounded_screen_hit_error_m'] = (rounded_start_hit - hit).length
        mask = head.data.attributes.get('.sculpt_mask') or head.data.attributes.new('.sculpt_mask', 'FLOAT', 'POINT')
        for vertex in head.data.vertices:
            t = max(0., min(1., (.56 - vertex.co.y) / .06))
            mask.data[vertex.index].value = t * t * (3 - 2 * t)
        tree = KDTree(len(state['before']))
        for index, co in enumerate(state['before']):
            tree.insert(co, index)
        tree.balance()
        indices = {name: tree.find(points[name])[1] for name in
                   ('left_eye_region', 'right_eye_region', 'nose_midline', 'lower_lip_midline')}
        with bpy.context.temp_override(window=bpy.context.window, area=area, region=region):
            bpy.ops.object.mode_set(mode='SCULPT')
            bpy.context.tool_settings.sculpt.use_symmetry_x = True
            bpy.ops.brush.asset_activate(asset_library_type='ESSENTIALS',
                relative_asset_identifier='brushes/essentials_brushes-mesh_sculpt.blend/Brush/Elastic Grab')
            brush = bpy.context.tool_settings.sculpt.brush
            if brush is None or brush.sculpt_brush_type != 'ELASTIC_DEFORM':
                raise RuntimeError('Elastic Grab brush asset did not activate')
            unified = bpy.context.tool_settings.sculpt.unified_paint_settings
            unified.use_unified_size = False
            unified.use_unified_strength = False
            brush.strength = .35
            brush.size = size
            samples = []
            for i in range(16):
                t = i / 15
                xy = start_xy.lerp(end_xy, t)
                pos = hit.lerp(end, t)
                samples.append({'name': 'stroke', 'mouse': tuple(xy),
                    'mouse_event': (int(xy.x), int(xy.y)), 'is_start': i == 0,
                    'location': tuple(pos), 'pressure': 1., 'time': i * .05,
                    'size': size, 'x_tilt': 0, 'y_tilt': 0})
            status = bpy.ops.sculpt.brush_stroke(stroke=samples, override_location=False)
            bpy.ops.object.mode_set(mode='OBJECT')
        if len(head.data.vertices) != len(state['before']) or digest_topology(head.data) != state['topology_hash']:
            raise RuntimeError('Head topology changed; candidate not saved')
        movement = [(v.co - old).length for v, old in zip(head.data.vertices, state['before'])]
        protected = [movement[i] for i, old in enumerate(state['before']) if old.y <= .50]
        state['measurements'].update({'head_max_movement_m': max(movement),
                                      'head_vertices_moved_over_1e-6': sum(d > 1e-6 for d in movement),
                                      'protected_max_movement_m': max(protected) if protected else None})
        if 'FINISHED' not in status:
            raise RuntimeError('Stroke failed or head vertex count changed')
        if max(movement) < .00001 or max(movement) > .04:
            raise RuntimeError('Movement outside measured guard; candidate not saved')
        if not protected or max(protected) > 1e-7 or digest_body(body) != state['body_hash']:
            raise RuntimeError('Protected seam or body changed')
        if seam_vertices(head.data) != state['seam'] or max(movement[i] for i in state['seam']) > 1e-7:
            raise RuntimeError('The 311-point seam moved or changed')
        if hashlib.sha256(source.read_bytes()).hexdigest() != source_hash:
            raise RuntimeError('Input source changed')
        mask = head.data.attributes.get('.sculpt_mask')
        if mask:
            head.data.attributes.remove(mask)
        render_views('after')
        output = out / 'varesh_elastic_face_unreviewed.blend'
        bpy.ops.wm.save_as_mainfile(filepath=str(output), compress=True, copy=True)
        result = {'status': 'UNREVIEWED CANDIDATE - NO ART OR GAME ACCEPTANCE',
                  'source': source.name, 'source_hash': source_hash,
                  'source_unchanged': hashlib.sha256(source.read_bytes()).hexdigest() == source_hash,
                  'candidate': output.name, 'protected_body_unchanged': True,
                  'head_topology_unchanged': True, 'seam_vertices_verified': len(state['seam']),
                  'seam_max_movement_m': max(movement[i] for i in state['seam']),
                  'protected_head_vertices': len(protected),
                  'protected_max_movement_m': max(protected),
                  'head_vertices_moved_over_1e-6': sum(d > 1e-6 for d in movement),
                  'head_max_movement_m': max(movement), 'screen_hit_error_m': (screen_hit - hit).length,
                  'screen_sample_hit_count': sum(screen_hits), 'screen_sample_hits': screen_hits,
                  'brush_size_pixels': size, 'requested_drag_yz_m': [delta.y, delta.z],
                  'tracked_landmark_displacements_m': {k: list(head.data.vertices[i].co - state['before'][i])
                                                       for k, i in indices.items()},
                  'elapsed_seconds': round(time.perf_counter() - START, 3),
                  'peak_process_working_set_bytes': peak_working_set()}
        (out / 'result.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
        print('DONE ELASTIC_FACE', json.dumps(result), flush=True)
        bpy.ops.wm.quit_blender()
    except Exception as exc:
        fail(exc)
    return None


bpy.app.timers.register(setup, first_interval=3.0)
