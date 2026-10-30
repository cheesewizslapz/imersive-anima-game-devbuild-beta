extends SkeletonModifier3D
## One-arm contact correction; hips, feet and off-hand are never solved here.
## arc_mode "tool_arcs" (checkpoint 27) drives the right arm through a per-tool chop/strike arc for the
## whole cycle: separate wind-up height, wrist cock on the way up, late wrist snap into the same proven
## impact pose, short rebound and recovery. arc_mode "sword_clip" is the unchanged checkpoint-26 path.
var work
var arc_mode="tool_arcs"
## Checkpoint 30 arm: "swing" = curved hand path around the shoulder, elbow up/out at the wind-up turning
## down/out into impact, axe wind-up out and back. "-- --arm-legacy" restores checkpoint 29 (straight path, fixed elbow).
var arm_style="legacy" if OS.get_cmdline_user_args().has("--arm-legacy") else "swing"
const AXE_WINDUP_SWING=Vector3(.26,.16,-.12)
## The axe comes in from the working side instead of straight at the face, so the hand sits out to the side
## with the arm opened up (the straight-on axe forced the hand against the chest).
const AXE_IMPACT_YAW_DEG=35.0
var last_impact_yaw_deg=0.0
## Checkpoint 32 wrist: "natural" = the elbow goes where the hand's rotation puts it, the hand's twist is handed to
## the forearm roll (hand world pose and contact unchanged), and the axe swings in a tilted diagonal plane instead
## of the vertical one (the 35 deg yaw is then unused). "-- --wrist-legacy" restores checkpoint 31 exactly.
var wrist_style="legacy" if OS.get_cmdline_user_args().has("--wrist-legacy") else "natural"
## Swing plane (degrees): psi turns the shaft from pointing at the face (90) to across the body (0); tau tilts the
## plane from vertical (90) toward flat (0). At impact the blade points down by about asin(sin(tau)*cos(phi)).
## Reach-limited: the first of five steps from this plane toward the old vertical plane (90,90) the arm can reach.
## (45,30) at the 0.56m stance: blade into the bark ~38 deg off square and ~29 deg down, hand out to the working side
## (grid in evidence/wrist-check-grid.json).
const AXE_PLANE=Vector2(45.0,30.0)
const LEGACY_PLANE=Vector2(90.0,90.0)
## How far the elbow follows the hand's rotation instead of the old fixed hint (1 = fully).
const ELBOW_FROM_WRIST=.75
## How far the elbow is pulled toward straight down (0 = checkpoint 32 swivel, 1 = elbow hangs straight down).
const ELBOW_DROP=.6
## Away from contact the hand is posed against the forearm, not the world: neutral wrist plus a cock toward the thumb
## that builds through the wind-up and is released by impact. The world (contact) rotation blends in on the
## downswing, is fully on from impact to rebound, and blends out by phase .75. The arc's shaft angles then only
## matter near contact (the wind-up angles asked for wrists no arm can make: evidence/wrist-check-natural2.json).
## Negative = toward the thumb (radial); the probe reads -19 deg at the wind-up top (evidence/wrist-check-ck-20.json).
const WRIST_COCK_DEG=-20.0
## Largest extra forearm roll used to aim the shaft away from contact (180 drove the forearm to +-176 deg of twist).
const FOREARM_ROLL_MAX_DEG=90.0
var last_aim_roll=0.0
var last_plane=LEGACY_PLANE
var plane_cache_key=""
var plane_grid={}
var last_forearm_roll_deg=0.0
## Chop pose v2 (2026-10-29, gathering visuals step 4; built from tests/measure_chop_arm.gd run 20261029-204011,
## evidence/chop_arm_angles.json, tests/inspect_chop_reference.gd, and
## docs/research/2026-10-29-gathering-visuals-arm-stump-marker.md recs 3-4). AXE only, on top of arm "swing" + wrist
## "natural". Each change answers one measured number:
##  a. Wind-up hand and wind-up elbow hint taken from the plain UAL TreeChopping clip's wind-up (t=0: hand and elbow
##     offsets from the right shoulder, tests/inspect_chop_reference.gd): legacy reached 160 deg upper-arm elevation,
##     plane 138 (behind), elbow 0.24 m above the shoulder (clip: 87-112 deg, plane 0-58, elbow <= 0.10 m above).
##  b. Right clavicle lift scaled to the upper-arm elevation by the clip's own rhythm (0.29 deg per deg above 88 deg):
##     legacy lifted only 8 deg above idle at 160 deg.
##  c. Twist spread: the hand keeps 27% of the forearm+hand twist (the clip's share: hand 36-48 of 124-177 deg)
##     instead of 0%: legacy forearm 179.6 deg with the hand at ~0, elbow skin collapse dist_p5 0.366, pinch 0.254.
##  Impact hand and contact are unchanged (solved from the contact surface as before).
## "-- --chop-pose-legacy" restores the pose before this change exactly.
## TRIAL, OFF by default: "-- --chop-two-hand" (with v2) also puts the left hand on the handle (DECISION-LOG 33: the
## gathering axe is two-handed): mirror of the fitted right grip, one hand-width down the shaft, two-bone IK with the
## clip's left elbow direction as the hint, the same twist spread, mirrored finger curl; ready and wind-up move in
## front of / over the right shoulder (reach geometry; the clip is one-handed). Measured FAIL (run 20261029-205636,
## evidence/chop_pose_trial1_twohand/): the left hand is up to 0.30 m short of the handle from impact through recovery
## (430 of 893 frames over 1 cm) because the impact hand sits out to the working side, the left wrist bends 82-169
## deg, and at the wind-up the left hand goes into the face. Needs a two-handed reference (CMU 79-1) before more work.
var chop_pose="legacy" if OS.get_cmdline_user_args().has("--chop-pose-legacy") else "v2"
var two_hand=OS.get_cmdline_user_args().has("--chop-two-hand")
var v2_active=false
const V2_AXE_WINDUP=Vector3(.264,.315,.190)   # clip TreeChopping t=0 right hand offset (working side, up, forward)
const V2_ELBOW_WINDUP=Vector3(.168,.095,.158) # clip TreeChopping t=0 right elbow offset (working side, up, forward)
const V2_2H_READY=Vector3(-.06,-.26,.28)      # two-hand trial only (to the working side, up, forward), torso frame
const V2_2H_WINDUP=Vector3(-.03,.15,.12)      # two-hand trial only
const V2_LEFT_ELBOW=Vector3(.187,-.165,.012)  # clip TreeChopping left elbow offset (outward, up, forward)
const V2_CLAV_FROM_DEG=88.0
const V2_CLAV_PER_DEG=.29
const V2_HAND_TWIST_SHARE=.27
var left_grip_hand=Transform3D.IDENTITY       # left hand bone in right-hand bone space (fixed: the axe is rigid)
var left_grip_ready=false
var left_finger_pose={}                        # left bone -> local rotation (mirrored right grip)
var left_grip_offset_m=0.0
var last_left_locals={}
var has_left=false
var left_weight=0.0
var last_left_error=0.0
var max_left_error=0.0
var left_samples=0
var left_clamped_samples=0
var last_clavicle_lift_deg=0.0
var last_twist_moved_deg=0.0
var last_left_twist_moved_deg=0.0
var last_hand_gap_m=0.0

