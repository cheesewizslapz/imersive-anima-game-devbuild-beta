"""Render close, matching views of the retained actual Varesh head, read-only."""
import argparse
import hashlib
import json
import sys
import time
from pathlib import Path

import bpy
from mathutils import Vector

started = time.perf_counter()
parser = argparse.ArgumentParser()
parser.add_argument('--source', type=Path, required=True)
parser.add_argument('--output', type=Path, required=True)
args = parser.parse_args(sys.argv[sys.argv.index('--') + 1:])
source, out = args.source.resolve(strict=True), args.output.resolve()
if not bpy.app.background or out.exists() or Path(bpy.data.filepath).resolve() != source:
    raise RuntimeError('Require background Blender, expected source and new output')
digest = lambda: hashlib.sha256(source.read_bytes()).hexdigest()
before = digest()
scene = bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
head = bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
body = bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
if head.name not in scene.objects or body.name not in scene.objects:
    raise RuntimeError('Correct working head/body not linked')
camera, center = scene.camera, Vector((0, .635, .405))
camera.data.type = 'ORTHO'
camera.data.ortho_scale = .32
scene.render.engine = 'BLENDER_WORKBENCH'
scene.render.resolution_x = scene.render.resolution_y = 1000
scene.render.resolution_percentage = 100
sh = scene.display.shading
sh.light, sh.color_type, sh.single_color = 'STUDIO', 'SINGLE', (.6, .6, .6)
sh.show_cavity = sh.show_shadows = False
sh.background_type = 'WORLD'
out.mkdir(parents=True)
views = [('side', (-3, 0, 0)), ('front', (0, 3, 0)),
         ('oblique', (-3, 3, 1.8)), ('underside', (0, 0, -3))]
for label, offset in views:
    camera.location = center + Vector(offset)
    camera.rotation_euler = (center - camera.location).to_track_quat('-Z', 'Y').to_euler()
    scene.render.filepath = str(out / (label + '.png'))
    bpy.ops.render.render(write_still=True, scene=scene.name)
after = digest()
if before != after:
    raise RuntimeError('Input hash changed')
result = {'source': source.name, 'source_hash_before': before, 'source_hash_after': after,
          'views': [name for name, _ in views], 'ortho_scale_m': .32,
          'resolution': [1000, 1000], 'center_xyz_m': list(center),
          'elapsed_seconds': round(time.perf_counter() - started, 3),
          'status': 'Diagnostic views of existing unapproved geometry; not an art improvement'}
(out / 'diagnostic.json').write_text(json.dumps(result, indent=2), encoding='utf-8')
print('DONE MOUTH_CLOSEUP', json.dumps(result), flush=True)
