extends SceneTree
## Chop-pose step 4 (2026-10-29) reference numbers, measurement only (changes nothing).
## 1. Plain UAL "TreeChopping" clip on the approved v5 body (mannequin_grey.glb): per sample, in the torso frame
##    (UpperChest rotation from rest; +X body left, +Y up, +Z front), right hand and right elbow offsets from the right
##    shoulder joint (UpperArm origin), left hand offset from the right hand, both hands' distance, left elbow offset
##    from the left shoulder joint. These are the clean reference the candidate code pose is built from.
## 2. Mirror check of the game body (standin_body.glb): is every Left* rest = S * Right* rest * S (S = flip of X)?
##    If yes, a right-hand pose mirrors onto the left hand exactly by q -> (x,-y,-z,w).
## 3. The working axe mesh: extent along the shaft (tool +Y), so we know where a second hand can go.
## Prints CHOPREF lines and CHOPREF RESULT PASS|FAIL. Run only through tests/run_suite.py.

const V5_PATH := "res://assets/characters/mannequin/mannequin_grey.glb"
const GAME_BODY := "res://assets/character/standin_body.glb"
const AXE := "res://assets/adapted/catalogue_axe_working.glb"
var fails: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	print("CHOPREF ", "ok   " if ok else "FAIL ", what)
	if not ok:
		fails.append(what)


func _v(p: Vector3) -> String:
	return "(%+.3f,%+.3f,%+.3f)" % [p.x, p.y, p.z]


