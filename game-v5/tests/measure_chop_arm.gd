extends SceneTree
## Measurement (2026-10-29, gathering visuals step 3; Tyler: "your weights on the arm when chopping are wrong, it looks
## weird"). Measures BOTH arms through a REAL in-game chop before anyone changes weights or pose.
## Real pilot scene with the opening on (like tests/test_gather_card.gd): the player stands 0.9 m from a Thaelun gather
## tree, starter_resources.start_chop(tree) runs the real 3-swing gather (assist step-in, gathering_visual, body /
## contact / grip modifiers). A recorder SkeletonModifier3D added LAST on the player's skeleton reads the FINAL pose on
## every skeleton update (modifier output is restored after the frame, so it can only be read inside the modifier
## pass). Per frame and per arm: upper-arm elevation from the torso's down axis, its plane, upper-arm twist about its
## own axis vs rest, clavicle elevation/protraction vs rest, elbow bend, forearm twist vs rest, hand twist vs rest,
## wrist bend, and which code layer ran. Also a CPU linear-blend-skinning probe of the real body mesh (same maths as
## Godot's GPU skinning): shoulder / elbow / wrist triangle-area and distance ratios vs the modelled T-pose, i.e. how
## much the skin pinches or collapses.
## Then: the worst 3 frames are re-posed statically on the player (modifiers off, exact recorded pose) and captured from
## front 3/4, side and back 3/4 with tests/capture_lib.gd clearing whatever is in the way; the same angles are captured
## for (a) the plain UAL "TreeChopping" clip (from mannequin_grey.glb) at the frame with the nearest right-arm
## elevation, on the SAME game body, and (b) the same code pose on the approved v5 body (mannequin_grey.glb).
## Writes evidence/chop_arm_angles.json, evidence/chop_arm_worst_*.png, chop_arm_clip_*.png, chop_arm_v5_*.png,
## evidence/chop_arm_sheet.png. Prints CHOPARM lines and CHOPARM RESULT PASS|FAIL. Run only through tests/run_suite.py.
## Step 4 (2026-10-29): the pose mode follows the game switch ("-- --chop-pose-legacy" = the pose before the v2 change,
## default = whatever gathering_contact_modifier.gd defaults to). With either switch given explicitly
## ("--chop-pose-legacy", "--chop-pose-v2-out" or the two-hand trial "--chop-two-hand") the outputs are suffixed by mode: evidence/chop_arm_angles_<mode>.json,
## evidence/chop_arm_poses_<mode>.bin (every working frame's local pose + rig transform, read by
## tests/capture_chop_pose_side_by_side.gd) and chop_arm_<mode>_*.png. "--no-pictures" skips the stills and sheet.
## Also records the v2 left-hand handle error, clavicle lift, twist moved into the hand and the two-hand finger gap.

const Lib := preload("res://tests/opening_test_lib.gd")
const Cap := preload("res://tests/capture_lib.gd")
var OUT := "res://evidence/chop_arm_angles.json"
var POSES := ""
var PIC := "chop_arm_"
var mode := ""
var no_pictures := false
const EV := "res://evidence/"
const V5_PATH := "res://assets/characters/mannequin/mannequin_grey.glb"
const CLIP := "TreeChopping"
const SIDES := ["Right", "Left"]
## Phase boundaries copied from scripts/gathering_contact_modifier.gd (T_WINDUP .21, T_COCK .25, T_IMPACT .31,
## T_HOLD .40, T_REBOUND .47) and its 1.45 s cycle.
const CYCLE := 1.45
const VIEWS := ["front34", "side", "back34"]


class Recorder extends SkeletonModifier3D:
	var on_frame: Callable
	func _process_modification_with_delta(delta: float) -> void:
		if on_frame.is_valid():
			on_frame.call(get_skeleton(), delta)


var L: RefCounted
var sr: Node
var gv: Node
var player: Node3D
var rig: Skeleton3D
var frames_rec: Array = []      ## per skeleton update: context dictionary
var poses_rec: Array = []       ## per skeleton update: PackedFloat32Array local pose (10 floats per bone)
var xf_rec: Array = []          ## per skeleton update: rig global transform
var recording := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	no_pictures = args.has("--no-pictures")
	if args.has("--chop-pose-legacy") or args.has("--chop-pose-v2-out") or args.has("--chop-two-hand"):
		mode = "legacy" if args.has("--chop-pose-legacy") else ("v2twohand" if args.has("--chop-two-hand") else "v2")
		OUT = "res://evidence/chop_arm_angles_%s.json" % mode
		POSES = "res://evidence/chop_arm_poses_%s.bin" % mode
		PIC = "chop_arm_%s_" % mode
	_run.call_deferred()


static func phase_name(p: float) -> String:
	if p < 0.21: return "windup"
	if p < 0.25: return "cock"
	if p < 0.31: return "downswing"
	if p < 0.40: return "impact_hold"
	if p < 0.47: return "rebound"
	return "recovery"


# ---------------------------------------------------------------- pose maths

static func pack_pose(s: Skeleton3D) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(s.get_bone_count() * 10)
	for i: int in s.get_bone_count():
		var q := s.get_bone_pose_rotation(i)
		var p := s.get_bone_pose_position(i)
		var sc := s.get_bone_pose_scale(i)
		var k := i * 10
		out[k] = q.x; out[k + 1] = q.y; out[k + 2] = q.z; out[k + 3] = q.w
		out[k + 4] = p.x; out[k + 5] = p.y; out[k + 6] = p.z
		out[k + 7] = sc.x; out[k + 8] = sc.y; out[k + 9] = sc.z
	return out


static func pose_q(pose: PackedFloat32Array, i: int) -> Quaternion:
	var k := i * 10
	return Quaternion(pose[k], pose[k + 1], pose[k + 2], pose[k + 3]).normalized()


static func pose_local(pose: PackedFloat32Array, i: int) -> Transform3D:
	var k := i * 10
	var b := Basis(pose_q(pose, i)) * Basis.from_scale(Vector3(pose[k + 7], pose[k + 8], pose[k + 9]))
	return Transform3D(b, Vector3(pose[k + 4], pose[k + 5], pose[k + 6]))


static func apply_pose(s: Skeleton3D, pose: PackedFloat32Array) -> void:
	for i: int in s.get_bone_count():
		var k := i * 10
		s.set_bone_pose_rotation(i, pose_q(pose, i))
		s.set_bone_pose_position(i, Vector3(pose[k + 4], pose[k + 5], pose[k + 6]))
		s.set_bone_pose_scale(i, Vector3(pose[k + 7], pose[k + 8], pose[k + 9]))


