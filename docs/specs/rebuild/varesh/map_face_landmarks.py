"""Map visually selected facial points to the real restored head by camera rays.

Markers are diagnostic, not an approved anatomy design. Input is never saved.
"""
import argparse
import hashlib
import json
import sys
import time
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree

start=time.perf_counter()
p=argparse.ArgumentParser()
p.add_argument('--source',type=Path,required=True)
p.add_argument('--output',type=Path,required=True)
p.add_argument('--preset',choices=('initial','refined'),default='initial')
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.source.resolve(strict=True);out=a.output.resolve()
if not bpy.app.background or out.exists():raise RuntimeError('Require new output and background Blender')
before=hashlib.sha256(source.read_bytes()).hexdigest()
bpy.ops.wm.open_mainfile(filepath=str(source),load_ui=False,use_scripts=False)
scene=bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
if bpy.context.window is None:raise RuntimeError('Scene context unavailable')
bpy.context.window.scene=scene;bpy.context.view_layer.update()
head=bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
if head.name not in scene.objects:raise RuntimeError('Correct head absent from working scene')
if any(abs(head.matrix_world[i][j]-(1.0 if i==j else 0.0))>1e-7 for i in range(4) for j in range(4)):
    raise RuntimeError('Ray mapping requires expected identity transform')
dg=bpy.context.evaluated_depsgraph_get();bvh=BVHTree.FromObject(head,dg)
camera=scene.camera;camera.data.type='ORTHO';camera.data.ortho_scale=.62
center=Vector((0,.46,.46));camera.location=center+Vector((0,3,0))
camera.rotation_euler=(center-camera.location).to_track_quat('-Z','Y').to_euler()
rotation=camera.rotation_euler.to_quaternion()
right=rotation@Vector((1,0,0));up=rotation@Vector((0,1,0));direction=rotation@Vector((0,0,-1))
# Estimated pixels on the existing 900px front render. Labels indicate intended
# regions, not verified anatomical centers. Rendered markers must be inspected.
points=[('left_eye_region',382,479,(.2,.6,1,1)),('right_eye_region',518,479,(.2,.6,1,1)),
        ('left_nostril_region',431,586,(1,.18,.12,1)),('right_nostril_region',469,586,(1,.18,.12,1)),
        ('nose_midline',450,573,(1,.65,.08,1)),('lower_lip_midline',450,625,(.2,1,.35,1)),
        ('left_cheek_region',346,530,(.8,.25,1,1)),('right_cheek_region',554,530,(.8,.25,1,1))]
if a.preset=='refined':
    # Visual correction: the first red dots landed on top of the nose, above
    # the visible nostrils. The green dot was above the lower edge of the lip.
    corrected={'left_nostril_region':(426,608),'right_nostril_region':(474,608),
               'lower_lip_midline':(450,632)}
    points=[(label,*corrected[label],color) if label in corrected else (label,x,y,color)
            for label,x,y,color in points]
results=[]
for label,x,y,color in points:
    origin=camera.location+right*((x/900-.5)*.62)+up*((.5-y/900)*.62)
    hit,normal,face,distance=bvh.ray_cast(origin,direction)
    if hit is None:
        results.append({'label':label,'pixel':[x,y],'hit':False});continue
    marker_mesh=bpy.data.meshes.new('DIAGNOSTIC_MARKER')
    marker_bm=bmesh.new();bmesh.ops.create_uvsphere(marker_bm,u_segments=16,v_segments=8,radius=.0035)
    marker_bm.to_mesh(marker_mesh);marker_bm.free()
    marker=bpy.data.objects.new('MARKER_'+label,marker_mesh);marker.location=hit+normal*.001
    marker.color=color;scene.collection.objects.link(marker)
    results.append({'label':label,'pixel':[x,y],'hit':True,'position':list(hit),
                    'normal':list(normal),'face_index':face,'ray_distance':distance,'color_rgba':color})
scene.render.engine='BLENDER_WORKBENCH';scene.render.resolution_x=scene.render.resolution_y=900
scene.render.resolution_percentage=100
sh=scene.display.shading;sh.light='STUDIO';sh.color_type='OBJECT';sh.show_cavity=False
sh.show_shadows=False;sh.background_type='WORLD'
head.color=(.60,.60,.60,1)
body=bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK'];body.color=(.60,.60,.60,1)
out.mkdir(parents=True)
for name,offset in [('front',(0,3,0)),('side',(-3,0,0)),('oblique',(-3,3,1.8))]:
    camera.location=center+Vector(offset);camera.rotation_euler=(center-camera.location).to_track_quat('-Z','Y').to_euler()
    scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True,scene=scene.name)
after=hashlib.sha256(source.read_bytes()).hexdigest()
if before!=after:raise RuntimeError('Input changed')
report={'source':source.name,'source_hash_before':before,'source_hash_after':after,
        'head':head.name,'preset':a.preset,'resolution':[900,900],'ortho_scale':.62,'landmarks':results,
        'status':'Estimated ray hits; visually inspect; no source geometry modified',
        'elapsed_seconds':round(time.perf_counter()-start,3)}
(out/'landmarks.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
print('DONE FACE_LANDMARKS',json.dumps(report),flush=True)
