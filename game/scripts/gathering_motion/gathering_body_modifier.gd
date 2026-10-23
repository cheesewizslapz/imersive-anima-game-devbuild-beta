extends SkeletonModifier3D
@warning_ignore_start("untyped_declaration", "unused_variable", "unused_parameter", "shadowed_variable", "shadowed_variable_base_class", "shadowed_global_identifier", "integer_division", "narrowing_conversion", "confusable_local_declaration", "confusable_local_usage", "standalone_ternary", "incompatible_ternary", "return_value_discarded", "unsafe_property_access", "unsafe_method_access", "unsafe_call_argument", "unsafe_cast", "inference_on_variant", "unassigned_variable")
## build-1-40 A3 (2026-10-20): ported from the woodland pilot (anima-visual-pilot/scripts/gathering_body_modifier.gd, latest master incl.
## nonstop-1). The pilot's review command-line switches are frozen at their defaults (no OS.get_cmdline_user_args),
## and the pilot code style (untyped) is kept, so its typing warnings are silenced for this file only.

## Checkpoint 28 code-driven body weight for the gathering swings (axe chop, pick strike).
## Runs after the animation and BEFORE gathering_contact_modifier.gd, so the arm solve starts from the moved
## shoulder and the impact contact stays exact. Hips load back/down on the wind-up, drive forward and down
## with the hips leading the shoulders (spine counter-rotation), then settle. The torso opens, extends and
## side-bends on the wind-up so the arm need not over-rotate; the working clavicle lifts a little.
## Feet: two-bone leg IK pins each foot to the pose locked at the start of the action (no sliding).
## Only active when gathering_visual.body_mode == "weight"; "arm_only" is checkpoint 27 (this node is not added).
var work
var weight=0.0
var torso_delta=Basis.IDENTITY # rotation added to UpperChest this frame (skeleton space); read by the arm arc
var foot_lock={}
var lock_serial=-1
var last_channels={}
var last_frame={}
# Measured inside the modifier (Godot restores modifier output after the frame).
var samples=0
var leg_clamped_samples=0
var max_foot_lock_error=0.0
var last_values={}
const LEG_SIDES=["Left","Right"]
const SPINE=[["Spine",.30,.40,.35],["Chest",.35,.35,.35],["UpperChest",.35,.25,.30]] # bone, yaw/pitch/side share
const HEAD_HOLD=.65 # fraction of the pre-body head orientation kept, so the eyes stay on the work
## Channel keys [phase, value]; phases match the arm arc (wind-up .21, cock .25, impact .31, hold .40, rebound .47).
## fwd/down metres (hips, toward the work / downward), yaw/twist/pitch/side/clav degrees.
## yaw + twist > 0 opens the working shoulder back; pitch > 0 flexes forward; side/clav > 0 lift the working side.
const KEYS={
	"AXE":{
		"fwd":[[0,0],[.21,-.035],[.31,.025],[.40,.02],[.47,.014],[.75,.004],[1,0]],
		"down":[[0,0],[.21,-.018],[.31,-.045],[.40,-.042],[.47,-.03],[.75,-.008],[1,0]],
		"yaw":[[0,0],[.21,9.0],[.25,4.0],[.31,-5.0],[.40,-4.0],[.47,-3.0],[.75,-1.0],[1,0]],
		"twist":[[0,0],[.21,13.0],[.25,15.0],[.29,6.0],[.31,-1.0],[.40,-2.0],[.47,-1.5],[.75,0],[1,0]],
		"pitch":[[0,0],[.21,-8.0],[.25,-7.0],[.31,11.0],[.40,12.0],[.47,9.0],[.75,2.0],[1,0]],
		"side":[[0,0],[.21,6.0],[.25,5.0],[.31,-3.0],[.40,-3.0],[.47,-2.0],[.75,0],[1,0]],
		"clav":[[0,0],[.21,10.0],[.25,9.0],[.31,0],[.40,-1.0],[.47,0],[1,0]]},
	"PICK":{
		"fwd":[[0,0],[.21,-.04],[.31,.028],[.40,.022],[.47,.015],[.75,.004],[1,0]],
		"down":[[0,0],[.21,-.02],[.31,-.05],[.40,-.047],[.47,-.034],[.75,-.008],[1,0]],
		"yaw":[[0,0],[.21,10.0],[.25,4.0],[.31,-6.0],[.40,-5.0],[.47,-3.0],[.75,-1.0],[1,0]],
		"twist":[[0,0],[.21,15.0],[.25,17.0],[.29,7.0],[.31,-1.0],[.40,-2.0],[.47,-1.5],[.75,0],[1,0]],
		"pitch":[[0,0],[.21,-10.0],[.25,-9.0],[.31,14.0],[.40,15.0],[.47,11.0],[.75,2.0],[1,0]],
		"side":[[0,0],[.21,8.0],[.25,7.0],[.31,-3.0],[.40,-3.0],[.47,-2.0],[.75,0],[1,0]],
		"clav":[[0,0],[.21,14.0],[.25,12.0],[.31,0],[.40,-1.0],[.47,0],[1,0]]}}