static func rest_pose(s: Skeleton3D) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(s.get_bone_count() * 10)
	for i: int in s.get_bone_count():
		var r := s.get_bone_rest(i)
		var q := r.basis.get_rotation_quaternion()
		var sc := r.basis.get_scale()
		var k := i * 10
		out[k] = q.x; out[k + 1] = q.y; out[k + 2] = q.z; out[k + 3] = q.w
		out[k + 4] = r.origin.x; out[k + 5] = r.origin.y; out[k + 6] = r.origin.z
		out[k + 7] = sc.x; out[k + 8] = sc.y; out[k + 9] = sc.z
	return out


## Re-targets a local pose between two skeletons with the same bone names: the rotation/offset FROM REST carries over
## (q_dst = rest_dst * rest_src^-1 * q_src). Bones missing in the source keep the destination rest.
static func convert_pose(src: Skeleton3D, pose: PackedFloat32Array, dst: Skeleton3D) -> PackedFloat32Array:
	var out := rest_pose(dst)
	for i: int in dst.get_bone_count():
		var j := src.find_bone(dst.get_bone_name(i))
		if j < 0:
			continue
		var rs := src.get_bone_rest(j)
		var rd := dst.get_bone_rest(i)
		var q := (rd.basis.get_rotation_quaternion() * rs.basis.get_rotation_quaternion().inverse() * pose_q(pose, j)).normalized()
		var kj := j * 10
		var p := rd.origin + (Vector3(pose[kj + 4], pose[kj + 5], pose[kj + 6]) - rs.origin)
		var k := i * 10
		out[k] = q.x; out[k + 1] = q.y; out[k + 2] = q.z; out[k + 3] = q.w
		out[k + 4] = p.x; out[k + 5] = p.y; out[k + 6] = p.z
	return out


static func globals(s: Skeleton3D, pose: PackedFloat32Array) -> Array:
	var n := s.get_bone_count()
	var g: Array = []
	g.resize(n)
	for i: int in n:
		_glob(s, pose, g, i)
	return g


static func _glob(s: Skeleton3D, pose: PackedFloat32Array, g: Array, i: int) -> Transform3D:
	if g[i] != null:
		return g[i]
	var p := s.get_bone_parent(i)
	var t := pose_local(pose, i)
	if p >= 0:
		t = _glob(s, pose, g, p) * t
	g[i] = t
	return t


static func twist_deg(q: Quaternion, axis: Vector3) -> float:
	var d := Vector3(q.x, q.y, q.z).dot(axis)
	return wrapf(rad_to_deg(2.0 * atan2(d, q.w)), -180.0, 180.0)


static func swing_deg(q: Quaternion, axis: Vector3) -> float:
	return rad_to_deg(axis.angle_to(Basis(q) * axis))


static func total_deg(q: Quaternion) -> float:
	return rad_to_deg(2.0 * acos(clampf(absf(q.w), 0.0, 1.0)))


## Angles for both arms. All positions in skeleton space; the torso frame is UpperChest's rotation from its rest
## (so at the rest pose the torso frame equals the rig frame: +Y up, +Z body front, +X body left).
static func arm_angles(s: Skeleton3D, pose: PackedFloat32Array, rest_g: Array) -> Dictionary:
	var g := globals(s, pose)
	var uc := s.find_bone("UpperChest")
	var T: Basis = (g[uc] as Transform3D).basis.orthonormalized() * (rest_g[uc] as Transform3D).basis.orthonormalized().inverse()
	var Ti := T.inverse()
	var out := {}
	for side: String in SIDES:
		var sh := s.find_bone(side + "Shoulder")
		var ua := s.find_bone(side + "UpperArm")
		var la := s.find_bone(side + "LowerArm")
		var ha := s.find_bone(side + "Hand")
		var mp := s.find_bone(side + "MiddleProximal")
		var o_sh: Vector3 = (g[sh] as Transform3D).origin
		var o_ua: Vector3 = (g[ua] as Transform3D).origin
		var o_la: Vector3 = (g[la] as Transform3D).origin
		var o_ha: Vector3 = (g[ha] as Transform3D).origin
		var o_mp: Vector3 = (g[mp] as Transform3D).origin
		var u := (Ti * (o_la - o_ua)).normalized()
		var f := (o_ha - o_la).normalized()
		var outward := -1.0 if side == "Right" else 1.0
		var c := Ti * (o_ua - o_sh)
		var c0: Vector3 = (rest_g[ua] as Transform3D).origin - (rest_g[sh] as Transform3D).origin
		var d_ua := s.get_bone_rest(ua).basis.get_rotation_quaternion().inverse() * pose_q(pose, ua)
		var d_la := s.get_bone_rest(la).basis.get_rotation_quaternion().inverse() * pose_q(pose, la)
		var d_ha := s.get_bone_rest(ha).basis.get_rotation_quaternion().inverse() * pose_q(pose, ha)
		var d_sh := s.get_bone_rest(sh).basis.get_rotation_quaternion().inverse() * pose_q(pose, sh)
		var ax_ua := s.get_bone_rest(la).origin.normalized()
		var ax_la := s.get_bone_rest(ha).origin.normalized()
		var ax_ha := s.get_bone_rest(mp).origin.normalized()
		out[side] = {
			"upper_arm_elevation_deg": rad_to_deg(u.angle_to(Vector3.DOWN)),
			"upper_arm_plane_deg": rad_to_deg(atan2(u.x * outward, u.z)),
			"upper_arm_dir_torso": [u.x, u.y, u.z],
			"upper_arm_twist_deg": twist_deg(d_ua, ax_ua),
			"upper_arm_from_rest_deg": total_deg(d_ua),
			"clavicle_elevation_deg": rad_to_deg(asin(clampf(c.y / c.length(), -1, 1)) - asin(clampf(c0.y / c0.length(), -1, 1))),
			"clavicle_protraction_deg": rad_to_deg(asin(clampf(c.z / c.length(), -1, 1)) - asin(clampf(c0.z / c0.length(), -1, 1))),
			"clavicle_from_rest_deg": total_deg(d_sh),
			"elbow_bend_deg": rad_to_deg((o_la - o_ua).angle_to(o_ha - o_la)),
			"elbow_above_shoulder_m": (Ti * (o_la - o_ua)).y,
			"elbow_axis_ua_local": _hinge(g, ua, o_la - o_ua, o_ha - o_la),
			"forearm_twist_deg": twist_deg(d_la, ax_la),
			"hand_twist_deg": twist_deg(d_ha, ax_ha),
			"wrist_bend_deg": swing_deg(d_ha, ax_ha),
			"wrist_geom_deg": rad_to_deg(f.angle_to(o_mp - o_ha)),
		}
	return out


# ---------------------------------------------------------------- CPU skinning probe