func wrist_world_weight(phase: float) -> float:
	if phase<T_COCK:return 0.0
	if phase<T_IMPACT:return pow((phase-T_COCK)/(T_IMPACT-T_COCK),1.5)
	if phase<T_REBOUND:return 1.0
	return 1.0-smoothstep(T_REBOUND,.75,phase)

func wrist_cock_deg(phase: float) -> float:
	if phase<T_WINDUP:return WRIST_COCK_DEG*smoothstep(.05,T_WINDUP,phase)
	if phase<T_COCK:return WRIST_COCK_DEG
	if phase<T_IMPACT:return WRIST_COCK_DEG*(1.0-smoothstep(T_COCK,T_IMPACT,phase))
	return 0.0
var _along=Vector3.ZERO
var yaw_cache_key="" # chosen once per action and work face, so the angle never snaps mid-swing
var contact_samples=0
var max_contact_error=0.0
var last_contact_error=0.0
var reach_clamped_samples=0
var arc_reach_clamped_samples=0
var arc_samples=0
var last_burst=""
var rendered_hand_world=Transform3D.IDENTITY
var drive_weight=0.0
var last_target=Vector3.ZERO
var last_wrist=Basis.IDENTITY
var has_last=false
## Checkpoint 28: gathering_body_modifier.gd (runs before this node) or null in "arm_only" mode.
var body
## Offsets are (lateral to the working side, up, forward toward the face) from the right shoulder, metres.
## phi is the shaft angle in the vertical swing plane: 0 = pointing at the face horizontally, 90 = straight up.
const ARCS={
	"AXE":{"ready":Vector3(.12,-.30,.22),"ready_phi":55.0,"windup":Vector3(.20,.12,0.0),"windup_phi":125.0,"cock":22.0,"rebound":Vector3(0,.05,-.06),"rebound_phi":12.0},
	"PICK":{"ready":Vector3(.12,-.28,.20),"ready_phi":65.0,"windup":Vector3(.16,.28,-.03),"windup_phi":145.0,"cock":18.0,"rebound":Vector3(0,.10,-.04),"rebound_phi":22.0}}
## Checkpoint 28 weight mode: the torso opens/extends/lifts the clavicle on the wind-up, so the hand offsets ride
## the torso frame and the wind-up sits lower relative to the shoulder (less upper-arm elevation, no deltoid crush).
## Tuned in the modifier against checkpoint 27: wind-up tool head within 2.5 cm of checkpoint 27, upper arm 65/81 deg
## from the torso axis (was 72/110), elbow below the shoulder. Pick wind-up shaft 125 deg (was 145) for height.
## The impact hand is still solved exactly from the contact surface.
const ARCS_WEIGHT={
	"AXE":{"ready":Vector3(.12,-.30,.22),"ready_phi":55.0,"windup":Vector3(.17,.10,-.03),"windup_phi":125.0,"cock":22.0,"rebound":Vector3(0,.05,-.06),"rebound_phi":12.0},
	"PICK":{"ready":Vector3(.12,-.28,.20),"ready_phi":65.0,"windup":Vector3(.15,.16,-.06),"windup_phi":125.0,"cock":18.0,"rebound":Vector3(0,.10,-.04),"rebound_phi":22.0}}
const IMPACT_PHI=16.26 # atan2(.28,.96): the checkpoint-24..26 contact orientation, kept exactly.
## Nonstop-1 pick wrist: the pick's impact shaft angle in natural wrist mode. 16.26 (checkpoint 32) left the wrist
## ~50 deg extended at impact (knuckles pointing down, forearm in from the side). Sweep at VEYRITE_02, 0.72 m stance
## (evidence/wrist-check-nonstop-phi*.json): 16/20 -> -50, 25 -> -28, 30 -> -17 (ulnar 17), 35 -> -11 (ulnar 1),
## 40 -> -6 (radial 16). 35 keeps a margin from the cliff at 25. Test-only override: "-- --pick-phi <deg>"
## ("-- --pick-phi 16.26" = checkpoint 32). "-- --wrist-legacy" always uses IMPACT_PHI.
## Reach-limited like the axe plane: per action, the first of five steps from this angle back toward IMPACT_PHI
## that the arm can reach (35 alone left one sweep approach at VEYRITE_02 0.13 m short).
var pick_impact_phi=35.0
var last_pick_phi=35.0
var pick_cache_key=""
func pick_phi_ideal() -> float:
	var args=OS.get_cmdline_user_args()
	if args.has("--pick-phi"):return float(args[args.find("--pick-phi")+1])
	return pick_impact_phi
