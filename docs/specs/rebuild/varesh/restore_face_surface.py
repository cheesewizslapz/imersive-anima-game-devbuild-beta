"""Read-only source alignment and bounded facial projection on disposable copies.

Blender --background --factory-startup --python this.py -- SOURCE_DIR OUTPUT_DIR
Original files are never saved. Output directories must be new.
"""
import bpy
import bmesh
import json
import math
import sys
from pathlib import Path
from mathutils import Vector
import numpy as np

src, out = map(Path, sys.argv[sys.argv.index('--') + 1:])
if out.exists():
    raise RuntimeError('Output already exists; use a new review checkpoint')
out.mkdir(parents=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

def load(name, filename):
    bpy.ops.wm.ply_import(filepath=str(src / filename))
    obj = bpy.context.object
    obj.name = name
    for p in obj.data.polygons:
        p.use_smooth = True
    return obj

body = load('SK_Varesh_ClosedBody', 'varesh_sculpt5.ply')
source = load('REF_FacialSurface', 'varesh_clean.ply')

def coords(obj):
    a = np.empty(len(obj.data.vertices) * 3, dtype=np.float64)
    obj.data.vertices.foreach_get('co', a)
    return a.reshape((-1, 3))

def ss(value, lo, hi):
    t = np.clip((value - lo) / (hi - lo), 0, 1)
    return t*t*(3-2*t)

a = coords(source)

def bend(deg, pivot, mask):
    # Positive X rotation lifts the forward (+Y) part of the mesh.
    ang = np.radians(deg) * mask
    yy, zz = a[:, 1].copy() - pivot[0], a[:, 2].copy() - pivot[1]
    a[:, 1] = pivot[0] + np.cos(ang)*yy - np.sin(ang)*zz
    a[:, 2] = pivot[1] + np.sin(ang)*yy + np.cos(ang)*zz

bend(-11, (.16, .47), ss(a[:, 1], .12, .34)*ss(a[:, 2], .33, .45))
bend(-18, (.20, .50), ss(a[:, 1], .18, .42)*ss(a[:, 2], .36, .46))
a[:, 1] += .045*ss(a[:, 1], .24, .42)*ss(a[:, 2], .34, .44)
bend(22, (.52, .48), ss(a[:, 1], .46, .56)*(a[:, 2] > .27))
a[:, 2] -= .03*ss(a[:, 1], .34, .50)
source.data.vertices.foreach_set('co', a.ravel())
source.data.update()

before = coords(body)
measure = {'source_bounds': [a.min(axis=0).tolist(), a.max(axis=0).tolist()],
           'sculpt_bounds': [before.min(axis=0).tolist(), before.max(axis=0).tolist()]}

scene.render.engine = 'BLENDER_WORKBENCH'
scene.render.resolution_x, scene.render.resolution_y = 1100, 800
scene.render.resolution_percentage = 100
sh = scene.display.shading
sh.light = 'STUDIO'
sh.color_type = 'SINGLE'
sh.single_color = (.58, .58, .58)
sh.show_shadows = True
sh.show_cavity = True
sh.cavity_type = 'BOTH'
sh.background_type = 'WORLD'
scene.world = bpy.data.worlds.new('ReviewWorld')
scene.world.color = (.055, .055, .055)
camdata = bpy.data.cameras.new('ReviewCamera')
cam = bpy.data.objects.new('ReviewCamera', camdata)
scene.collection.objects.link(cam)
scene.camera = cam
camdata.type = 'ORTHO'

def render(name, pos, target, scale):
    cam.location = pos
    cam.rotation_euler = (Vector(target)-cam.location).to_track_quat('-Z', 'Y').to_euler()
    camdata.ortho_scale = scale
    scene.render.filepath = str(out / (name + '.png'))
    bpy.ops.render.render(write_still=True)

for obj, prefix in [(source, 'aligned_reference'), (body, 'before')]:
    source.hide_render = obj != source
    body.hide_render = obj != body
    render(prefix+'_side', (-3, .52, .46), (0, .52, .46), .62)
    render(prefix+'_face', (-1.6, 2.4, 1.0), (0, .53, .46), .58)

# Source alignment is reviewed first. A later run may enable the projection.
source.hide_render = True
body.hide_render = False
render('before_whole', (-1.7, 2.4, 1.2), (0, .02, .34), 1.8)
with (out / 'alignment.json').open('w') as f:
    json.dump(measure, f, indent=2)
bpy.ops.wm.save_as_mainfile(filepath=str(out / 'aligned_sources.blend'), compress=True)
print('DONE ALIGNMENT', json.dumps(measure), flush=True)