static func sample(keys: Array,phase: float) -> float:
	# Looping Catmull-Rom through the keys (first and last key share the value), continuous velocity.
	var n=keys.size()
	var i=0
	while i<n-2 and phase>=keys[i+1][0]:i+=1
	var p0=keys[i];var p1=keys[i+1]
	var pre=keys[i-1] if i>0 else [keys[n-2][0]-1.0,keys[n-2][1]]
	var post=keys[i+2] if i+2<n else [keys[1][0]+1.0,keys[1][1]]
	var span=p1[0]-p0[0]
	var w=clampf((phase-p0[0])/span,0,1) if span>0 else 0.0
	return cubic_interpolate_in_time(p0[1],p1[1],pre[1],post[1],w,span,pre[0]-p0[0],post[0]-p0[0])

func channels(phase: float,family: String) -> Dictionary:
	var out={}
	for k in KEYS[family]:out[k]=sample(KEYS[family][k],phase)
	return out

func _set_global_basis(rig: Skeleton3D,bone: int,basis: Basis) -> void:
	var parent=rig.get_bone_parent(bone)
	var pb=rig.get_bone_global_pose(parent).basis if parent>=0 else Basis.IDENTITY
	rig.set_bone_pose_rotation(bone,(pb.orthonormalized().inverse()*basis.orthonormalized()).get_rotation_quaternion())

func _rotate_global(rig: Skeleton3D,bone: int,rotation: Basis) -> void:
	_set_global_basis(rig,bone,rotation*rig.get_bone_global_pose(bone).basis.orthonormalized())

func _solve_leg(rig: Skeleton3D,side: String,target: Transform3D) -> void:
	var upper=rig.find_bone(side+"UpperLeg");var lower=rig.find_bone(side+"LowerLeg");var foot=rig.find_bone(side+"Foot")
	var hip=rig.get_bone_global_pose(upper).origin
	var knee_now=rig.get_bone_global_pose(lower).origin
	var a=rig.get_bone_rest(lower).origin.length();var b=rig.get_bone_rest(foot).origin.length()
	var offset=target.origin-hip
	var distance=clampf(offset.length(),absf(a-b)+.005,a+b-.002)
	if distance<offset.length()-.002:leg_clamped_samples+=1
	var direction=offset.normalized()
	var bend=knee_now-hip;bend=bend-direction*bend.dot(direction)
	if bend.length()<.01:bend=last_frame.get("forward",Vector3.FORWARD)
	bend=bend.normalized()
	var along=(a*a-b*b+distance*distance)/(2*distance)
	var knee=hip+direction*along+bend*sqrt(maxf(0,a*a-along*along))
	_aim(rig,upper,lower,knee);_aim(rig,lower,foot,hip+direction*distance)
	_set_global_basis(rig,foot,target.basis)
	max_foot_lock_error=maxf(max_foot_lock_error,rig.get_bone_global_pose(foot).origin.distance_to(target.origin))

func _aim(rig: Skeleton3D,index: int,child: int,target: Vector3) -> void:
	var pose=rig.get_bone_global_pose(index)
	var current=(rig.get_bone_global_pose(child).origin-pose.origin).normalized()
	var wanted=(target-pose.origin).normalized()
	_set_global_basis(rig,index,Basis(Quaternion(current,wanted))*pose.basis.orthonormalized())

var cost_usec_total=0
var cost_calls=0

func _process_modification_with_delta(delta: float) -> void:
	var started=Time.get_ticks_usec()
	_modify(delta)
	cost_usec_total+=Time.get_ticks_usec()-started;cost_calls+=1