func impact_phi(family: String) -> float:
	if wrist_style!="natural" or family!="PICK":return IMPACT_PHI
	return last_pick_phi
const T_WINDUP=.21
const T_COCK=.25
const T_IMPACT=.31
const T_HOLD=.40
const T_REBOUND=.47

func _aim(rig: Skeleton3D,index: int,child: int,target: Vector3) -> void:
	var pose=rig.get_bone_global_pose(index)
	var current=(rig.get_bone_global_pose(child).origin-pose.origin).normalized()
	var wanted=(target-pose.origin).normalized()
	var desired=Basis(Quaternion(current,wanted))*pose.basis
	var parent=rig.get_bone_parent(index)
	var parent_basis=rig.get_bone_global_pose(parent).basis if parent>=0 else Basis.IDENTITY
	rig.set_bone_pose_rotation(index,(parent_basis.inverse()*desired).orthonormalized().get_rotation_quaternion())

func _process_modification_with_delta(delta: float) -> void:
	if arc_mode=="sword_clip":_legacy(delta)
	else:_tool_arc(delta)

func _tool_basis(phi_degrees: float,forward: Vector3,side:=Vector3.ZERO,plane:=LEGACY_PLANE) -> Basis:
	var phi=deg_to_rad(phi_degrees)
	var e1=forward;var e2=Vector3.UP
	if plane!=LEGACY_PLANE:
		var psi=deg_to_rad(plane.x);var tau=deg_to_rad(plane.y)
		e1=(-side*cos(psi)+forward*sin(psi)).normalized()
		e2=(-(forward*cos(psi)+side*sin(psi))*cos(tau)+Vector3.UP*sin(tau)).normalized()
	var shaft=(e1*cos(phi)+e2*sin(phi)).normalized()
	var blade=(e1*sin(phi)-e2*cos(phi)).normalized()
	return Basis(blade,shaft,blade.cross(shaft)).orthonormalized()

func _hand_along(rig: Skeleton3D) -> Vector3:
	# Wrist -> knuckles in the hand's own frame; a neutral wrist has the forearm on this line.
	if _along==Vector3.ZERO:
		var k=Vector3.ZERO
		for f in ["Index","Middle","Ring","Little"]:k+=rig.get_bone_rest(rig.find_bone("Right"+f+"Proximal")).origin
		_along=k.normalized()
	return _along

func _palm_axis() -> Vector3:
	# Hand-local palm normal (from the grip fit); the cock rotates the hand about it, toward the thumb.
	var g=work.grip_modifier if work and "grip_modifier" in work else null
	return g.palm_normal.normalized() if g and g.palm_normal!=Vector3.ZERO else Vector3.FORWARD

func _solve_arm(rig: Skeleton3D,target: Vector3,wrist_basis: Basis,hint: Vector3,world_weight:=1.0,cock_deg:=0.0,aim_basis:=Basis()) -> bool:
	var hand=rig.find_bone("RightHand");var upper=rig.find_bone("RightUpperArm");var lower=rig.find_bone("RightLowerArm")
	var shoulder=rig.get_bone_global_pose(upper).origin
	var offset=target-shoulder
	var a=rig.get_bone_rest(lower).origin.length();var b=rig.get_bone_rest(hand).origin.length()
	var distance=clampf(offset.length(),absf(a-b)+.008,a+b-.008)
	var clamped=distance<offset.length()-.005
	var direction=offset.normalized()
	var bend=hint-direction*hint.dot(direction)
	if bend.length()<.05:bend=rig.get_bone_global_pose(lower).origin-shoulder;bend=bend-direction*bend.dot(direction)
	bend=bend.normalized()
	var natural=wrist_style=="natural"
	if natural:
		# Swivel the elbow toward where the hand's rotation puts it, so the forearm lines up with the hand.
		var ideal=shoulder+direction*distance-wrist_basis.orthonormalized()*_hand_along(rig)*b-shoulder
		ideal=ideal-direction*ideal.dot(direction)
		if ideal.length()>.02:bend=bend.lerp(ideal.normalized(),ELBOW_FROM_WRIST*world_weight).normalized()
		# Nonstop-1 (Tyler: "drop the elbow"): pull the elbow toward straight down for the whole swing. Only the elbow's
		# swivel changes; the hand target and rotation (and tool contact) are untouched. "-- --elbow-high" = before.
		# Pick only: on the axe it flexed the wrist 4 -> 59 deg (evidence/wrist-check-nonstop1-elbow.json).
		if work and work.family=="PICK" and not OS.get_cmdline_user_args().has("--elbow-high"):
			var down=Vector3.DOWN-direction*Vector3.DOWN.dot(direction)
			if down.length()>.05:bend=bend.lerp(down.normalized(),ELBOW_DROP).normalized()
	var along=(a*a-b*b+distance*distance)/(2*distance)
	var elbow=shoulder+direction*along+bend*sqrt(maxf(0,a*a-along*along))
	_aim(rig,upper,lower,elbow);_aim(rig,lower,hand,shoulder+direction*distance)
	if natural and world_weight<1.0:
		var rel=rig.get_bone_rest(hand).basis.get_rotation_quaternion()*Quaternion(_palm_axis(),deg_to_rad(cock_deg))
		var anat=(rig.get_bone_global_pose(lower).basis.orthonormalized()*Basis(rel)).get_rotation_quaternion()
		if work and work.tool:
			# Roll the forearm so the shaft points as near as it can to the arc's shaft (head up and back on the
			# wind-up) while the wrist stays neutral + cock; the roll is the free choice, the wrist is not.
			var axis_w=(rig.get_bone_global_pose(hand).origin-rig.get_bone_global_pose(lower).origin).normalized()
			var shaft_h=work.tool.basis.y.normalized()
			var have=Basis(anat)*shaft_h;var want=aim_basis.orthonormalized()*shaft_h
			have=have-axis_w*have.dot(axis_w);want=want-axis_w*want.dot(axis_w)
			if have.length()>.05 and want.length()>.05:
				# Near 180 deg the signed angle flips sides frame to frame; take the turn nearest last frame's.
				var raw=have.signed_angle_to(want,axis_w)
				for alt in [raw-TAU,raw+TAU]:if absf(alt-last_aim_roll)<absf(raw-last_aim_roll):raw=alt
				raw=clampf(raw,-deg_to_rad(FOREARM_ROLL_MAX_DEG),deg_to_rad(FOREARM_ROLL_MAX_DEG));last_aim_roll=raw
				var roll=raw*(1.0-world_weight)
				rig.set_bone_pose_rotation(lower,(rig.get_bone_pose_rotation(lower)*Quaternion(rig.get_bone_rest(hand).origin.normalized(),roll)).normalized())
				anat=(rig.get_bone_global_pose(lower).basis.orthonormalized()*Basis(rel)).get_rotation_quaternion()
		wrist_basis=Basis(anat.slerp(wrist_basis.orthonormalized().get_rotation_quaternion(),world_weight))
	if natural:
		# Hand the hand's twist about the forearm to the forearm roll: the lower arm turns about elbow->wrist, so the
		# wrist position and the hand's world rotation (and tool contact) are unchanged; the wrist only bends.
		var q=(rig.get_bone_global_pose(lower).basis.inverse()*wrist_basis).orthonormalized().get_rotation_quaternion()
		var p=q*rig.get_bone_rest(hand).basis.get_rotation_quaternion().inverse()
		var axis=rig.get_bone_rest(hand).origin.normalized()
		var proj=axis*Vector3(p.x,p.y,p.z).dot(axis)
		var tw=Quaternion(proj.x,proj.y,proj.z,p.w)
		if tw.length()>.001:
			tw=tw.normalized()
			last_forearm_roll_deg=rad_to_deg(2.0*atan2(Vector3(tw.x,tw.y,tw.z).dot(axis),tw.w))
			if last_forearm_roll_deg>180.0:last_forearm_roll_deg-=360.0
			if last_forearm_roll_deg<-180.0:last_forearm_roll_deg+=360.0
			rig.set_bone_pose_rotation(lower,(rig.get_bone_pose_rotation(lower)*tw).normalized())
	var parent=rig.get_bone_parent(hand)
	rig.set_bone_pose_rotation(hand,(rig.get_bone_global_pose(parent).basis.inverse()*wrist_basis).orthonormalized().get_rotation_quaternion())
	if v2_active:last_twist_moved_deg=_spread_twist(rig,"Right")
	return clamped

