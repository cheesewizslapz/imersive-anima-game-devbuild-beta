"""Join the rejected Varesh face to its body on an isolated evidence copy.

This mechanical proof cannot approve the art, jaw, rig, or game integration.
The original source and failed candidate input are never overwritten.
"""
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

import bmesh
import bpy
from mathutils.kdtree import KDTree

started = time.perf_counter()
parser = argparse.ArgumentParser()
parser.add_argument('--source', required=True, type=Path)
parser.add_argument('--failed', required=True, type=Path)
parser.add_argument('--output', required=True, type=Path)
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
source, failed, out = args.source.resolve(strict=True), args.failed.resolve(strict=True), args.output.resolve()
if not bpy.app.background or out.exists() or Path(bpy.data.filepath).resolve() != failed:
    raise RuntimeError('Require background Blender, expected failed input, new output')
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
source_hash, failed_hash = sha(source), sha(failed)
out.mkdir(parents=True)
report = {}


def topo(mesh):
    h = hashlib.sha256()
    h.update(struct.pack('<III', len(mesh.vertices), len(mesh.edges), len(mesh.polygons)))
    for e in mesh.edges:
        h.update(struct.pack('<II', *e.vertices))
    for face in mesh.polygons:
        h.update(struct.pack('<I', len(face.vertices)))
        for i in face.vertices:
            h.update(struct.pack('<I', i))
    return h.hexdigest()


def positions_hash(mesh):
    h = hashlib.sha256()
    for vertex in mesh.vertices:
        h.update(bytes(vertex.co))
    return h.hexdigest()


def boundary(mesh):
    counts = Counter(key for face in mesh.polygons for key in face.edge_keys)
    edges = {key for key, count in counts.items() if count == 1 and
             all(abs(mesh.vertices[i].co.y - .48) < .00001 for i in key)}
    vertices = {i for edge in edges for i in edge}
    if len(edges) != 311 or len(vertices) != 311:
        raise RuntimeError('Expected 311-edge boundary missing')
    return vertices, edges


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


