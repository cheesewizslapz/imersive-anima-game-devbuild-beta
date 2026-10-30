extends SceneTree
const Meas := preload("res://tests/measure_chop_arm.gd")
const Hold := preload("res://scripts/two_hand_axe_hold.gd")
var body: Node3D
var rig: Skeleton3D
var ap: AnimationPlayer
var axe: Node3D
var hold: Node3D

func _initialize() -> void:
	_run.call_deferred()

func point(bone: String) -> Vector3:
	return rig.global_transform * rig.get_bone_global_pose(rig.find_bone(bone)).origin

func _run() -> void:
	body = load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate()
	root.add_child(body)
	rig = body.find_children("*", "Skeleton3D", true, false)[0]
	ap = AnimationPlayer.new(); body.add_child(ap); ap.root_node = ap.get_path_to(body)
	var lib := AnimationLibrary.new()
	lib.add_animation("Chop_TwoHand", load("res://assets/characters/mannequin/chop_two_hand_mocap.res"))
	ap.add_animation_library("mocap", lib)
	axe = load("res://assets/adapted/woodland_gather_axe.glb").instantiate(); root.add_child(axe)
	hold = Hold.new(); root.add_child(hold); hold.rig = rig; hold.axe = axe; hold.actor_root = body
	var rest := Meas.globals(rig, Meas.rest_pose(rig))
	var samples: Array = []
	var collisions: Array = []
	var meshes := axe.find_children("*", "MeshInstance3D", true, false)
	for m: MeshInstance3D in meshes:
		print("AXEBOX ", m.name, " ", m.get_aabb(), " transform ", m.transform)
	var details: Array = []
	var separations: Array = []
	var failures: Array = []
	ap.play("mocap/Chop_TwoHand"); ap.pause()
	for f: int in 127:
		ap.seek(float(f) / 60.0, true)
		await process_frame
		if not hold.update_hold():
			failures.append(f); continue
		var model: Node3D = axe.get_node("GatherAxe_Woodland_ROOT")
		var blade: Vector3 = model.global_transform * Vector3(0.17, 0.74, 0.0)
		var hits: Array = []
		var capsules := {"head":[point("Neck"),point("Head"),0.12], "chest":[point("Spine"),point("Chest"),0.19], "left_upper_arm":[point("LeftUpperArm"),point("LeftLowerArm"),0.09], "right_upper_arm":[point("RightUpperArm"),point("RightLowerArm"),0.09]}
		for m: MeshInstance3D in meshes:
			var inv := m.global_transform.affine_inverse()
			for part: String in capsules:
				var c: Array = capsules[part]
				var box := m.get_aabb().grow(float(c[2]))
				var a: Vector3 = inv * (c[0] as Vector3); var b: Vector3 = inv * (c[1] as Vector3)
				if box.has_point(a) or box.has_point(b) or box.intersects_segment(a,b) != null:
					hits.append(str(m.name)+":"+part)
		if not hits.is_empty(): collisions.append(f)
		var axis: Vector3 = model.global_basis.y.normalized()
		var edge: Vector3 = model.global_basis.x.normalized()
		var shoulder := point("RightUpperArm")
		details.append({"frame":f,"hits":hits,"handle_angle_from_vertical_deg":rad_to_deg(acos(clampf(absf(axis.dot(Vector3.UP)),0,1))),"head_position":[blade.x,blade.y,blade.z],"right_shoulder":[shoulder.x,shoulder.y,shoulder.z],"blade_positive_x_axis":[edge.x,edge.y,edge.z]})
		var angles := Meas.arm_angles(rig, Meas.pack_pose(rig), rest)
		var hips := point("Hips")
		var s: float = hold.separation
		separations.append(s)
		samples.append({"frame":f,"source_frame":f+37,"time":float(f)/60.0,"blade":[blade.x,blade.y,blade.z],"separation":s,"hips":[hips.x,hips.y,hips.z],"left_elbow":angles.Left.elbow_bend_deg,"right_elbow":angles.Right.elbow_bend_deg,"left_wrist":angles.Left.wrist_bend_deg,"right_wrist":angles.Right.wrist_bend_deg})
	if samples.size() != 127:
		print("CHOPMEASURE RESULT FAIL: invalid hold frames ",failures)
		quit(1); return
	var fast := 73
	for f: int in range(74, 100):
		if float(samples[f].blade[1]) - float(samples[f-1].blade[1]) < float(samples[fast].blade[1]) - float(samples[fast-1].blade[1]): fast = f
	var impact := fast
	for f: int in range(fast + 1, 120):
		if float(samples[f].blade[1]) >= float(samples[f-1].blade[1]):
			impact = f-1; break
	var worst := 0.0
	for i: int in rig.get_bone_count():
		ap.seek(0.0, true); var a := rig.get_bone_pose_rotation(i)
		ap.seek(2.1, true); var b := rig.get_bone_pose_rotation(i)
		worst = maxf(worst, rad_to_deg(a.angle_to(b)))
	separations.sort()
	var bad_sep: Array = []
	var bad_angles := {"left_elbow":[],"right_elbow":[],"left_wrist":[],"right_wrist":[]}
	for row: Dictionary in samples:
		if row.separation > 0.35: bad_sep.append(row.frame)
		for key: String in bad_angles:
			if row[key] > 60.0: bad_angles[key].append(row.frame)
	var h0: Array = samples[0].hips
	var drift := 0.0
	for row: Dictionary in samples:
		drift = maxf(drift, Vector2(float(row.hips[0])-float(h0[0]),float(row.hips[2])-float(h0[2])).length())
	var result := {"loop_seconds":2.1,"source_frames":"37-163 inclusive","sample_rate":60,"blend_frames":"120-126","fast_down_frame":fast,"impact_frame":impact,"impact_seconds":float(impact)/60.0,"impact_blade_xyz":samples[impact].blade,"separation_min_m":separations[0],"separation_median_m":separations[63],"separation_max_m":separations[-1],"over_035_frames":bad_sep,"joint_over_60_frames":bad_angles,"horizontal_hips_drift_m":drift,"seam_bone_angle_deg":worst,"samples":samples,"collision_frames_conservative_aabb":collisions,"collision_details":details}
	var f := FileAccess.open("res://evidence/chop_mocap_measurements.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(result,"  ")); f.close()
	print("CHOPMEASURE ",JSON.stringify(result).substr(0,1500))
	print("CHOPMEASURE RESULT PASS")
	quit(0)