func elbow_hint(phase: float,side: Vector3,forward: Vector3) -> Vector3:
	var low=side*.6-Vector3.UP*.6+forward*.15
	if arm_style!="swing":return low
	# Swing style: at impact the elbow sits a little out from the ribs instead of hanging straight down.
	low=side*.7-Vector3.UP*.35+forward*.1
	# Elbow lifts up and out as the hand goes up and back, then turns down/out through the downswing; the
	# impact-phase hint equals the old one, so the proven impact pose is unchanged.
	var high=side*.55+Vector3.UP*.55-forward*.25
	if v2_active:high=(side*V2_ELBOW_WINDUP.x+Vector3.UP*V2_ELBOW_WINDUP.y+forward*V2_ELBOW_WINDUP.z).normalized()*low.length()
	var w=0.0
	if phase<T_WINDUP:w=smoothstep(0,T_WINDUP,phase)
	elif phase<T_IMPACT:w=1.0-smoothstep(T_WINDUP+.02,T_IMPACT,phase)
	elif phase>=T_REBOUND:w=smoothstep(T_REBOUND+.15,1.0,phase)*.0
	return low.lerp(high,w)

func arc_key(phase: float,family: String,shoulder: Vector3,side: Vector3,forward: Vector3,impact_hand: Vector3,torso:=Basis.IDENTITY,weighted:=false) -> Array:
	# Returns [hand target (rig space), shaft phi degrees]. Keys: ready -> wind-up top -> (wrist cock) ->
	# accelerating downswing -> impact hold -> rebound -> recovery to ready (seamless at phase 1).
	var arc=ARCS_WEIGHT[family] if weighted else ARCS[family]
	var at=func(o: Vector3):return shoulder+torso*(side*o.x+Vector3.UP*o.y+forward*o.z)
	var ready=at.call(arc.ready);var windup=at.call(AXE_WINDUP_SWING if arm_style=="swing" and family=="AXE" else arc.windup)
	if v2_active and two_hand:ready=at.call(V2_2H_READY);windup=at.call(V2_2H_WINDUP)
	elif v2_active:windup=at.call(V2_AXE_WINDUP)
	var rebound=impact_hand+side*arc.rebound.x+Vector3.UP*arc.rebound.y+forward*arc.rebound.z
	var hand: Vector3;var phi: float
	var iphi=impact_phi(family)
	if phase<T_WINDUP:
		var t=smoothstep(0,T_WINDUP,phase);hand=ready.lerp(windup,t);phi=lerpf(arc.ready_phi,arc.windup_phi,t)
	elif phase<T_IMPACT:
		var t=pow((phase-T_WINDUP)/(T_IMPACT-T_WINDUP),1.7);hand=windup.lerp(impact_hand,t)
		if arm_style=="swing":
			# Swing around the shoulder: direction slerps, reach lerps, so the hand travels on an arc, not a line.
			var a0=windup-shoulder;var a1=impact_hand-shoulder
			if a0.length()>.01 and a1.length()>.01:
				hand=shoulder+a0.normalized().slerp(a1.normalized(),t)*lerpf(a0.length(),a1.length(),t)
		# Wrist keeps cocking back while the hand starts down, then snaps late into the impact angle.
		if phase<T_COCK:phi=lerpf(arc.windup_phi,arc.windup_phi+arc.cock,smoothstep(T_WINDUP,T_COCK,phase))
		else:phi=lerpf(arc.windup_phi+arc.cock,iphi,pow((phase-T_COCK)/(T_IMPACT-T_COCK),2.4))
	elif phase<T_HOLD:
		hand=impact_hand;phi=iphi
	elif phase<T_REBOUND:
		var t=1.0-pow(1.0-(phase-T_HOLD)/(T_REBOUND-T_HOLD),2.0);hand=impact_hand.lerp(rebound,t);phi=iphi+arc.rebound_phi*t
	else:
		var t=smoothstep(T_REBOUND,1.0,phase);hand=rebound.lerp(ready,t);phi=lerpf(iphi+arc.rebound_phi,arc.ready_phi,t)
	return [hand,phi]

