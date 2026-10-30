extends SceneTree
## Measurement (2026-10-29): on the game body in its Idle base pose, rotate a bone 0.5 rad about its local X, Y and Z
## and print how far the end point (foot / hand) moves forward (+z, the body's front), up (+y) and sideways (+x).
## Tells which local axis swings a limb forward/back on this rig. Prints AXES RESULT PASS.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var body: Node3D = load("res://assets/character/standin_body.glb").instantiate()
	root.add_child(body)
	var rig: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var ap := AnimationPlayer.new()
	body.add_child(ap)
	ap.root_node = ap.get_path_to(body)
	ap.add_animation_library("ual1", load("res://assets/character/ual1_lib.res").duplicate(true))
	ap.play("ual1/Idle")
	ap.seek(0.0, true)
	ap.pause()
	var cases := [["LeftUpperLeg", "LeftFoot"], ["LeftLowerLeg", "LeftFoot"], ["LeftUpperArm", "LeftHand"], ["LeftLowerArm", "LeftHand"],
		["RightUpperArm", "RightHand"], ["RightLowerArm", "RightHand"], ["Spine", "Head"]]
	for c: Array in cases:
		var b := rig.find_bone(c[0])
		var e := rig.find_bone(c[1])
		var base_q := rig.get_bone_pose_rotation(b)
		var p0 := rig.get_bone_global_pose(e).origin
		var out := []
		for ax: Array in [["X", Vector3.RIGHT], ["Y", Vector3.UP], ["Z", Vector3.BACK]]:
			rig.set_bone_pose_rotation(b, base_q * Quaternion(ax[1], 0.5))
			var p := rig.get_bone_global_pose(e).origin
			var d := (rig.global_transform.basis * (p - p0))
			out.append("%s: fwd %+.2f up %+.2f side %+.2f" % [ax[0], d.z, d.y, d.x])
			rig.set_bone_pose_rotation(b, base_q)
		print("AXES %s -> %s | %s" % [c[0], c[1], " | ".join(out)])
	print("AXES RESULT PASS")
	quit(0)
