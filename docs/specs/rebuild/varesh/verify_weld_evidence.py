"""Reopen saved rejected-art weld evidence and recheck persisted geometry."""
import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

import bmesh
import bpy
from mathutils.kdtree import KDTree

started = time.perf_counter()
parser = argparse.ArgumentParser()
parser.add_argument('--file', required=True, type=Path)
parser.add_argument('--source', required=True, type=Path)
parser.add_argument('--output', required=True, type=Path)
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
path, source, out = args.file.resolve(strict=True), args.source.resolve(strict=True), args.output.resolve()
if not bpy.app.background or out.exists() or Path(bpy.data.filepath).resolve() != path:
    raise RuntimeError('Require expected saved copy, background mode, and new output')
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
before, source_before = sha(path), sha(source)
if source_before != 'b40e2a434ab4d0cd93099b785fff7fdb5641fd79ea762b72d12a860b84f7b7df':
    raise RuntimeError('Unexpected original source')
scene = bpy.data.scenes['VARESH_WELD_FAILED_ART_EVIDENCE']
obj = bpy.data.objects['FAILED_ART_WELDED_MECHANICAL_EVIDENCE_ONLY']
body = bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
if obj.name not in scene.objects:
    raise RuntimeError('Welded object missing from evidence scene')
bm = bmesh.new()
bm.from_mesh(obj.data)
edges = sum(not e.is_manifold for e in bm.edges)
vertices = sum(not v.is_manifold for v in bm.verts)
orientation = sum(e.is_manifold and not e.is_contiguous for e in bm.edges)
degenerate = sum(face.calc_area() <= 1e-12 for face in bm.faces)
for v in bm.verts:
    v.tag = False
components = 0
for v in bm.verts:
    if v.tag:
        continue
    components += 1
    v.tag = True
    stack = [v]
    while stack:
        current = stack.pop()
        for edge in current.link_edges:
            other = edge.other_vert(current)
            if not other.tag:
                other.tag = True
                stack.append(other)
counts = (len(bm.verts), len(bm.faces))
bm.free()
if counts != (206223, 206221) or edges or vertices or orientation or degenerate or components != 1:
    raise RuntimeError('Reopened geometry failed topology checks')
tree = KDTree(len(obj.data.vertices))
for i, v in enumerate(obj.data.vertices):
    tree.insert(v.co, i)
tree.balance()
body_max = max(tree.find(v.co)[2] for v in body.data.vertices)
if body_max > 1e-8:
    raise RuntimeError('Reopened mesh does not retain all body positions')
out.mkdir(parents=True)
result = {'status': 'REOPENED MECHANICAL EVIDENCE ONLY; ART STILL REJECTED',
          'file': path.name, 'file_hash_before': before, 'file_hash_after': sha(path),
          'source_hash_before': source_before, 'source_hash_after': sha(source),
          'vertices': counts[0], 'faces': counts[1], 'nonmanifold_edges': edges,
          'nonmanifold_vertices': vertices, 'inconsistent_manifold_edges': orientation,
          'degenerate_faces': degenerate, 'connected_components': components,
          'body_positions_checked': len(body.data.vertices), 'body_nearest_max_m': body_max,
          'elapsed_seconds': round(time.perf_counter() - started, 3),
          'limitations': 'Nearest-position check alone does not prove body edge identity; original weld run checked those edges before save. No art, jaw, UV, rig or engine acceptance.'}
if before != result['file_hash_after'] or source_before != result['source_hash_after']:
    raise RuntimeError('An input changed during read-only verification')
(out / 'verification.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
print('DONE VERIFY_WELD_EVIDENCE', json.dumps(result), flush=True)