func _tool_arc(delta: float) -> void:
	var rig=get_skeleton()
	var hand=rig.find_bone("RightHand")
	rendered_hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
	var active=work and work.working and not work.contact_surface.is_empty() and work.tool and ARCS.has(work.family)
	if not active:
		# Release: fade from the last driven pose back to the animation instead of popping.
		if has_last and drive_weight>.001:
			drive_weight=move_toward(drive_weight,0,delta/.2)
			var anim=rig.get_bone_global_pose(hand)
			_solve_arm(rig,anim.origin.lerp(last_target,drive_weight),Basis(anim.basis.orthonormalized().get_rotation_quaternion().slerp(last_wrist.get_rotation_quaternion(),drive_weight)),Vector3.DOWN)
			if has_left:_fade_left(rig,drive_weight)
			rendered_hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
		else:has_last=false;drive_weight=0;has_left=false;v2_active=false
		return
	var phase=fmod(work.clock,1.45)/1.45
	drive_weight=smoothstep(0,.18,work.clock)
	v2_active=chop_pose=="v2" and work.family=="AXE" and arm_style=="swing" and wrist_style=="natural"
	var upper=rig.find_bone("RightUpperArm")
	var shoulder=rig.get_bone_global_pose(upper).origin
	var tip=Vector3(.115,.44,0) if work.family=="AXE" else Vector3(.254,.50,0)
	var surface=rig.to_local(work.contact_surface.position)
	var forward=surface-shoulder;forward.y=0;forward=forward.normalized()
	var side=forward.cross(Vector3.UP).normalized()
	var left=rig.get_bone_global_pose(rig.find_bone("LeftUpperArm")).origin
	if side.dot(shoulder-left)<0:side=-side
	var tool_fwd=forward
	var plane=LEGACY_PLANE
	if wrist_style=="natural" and work.family=="AXE":
		# Diagonal chop plane, chosen once per action and work face (reach-limited, steps back toward vertical).
		var cache_key=str(work.action_serial)+":"+str(work.contact_surface.position.snapped(Vector3.ONE*.01))
		if cache_key!=plane_cache_key:
			var reach=rig.get_bone_rest(rig.find_bone("RightLowerArm")).origin.length()+rig.get_bone_rest(rig.find_bone("RightHand")).origin.length()-.03
			last_plane=LEGACY_PLANE
			if OS.get_cmdline_user_args().has("--plane-grid"):
				# Test-only evidence: shoulder->impact-hand distance for a grid of planes and impact angles.
				plane_grid={"reach":reach,"rows":[]}
				for ps in [0.0,15.0,30.0,45.0,60.0,75.0,90.0]:
					for ta in [30.0,45.0,60.0,75.0,90.0]:
						for ph in [-20.0,0.0,16.26]:
							var bg=(_tool_basis(ph,forward,side,Vector2(ps,ta))*work.tool.basis.inverse()).orthonormalized()
							var hg=surface-bg*(work.tool.transform*tip)-shoulder
							plane_grid.rows.append([ps,ta,ph,hg.length(),hg.dot(forward),hg.dot(side),hg.y])
			for i in 5:
				var p=AXE_PLANE.lerp(LEGACY_PLANE,i/4.0)
				var b2=(_tool_basis(IMPACT_PHI,forward,side,p)*work.tool.basis.inverse()).orthonormalized()
				if (surface-b2*(work.tool.transform*tip)-shoulder).length()<=reach:last_plane=p;break
			plane_cache_key=cache_key
		plane=last_plane;last_impact_yaw_deg=0.0
	elif arm_style=="swing" and work.family=="AXE":
		# Largest side angle (35 deg down to 0) whose impact hand the arm can still reach without stretching.
		var reach=rig.get_bone_rest(rig.find_bone("RightLowerArm")).origin.length()+rig.get_bone_rest(rig.find_bone("RightHand")).origin.length()-.03
		var deg=AXE_IMPACT_YAW_DEG
		var cache_key=str(work.action_serial)+":"+str(work.contact_surface.position.snapped(Vector3.ONE*.01))
		if cache_key==yaw_cache_key:deg=-1.0
		while deg>0.0:
			var y=deg_to_rad(deg);var f2=(forward*cos(y)-side*sin(y)).normalized()
			var b2=(_tool_basis(IMPACT_PHI,f2)*work.tool.basis.inverse()).orthonormalized()
			if (surface-b2*(work.tool.transform*tip)-shoulder).length()<=reach:break
			deg-=5.0
		if deg>=0.0:last_impact_yaw_deg=maxf(deg,0.0);yaw_cache_key=cache_key
		var yaw=deg_to_rad(last_impact_yaw_deg);tool_fwd=(forward*cos(yaw)-side*sin(yaw)).normalized()
	if wrist_style=="natural" and work.family=="PICK":
		var cache_key=str(work.action_serial)+":"+str(work.contact_surface.position.snapped(Vector3.ONE*.01))
		if cache_key!=pick_cache_key:
			# The arm solver's own limit (a+b-.008), not the axe's 3 cm margin: that margin dropped the wrist-check stance to
			# 25.6 deg (-26.5 extension) though 30 reached with zero contact error. Nine steps, so it stops near the limit.
			var reach=rig.get_bone_rest(rig.find_bone("RightLowerArm")).origin.length()+rig.get_bone_rest(rig.find_bone("RightHand")).origin.length()-.008
			var ideal=pick_phi_ideal();last_pick_phi=IMPACT_PHI
			for i in 9:
				var ph=lerpf(ideal,IMPACT_PHI,i/8.0)
				var b2=(_tool_basis(ph,tool_fwd)*work.tool.basis.inverse()).orthonormalized()
				if (surface-b2*(work.tool.transform*tip)-shoulder).length()<=reach:last_pick_phi=ph;break
			pick_cache_key=cache_key
	var impact_basis=(_tool_basis(impact_phi(work.family),tool_fwd,side,plane)*work.tool.basis.inverse()).orthonormalized()
	var impact_hand=surface-impact_basis*(work.tool.transform*tip)
	var weighted=body!=null
	var torso=body.torso_delta if weighted else Basis.IDENTITY
	var key=arc_key(phase,work.family,shoulder,side,forward,impact_hand,torso,weighted)
	var wrist=(_tool_basis(key[1],tool_fwd,side,plane)*work.tool.basis.inverse()).orthonormalized()
	var anim=rig.get_bone_global_pose(hand)
	var target=anim.origin.lerp(key[0],drive_weight)
	var wrist_basis=Basis(anim.basis.orthonormalized().get_rotation_quaternion().slerp(wrist.get_rotation_quaternion(),drive_weight))
	# Elbow out to the working side and down; rises forward/out at the wind-up.
	# Away from contact the forearm roll aims the shaft along the vertical-plane arc (head up and back over the
	# shoulder); the tilted plane only shapes the contact blend.
	var aim=(_tool_basis(key[1],tool_fwd)*work.tool.basis.inverse()).orthonormalized()
	var hint_now=torso*elbow_hint(phase,side,forward)
	if v2_active:last_clavicle_lift_deg=_lift_clavicle(rig,target,hint_now,drive_weight)
	var clamped=_solve_arm(rig,target,wrist_basis,hint_now,lerpf(1.0,wrist_world_weight(phase),drive_weight),wrist_cock_deg(phase),aim)
	if v2_active and two_hand:_solve_left(rig,torso,side,forward,drive_weight)
	elif has_left:_fade_left(rig,0.0)
	last_target=target;last_wrist=wrist_basis;has_last=true
	arc_samples+=1
	if clamped and drive_weight>.98:arc_reach_clamped_samples+=1
	rendered_hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
	var at_contact=phase>=T_IMPACT and phase<=T_HOLD-.01 and drive_weight>.98
	if at_contact:
		if clamped:reach_clamped_samples+=1
		last_contact_error=(rig.get_bone_global_pose(hand)*work.tool.transform*tip).distance_to(surface)
		max_contact_error=maxf(max_contact_error,last_contact_error);contact_samples+=1
		var stamp=str(work.action_serial)+":"+str(int(work.clock/1.45))
		if last_contact_error<.06 and stamp!=last_burst and work.feedback:
			work.feedback.emit_shards(work.contact_surface,work.family,work.action_serial*7919+int(work.clock/1.45));last_burst=stamp