try:
    if source_hash != 'b40e2a434ab4d0cd93099b785fff7fdb5641fd79ea762b72d12a860b84f7b7df':
        raise RuntimeError('Correct baseline does not match the recorded landmark input')
    work_scene = bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
    bpy.context.window.scene = work_scene
    bpy.context.view_layer.update()
    reference = bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
    body = bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
    deformed = bpy.data.objects['HEAD_LAPLACIAN_CANDIDATE_UNAPPROVED']
    for obj in (reference, body, deformed):
        if obj.name not in work_scene.objects or any(
            abs(obj.matrix_world[i][j] - (1 if i == j else 0)) > 1e-7
            for i in range(4) for j in range(4)):
            raise RuntimeError('Object missing from expected scene or non-identity transform')
    with bpy.data.libraries.load(str(source), link=False) as (available, requested):
        names = ['HEAD_CORRECT_EVALUATED_UNWELDED', 'WORKING_VARESH_BODY_OPEN_NECK']
        if not all(name in available.objects for name in names):
            raise RuntimeError('Correct source objects are missing')
        requested.objects = names
    baseline_head, baseline_body = requested.objects
    if baseline_head is None or baseline_body is None:
        raise RuntimeError('Could not read correct source geometry')
    for actual, baseline in ((reference, baseline_head), (body, baseline_body)):
        if topo(actual.data) != topo(baseline.data) or positions_hash(actual.data) != positions_hash(baseline.data):
            raise RuntimeError('Failed file reference geometry differs from original source')
    report['reference_and_body_match_source'] = True
    head_seam, head_boundary_edges = boundary(reference.data)
    body_seam, body_boundary_edges = boundary(body.data)
    body_tree = KDTree(len(body_seam))
    for i in body_seam:
        body_tree.insert(body.data.vertices[i].co, i)
    body_tree.balance()
    pairs = {i: body_tree.find(reference.data.vertices[i].co)[1] for i in head_seam}
    if len(set(pairs.values())) != 311:
        raise RuntimeError('Boundary correspondence is not one-to-one')
    if any((reference.data.vertices[i].co - body.data.vertices[j].co).length > 1e-7
           for i, j in pairs.items()):
        raise RuntimeError('Original boundary pairs are not coincident')
    mapped_head_boundary = {tuple(sorted((pairs[a], pairs[b]))) for a, b in head_boundary_edges}
    if mapped_head_boundary != body_boundary_edges:
        raise RuntimeError('Original boundary edge loops do not correspond')
    depsgraph = bpy.context.evaluated_depsgraph_get()
    depsgraph.update()
    evaluated = deformed.evaluated_get(depsgraph)
    head_mesh = bpy.data.meshes.new_from_object(evaluated, preserve_all_data_layers=True, depsgraph=depsgraph)
    if topo(head_mesh) != topo(reference.data):
        raise RuntimeError('Evaluated head topology no longer matches baseline')
    head_positions = [v.co.copy() for v in head_mesh.vertices]
    body_positions = [v.co.copy() for v in body.data.vertices]
    if not all(math.isfinite(x) for co in head_positions for x in co):
        raise RuntimeError('Head contains non-finite coordinates')
    seam_distance = max((head_positions[i] - body_positions[j]).length for i, j in pairs.items())
    report.update(original_seam_pairs=len(pairs), evaluated_seam_max_m=seam_distance)
    if seam_distance > .0001:
        raise RuntimeError('Evaluated head seam exceeds 0.1 mm stop limit')
    body_edges = [tuple(e.vertices) for e in body.data.edges]
    head_edges = [tuple(e.vertices) for e in head_mesh.edges]
    expected_faces = len(body.data.polygons) + len(head_mesh.polygons)
    evidence_scene = bpy.data.scenes.new('VARESH_WELD_FAILED_ART_EVIDENCE')
    bpy.context.window.scene = evidence_scene
    body_copy = bpy.data.objects.new('BODY_COPY_FOR_WELD', body.data.copy())
    head_copy = bpy.data.objects.new('FAILED_HEAD_COPY_FOR_WELD', head_mesh)
    evidence_scene.collection.objects.link(body_copy)
    evidence_scene.collection.objects.link(head_copy)
    bpy.context.view_layer.update()
    for obj in bpy.context.selected_objects:
        obj.select_set(False)
    body_copy.select_set(True)
    head_copy.select_set(True)
    bpy.context.view_layer.objects.active = body_copy
    if 'FINISHED' not in bpy.ops.object.join():
        raise RuntimeError('Copy join did not complete')
    joined = body_copy.data
    body_count, head_count = len(body_positions), len(head_positions)
    if len(joined.vertices) != body_count + head_count:
        raise RuntimeError('Join changed vertex count')
    if any((joined.vertices[i].co - co).length > 1e-8 for i, co in enumerate(body_positions)):
        raise RuntimeError('Join did not preserve body order or coordinates')
    if any((joined.vertices[body_count + i].co - co).length > 1e-8
           for i, co in enumerate(head_positions)):
        raise RuntimeError('Join did not preserve head order or coordinates')
    bm = bmesh.new()
    bm.from_mesh(joined)
    bm.verts.ensure_lookup_table()
    all_refs = list(bm.verts)
    body_refs = all_refs[:body_count]
    head_refs = all_refs[body_count:]
    targetmap = {head_refs[i]: body_refs[j] for i, j in pairs.items()}
    bmesh.ops.weld_verts(bm, targetmap=targetmap, use_centroid=False, average_vert_data=False)
    if len(bm.verts) != body_count + head_count - 311 or len(bm.faces) != expected_faces:
        raise RuntimeError('Unexpected vertices or faces after weld')
    if any(not v.is_valid or (v.co - body_positions[i]).length > 1e-8 for i, v in enumerate(body_refs)):
        raise RuntimeError('A protected body vertex moved or was removed')
    if any(not v.is_valid or (v.co - head_positions[i]).length > 1e-8
           for i, v in enumerate(head_refs) if i not in head_seam):
        raise RuntimeError('A non-seam head vertex moved or was removed')
    if any(bm.edges.get((body_refs[a], body_refs[b])) is None for a, b in body_edges):
        raise RuntimeError('A protected body edge disappeared')
    def mapped_head(i):
        return body_refs[pairs[i]] if i in pairs else head_refs[i]
    if any(bm.edges.get((mapped_head(a), mapped_head(b))) is None for a, b in head_edges):
        raise RuntimeError('A mapped head edge disappeared')
    seam_edges = [bm.edges.get((body_refs[a], body_refs[b])) for a, b in body_boundary_edges]
    if any(edge is None or len(edge.link_faces) != 2 or not edge.is_contiguous for edge in seam_edges):
        raise RuntimeError('A welded seam edge lacks two consistently wound faces')
    nonmanifold = sum(not e.is_manifold for e in bm.edges)
    nonmanifold_vertices = sum(not v.is_manifold for v in bm.verts)
    inconsistent = sum(e.is_manifold and not e.is_contiguous for e in bm.edges)
    degenerate_faces = sum(face.calc_area() <= 1e-12 for face in bm.faces)
    for vertex in bm.verts:
        vertex.tag = False
    components = 0
    for vertex in bm.verts:
        if vertex.tag:
            continue
        components += 1
        vertex.tag = True
        stack = [vertex]
        while stack:
            current = stack.pop()
            for edge in current.link_edges:
                other = edge.other_vert(current)
                if not other.tag:
                    other.tag = True
                    stack.append(other)
    report.update(welded_pairs=311, body_vertices_verified=body_count,
                  body_edges_verified=len(body_edges), nonseam_head_vertices_verified=head_count - 311,
                  mapped_head_edges_verified=len(head_edges), faces_verified=expected_faces,
                  nonmanifold_edges=nonmanifold, nonmanifold_vertices=nonmanifold_vertices,
                  inconsistent_manifold_edges=inconsistent, degenerate_faces=degenerate_faces,
                  connected_components=components)
    if nonmanifold or nonmanifold_vertices or inconsistent or degenerate_faces or components != 1:
        raise RuntimeError('Joined mesh failed topology gates')
    bm.to_mesh(joined)
    bm.free()
    body_copy.name = 'FAILED_ART_WELDED_MECHANICAL_EVIDENCE_ONLY'
    if sha(source) != source_hash or sha(failed) != failed_hash:
        raise RuntimeError('Input file changed')
    output = out / 'varesh_FAILED_ART_welded_mechanical_evidence.blend'
    bpy.ops.wm.save_as_mainfile(filepath=str(output), compress=True, copy=True)
    report.update(status='MECHANICAL WELD ONLY - ART REJECTED, NO GAME ACCEPTANCE',
                  output=output.name, input_source_unchanged=sha(source) == source_hash,
                  input_failed_candidate_unchanged=sha(failed) == failed_hash,
                  elapsed_seconds=round(time.perf_counter() - started, 3),
                  peak_process_working_set_bytes=peak_working_set(),
                  limitations='No UV, material, jaw, rig, animation, engine or human visual acceptance test')
    (out / 'result.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    print('DONE WELD_EVIDENCE', json.dumps(report), flush=True)
except Exception as exc:
    traceback.print_exc()
    report.update(status='FAILED - NO MECHANICAL WELD ACCEPTED', error=str(exc),
                  input_source_unchanged=sha(source) == source_hash,
                  input_failed_candidate_unchanged=sha(failed) == failed_hash,
                  elapsed_seconds=round(time.perf_counter() - started, 3),
                  peak_process_working_set_bytes=peak_working_set())
    (out / 'result.json').write_text(json.dumps(report, indent=2), encoding='utf-8')
    print('FAILED WELD_EVIDENCE', json.dumps(report), flush=True)