func _modify(delta: float) -> void:
	var rig=get_skeleton()
	torso_delta=Basis.IDENTITY
	var active=work and work.working and not work.contact_surface.is_empty() and work.tool and KEYS.has(work.family)
	var ch: Dictionary
	if active:
		weight=smoothstep(0,.18,work.clock)
		var phase=fmod(work.clock,1.45)/1.45
		ch=channels(phase,work.family)
		var hips_origin=rig.get_bone_global_pose(rig.find_bone("Hips")).origin
		var surface=rig.to_local(work.contact_surface.position)
		var forward=surface-hips_origin;forward.y=0;forward=forward.normalized()
		var side=forward.cross(Vector3.UP).normalized()
		var right=rig.get_bone_global_pose(rig.find_bone("RightUpperArm")).origin;var left=rig.get_bone_global_pose(rig.find_bone("LeftUpperArm")).origin
		if side.dot(right-left)<0:side=-side
		last_frame={"forward":forward,"side":side}
		last_channels=ch
		if lock_serial!=work.action_serial:foot_lock={};lock_serial=work.action_serial
	else:
		if weight<=.001 or last_frame.is_empty():weight=0.0;foot_lock={};lock_serial=-1;return
		weight=move_toward(weight,0,delta/.2);ch=last_channels
	_apply(rig,ch,last_frame.forward,last_frame.side,weight,active)

func _apply(rig: Skeleton3D,ch: Dictionary,forward: Vector3,side: Vector3,w: float,record: bool) -> void:
	var up=Vector3.UP
	var yaw_axis=up if up.cross(side).dot(forward)<0 else -up
	var pitch_axis=up.cross(forward).normalized()
	var side_axis=side.cross(up).normalized()
	var hips=rig.find_bone("Hips");var upper_chest=rig.find_bone("UpperChest");var head=rig.find_bone("Head")
	# Feet as animated, before anything moves; lock them at the first frame of the action.
	var feet={}
	for s in LEG_SIDES:
		feet[s]=rig.get_bone_global_pose(rig.find_bone(s+"Foot"))
		if not foot_lock.has(s):foot_lock[s]=feet[s]
	var chest_before=rig.get_bone_global_pose(upper_chest).basis.orthonormalized()
	var head_before=rig.get_bone_global_pose(head).basis.orthonormalized()
	# Hips: translate (load back/down, drive forward/down) and yaw (leads the shoulders).
	var hp=rig.get_bone_global_pose(hips)
	var origin=hp.origin+(forward*ch.fwd+up*ch.down)*w
	var parent=rig.get_bone_parent(hips)
	var parent_pose=rig.get_bone_global_pose(parent) if parent>=0 else Transform3D.IDENTITY
	rig.set_bone_pose_position(hips,parent_pose.affine_inverse()*origin)
	_rotate_global(rig,hips,Basis(yaw_axis,deg_to_rad(ch.yaw*w)))
	# Spine: twist on top of the hips (counter-rotation), pitch and side bend shared over three bones.
	for row in SPINE:
		var r=Basis(yaw_axis,deg_to_rad(ch.twist*row[1]*w))*Basis(pitch_axis,deg_to_rad(ch.pitch*row[2]*w))*Basis(side_axis,deg_to_rad(ch.side*row[3]*w))
		_rotate_global(rig,rig.find_bone(row[0]),r)
	torso_delta=(rig.get_bone_global_pose(upper_chest).basis.orthonormalized()*chest_before.inverse()).orthonormalized()
	# Working clavicle lifts on the wind-up so the upper arm needs less elevation (shoulder crush).
	var clav=rig.find_bone("RightShoulder")
	_rotate_global(rig,clav,Basis((torso_delta*side).cross(up).normalized(),deg_to_rad(ch.clav*w)))
	# Head keeps most of its pre-body orientation so the gaze stays on the strike point.
	var head_now=rig.get_bone_global_pose(head).basis.orthonormalized()
	_set_global_basis(rig,head,Basis(head_now.get_rotation_quaternion().slerp(head_before.get_rotation_quaternion(),HEAD_HOLD*w)))
	# Legs: pin each foot to the locked pose (blended in with the drive weight).
	for s in LEG_SIDES:
		var target=feet[s].interpolate_with(foot_lock[s],w)
		_solve_leg(rig,s,target)
	if record:
		samples+=1
		last_values={"weight":w,"hips_offset_m":[ch.fwd*w,ch.down*w],"hips_yaw_deg":ch.yaw*w,"chest_yaw_deg":rad_to_deg(torso_delta.get_euler().y),"channels":ch}