# ---------------------------------------------------------------- chop pose v2 helpers

static func _twist_deg(q: Quaternion,axis: Vector3) -> float:
	return wrapf(rad_to_deg(2.0*atan2(Vector3(q.x,q.y,q.z).dot(axis),q.w)),-180.0,180.0)

func _spread_twist(rig: Skeleton3D,side_name: String) -> float:
	# v2 c: keep V2_HAND_TWIST_SHARE of the forearm+hand twist (about each bone's own axis, from rest) in the hand.
	# The forearm turns about elbow->wrist, so the wrist position and the hand's world rotation are unchanged.
	var lower=rig.find_bone(side_name+"LowerArm");var hand=rig.find_bone(side_name+"Hand");var mp=rig.find_bone(side_name+"MiddleProximal")
	var hand_world=rig.get_bone_global_pose(hand).basis.orthonormalized()
	var ax_la=rig.get_bone_rest(hand).origin.normalized();var ax_ha=rig.get_bone_rest(mp).origin.normalized()
	var tf=_twist_deg(rig.get_bone_rest(lower).basis.get_rotation_quaternion().inverse()*rig.get_bone_pose_rotation(lower),ax_la)
	var th=_twist_deg(rig.get_bone_rest(hand).basis.get_rotation_quaternion().inverse()*rig.get_bone_pose_rotation(hand),ax_ha)
	var move=V2_HAND_TWIST_SHARE*(tf+th)-th
	rig.set_bone_pose_rotation(lower,(rig.get_bone_pose_rotation(lower)*Quaternion(ax_la,-deg_to_rad(move))).normalized())
	rig.set_bone_pose_rotation(hand,(rig.get_bone_global_pose(lower).basis.orthonormalized().inverse()*hand_world).orthonormalized().get_rotation_quaternion())
	return move

func _torso_rest_frame(rig: Skeleton3D) -> Basis:
	var uc=rig.find_bone("UpperChest")
	return rig.get_bone_global_pose(uc).basis.orthonormalized()*rig.get_bone_global_rest(uc).basis.orthonormalized().inverse()

func _clavicle_elevation(rig: Skeleton3D,T: Basis) -> float:
	var sh=rig.find_bone("RightShoulder");var ua=rig.find_bone("RightUpperArm")
	var c=T.inverse()*(rig.get_bone_global_pose(ua).origin-rig.get_bone_global_pose(sh).origin)
	var c0=rig.get_bone_global_rest(ua).origin-rig.get_bone_global_rest(sh).origin
	return rad_to_deg(asin(clampf(c.y/c.length(),-1,1))-asin(clampf(c0.y/c0.length(),-1,1)))

