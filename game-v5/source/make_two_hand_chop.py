# First blocking pass, based on the two-handed chop research; stops on failed gates.
import bpy, math, json, os
from mathutils import Vector, Matrix, Quaternion
from math import radians
BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=os.path.join(BASE,'assets/characters/mannequin/mannequin_grey.glb'))
rig=next(o for o in bpy.context.scene.objects if o.type=='ARMATURE')
rig.rotation_euler[2]=math.pi
bpy.context.view_layer.update()
for ob in bpy.context.scene.objects:
 if ob.type=='MESH' and ob.find_armature()==rig: ob.rotation_euler[2]=math.pi
rig.animation_data_clear()
for p in rig.pose.bones: p.rotation_mode='QUATERNION'
# Axe world origin is offset by +1.1 m in the imported file.
before=set(bpy.context.scene.objects)
bpy.ops.import_scene.gltf(filepath=os.path.join(BASE,'assets/adapted/woodland_gather_axe.glb'))
axe_objects=set(bpy.context.scene.objects)-before
axe_root=next(o for o in axe_objects if o.name.startswith('GatherAxe_Woodland_ROOT'))
ctrl=bpy.data.objects.new('AxeCtrl',None); bpy.context.collection.objects.link(ctrl)
axe_root.parent=ctrl; axe_root.location=(0,0,0)
# Separately rooted lashings keep their original geometry relative to the imported root.
for o in axe_objects:
 if o!=axe_root and o.parent is None:
  o.parent=ctrl; o.matrix_parent_inverse=Matrix.Identity(4); o.location.x-=1.1

def empty(name,loc,parent=None):
 o=bpy.data.objects.new(name,None); bpy.context.collection.objects.link(o); o.parent=parent; o.location=loc; return o
left=empty('Grip_L',(0,0,.08),ctrl); right=empty('Grip_R',(0,0,.35),ctrl)
poles={s:empty('ElbowPole_'+s, (x,.15, .78)) for s,x in [('l',-.55),('r',.55)]}
for s, target in [('l',left),('r',right)]:
 p=rig.pose.bones['lowerarm_'+s]; ik=p.constraints.new('IK'); ik.target=target; ik.pole_target=poles[s]; ik.chain_count=2; ik.pole_angle=0
 hand=rig.pose.bones['hand_'+s]; c=hand.constraints.new('COPY_ROTATION'); c.target=target
# Foot position targets are fixed in world coordinates. Foot rotation is held by a copy rotation constraint.
for s in ('l','r'):
 foot=rig.pose.bones['foot_'+s]; m=rig.matrix_world @ foot.matrix
 target=empty('FootTarget_'+s,m.translation); target.rotation_mode='QUATERNION'; target.rotation_quaternion=m.to_quaternion()
 pole=empty('KneePole_'+s,(m.translation.x,m.translation.y+.8,.5))
 ik=rig.pose.bones['calf_'+s].constraints.new('IK'); ik.target=target; ik.pole_target=pole; ik.chain_count=2
 cr=foot.constraints.new('COPY_ROTATION'); cr.target=target
# Set local bone orientation to rotation around armature-space vertical.
def bone_yaw(name,angle,frame):
 p=rig.pose.bones[name]; rest=p.bone.matrix_local.to_3x3().to_quaternion(); q=Quaternion((0,0,1),radians(angle)); p.rotation_quaternion=rest.inverted() @ q @ rest; p.keyframe_insert('rotation_quaternion',frame=frame)
# Shaft points are deliberately explicit blocking estimates, not claimed measured motion.
# origin, shaft direction, pelvis yaw, distributed upper-body yaw.
poses={
 0: ((.30,.12,.67),(.35,.35,.87),0,0),
 6: ((.34,.04,.70),(.48,.22,.85),-17,-10),
 12:((.30,.07,1.02),(.40,.14,.91),-17,-10),
 20:((.24,.17,.81),(.31,.56,.77),-7,-9),
 25:((.12,.06,.65),(.12,.72,.68),0,0),
 29:((.06,.12,.62),(-.10,.76,.64),5,4),
 44:((.30,.12,.67),(.35,.35,.87),0,0)}
