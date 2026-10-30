extends SceneTree
## Measurement (2026-10-29, Tyler: "figure out the mannequin's pose"): the REST pose of the game body and of
## mannequin_grey.glb. For each upper arm: the angle of the arm below horizontal (0 = T-pose, ~45 = A-pose, 90 = arms
## down), and the forearm bend. Prints REST lines and REST RESULT PASS.

func _initialize() -> void:
	_run.call_deferred()


func _rest_global(rig: Skeleton3D, b: int) -> Transform3D:
	var t := rig.get_bone_rest(b)
	var p := rig.get_bone_parent(b)
	while p >= 0:
		t = rig.get_bone_rest(p) * t
		p = rig.get_bone_parent(p)
	return t


func _report(label: String, rig: Skeleton3D) -> void:
	for side: String in ["Left", "Right"]:
		var names: Array = {"Left": ["LeftUpperArm", "upperarm_l"], "Right": ["RightUpperArm", "upperarm_r"]}[side]
		var lower: Array = {"Left": ["LeftLowerArm", "lowerarm_l"], "Right": ["RightLowerArm", "lowerarm_r"]}[side]
		var hand: Array = {"Left": ["LeftHand", "hand_l"], "Right": ["RightHand", "hand_r"]}[side]
		var u := -1
		var l := -1
		var h := -1
		for n: String in names:
			if u < 0: u = rig.find_bone(n)
		for n: String in lower:
			if l < 0: l = rig.find_bone(n)
		for n: String in hand:
			if h < 0: h = rig.find_bone(n)
		if u < 0 or l < 0 or h < 0:
			print("REST %s %s: bones not found" % [label, side])
			continue
		var pu := _rest_global(rig, u).origin
		var pl := _rest_global(rig, l).origin
		var ph := _rest_global(rig, h).origin
		var arm := pl - pu
		var below := rad_to_deg(asin(clampf(-arm.normalized().y, -1.0, 1.0)))
		var fore := ph - pl
		var bend := rad_to_deg(arm.angle_to(fore))
		print("REST %s %s upper arm %.1f deg below horizontal, elbow bend %.1f deg, arm dir %s" % [label, side, below, bend, str(arm.normalized())])


func _run() -> void:
	for f: Array in [["game body standin_body.glb", "res://assets/character/standin_body.glb"], ["mannequin_grey.glb", "res://assets/characters/mannequin/mannequin_grey.glb"]]:
		var s: Node = load(f[1]).instantiate()
		root.add_child(s)
		var rig: Skeleton3D = s.find_children("*", "Skeleton3D", true, false)[0]
		_report(f[0], rig)
		s.queue_free()
	print("REST RESULT PASS")
	quit(0)