func _lift_clavicle(rig: Skeleton3D,target: Vector3,hint: Vector3,w: float) -> float:
	# v2 b: predict the upper-arm elevation this target and hint give, then lift the clavicle to the clip's rhythm
	# (elevation above 88 deg x 0.29). Two passes, because the lift itself lowers the elevation a little. Never lowers.
	var upper=rig.find_bone("RightUpperArm");var lower=rig.find_bone("RightLowerArm");var hand=rig.find_bone("RightHand")
	var clav=rig.find_bone("RightShoulder")
	var a=rig.get_bone_rest(lower).origin.length();var b=rig.get_bone_rest(hand).origin.length()
	var T=_torso_rest_frame(rig)
	var lifted=0.0
	for i in 2:
		var shoulder=rig.get_bone_global_pose(upper).origin
		var offset=target-shoulder
		var distance=clampf(offset.length(),absf(a-b)+.008,a+b-.008)
		var direction=offset.normalized()
		var bend=hint-direction*hint.dot(direction)
		if bend.length()<.05:return lifted
		bend=bend.normalized()
		var along=(a*a-b*b+distance*distance)/(2*distance)
		var elbow=shoulder+direction*along+bend*sqrt(maxf(0,a*a-along*along))
		var e=rad_to_deg((T.inverse()*(elbow-shoulder)).normalized().angle_to(Vector3.DOWN))
		var want=V2_CLAV_PER_DEG*(e-V2_CLAV_FROM_DEG)
		var add=(want-_clavicle_elevation(rig,T))*w
		if add<=.05:return lifted
		var c=rig.get_bone_global_pose(upper).origin-rig.get_bone_global_pose(clav).origin
		var axis=c.cross(T*Vector3.UP)
		if axis.length()<.001:return lifted
		var g=rig.get_bone_global_pose(clav)
		var parent=rig.get_bone_parent(clav)
		var pb=rig.get_bone_global_pose(parent).basis.orthonormalized() if parent>=0 else Basis.IDENTITY
		rig.set_bone_pose_rotation(clav,(pb.inverse()*(Basis(axis.normalized(),deg_to_rad(add))*g.basis.orthonormalized())).orthonormalized().get_rotation_quaternion())
		lifted+=add
	return lifted

static func _mirror_q(q: Quaternion) -> Quaternion:
	# The game body is mirrored across its X plane (tests/inspect_chop_reference.gd: 0.04 deg): Left = S*Right*S.
	return Quaternion(q.x,-q.y,-q.z,q.w)

func _setup_left_grip(rig: Skeleton3D) -> bool:
	# v2 d: the left hand is the mirror image of the fitted right hand across the plane through the handle axis whose
	# normal is the palm normal (palms face opposite sides, both forearms come from the body side, thumbs toward the
	# head), moved one hand-width toward the end of the handle. Fixed in right-hand space because the axe is rigid.
	var g=work.grip_modifier if work and "grip_modifier" in work else null
	if g==null or not g.handles.has("AXE") or not g.poses.has("AXE"):return false
	var h=g.handles["AXE"]
	var u=(h.axis as Vector3).normalized()
	var n=g.palm_normal-u*g.palm_normal.dot(u)
	if n.length()<.1:return false
	n=n.normalized()
	var R=Basis(Vector3(1,0,0)-n*2.0*n.x,Vector3(0,1,0)-n*2.0*n.y,Vector3(0,0,1)-n*2.0*n.z)
	var S=Basis(Vector3(-1,0,0),Vector3(0,1,0),Vector3(0,0,1))
	# One hand-width: index-to-little knuckle span along the shaft plus one knuckle spacing.
	var ip=rig.get_bone_rest(rig.find_bone("RightIndexProximal")).origin;var lp=rig.get_bone_rest(rig.find_bone("RightLittleProximal")).origin
	var span=absf((ip-lp).dot(u))
	left_grip_offset_m=span+span/3.0
	# Toward the end of the handle = away from the head; the head is on the index side of the hand.
	var to_end=-u if (ip-lp).dot(u)>0 else u
	var c: Vector3=h.centre
	left_grip_hand=Transform3D(R*S,c-R*c+to_end*left_grip_offset_m)
	left_finger_pose={}
	for bone in g.poses["AXE"]:
		var lb=rig.find_bone(rig.get_bone_name(bone).replace("Right","Left"))
		if lb>=0:left_finger_pose[lb]=_mirror_q(g.poses["AXE"][bone])
	left_grip_ready=true
	return true

func _left_bones(rig: Skeleton3D) -> Array:
	var out=[rig.find_bone("LeftUpperArm"),rig.find_bone("LeftLowerArm"),rig.find_bone("LeftHand")]
	for b in left_finger_pose:out.append(b)
	return out

