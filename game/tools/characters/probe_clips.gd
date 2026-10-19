extends SceneTree
## Clip probe (avatar helper, Oct 11, 2026): prints each UAL clip's length, loop mode and how far the hips travel
## (in-place clips stay near zero; clips that move the body show it), plus the stand-in's hand frames.
##   godot --headless --path <proj> --script res://tools/characters/probe_clips.gd [-- Roll Sword_Dash ...]

const LIBS: Array[String] = ["res://assets/characters/ual/ual1_lib.res", "res://assets/characters/ual/ual2_lib.res"]


func _initialize() -> void:
	var only := OS.get_cmdline_user_args()
	for lp: String in LIBS:
		var lib: AnimationLibrary = load(lp)
		if lib == null:
			continue
		for an: StringName in lib.get_animation_list():
			if not only.is_empty() and not only.has(str(an)):
				continue
			var a := lib.get_animation(an)
			var t := a.find_track(NodePath("%GeneralSkeleton:Hips"), Animation.TYPE_POSITION_3D)
			var travel := Vector3.ZERO
			var lo := 1e9
			if t >= 0:
				var p0: Vector3 = a.position_track_interpolate(t, 0.0)
				var p1: Vector3 = a.position_track_interpolate(t, a.length)
				travel = p1 - p0
				var s := 0.0
				while s <= a.length:
					lo = minf(lo, (a.position_track_interpolate(t, s) as Vector3).y)
					s += 0.05
			print("PROBE %s/%s len %.2f loop %d hips travel %s lowest hips %.2f" % [lp.get_file().get_basename(), an, a.length, a.loop_mode, str(travel.snapped(Vector3.ONE * 0.01)), lo])
	var ps: PackedScene = load("res://assets/characters/standin/standin_body.glb")
	var inst := ps.instantiate()
	var sk := inst.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	for b: String in ["RightHand", "LeftHand", "RightIndexProximal", "RightLittleProximal", "RightMiddleProximal", "Head", "Hips", "RightFoot"]:
		var i := sk.find_bone(b)
		if i >= 0:
			var g := sk.get_bone_global_rest(i)
			print("PROBE bone %s at %s basis x %s y %s z %s" % [b, str(g.origin.snapped(Vector3.ONE * 0.001)), str(g.basis.x.snapped(Vector3.ONE * 0.01)), str(g.basis.y.snapped(Vector3.ONE * 0.01)), str(g.basis.z.snapped(Vector3.ONE * 0.01))])
	var names := PackedStringArray()
	for m: Dictionary in ClassDB.class_get_method_list("SpringBoneSimulator3D", true):
		names.append(str(m["name"]))
	print("PROBE SpringBoneSimulator3D: ", ", ".join(names))
	inst.free()
	quit(0)
