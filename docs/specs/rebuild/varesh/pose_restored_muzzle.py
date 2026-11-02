"""One visually planned native Pose-brush stroke on the restored actual head.

Run in a task-owned hidden Blender window. No desktop mouse/keyboard input.
Saves only a new candidate, with source, body and seam protection checks.
"""
raise RuntimeError('EVIDENCE ONLY: two Pose setup/operation attempts were spent; no measurable movement. Do not rerun this route.')

import argparse
import ctypes
import hashlib
import json
import math
import struct
import sys
import time
import traceback
from pathlib import Path
import bpy
from bpy_extras.view3d_utils import location_3d_to_region_2d
from mathutils import Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

started=time.perf_counter()
p=argparse.ArgumentParser()
p.add_argument('--source',required=True,type=Path)
p.add_argument('--landmarks',required=True,type=Path)
p.add_argument('--output',required=True,type=Path)
a=p.parse_args(sys.argv[sys.argv.index('--')+1:])
source=a.source.resolve(strict=True);landmarks_file=a.landmarks.resolve(strict=True);out=a.output.resolve()
if bpy.app.background or out.exists():raise RuntimeError('Require hidden windowed Blender and new output')
if Path(bpy.data.filepath).resolve()!=source:raise RuntimeError('Unexpected loaded working file')
source_hash=hashlib.sha256(source.read_bytes()).hexdigest()
landmarks=json.loads(landmarks_file.read_text(encoding='utf-8'))
if landmarks['source_hash_before']!=source_hash:raise RuntimeError('Landmarks refer to different working source')
positions={p['label']:Vector(p['position']) for p in landmarks['landmarks'] if p['hit']}
eye=(positions['left_eye_region']+positions['right_eye_region'])*.5
nose=positions['nose_midline']
dy,dz=nose.y-eye.y,nose.z-eye.z
if dy<=0 or dz>=0:raise RuntimeError('Unexpected eye/nose orientation; no sculpt')
current_angle=math.degrees(math.atan2(-dz,dy))
# Approximate visual points from the prior orthographic reference side render:
# eye=(440,432), nose=(288,560). They are artistic estimates, not canon.
reference_angle=math.degrees(math.atan2(560-432,440-288))
turn=math.radians(current_angle-reference_angle)
target_y=math.cos(turn)*dy-math.sin(turn)*dz
target_z=math.sin(turn)*dy+math.cos(turn)*dz
desired=Vector((0,target_y-dy,target_z-dz))
if desired.length<.001 or desired.length>.06:raise RuntimeError('Proposed stroke exceeds measured bound')
out.mkdir(parents=True)

def peak_working_set():
    class PMC(ctypes.Structure):
        _fields_=[('cb',ctypes.c_ulong),('PageFaultCount',ctypes.c_ulong)]+[(n,ctypes.c_size_t) for n in
         ['PeakWorkingSetSize','WorkingSetSize','QuotaPeakPagedPoolUsage','QuotaPagedPoolUsage',
          'QuotaPeakNonPagedPoolUsage','QuotaNonPagedPoolUsage','PagefileUsage','PeakPagefileUsage']]
    info=PMC();info.cb=ctypes.sizeof(info);ctypes.windll.kernel32.GetCurrentProcess.restype=ctypes.c_void_p
    fn=ctypes.windll.psapi.GetProcessMemoryInfo;fn.argtypes=[ctypes.c_void_p,ctypes.POINTER(PMC),ctypes.c_ulong]
    return info.PeakWorkingSetSize if fn(ctypes.windll.kernel32.GetCurrentProcess(),ctypes.byref(info),info.cb) else None

def hash_body(body):
    h=hashlib.sha256()
    for v in body.data.vertices:h.update(bytes(v.co))
    for e in body.data.edges:h.update(struct.pack('<II',*e.vertices))
    return h.hexdigest()