func _solve_left(rig: Skeleton3D,torso: Basis,side: Vector3,forward: Vector3,w: float) -> void:
	if not left_grip_ready and not _setup_left_grip(rig):return
	var upper=rig.find_bone("LeftUpperArm");var lower=rig.find_bone("LeftLowerArm");var hand=rig.find_bone("LeftHand")
	var bones=_left_bones(rig)
	var anim={}
	for bn in bones:anim[bn]=rig.get_bone_pose_rotation(bn)
	var goal=rig.get_bone_global_pose(rig.find_bone("RightHand"))*left_grip_hand
	var shoulder=rig.get_bone_global_pose(upper).origin
	var a=rig.get_bone_rest(lower).origin.length();var b=rig.get_bone_rest(hand).origin.length()
	var offset=goal.origin-shoulder
	var distance=clampf(offset.length(),absf(a-b)+.008,a+b-.008)
	var direction=offset.normalized()
	var hint=torso*(-side*V2_LEFT_ELBOW.x+Vector3.UP*V2_LEFT_ELBOW.y+forward*V2_LEFT_ELBOW.z)
	var bend=hint-direction*hint.dot(direction)
	if bend.length()<.02:bend=rig.get_bone_global_pose(lower).origin-shoulder;bend=bend-direction*bend.dot(direction)
	bend=bend.normalized()
	var along=(a*a-b*b+distance*distance)/(2*distance)
	var elbow=shoulder+direction*along+bend*sqrt(maxf(0,a*a-along*along))
	_aim(rig,upper,lower,elbow);_aim(rig,lower,hand,shoulder+direction*distance)
	rig.set_bone_pose_rotation(hand,(rig.get_bone_global_pose(lower).basis.orthonormalized().inverse()*goal.basis.orthonormalized()).orthonormalized().get_rotation_quaternion())
	for fb in left_finger_pose:rig.set_bone_pose_rotation(fb,left_finger_pose[fb])
	last_left_twist_moved_deg=_spread_twist(rig,"Left")
	var solved={}
	for bb in bones:solved[bb]=rig.get_bone_pose_rotation(bb)
	last_left_locals=solved;has_left=true;left_weight=w
	if w<.999:
		for bb in bones:rig.set_bone_pose_rotation(bb,(anim[bb] as Quaternion).slerp(solved[bb],w))
	if w>.98:
		last_left_error=rig.get_bone_global_pose(hand).origin.distance_to(goal.origin)
		max_left_error=maxf(max_left_error,last_left_error);left_samples+=1
		if distance<offset.length()-.005:left_clamped_samples+=1
		last_hand_gap_m=_hand_gap(rig)

func _fade_left(rig: Skeleton3D,w: float) -> void:
	left_weight=w
	if w<=.001:has_left=false;return
	for b in last_left_locals:rig.set_bone_pose_rotation(b,rig.get_bone_pose_rotation(b).slerp(last_left_locals[b],w))

const _GAP_PARTS={"Index":["Proximal","Intermediate","Distal"],"Middle":["Proximal","Intermediate","Distal"],"Ring":["Proximal","Intermediate","Distal"],"Little":["Proximal","Intermediate","Distal"],"Thumb":["Metacarpal","Proximal","Distal"]}
func _hand_gap(rig: Skeleton3D) -> float:
	# Smallest distance between a right-hand finger joint and a left-hand finger joint (overlap check, metres).
	var right=[];var left=[]
	for f in _GAP_PARTS:
		for part in _GAP_PARTS[f]:
			var r=rig.find_bone("Right"+f+part);var l=rig.find_bone("Left"+f+part)
			if r>=0:right.append(rig.get_bone_global_pose(r).origin)
			if l>=0:left.append(rig.get_bone_global_pose(l).origin)
	var best=9.0
	for pr in right:
		for pl in left:best=minf(best,(pr as Vector3).distance_to(pl))
	return best

func _legacy(_delta: float) -> void:
	if not work or not work.working or work.contact_surface.is_empty() or not work.tool:return
	var rig=get_skeleton()
	var hand=rig.find_bone("RightHand")
	rendered_hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
	var phase=fmod(work.clock,1.45)/1.45
	var weight=smoothstep(.20,.32,phase)*(1.0-smoothstep(.39,.58,phase))
	if weight<=.001:return
	var upper=rig.find_bone("RightUpperArm");var lower=rig.find_bone("RightLowerArm")
	var hand_pose=rig.get_bone_global_pose(hand)
	var shoulder=rig.get_bone_global_pose(upper).origin
	var tip=Vector3(.115,.44,0) if work.family=="AXE" else Vector3(.254,.50,0)
	var surface=rig.to_local(work.contact_surface.position)
	var horizontal=surface-shoulder;horizontal.y=0;horizontal=horizontal.normalized()
	# The blade/tine meets the face; the shaft must not point upward away from it.
	var shaft=(horizontal*.96+Vector3.UP*.28).normalized()
	var blade=(horizontal*.28-Vector3.UP*.96).normalized()
	var tool_basis=Basis(blade,shaft,blade.cross(shaft)).orthonormalized()
	var desired_basis=(tool_basis*work.tool.basis.inverse()).orthonormalized()
	var grip_offset=work.tool.transform*tip
	var target=hand_pose.origin.lerp(surface-desired_basis*grip_offset,weight)
	var wrist_basis=Basis(hand_pose.basis.orthonormalized().get_rotation_quaternion().slerp(desired_basis.get_rotation_quaternion(),weight))
	var offset=target-shoulder
	var a=rig.get_bone_rest(lower).origin.length();var b=rig.get_bone_rest(hand).origin.length()
	var distance=clampf(offset.length(),absf(a-b)+.008,a+b-.008)
	if weight>.98 and distance<offset.length()-.005:reach_clamped_samples+=1
	var direction=offset.normalized()
	var bend=rig.get_bone_global_pose(lower).origin-shoulder
	bend=(bend-direction*bend.dot(direction)).normalized()
	if bend.length()<.1:bend=Vector3.RIGHT.cross(direction).normalized()
	var along=(a*a-b*b+distance*distance)/(2*distance)
	var elbow=shoulder+direction*along+bend*sqrt(maxf(0,a*a-along*along))
	_aim(rig,upper,lower,elbow);_aim(rig,lower,hand,shoulder+direction*distance)
	var parent=rig.get_bone_parent(hand)
	rig.set_bone_pose_rotation(hand,(rig.get_bone_global_pose(parent).basis.inverse()*wrist_basis).orthonormalized().get_rotation_quaternion())
	rendered_hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
	if weight>.98:
		last_contact_error=(rig.get_bone_global_pose(hand)*work.tool.transform*tip).distance_to(surface)
		max_contact_error=maxf(max_contact_error,last_contact_error);contact_samples+=1
		var stamp=str(work.action_serial)+":"+str(int(work.clock/1.45))
		if last_contact_error<.06 and stamp!=last_burst and work.feedback:
			work.feedback.emit_shards(work.contact_surface,work.family,work.action_serial*7919+int(work.clock/1.45));last_burst=stamp