# Use shaft as local Z, orient the blade towards +Y. Approximate edge uses measured blade max X.
def set_axe(frame, origin, shaft):
 z=Vector(shaft).normalized(); f=Vector((0,1,0)); x=(f-z*f.dot(z)).normalized(); y=z.cross(x).normalized()
 rot=Matrix(((x.x,y.x,z.x),(x.y,y.y,z.y),(x.z,y.z,z.z))).to_quaternion()
 ctrl.location=origin; ctrl.rotation_mode='QUATERNION'; ctrl.rotation_quaternion=rot
 ctrl.keyframe_insert('location',frame=frame); ctrl.keyframe_insert('rotation_quaternion',frame=frame)
for f,(origin,shaft,hip,chest) in poses.items():
 set_axe(f,origin,shaft); bone_yaw('pelvis',hip,f); bone_yaw('spine_02',chest,f)
scene=bpy.context.scene; scene.render.fps=30; scene.frame_start=0; scene.frame_end=44
# One researched correction: project shaft placements into both measured arm-reach spheres.
# Blender IK uses the constrained lowerarm tail as chain tip; the arm lengths
# are measured from the imported skeleton. This does not force contact.
# https://docs.blender.org/manual/en/latest/animation/constraints/tracking/ik_solver.html
for f in poses:
 scene.frame_set(f); bpy.context.view_layer.update()
 for iteration in range(100):
  worst=0.0
  for side, target in (("l",left),("r",right)):
   shoulder=rig.matrix_world @ rig.pose.bones["upperarm_"+side].head
   length=rig.data.bones["upperarm_"+side].length + rig.data.bones["lowerarm_"+side].length
   delta=target.matrix_world.translation-shoulder
   excess=delta.length-(length-.015)
   if excess>0:
    ctrl.location-=delta.normalized()*excess
    bpy.context.view_layer.update()
    worst=max(worst,excess)
  if worst<0.00001: break
 ctrl.keyframe_insert("location",frame=f)
# Sample all frames, not only keys. The target is the wrist bone head.
errors={s:[] for s in ('l','r')}; foots={s:[] for s in ('l','r')}; elbows={s:[] for s in ('l','r')}
for f in range(45):
 scene.frame_set(f); bpy.context.view_layer.update()
 for s,t in [('l',left),('r',right)]:
  hand=rig.matrix_world @ rig.pose.bones['hand_'+s].head
  errors[s].append((hand-t.matrix_world.translation).length)
  foots[s].append((rig.matrix_world @ rig.pose.bones['foot_'+s].head).copy())
  a=rig.matrix_world @ rig.pose.bones['upperarm_'+s].head; b=rig.matrix_world @ rig.pose.bones['lowerarm_'+s].head; c=hand
  elbows[s].append(180-math.degrees((a-b).angle(c-b)))
 if f in poses: print('GRIP',f,'left_m',round(errors['l'][-1],4),'right_m',round(errors['r'][-1],4))
 if f==25:
  edge=ctrl.matrix_world @ Vector((.305,-.014,.74)); surface=abs(math.hypot(edge.x,edge.y-.95)-.2); print('CONTACT_EDGE',tuple(round(v,4) for v in edge),'surface_distance_m',round(surface,4))
for s in ('l','r'):
 print('MAX',s,'grip_m',round(max(errors[s]),4),'foot_drift_m',round(max((p-foots[s][0]).length for p in foots[s]),4),'elbow_bend_deg',round(max(elbows[s]),1))
print('REACH_CORRECTION_BLOCKING_ONLY: stop on failed gates; no baked clip or offset exported.')
print('DONE')