def run():
    try:
        scene=bpy.data.scenes['WORKING_VARESH_HEAD_REBUILD']
        bpy.context.window.scene=scene;bpy.context.view_layer.update()
        head=bpy.data.objects['HEAD_CORRECT_EVALUATED_UNWELDED']
        body=bpy.data.objects['WORKING_VARESH_BODY_OPEN_NECK']
        if head.name not in scene.objects or body.name not in scene.objects:
            raise RuntimeError('Correct head or protected body absent')
        camera=scene.camera;center=Vector((0,.46,.46));camera.data.type='ORTHO';camera.data.ortho_scale=.62
        scene.render.engine='BLENDER_WORKBENCH';scene.render.resolution_x=scene.render.resolution_y=900
        scene.render.resolution_percentage=100
        sh=scene.display.shading;sh.light='STUDIO';sh.color_type='SINGLE';sh.single_color=(.6,.6,.6)
        sh.show_cavity=False;sh.show_shadows=False;sh.background_type='WORLD'
        views=[('side',(-3,0,0)),('front',(0,3,0)),('oblique',(-3,3,1.8)),('underside',(0,0,-3))]
        def render(prefix):
            for name,offset in views:
                camera.location=center+Vector(offset)
                camera.rotation_euler=(center-camera.location).to_track_quat('-Z','Y').to_euler()
                scene.render.filepath=str(out/(prefix+'_'+name+'.png'))
                bpy.ops.render.render(write_still=True,scene=scene.name)
        body_before=hash_body(body)
        before=[v.co.copy() for v in head.data.vertices]
        tree=KDTree(len(before))
        for i,co in enumerate(before):tree.insert(co,i)
        tree.balance()
        named_indices={k:tree.find(positions[k])[1] for k in ('left_eye_region','right_eye_region','nose_midline')}
        render('before')
        for ob in bpy.context.selected_objects:ob.select_set(False)
        head.select_set(True);bpy.context.view_layer.objects.active=head
        area=next(area for area in bpy.context.screen.areas if area.type=='VIEW_3D')
        region=next(region for region in area.regions if region.type=='WINDOW')
        view=area.spaces.active.region_3d;view.view_perspective='ORTHO'
        view.view_location=(0,.59,.43);view.view_distance=.8
        view.view_rotation=Vector((1,0,0)).to_track_quat('-Z','Y')
        bpy.context.view_layer.update()
        bvh=BVHTree.FromObject(head,bpy.context.evaluated_depsgraph_get())
        hit,normal,face,distance=bvh.ray_cast(Vector((-1,nose.y,nose.z)),Vector((1,0,0)))
        if hit is None:raise RuntimeError('Visible side of actual nose not found')
        end=hit+desired
        start_2d=location_3d_to_region_2d(region,view,hit)
        end_2d=location_3d_to_region_2d(region,view,end)
        span_2d=location_3d_to_region_2d(region,view,hit+Vector((0,math.hypot(dy,dz)*1.5,0)))
        if any(p is None for p in (start_2d,end_2d,span_2d)):
            raise RuntimeError('Viewport projection failed')
        if not (0<=start_2d.x<region.width and 0<=start_2d.y<region.height):
            raise RuntimeError('Nose lies outside hidden viewport')
        # An approximate diameter based on the measured eye-to-nose span;
        # Blender's Pose origin is automatic, so the visual result is the gate.
        size=max(25,min(400,round((span_2d-start_2d).length)))
        mask=head.data.attributes.get('.sculpt_mask') or head.data.attributes.new('.sculpt_mask','FLOAT','POINT')
        def masked(y):
            t=max(0.,min(1.,(.56-y)/.06))
            return t*t*(3-2*t)
        for v in head.data.vertices:mask.data[v.index].value=masked(v.co.y)
        with bpy.context.temp_override(area=area,region=region):
            bpy.ops.object.mode_set(mode='SCULPT')
            bpy.context.tool_settings.sculpt.use_symmetry_x=True
            bpy.ops.brush.asset_activate(asset_library_type='ESSENTIALS',relative_asset_identifier=
               'brushes/essentials_brushes-mesh_sculpt.blend/Brush/Pose')
            brush=bpy.context.tool_settings.sculpt.brush
            if brush is None or brush.sculpt_brush_type!='POSE':raise RuntimeError('Pose brush asset not active')
            brush.pose_deform_type='ROTATE_TWIST';brush.pose_origin_type='TOPOLOGY'
            brush.pose_ik_segments=1;brush.use_pose_ik_anchored=True;brush.size=size
            samples=[]
            for i in range(16):
                t=i/15;xy=start_2d.lerp(end_2d,t);pos=hit.lerp(end,t)
                samples.append({'name':'stroke','mouse':tuple(xy),'mouse_event':(int(xy.x),int(xy.y)),
                    'is_start':i==0,'location':tuple(pos),'pressure':1.0,'time':i*.05,
                    'size':size,'x_tilt':0,'y_tilt':0})
            status=bpy.ops.sculpt.brush_stroke(stroke=samples,override_location=True)
            bpy.ops.object.mode_set(mode='OBJECT')
        if 'FINISHED' not in status:raise RuntimeError('Pose stroke did not finish: '+str(status))
        movement=[(v.co-old).length for v,old in zip(head.data.vertices,before)]
        protected=[movement[i] for i,v in enumerate(before) if v.y<=.50]
        if len(head.data.vertices)!=len(before) or max(movement)<1e-5 or max(movement)>.08:
            raise RuntimeError('Unexpected movement or topology change; candidate not saved')
        if protected and max(protected)>1e-7:raise RuntimeError('Protected neck moved; candidate not saved')
        if hash_body(body)!=body_before:raise RuntimeError('Body changed; candidate not saved')
        mask=head.data.attributes.get('.sculpt_mask')
        if mask:head.data.attributes.remove(mask)
        render('after')
        candidate=out/'varesh_pose_candidate_01.blend'
        bpy.ops.wm.save_as_mainfile(filepath=str(candidate),compress=True,copy=True)
        if hashlib.sha256(source.read_bytes()).hexdigest()!=source_hash:
            raise RuntimeError('Source changed')
        result={'source':source.name,'source_hash_before':source_hash,
          'source_hash_after':hashlib.sha256(source.read_bytes()).hexdigest(),
          'candidate':candidate.name,'input_eye_to_nose_down_angle_degrees':current_angle,
          'reference_angle_estimate_degrees':reference_angle,'requested_drag_yz_m':[desired.y,desired.z],
          'stroke_start_xyz':list(hit),'screen_start_xy':list(start_2d),'screen_end_xy':list(end_2d),
          'brush_size_pixels':size,'brush_origin':'TOPOLOGY_AUTOMATIC','brush_ik_segments':1,
          'moved_vertices_over_1e-6':sum(x>1e-6 for x in movement),'max_movement_m':max(movement),
          'protected_head_vertices':len(protected),'protected_max_movement_m':max(protected) if protected else None,
          'protected_body_hash_unchanged':True,
          'tracked_landmark_displacements':{k:list(head.data.vertices[i].co-before[i]) for k,i in named_indices.items()},
          'elapsed_seconds':round(time.perf_counter()-started,3),
          'peak_process_working_set_bytes':peak_working_set(),
          'status':'UNREVIEWED POSE CANDIDATE; seam remains unwelded; no art or game acceptance'}
        (out/'pose_result.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
        print('DONE POSE_CANDIDATE',json.dumps(result),flush=True)
    except Exception:
        print('FAILED POSE_CANDIDATE',flush=True);traceback.print_exc()
    finally:
        bpy.ops.wm.quit_blender()
    return None

bpy.app.timers.register(run,first_interval=3.0)