## Elbow bend axis in the upper arm's own frame (zero when the elbow is nearly straight). Compared with the Idle
## clip's axis it shows whether the code bends the elbow in its natural hinge plane or sideways.
static func _hinge(g: Array, ua: int, upper: Vector3, fore: Vector3) -> Array:
	var n := upper.normalized().cross(fore.normalized())
	if n.length() < sin(deg_to_rad(10.0)):
		return [0.0, 0.0, 0.0]
	var l := (g[ua] as Transform3D).basis.orthonormalized().inverse() * n.normalized()
	return [l.x, l.y, l.z]


static func add_hinge(arms: Dictionary, idle_arms: Dictionary) -> void:
	for side: String in SIDES:
		var a: Array = arms[side].elbow_axis_ua_local
		var b: Array = idle_arms[side].elbow_axis_ua_local
		var va := Vector3(a[0], a[1], a[2])
		var vb := Vector3(b[0], b[1], b[2])
		arms[side]["elbow_hinge_offset_deg"] = rad_to_deg(va.angle_to(vb)) if va.length() > 0.5 and vb.length() > 0.5 else -1.0


static func body_mesh(node: Node) -> MeshInstance3D:
	var best: MeshInstance3D = null
	var most := -1
	for m: Variant in node.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi.mesh == null or mi.skin == null:
			continue
		var n := 0
		for s: int in mi.mesh.get_surface_count():
			n += (mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		if n > most:
			most = n
			best = mi
	return best


static func skin_setup(mi: MeshInstance3D, s: Skeleton3D, rest_g: Array) -> Dictionary:
	var skin := mi.skin
	var bind_bone := PackedInt32Array()
	var bind_pose: Array = []
	var missing: Array = []
	for i: int in skin.get_bind_count():
		var b := skin.get_bind_bone(i)
		if b < 0:
			b = s.find_bone(str(skin.get_bind_name(i)))
		if b < 0:
			missing.append(str(skin.get_bind_name(i)))
		bind_bone.append(b)
		bind_pose.append(skin.get_bind_pose(i))
	var verts := PackedVector3Array()
	var infl: Array = []   ## per vertex: [[bind, w], ...]
	var tris := PackedInt32Array()
	for sf: int in mi.mesh.get_surface_count():
		var arr := mi.mesh.surface_get_arrays(sf)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var bo: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var we: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var base := verts.size()
		var per := bo.size() / maxi(1, v.size())
		for k: int in v.size():
			verts.append(v[k])
			var l: Array = []
			for j: int in per:
				var w := we[k * per + j]
				if w > 0.0001:
					l.append([bo[k * per + j], w])
			infl.append(l)
		for k: int in idx.size():
			tris.append(base + idx[k])
	var setup := {"bind_bone": bind_bone, "bind_pose": bind_pose, "verts": verts, "infl": infl, "tris": tris,
		"missing": missing, "vertex_count": verts.size(), "mesh": str(mi.name)}
	var rest := skin_positions(setup, rest_g, range(verts.size()))
	var err := 0.0
	for k: int in verts.size():
		err = maxf(err, (rest[k] as Vector3).distance_to(verts[k]))
	setup["rest_vs_mesh_max_m"] = err
	setup["rest"] = rest
	# regions, chosen on the T-pose
	var regions := {}
	for side: String in SIDES:
		for r: Array in [["shoulder", [side + "Shoulder", side + "UpperArm"], side + "UpperArm", 0.14],
				["elbow", [side + "UpperArm", side + "LowerArm"], side + "LowerArm", 0.08],
				["wrist", [side + "LowerArm", side + "Hand"], side + "Hand", 0.07]]:
			var bones: Array = []
			for nm: String in r[1]:
				bones.append(s.find_bone(nm))
			var centre: Vector3 = (rest_g[s.find_bone(r[2])] as Transform3D).origin
			var members := {}
			for k: int in verts.size():
				var ws := 0.0
				for e: Array in infl[k]:
					if bind_bone[int(e[0])] in bones:
						ws += float(e[1])
				if ws >= 0.25 and (rest[k] as Vector3).distance_to(centre) < float(r[3]):
					members[k] = true
			var rt := PackedInt32Array()
			for t: int in range(0, tris.size(), 3):
				if members.has(tris[t]) and members.has(tris[t + 1]) and members.has(tris[t + 2]):
					rt.append(t)
			regions[side + "_" + str(r[0])] = {"verts": members.keys(), "tris": rt, "joint": r[2]}
	setup["regions"] = regions
	return setup


static func skin_positions(setup: Dictionary, g: Array, which: Array) -> Dictionary:
	var out := {}
	var bb: PackedInt32Array = setup.bind_bone
	var bp: Array = setup.bind_pose
	var verts: PackedVector3Array = setup.verts
	var infl: Array = setup.infl
	for k: Variant in which:
		var v := verts[int(k)]
		var p := Vector3.ZERO
		for e: Array in infl[int(k)]:
			var b := bb[int(e[0])]
			if b < 0:
				continue
			p += ((g[b] as Transform3D) * (bp[int(e[0])] as Transform3D) * v) * float(e[1])
		out[int(k)] = p
	return out


static func _pct(a: Array, q: float) -> float:
	if a.is_empty():
		return -1.0
	a.sort()
	return float(a[clampi(int(floor(q * (a.size() - 1))), 0, a.size() - 1)])


## Ratios vs the T-pose (1.0 = unchanged). area_p5: 5th percentile triangle area ratio (pinch);
## dist_p5: 5th percentile of each vertex's distance to the joint centre (shoulder/elbow) or to the forearm axis
## (wrist) (collapse / candy-wrap). frac_area_lt_half: share of triangles squashed below half their area.
static func skin_metrics(setup: Dictionary, s: Skeleton3D, g: Array, rest_g: Array) -> Dictionary:
	var out := {}
	var rest: Dictionary = setup.rest
	var tris: PackedInt32Array = setup.tris
	for key: String in setup.regions:
		var reg: Dictionary = setup.regions[key]
		var pos := skin_positions(setup, g, reg.verts)
		var j := s.find_bone(str(reg.joint))
		var c: Vector3 = (g[j] as Transform3D).origin
		var c0: Vector3 = (rest_g[j] as Transform3D).origin
		var wrist := key.ends_with("wrist")
		var axis := Vector3.ZERO
		var axis0 := Vector3.ZERO
		if wrist:
			var la := s.find_bone(str(reg.joint).replace("Hand", "LowerArm"))
			axis = (c - (g[la] as Transform3D).origin).normalized()
			axis0 = (c0 - (rest_g[la] as Transform3D).origin).normalized()
		var dr: Array = []
		for k: Variant in reg.verts:
			var p: Vector3 = pos[int(k)]
			var p0: Vector3 = rest[int(k)]
			var a := p - c
			var a0 := p0 - c0
			if wrist:
				a = a - axis * a.dot(axis)
				a0 = a0 - axis0 * a0.dot(axis0)
			if a0.length() > 0.004:
				dr.append(a.length() / a0.length())
		var ar: Array = []
		var lt := 0
		for t: int in reg.tris:
			var i0 := tris[t]; var i1 := tris[t + 1]; var i2 := tris[t + 2]
			var A0 := ((rest[i1] as Vector3) - (rest[i0] as Vector3)).cross((rest[i2] as Vector3) - (rest[i0] as Vector3)).length()
			if A0 < 1e-9:
				continue
			var A := ((pos[i1] as Vector3) - (pos[i0] as Vector3)).cross((pos[i2] as Vector3) - (pos[i0] as Vector3)).length()
			ar.append(A / A0)
			if A / A0 < 0.5:
				lt += 1
		var mn := 99.0
		for x: float in ar:
			mn = minf(mn, x)
		out[key] = {"area_p5": _pct(ar, 0.05), "area_min": mn, "frac_area_lt_half": float(lt) / maxf(1, ar.size()),
			"dist_p5": _pct(dr, 0.05), "dist_mean": (dr.reduce(func(acc, x): return acc + x, 0.0) / maxf(1, dr.size())) if not dr.is_empty() else -1.0}
	return out


# ---------------------------------------------------------------- recording

func _on_frame(s: Skeleton3D, delta: float) -> void:
	if not recording:
		return
	var body: Node = gv.get("body_modifier")
	var contact: Node = gv.get("contact_modifier")
	var grip: Node = gv.get("grip_modifier")
	var working := bool(gv.get("working"))
	var clock := float(gv.get("clock"))
	var phase := fmod(clock, CYCLE) / CYCLE
	var ctx := {
		"i": frames_rec.size(), "physics_frame": Engine.get_physics_frames(), "process_frame": Engine.get_process_frames(),
		"delta": delta, "working": working, "clock": clock, "phase": phase,
		"phase_name": phase_name(phase) if working else "not_working",
		"cycle": int(clock / CYCLE) if working else -1,
		"anim": str(player.get("animator").current_animation) if player.get("animator") else "",
		"body_weight": float(body.get("weight")) if body else 0.0,
		"body_samples": int(body.get("samples")) if body else 0,
		"arm_drive": float(contact.get("drive_weight")) if contact else 0.0,
		"arm_samples": int(contact.get("arc_samples")) if contact else 0,
		"wrist_world": float(contact.call("wrist_world_weight", phase)) if contact and working else 0.0,
		"wrist_cock_deg": float(contact.call("wrist_cock_deg", phase)) if contact and working else 0.0,
		"code_forearm_roll_deg": float(contact.get("last_forearm_roll_deg")) if contact else 0.0,
		"code_aim_roll_deg": rad_to_deg(float(contact.get("last_aim_roll"))) if contact else 0.0,
		"grip_weight": float(grip.get("weight")) if grip else 0.0,
		"chop_pose": str(contact.get("chop_pose")) if contact else "",
		"v2_active": bool(contact.get("v2_active")) if contact else false,
		"clavicle_lift_deg": float(contact.get("last_clavicle_lift_deg")) if contact and bool(contact.get("v2_active")) else 0.0,
		"twist_moved_to_hand_deg": float(contact.get("last_twist_moved_deg")) if contact and bool(contact.get("v2_active")) else 0.0,
		"left_weight": float(contact.get("left_weight")) if contact and bool(contact.get("has_left")) else 0.0,
		"left_error_m": float(contact.get("last_left_error")) if contact and bool(contact.get("has_left")) else -1.0,
		"left_samples": int(contact.get("left_samples")) if contact else 0,
		"left_clamped_samples": int(contact.get("left_clamped_samples")) if contact else 0,
		"hand_gap_m": float(contact.get("last_hand_gap_m")) if contact and bool(contact.get("has_left")) else -1.0,
		"contact_error_m": float(contact.get("last_contact_error")) if contact else -1.0,
		"swings_paid": int((sr.get("swings_paid") as Dictionary).get(str(sr.get("chop_id")), 0)) if str(sr.get("chop_id")) != "" else -1,
		"progress": float(sr.get("progress")),
	}
	frames_rec.append(ctx)
	poses_rec.append(pack_pose(s))
	xf_rec.append(s.global_transform)


func _layers(ctx: Dictionary, prev: Dictionary) -> String:
	var l: Array = ["anim:" + str(ctx.anim)]
	if not prev.is_empty():
		if int(ctx.body_samples) > int(prev.body_samples): l.append("body(w=%.2f)" % float(ctx.body_weight))
		if int(ctx.arm_samples) > int(prev.arm_samples): l.append("arm_arc(drive=%.2f,wrist_world=%.2f)" % [float(ctx.arm_drive), float(ctx.wrist_world)])
		elif float(ctx.arm_drive) > 0.001: l.append("arm_release(%.2f)" % float(ctx.arm_drive))
	if float(ctx.grip_weight) > 0.001: l.append("grip(%.2f)" % float(ctx.grip_weight))
	return "+".join(l)


# ---------------------------------------------------------------- main

func _run() -> void:
	L = Lib.new(self, "CHOPARM")
	if not await L.load_scene():
		_finish({})
		return
	await L.choose_origin_first()
	sr = L.scene.get("starter_resources")
	player = L.player()
	gv = player.get("gathering_visual")
	rig = player.get("rig")
	var tree: Dictionary = {}
	for n: Variant in sr.get("nodes"):
		if str(n.item) == "M_WOODCUTTING_01" and not sr.depleted.has(n.id):
			tree = n
			break
	L.check(not tree.is_empty() and rig != null and gv != null, "a Thaelun tree, the player's skeleton and gathering_visual")
	if tree.is_empty() or rig == null:
		_finish({})
		return
	var mods: Array = []
	for c: Node in rig.get_children():
		if c is SkeletonModifier3D:
			mods.append(str(c.get_script().resource_path.get_file()) if c.get_script() else c.get_class())
	var rec := Recorder.new()
	rec.name = "MeasureChopArmRecorder"
	rec.on_frame = _on_frame
	rig.add_child(rec)
	mods.append("RECORDER (measure_chop_arm.gd)")
	print("CHOPARM skeleton modifiers in run order: ", mods)
	print("CHOPARM chop pose mode: %s (outputs %s)" % [str((gv.get("contact_modifier") as Node).get("chop_pose")), OUT])
	var body_mi := body_mesh(player.get("visual"))
	print("CHOPARM game body: %s bones, mesh '%s', skin binds %d, mode body=%s arc=%s wrist=%s arm=%s grip=%s" % [rig.get_bone_count(),
		body_mi.name if body_mi else "?", body_mi.skin.get_bind_count() if body_mi else -1, gv.get("body_mode"), gv.get("arc_mode"),
		(gv.get("contact_modifier") as Node).get("wrist_style"), (gv.get("contact_modifier") as Node).get("arm_style"), gv.get("grip_mode")])

	var root3: Node3D = tree.root
	await L.teleport(root3.global_position + Vector3(0.9, 0, 0))
	await L.frames(30)
	recording = true
	await L.frames(20)       # idle baseline
	var idle_end := frames_rec.size()
	var inv0 := int(sr.inventory.get("M_WOODCUTTING_01", 0))
	sr.call("start_chop", tree)
	var t_end := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < t_end and not sr.depleted.has(tree.id):
		await L.frames(1)
	await L.frames(20)       # release fade
	recording = false
	var got := int(sr.inventory.get("M_WOODCUTTING_01", 0)) - inv0
	L.check(sr.depleted.has(tree.id) and got == 3, "the real chop ran all 3 swings (+%d wood, depleted %s)" % [got, str(sr.depleted.has(tree.id))])
	L.check(frames_rec.size() > 300, "recorded %d skeleton updates" % frames_rec.size())

	# ---- angles + skin for every frame
	var rest_g := globals(rig, rest_pose(rig))
	var setup := skin_setup(body_mi, rig, rest_g)
	print("CHOPARM skin: %d verts, missing binds %s, rest skin vs mesh max %.5f m, regions %s" % [setup.vertex_count, setup.missing,
		setup.rest_vs_mesh_max_m, str(setup.regions.keys().map(func(k): return "%s=%dv/%dt" % [k, setup.regions[k].verts.size(), setup.regions[k].tris.size()]))])
	L.check((setup.missing as Array).is_empty(), "every skin bind maps to a bone")
	var rows: Array = []
	var work: Array = []
	for i: int in frames_rec.size():
		var ctx: Dictionary = frames_rec[i]
		var row := ctx.duplicate()
		row["layers"] = _layers(ctx, frames_rec[i - 1] if i > 0 else {})
		row["arms"] = arm_angles(rig, poses_rec[i], rest_g)
		row["skin"] = skin_metrics(setup, rig, globals(rig, poses_rec[i]), rest_g)
		rows.append(row)
		if bool(ctx.working) and float(ctx.arm_drive) > 0.98:
			work.append(i)
	var idle_i := maxi(0, idle_end - 1)
	var idle_arms: Dictionary = rows[idle_i].arms.duplicate(true)
	for r: Dictionary in rows:
		add_hinge(r.arms, idle_arms)
	if not L.check(work.size() > 200, "steady chop frames (arm drive > 0.98): %d" % work.size()):
		_finish({"frames_recorded": frames_rec.size()})
		return

	# ---- summary
	var keys := ["upper_arm_elevation_deg", "elbow_above_shoulder_m", "elbow_hinge_offset_deg", "upper_arm_plane_deg", "upper_arm_twist_deg", "upper_arm_from_rest_deg", "clavicle_elevation_deg",
		"clavicle_protraction_deg", "elbow_bend_deg", "forearm_twist_deg", "hand_twist_deg", "wrist_bend_deg"]
	var summary := {}
	for side: String in SIDES:
		summary[side] = {}
		for k: String in keys:
			var mx := -1e9; var mn := 1e9; var imx := -1; var imn := -1
			for i: int in work:
				var v := float(rows[i].arms[side][k])
				if v > mx: mx = v; imx = i
				if v < mn: mn = v; imn = i
			summary[side][k] = {"idle": float(rows[idle_i].arms[side][k]), "max": mx, "max_frame": imx, "max_phase": "%s %.3f" % [rows[imx].phase_name, rows[imx].phase],
				"min": mn, "min_frame": imn, "min_phase": "%s %.3f" % [rows[imn].phase_name, rows[imn].phase]}
			print("CHOPARM %-5s %-26s idle %8.2f | max %8.2f @f%d %s %.3f | min %8.2f @f%d %s %.3f" % [side, k, summary[side][k].idle, mx, imx, rows[imx].phase_name, rows[imx].phase, mn, imn, rows[imn].phase_name, rows[imn].phase])
	var skin_sum := {}
	for key: String in setup.regions:
		var worst := 99.0; var wi := -1; var worst_d := 99.0; var wdi := -1
		for i: int in work:
			var m: Dictionary = rows[i].skin[key]
			if float(m.area_p5) < worst: worst = float(m.area_p5); wi = i
			if float(m.dist_p5) < worst_d: worst_d = float(m.dist_p5); wdi = i
		skin_sum[key] = {"idle": rows[idle_i].skin[key], "area_p5_min": worst, "area_frame": wi, "area_phase": "%s %.3f" % [rows[wi].phase_name, rows[wi].phase],
			"dist_p5_min": worst_d, "dist_frame": wdi, "dist_phase": "%s %.3f" % [rows[wdi].phase_name, rows[wdi].phase], "at_area_frame": rows[wi].skin[key]}
		print("CHOPARM skin %-15s idle area_p5 %.3f dist_p5 %.3f | chop worst area_p5 %.3f @f%d %s %.3f (frac<0.5 %.3f) | worst dist_p5 %.3f @f%d %s %.3f" % [key,
			rows[idle_i].skin[key].area_p5, rows[idle_i].skin[key].dist_p5, worst, wi, rows[wi].phase_name, rows[wi].phase, rows[wi].skin[key].frac_area_lt_half, worst_d, wdi, rows[wdi].phase_name, rows[wdi].phase])

	# ---- worst 3 frames
	var cand: Array = []
	cand.append(["max right upper-arm elevation", summary.Right.upper_arm_elevation_deg.max_frame])
	cand.append(["worst right shoulder skin pinch", skin_sum.Right_shoulder.area_frame])
	var fa: Dictionary = summary.Right.forearm_twist_deg
	cand.append(["max right forearm twist", fa["max_frame"] if absf(float(fa["max"])) >= absf(float(fa["min"])) else fa["min_frame"]])
	cand.append(["worst right elbow skin collapse", skin_sum.Right_elbow.dist_frame])
	cand.append(["max right wrist bend", summary.Right.wrist_bend_deg.max_frame])
	var ut: Dictionary = summary.Right.upper_arm_twist_deg
	cand.append(["max right upper-arm twist", ut["max_frame"] if absf(float(ut["max"])) >= absf(float(ut["min"])) else ut["min_frame"]])
	cand.append(["worst right shoulder skin collapse", skin_sum.Right_shoulder.dist_frame])
	var worst_frames: Array = []
	for c: Array in cand:
		var dup := false
		for w: Array in worst_frames:
			if absf(float(rows[int(c[1])].phase) - float(rows[int(w[1])].phase)) < 0.03:
				dup = true
		if not dup and worst_frames.size() < 3:
			worst_frames.append(c)
	print("CHOPARM worst frames: ", worst_frames)

	# ---- plain clip TreeChopping (mannequin_grey.glb), retargeted onto the game body
	var v5_inst: Node3D = (load(V5_PATH) as PackedScene).instantiate()
	v5_inst.name = "MeasureChopArmV5Body"
	L.scene.add_child(v5_inst)
	v5_inst.visible = false
	var v5_rig: Skeleton3D = v5_inst.find_children("*", "Skeleton3D", true, false)[0]
	var v5_ap: AnimationPlayer = v5_inst.find_children("*", "AnimationPlayer", true, false)[0] if not v5_inst.find_children("*", "AnimationPlayer", true, false).is_empty() else null
	var rest_diff := 0.0
	for i: int in rig.get_bone_count():
		var j := v5_rig.find_bone(rig.get_bone_name(i))
		if j >= 0:
			rest_diff = maxf(rest_diff, rad_to_deg(rig.get_bone_rest(i).basis.get_rotation_quaternion().angle_to(v5_rig.get_bone_rest(j).basis.get_rotation_quaternion())))
	L.check(v5_rig.find_bone("RightUpperArm") >= 0 and v5_rig.find_bone("LeftShoulder") >= 0, "the v5 body uses the same humanoid bone names")
	print("CHOPARM v5 body: %d bones, max rest rotation difference vs game body %.3f deg" % [v5_rig.get_bone_count(), rest_diff])
	var clip_rows: Array = []
	var clip_poses: Array = []
	var have_clip := v5_ap != null and v5_ap.has_animation(CLIP)
	L.check(have_clip, "mannequin_grey.glb has the plain '%s' clip (anims: %s)" % [CLIP, str(v5_ap.get_animation_list().slice(0, 6)) + "..." if v5_ap else "none"])
	if have_clip:
		var anim := v5_ap.get_animation(CLIP)
		v5_ap.play(CLIP)
		var t := 0.0
		while t <= anim.length + 0.0001:
			v5_ap.seek(t, true)
			var p := convert_pose(v5_rig, pack_pose(v5_rig), rig)
			clip_poses.append(p)
			var ca := arm_angles(rig, p, rest_g)
			add_hinge(ca, idle_arms)
			clip_rows.append({"t": t, "arms": ca, "skin": skin_metrics(setup, rig, globals(rig, p), rest_g)})
			t += 1.0 / 30.0
		v5_ap.stop()
		v5_ap.active = false
		var cmax := 0.0; var cmi := 0
		for i: int in clip_rows.size():
			if float(clip_rows[i].arms.Right.upper_arm_elevation_deg) > cmax: cmax = float(clip_rows[i].arms.Right.upper_arm_elevation_deg); cmi = i
		print("CHOPARM clip %s: %.2f s, %d samples, max right elevation %.1f at t=%.2f, left %.1f" % [CLIP, anim.length, clip_rows.size(), cmax, clip_rows[cmi].t, clip_rows[cmi].arms.Left.upper_arm_elevation_deg])
		for k: String in keys:
			var mx := -1e9; var mn := 1e9
			for r: Dictionary in clip_rows:
				mx = maxf(mx, float(r.arms.Right[k])); mn = minf(mn, float(r.arms.Right[k]))
			var mxl := -1e9; var mnl := 1e9
			for r: Dictionary in clip_rows:
				mxl = maxf(mxl, float(r.arms.Left[k])); mnl = minf(mnl, float(r.arms.Left[k]))
			print("CHOPARM clip  %-26s Right %8.2f..%8.2f | Left %8.2f..%8.2f" % [k, mn, mx, mnl, mxl])
		for key: String in setup.regions:
			var worst := 99.0; var wi := 0
			for i: int in clip_rows.size():
				if float(clip_rows[i].skin[key].area_p5) < worst: worst = float(clip_rows[i].skin[key].area_p5); wi = i
			print("CHOPARM clip skin %-15s worst area_p5 %.3f at t=%.2f (dist_p5 %.3f)" % [key, worst, clip_rows[wi].t, clip_rows[wi].skin[key].dist_p5])

	# ---- comparisons per worst frame
	var v5_mi := body_mesh(v5_inst)
	var v5_rest_g := globals(v5_rig, rest_pose(v5_rig))
	var v5_setup := skin_setup(v5_mi, v5_rig, v5_rest_g)
	print("CHOPARM v5 skin: %d verts, missing binds %s, rest vs mesh %.5f m" % [v5_setup.vertex_count, v5_setup.missing, v5_setup.rest_vs_mesh_max_m])
	var compare: Array = []
	var used_clip: Array = []
	for w: Array in worst_frames:
		var i := int(w[1])
		# nearest right upper-arm DIRECTION in the torso frame (elevation and plane together), each clip frame used once
		var ud: Array = rows[i].arms.Right.upper_arm_dir_torso
		var u0 := Vector3(ud[0], ud[1], ud[2])
		var best := -1; var bd := 1e9
		for k: int in clip_rows.size():
			if k in used_clip:
				continue
			var cd: Array = clip_rows[k].arms.Right.upper_arm_dir_torso
			var d := u0.angle_to(Vector3(cd[0], cd[1], cd[2]))
			if d < bd: bd = d; best = k
		used_clip.append(best)
		var v5p := convert_pose(rig, poses_rec[i], v5_rig)
		var v5a := arm_angles(v5_rig, v5p, v5_rest_g)
		add_hinge(v5a, idle_arms)
		var entry := {"why": w[0], "frame": i, "phase": rows[i].phase, "phase_name": rows[i].phase_name, "layers": rows[i].layers,
			"code_arms": rows[i].arms, "code_skin_game_body": rows[i].skin,
			"code_arms_on_v5": v5a, "clip_arm_dir_diff_deg": rad_to_deg(bd) if best >= 0 else -1.0, "code_skin_v5_body": skin_metrics(v5_setup, v5_rig, globals(v5_rig, v5p), v5_rest_g),
			"clip_t": clip_rows[best].t if best >= 0 else -1.0, "clip_arms": clip_rows[best].arms if best >= 0 else {},
			"clip_skin_game_body": clip_rows[best].skin if best >= 0 else {}, "clip_index": best,
			"pose_local_game_body": Array(poses_rec[i])}
		compare.append(entry)
		var ca: Dictionary = rows[i].arms.Right
		print("CHOPARM W f%d (%s) %s %.3f: R elev %.1f plane %.1f UAtwist %.1f clav %+.1f elbow %.1f FAtwist %.1f wrist %.1f | shoulder area_p5 game %.3f v5 %.3f | clip t=%.2f elev %.1f UAtwist %.1f clav %+.1f FAtwist %.1f shoulder area_p5 %.3f" % [
			i, w[0], rows[i].phase_name, rows[i].phase, ca.upper_arm_elevation_deg, ca.upper_arm_plane_deg, ca.upper_arm_twist_deg, ca.clavicle_elevation_deg,
			ca.elbow_bend_deg, ca.forearm_twist_deg, ca.wrist_bend_deg, rows[i].skin.Right_shoulder.area_p5, entry.code_skin_v5_body.Right_shoulder.area_p5,
			entry.clip_t, entry.clip_arms.Right.upper_arm_elevation_deg if best >= 0 else -1.0, entry.clip_arms.Right.upper_arm_twist_deg if best >= 0 else 0.0,
			entry.clip_arms.Right.clavicle_elevation_deg if best >= 0 else 0.0, entry.clip_arms.Right.forearm_twist_deg if best >= 0 else 0.0,
			entry.clip_skin_game_body.Right_shoulder.area_p5 if best >= 0 else -1.0])

	# ---- v2 extras: left hand on the handle, contact, clavicle, twist moved
	var contact_mod: Node = gv.get("contact_modifier")
	var extras := {"left_max_error_m": -1.0, "left_frames_over_1cm": 0, "left_frames": 0, "hand_gap_min_m": -1.0,
		"contact_max_error_m": float(contact_mod.get("max_contact_error")), "contact_samples": int(contact_mod.get("contact_samples")),
		"reach_clamped_samples": int(contact_mod.get("reach_clamped_samples")), "left_clamped_samples": int(contact_mod.get("left_clamped_samples")),
		"left_samples": int(contact_mod.get("left_samples")), "left_grip_offset_m": float(contact_mod.get("left_grip_offset_m")),
		"clavicle_lift_max_deg": 0.0, "twist_moved_abs_max_deg": 0.0}
	var gmin := 9.0
	for i: int in work:
		var r: Dictionary = rows[i]
		if float(r.left_error_m) >= 0.0 and float(r.left_weight) > 0.98:
			extras.left_frames += 1
			extras.left_max_error_m = maxf(float(extras.left_max_error_m), float(r.left_error_m))
			if float(r.left_error_m) > 0.01: extras.left_frames_over_1cm += 1
		if float(r.hand_gap_m) >= 0.0: gmin = minf(gmin, float(r.hand_gap_m))
		extras.clavicle_lift_max_deg = maxf(float(extras.clavicle_lift_max_deg), float(r.clavicle_lift_deg))
		extras.twist_moved_abs_max_deg = maxf(float(extras.twist_moved_abs_max_deg), absf(float(r.twist_moved_to_hand_deg)))
	extras.hand_gap_min_m = gmin if gmin < 9.0 else -1.0
	print("CHOPARM extras: ", JSON.stringify(extras))
	if POSES != "":
		var keep_i: Array = []
		var keep_p: Array = []
		var keep_x: Array = []
		for i: int in frames_rec.size():
			if bool(frames_rec[i].working):
				keep_i.append(i); keep_p.append(poses_rec[i]); keep_x.append(xf_rec[i])
		var pf := FileAccess.open(ProjectSettings.globalize_path(POSES), FileAccess.WRITE)
		if pf != null:
			pf.store_var({"mode": mode, "tree": str(tree.id), "frames": keep_i, "poses": keep_p, "xf": keep_x,
				"phase": keep_i.map(func(k): return float(frames_rec[k].phase)), "cycle": keep_i.map(func(k): return int(frames_rec[k].cycle)),
				"bone_names": range(rig.get_bone_count()).map(func(k): return rig.get_bone_name(k))})
			pf.close()
		L.check(FileAccess.file_exists(POSES), "pose file %s saved (%d working frames)" % [POSES, keep_i.size()])

	# ---- pictures
	var pics := {}
	if not no_pictures:
		pics = await _pictures(tree, compare, clip_poses, v5_inst, v5_rig, rows)

	var data := {"what": "measure_chop_arm 2026-10-29: real in-game chop, both arms, every skeleton update (process frame; modifiers run on process)",
		"definitions": {
			"torso_frame": "UpperChest rotation from its rest; at rest = rig frame (+Y up, +Z body front, +X body left)",
			"upper_arm_elevation_deg": "angle between upper arm (shoulder->elbow) and the torso's down axis: 0 hanging, 90 horizontal (T-pose rest), 180 straight up",
			"upper_arm_plane_deg": "plane of elevation in the torso's horizontal plane: 0 forward, 90 out to the side, 180 back",
			"upper_arm_twist_deg": "swing-twist decomposition of the bone's local rotation from rest (relative to the clavicle), twist about the bone's own axis",
			"upper_arm_from_rest_deg": "total angle of the upper arm's local rotation from rest (linear-blend loss grows with this)",
			"clavicle_elevation_deg": "Shoulder->UpperArm direction elevation in the torso frame, minus rest; + = lifted",
			"clavicle_protraction_deg": "same, forward component, minus rest; + = forward",
			"elbow_bend_deg": "angle between upper arm and forearm (rest 3.5)",
			"forearm_twist_deg": "LowerArm local rotation from rest, twist about its own axis (relative to the upper arm); no twist bone exists",
			"hand_twist_deg": "Hand local rotation from rest, twist about the hand's own axis (relative to the forearm)",
			"wrist_bend_deg": "Hand local rotation from rest, swing part (bend of the wrist away from rest)",
			"skin": "CPU linear-blend skinning of the real body mesh; ratios vs the modelled T-pose (1 = unchanged); area_p5 = 5th percentile triangle area ratio (pinch), dist_p5 = 5th percentile distance to the joint centre (shoulder/elbow) or forearm axis (wrist) (collapse)"},
		"phase_bounds": {"windup": [0, 0.21], "cock": [0.21, 0.25], "downswing": [0.25, 0.31], "impact_hold": [0.31, 0.40], "rebound": [0.40, 0.47], "recovery": [0.47, 1.0], "cycle_s": CYCLE},
		"chop_pose": str(contact_mod.get("chop_pose")), "extras": extras,
		"tree": str(tree.id), "skeleton_modifiers": mods, "game_body_mesh": setup.mesh, "game_body_vertices": setup.vertex_count, "game_body_bones": rig.get_bone_count(),
		"v5_body_vertices": v5_setup.vertex_count, "v5_body_bones": v5_rig.get_bone_count(), "v5_rest_rotation_diff_deg": rest_diff,
		"skin_regions": setup.regions.keys().map(func(k): return {k: [setup.regions[k].verts.size(), setup.regions[k].tris.size()]}),
		"idle_frame": idle_i, "steady_frames": work.size(), "summary": summary, "skin_summary": skin_sum,
		"worst": compare, "pictures": pics, "clip": {"name": CLIP, "rows": clip_rows}, "frames": rows}
	_finish(data)


func _view_dir(view: String) -> Vector3:
	var b := rig.global_basis.orthonormalized()
	var fwd := b.z; fwd.y = 0; fwd = fwd.normalized()
	var right := -b.x; right.y = 0; right = right.normalized()
	match view:
		"front34": return (fwd + right).normalized()
		"side": return right
		_: return (-fwd + right).normalized()


func _arm_box(s: Skeleton3D) -> AABB:
	var box := AABB()
	var first := true
	for nm: String in ["RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand", "LeftShoulder", "Neck", "UpperChest"]:
		var p := s.global_transform * s.get_bone_global_pose(s.find_bone(nm)).origin
		box = AABB(p, Vector3.ZERO) if first else box.expand(p)
		first = false
	return box.grow(0.07)


func _text_image(text: String, w: int, h: int) -> Image:
	var layer := CanvasLayer.new()
	layer.layer = 129
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.06)
	bg.position = Vector2.ZERO
	bg.size = Vector2(w, h)
	var t := Label.new()
	t.text = text
	t.add_theme_font_size_override("font_size", 20)
	t.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
	t.position = Vector2(8, 6)
	layer.add_child(bg)
	layer.add_child(t)
	root.add_child(layer)
	for i: int in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	layer.queue_free()
	img.convert(Image.FORMAT_RGBA8)
	return img.get_region(Rect2i(0, 0, mini(w, img.get_width()), mini(h, img.get_height())))