func _run() -> void:
	# ---- 1. clip geometry
	var inst: Node3D = (load(V5_PATH) as PackedScene).instantiate()
	root.add_child(inst)
	var rig: Skeleton3D = inst.find_children("*", "Skeleton3D", true, false)[0]
	var aps := inst.find_children("*", "AnimationPlayer", true, false)
	_check(not aps.is_empty() and (aps[0] as AnimationPlayer).has_animation("TreeChopping"), "v5 body has TreeChopping")
	if aps.is_empty():
		_end()
		return
	var ap: AnimationPlayer = aps[0]
	var uc := rig.find_bone("UpperChest")
	var rest_uc := rig.get_bone_global_rest(uc).basis.orthonormalized()
	var anim := ap.get_animation("TreeChopping")
	ap.play("TreeChopping")
	var rows: Array = []
	var t := 0.0
	while t <= anim.length + 0.0001:
		ap.seek(t, true)
		var T := rig.get_bone_global_pose(uc).basis.orthonormalized() * rest_uc.inverse()
		var Ti := T.inverse()
		var g := func(n: String) -> Vector3: return rig.get_bone_global_pose(rig.find_bone(n)).origin
		var rs: Vector3 = g.call("RightUpperArm"); var re: Vector3 = g.call("RightLowerArm"); var rh: Vector3 = g.call("RightHand")
		var ls: Vector3 = g.call("LeftUpperArm"); var le: Vector3 = g.call("LeftLowerArm"); var lh: Vector3 = g.call("LeftHand")
		var row := {"t": t, "r_hand": Ti * (rh - rs), "r_elbow": Ti * (re - rs), "l_hand_from_r_hand": Ti * (lh - rh),
			"hands_m": rh.distance_to(lh), "l_elbow": Ti * (le - ls), "l_hand": Ti * (lh - ls)}
		rows.append(row)
		print("CHOPREF clip t=%.3f Rhand %s Relbow %s | Lhand-Rhand %s dist %.3f | Lelbow %s Lhand %s" % [t, _v(row.r_hand), _v(row.r_elbow),
			_v(row.l_hand_from_r_hand), row.hands_m, _v(row.l_elbow), _v(row.l_hand)])
		t += 1.0 / 30.0
	ap.stop()
	var a := rig.get_bone_rest(rig.find_bone("RightLowerArm")).origin.length()
	var b := rig.get_bone_rest(rig.find_bone("RightHand")).origin.length()
	print("CHOPREF v5 arm: upper %.3f m, fore %.3f m" % [a, b])
	# ---- 2. mirror check on the game body
	var gb: Node3D = (load(GAME_BODY) as PackedScene).instantiate()
	root.add_child(gb)
	var grig: Skeleton3D = gb.find_children("*", "Skeleton3D", true, false)[0]
	var S := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, 1))
	var worst_rot := 0.0; var worst_pos := 0.0; var worst_local := 0.0; var worst_name := ""; var n := 0
	grig.reset_bone_poses()
	for i: int in grig.get_bone_count():
		var nm := grig.get_bone_name(i)
		if not nm.begins_with("Left"):
			continue
		var j := grig.find_bone("Right" + nm.substr(4))
		if j < 0:
			continue
		n += 1
		var L := grig.get_bone_global_rest(i)
		var R := grig.get_bone_global_rest(j)
		var mb := S * R.basis.orthonormalized() * S
		var e := rad_to_deg(mb.get_rotation_quaternion().angle_to(L.basis.orthonormalized().get_rotation_quaternion()))
		var ep := (S * R.origin).distance_to(L.origin)
		var ql := grig.get_bone_rest(i).basis.get_rotation_quaternion()
		var qr := grig.get_bone_rest(j).basis.get_rotation_quaternion()
		var el := rad_to_deg(Quaternion(qr.x, -qr.y, -qr.z, qr.w).angle_to(ql))
		if e > worst_rot: worst_rot = e; worst_name = nm
		worst_pos = maxf(worst_pos, ep); worst_local = maxf(worst_local, el)
	print("CHOPREF game body mirror: %d Left/Right pairs, global rest rot err max %.3f deg (%s), pos err max %.4f m, local q mirror err max %.3f deg" % [n, worst_rot, worst_name, worst_pos, worst_local])
	_check(n > 20, "Left/Right bone pairs found")
	var ga := grig.get_bone_rest(grig.find_bone("RightLowerArm")).origin.length()
	var gbb := grig.get_bone_rest(grig.find_bone("RightHand")).origin.length()
	var la := grig.get_bone_rest(grig.find_bone("LeftLowerArm")).origin.length()
	var lb := grig.get_bone_rest(grig.find_bone("LeftHand")).origin.length()
	print("CHOPREF game arm: right upper %.3f fore %.3f | left upper %.3f fore %.3f | shoulders %s %s" % [ga, gbb, la, lb,
		_v(grig.get_bone_global_rest(grig.find_bone("RightUpperArm")).origin), _v(grig.get_bone_global_rest(grig.find_bone("LeftUpperArm")).origin)])
	# ---- 3. axe extent along the shaft
	var axe: Node3D = (load(AXE) as PackedScene).instantiate()
	root.add_child(axe)
	var ymin := 9.0; var ymax := -9.0; var rows_low: Array = []
	for m: Variant in axe.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var tr := Transform3D.IDENTITY; var nd: Node = mi
		while nd and nd != axe:
			if nd is Node3D: tr = (nd as Node3D).transform * tr
			nd = nd.get_parent()
		for s: int in mi.mesh.get_surface_count():
			for v: Vector3 in mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var p := tr * v
				ymin = minf(ymin, p.y); ymax = maxf(ymax, p.y)
				if absf(p.x) < 0.06: rows_low.append(p)
	var bins := {}
	for p: Vector3 in rows_low:
		var k := int(floor(p.y / 0.04))
		if not bins.has(k): bins[k] = [9.0, -9.0, 9.0, -9.0, 0]
		var bn: Array = bins[k]
		bn[0] = minf(bn[0], p.x); bn[1] = maxf(bn[1], p.x); bn[2] = minf(bn[2], p.z); bn[3] = maxf(bn[3], p.z); bn[4] += 1
	print("CHOPREF axe mesh along tool +Y: %.3f .. %.3f m" % [ymin, ymax])
	var ks := bins.keys(); ks.sort()
	for k: int in ks:
		var bn: Array = bins[k]
		print("CHOPREF axe y %.2f..%.2f: x %.3f..%.3f z %.3f..%.3f (%d verts, |x|<.06)" % [k * 0.04, k * 0.04 + 0.04, bn[0], bn[1], bn[2], bn[3], bn[4]])
	_end()


func _end() -> void:
	print("CHOPREF failed=", fails.size(), " ", fails)
	print("CHOPREF RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
