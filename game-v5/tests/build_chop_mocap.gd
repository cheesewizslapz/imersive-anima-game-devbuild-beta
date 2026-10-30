extends SceneTree
## First-stroke CMU retarget; source frames are 1-based. 60 Hz samples, last 6 blend to frame 37.
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var src: Node = load("res://assets/character/mocap/cmu_79_01.glb").instantiate()
	root.add_child(src)
	var players := src.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty():
		print("CHOPBUILD RESULT FAIL: source AnimationPlayer missing")
		quit(1); return
	var ap: AnimationPlayer = players[0]
	var names := ap.get_animation_list()
	print("CHOPBUILD source animations=", names)
	var original: Animation = ap.get_animation(names[0])
	var body: Node3D = load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate()
	root.add_child(body)
	var rig: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var path := String(body.get_path_to(rig))
	var out := Animation.new()
	out.resource_name = "Chop_TwoHand"
	out.length = 126.0 / 60.0
	out.loop_mode = Animation.LOOP_LINEAR
	var added := 0
	for i: int in original.get_track_count():
		var typ := original.track_get_type(i)
		var p := original.track_get_path(i)
		if p.get_subname_count() == 0 or not (typ == Animation.TYPE_ROTATION_3D or typ == Animation.TYPE_POSITION_3D):
			continue
		var bone := String(p.get_subname(0))
		if rig.find_bone(bone) < 0:
			continue
		var j := out.add_track(typ)
		out.track_set_path(j, NodePath(path + ":" + bone))
		var start := 36.0 / 60.0
		var initial: Variant = original.rotation_track_interpolate(i, start) if typ == Animation.TYPE_ROTATION_3D else original.position_track_interpolate(i, start)
		for frame: int in 127:
			var time := float(frame) / 60.0
			var val: Variant = original.rotation_track_interpolate(i, start + time) if typ == Animation.TYPE_ROTATION_3D else original.position_track_interpolate(i, start + time)
			if typ == Animation.TYPE_POSITION_3D and bone == "Hips":
				val.x = initial.x; val.z = initial.z
			if frame >= 120:
				var weight := float(frame - 120) / 6.0
				val = val.slerp(initial, weight) if typ == Animation.TYPE_ROTATION_3D else val.lerp(initial, weight)
			out.track_insert_key(j, time, val)
		added += 1
	var dst := "res://assets/characters/mannequin/chop_two_hand_mocap.res"
	var err := ResourceSaver.save(out, dst)
	print("CHOPBUILD tracks=", added, " source_length=", original.length, " output_length=", out.length, " save=", err, " rig_path=", path)
	if added < 10 or err != OK:
		print("CHOPBUILD RESULT FAIL: missing retarget tracks or save failed")
		quit(1); return
	print("CHOPBUILD RESULT PASS")
	quit(0)