func _pictures(tree: Dictionary, compare: Array, clip_poses: Array, v5_inst: Node3D, v5_rig: Skeleton3D, rows: Array) -> Dictionary:
	var out := {"worst": [], "clip": [], "v5": [], "sheet": ""}
	paused = true
	sr.call("_set_depleted", tree, false)   # pictures only: show the standing tree again (the chop already finished)
	var visual: Node3D = player.get("visual")
	var animator: Node = player.get("animator")
	if animator: animator.set("active", false)
	for c: Node in rig.get_children():
		if c is SkeletonModifier3D:
			(c as SkeletonModifier3D).active = false
	var axe: Node3D = (gv.get("tools") as Dictionary).get("AXE")
	var socket: Node3D = gv.get("socket")
	var cap := Cap.new()
	cap.hide_hud(self)
	var cam := Camera3D.new()
	cam.name = "MeasureChopArmCamera"
	cam.fov = 40.0
	cam.near = 0.05
	cam.far = 200.0
	root.add_child(cam)
	cam.current = true
	var tiles: Array = []   # [row label, [img x3]]
	var tile := Vector2i(640, 360)
	for kind: String in ["worst", "clip", "v5"]:
		for wi: int in compare.size():
			var e: Dictionary = compare[wi]
			var fi := int(e.frame)
			rig.global_transform = xf_rec[fi]
			visual.visible = kind != "v5"
			v5_inst.visible = kind == "v5"
			if axe: axe.visible = kind == "worst"
			var subject_rig: Skeleton3D = rig
			var keep: Array = [player]
			var a: Dictionary
			if kind == "worst":
				apply_pose(rig, poses_rec[fi]); a = e.code_arms.Right
			elif kind == "clip":
				if int(e.clip_index) < 0: continue
				apply_pose(rig, clip_poses[int(e.clip_index)]); a = e.clip_arms.Right
			else:
				var rel := v5_inst.global_transform.affine_inverse() * v5_rig.global_transform
				v5_inst.global_transform = (xf_rec[fi] as Transform3D) * rel.affine_inverse()
				apply_pose(v5_rig, convert_pose(rig, poses_rec[fi], v5_rig)); a = e.code_arms_on_v5.Right
				subject_rig = v5_rig; keep = [v5_inst]
			for i: int in 3:
				await process_frame
			if kind == "worst" and socket:
				var want := rig.global_transform * rig.get_bone_global_pose(rig.find_bone("RightHand")).origin
				var err := socket.global_position.distance_to(want)
				L.check(err < 0.002, "re-posed frame f%d: the axe socket follows the recorded hand (%.4f m)" % [fi, err])
			var who: String = {"worst": "CODE pose, game body", "clip": "plain clip %s t=%.2fs, game body" % [CLIP, float(e.clip_t)], "v5": "CODE pose, approved v5 body"}[kind]
			var head := "W%d %s | f%d %s %.3f | %s | R elev %.0f plane %.0f UAtwist %.0f clav %+.0f elbow %.0f hinge-off %.0f FAtwist %.0f wrist %.0f" % [wi + 1, e.why,
				fi, e.phase_name, float(e.phase), who, a.upper_arm_elevation_deg, a.upper_arm_plane_deg, a.upper_arm_twist_deg, a.clavicle_elevation_deg,
				a.elbow_bend_deg, a.elbow_hinge_offset_deg, a.forearm_twist_deg, a.wrist_bend_deg]
			var imgs: Array = []
			for view: String in VIEWS:
				var box := _arm_box(subject_rig)
				var r := box.size.length() * 0.5
				Cap.frame(cam, box.get_center(), _view_dir(view), r / tan(deg_to_rad(cam.fov * 0.5)) * 0.85, 0.1)
				cap.clear_line(cam, box, keep)
				var label := "%s | %s | %s" % [view, who, cap.describe()]
				var path := "%s%s%s_%d_%s.png" % [EV, PIC, kind, wi + 1, view]
				var img := await cap.shot(self, path, label)
				cap.restore()
				L.check(FileAccess.file_exists(path), "%s saved" % path)
				(out[kind] as Array).append(path)
				var t := img.duplicate() as Image
				t.resize(tile.x, tile.y, Image.INTERPOLATE_LANCZOS)
				imgs.append(t)
			tiles.append([head, imgs])
	# sheet
	var strip_h := 32
	var sheet := Image.create_empty(tile.x * 3, tiles.size() * (tile.y + strip_h), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.05, 0.05, 0.05))
	for k: int in tiles.size():
		var y := k * (tile.y + strip_h)
		var strip := await _text_image(str(tiles[k][0]), tile.x * 3, strip_h)
		sheet.blit_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(0, y))
		for c: int in 3:
			var im: Image = tiles[k][1][c]
			im.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(im, Rect2i(Vector2i.ZERO, im.get_size()), Vector2i(c * tile.x, y + strip_h))
	var sp := EV + PIC + "sheet.png"
	Cap.save_png(sheet, sp)
	L.check(FileAccess.file_exists(sp), "sheet saved")
	out.sheet = sp
	cap.restore_hud()
	return out


func _finish(data: Dictionary) -> void:
	var fails: PackedStringArray = L.get("fails") if L else PackedStringArray(["no lib"])
	data["fails"] = Array(fails)
	data["passed"] = fails.is_empty()
	var fh := FileAccess.open(ProjectSettings.globalize_path(OUT), FileAccess.WRITE)
	if fh != null:
		fh.store_string(JSON.stringify(data, "\t"))
		fh.close()
	print("CHOPARM failed=", fails.size(), " ", fails)
	print("CHOPARM RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
