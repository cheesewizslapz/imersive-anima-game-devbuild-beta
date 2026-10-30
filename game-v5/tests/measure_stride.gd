extends SceneTree
## Measurement (2026-10-29, Tyler: "walking is floating and too fast"). The v4.3 feel matched clip playback to real
## speed with rate = speed / stride, where stride is the ground speed the in-place clip implies. v4.3's record says
## walk 1.6, jog 4.2, sprint 7.0 m/s but nobody measured them. This plays each clip on the v5 mannequin and measures
## how fast the planted foot slides backward (= the ground speed the clip shows at playback 1.0).
## Prints STRIDE <clip> m/s and STRIDE RESULT PASS when every clip was measured.

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var visual: Node3D = load("res://assets/character/standin_body.glb").instantiate()
	root.add_child(visual)
	var rig: Skeleton3D = null
	for n: Node in visual.find_children("*", "Skeleton3D", true, false):
		rig = n
		break
	var anim := AnimationPlayer.new()
	visual.add_child(anim)
	anim.root_node = anim.get_path_to(visual)
	anim.add_animation_library("ual1", load("res://assets/character/ual1_lib.res").duplicate(true))
	var names: Array = []
	for a: StringName in anim.get_animation_list():
		var s := String(a)
		if s.contains("Walk") or s.contains("Jog") or s.contains("Sprint") or s.contains("Run") or s.contains("Jump") or s.contains("Idle"):
			names.append(s)
	print("STRIDE clips: ", names)
	var hips := rig.find_bone("Hips") if rig.find_bone("Hips") >= 0 else 0
	print("STRIDE hips bone: ", rig.get_bone_name(hips))
	var feet: Array[int] = []
	for i: int in rig.get_bone_count():
		var b := rig.get_bone_name(i).to_lower()
		if b.contains("foot") and not b.contains("toe") and not b.contains("ik"):
			feet.append(i)
	print("STRIDE feet bones: ", feet.map(func(i: int) -> String: return rig.get_bone_name(i)))
	var ok := not feet.is_empty()
	for clip: String in ["ual1/Walk", "ual1/Jog_Fwd", "ual1/Sprint", "ual1/Walk_Formal", "ual1/Jog_Fwd_Loop", "ual1/Sprint_Loop"]:
		if not anim.has_animation(clip):
			continue
		var len_: float = anim.get_animation(clip).length
		anim.play(clip)
		var steps := 240
		var dt := len_ / steps
		var speeds: Array[float] = []
		for f: int in feet:
			var ys: Array[float] = []
			var rel: Array[Vector3] = []
			var hip_travel := Vector3.ZERO
			var hip0 := Vector3.ZERO
			for k: int in steps + 1:
				anim.seek(k * dt, true)
				var p: Vector3 = rig.global_transform * rig.get_bone_global_pose(f).origin
				var h: Vector3 = rig.global_transform * rig.get_bone_global_pose(hips).origin
				if k == 0:
					hip0 = h
				hip_travel = h - hip0
				ys.append(p.y)
				rel.append(p - h)   # foot relative to the hips: works for in-place and root-moving clips
			var sorted_y := ys.duplicate()
			sorted_y.sort()
			var low: float = sorted_y[int(sorted_y.size() * 0.25)]   # stance = the lowest quarter of the foot's height
			for k: int in steps:
				# stance only: low AND sliding backward relative to the hips (the body faces +z); a low swing foot moves forward
				var d := rel[k + 1] - rel[k]
				if ys[k] <= low and ys[k + 1] <= low and d.z < 0.0:
					speeds.append(-d.z / dt)
			if f == feet[0]:
				print("STRIDE %s hips travel over the clip: %s" % [clip, str(hip_travel)])
		speeds.sort()
		var med := speeds[speeds.size() / 2] if not speeds.is_empty() else 0.0
		print("STRIDE %s length=%.2fs stance_samples=%d ground_speed=%.2f m/s" % [clip, len_, speeds.size(), med])
		if speeds.size() < 10:
			ok = false
	print("STRIDE RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
