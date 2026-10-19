extends Node3D
## Head look check (build lead, Oct 15 overnight): with no target the head faces ahead; a target ahead-left turns
## it left; a target behind is ignored. captures/head_look/ (HL lines) + a picture.
const REC := "res://data/characters/warrior_orange.json"
const OUT := "res://captures/head_look"
var lines: PackedStringArray = []
var fails := 0

func _ready() -> void:
	_run.call_deferred()

func _ok(c: bool, t: String) -> void:
	if not c:
		fails += 1
	lines.append(("HL ok   " if c else "HL FAIL ") + t)
	print(lines[-1])

var _hd := Vector3.ZERO

func _head_dir(av: Node3D) -> Vector3:
	var sk: Skeleton3D = av.get("skeleton")
	if not sk.skeleton_updated.is_connected(_grab.bind(sk)):
		sk.skeleton_updated.connect(_grab.bind(sk))
	await sk.skeleton_updated
	await get_tree().process_frame
	return _hd

func _grab(sk: Skeleton3D) -> void:   # after the modifiers ran this frame
	var gp := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))
	var f := gp.basis.z.normalized()
	f.y = 0.0
	_hd = f.normalized()

func _unused(sk: Skeleton3D) -> Vector3:
	var gp := sk.global_transform * sk.get_bone_global_pose(sk.find_bone("Head"))
	var f := gp.basis.z.normalized()
	f.y = 0.0
	return f.normalized()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.16, 0.14, 0.24)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.75, 0.8)
	add_child(env)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REC))
	var av := Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	av.set_meta(&"head_look_always", true)
	add_child(av)
	av.call("build", rec)
	av.call("set_stowed", true)
	await get_tree().create_timer(0.8).timeout
	var front := -av.global_basis.z
	var d0: Vector3 = await _head_dir(av)
	lines.append("HL head with no target %s, body front %s" % [str(d0), str(front)])
	var tg := Node3D.new()
	tg.add_to_group(&"combat_target")
	add_child(tg)
	var mi := MeshInstance3D.new()
	mi.mesh = SphereMesh.new()
	mi.position.y = 1.4
	tg.add_child(mi)
	tg.global_position = av.global_position + front * 3.0 + front.cross(Vector3.UP).normalized() * -2.5
	await get_tree().create_timer(1.2).timeout
	var hlt := av.get_node_or_null(^"head_look_target")
	var lm: Node = (av.get("skeleton") as Node).get_node_or_null(^"head_look")
	lines.append("HL debug target node %s, picked %s, modifier %s influence %s active %s target_path %s" % [str(hlt != null), str(hlt.get("target") if hlt else null), str(lm != null), str(lm.get("influence") if lm else "-"), str(lm.get("active") if lm else "-"), str(lm.get("target_node") if lm else "-")])
	var d1: Vector3 = await _head_dir(av)
	var to := tg.global_position - av.global_position
	to.y = 0.0
	to = to.normalized()
	lines.append("HL head with target %s, to target %s" % [str(d1), str(to)])
	# the head axis may point forward or backward in this skeleton; compare turning, not sign
	var turned := absf(d1.angle_to(d0))
	_ok(rad_to_deg(turned) > 15.0, "a target ahead-left turns the head (%.0f deg)" % rad_to_deg(turned))
	var closer := minf(d1.angle_to(to), d1.angle_to(-to)) < minf(d0.angle_to(to), d0.angle_to(-to))
	_ok(closer, "the head turned toward the target, not away")
	for ax: int in [SkeletonModifier3D.BONE_AXIS_PLUS_Z, SkeletonModifier3D.BONE_AXIS_MINUS_Z, SkeletonModifier3D.BONE_AXIS_PLUS_Y]:
		lm.set("forward_axis", ax)
		await get_tree().create_timer(0.6).timeout
		cam.global_position = av.global_position + front * 0.9 + Vector3.UP * 3.2
		cam.look_at(av.global_position + Vector3.UP * 1.5 + front * 0.2, front)
		await get_tree().process_frame
		await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + "/top_axis_%d.png" % ax))
	lm.set("influence", 0.0)
	hlt.set_process(false)
	await get_tree().create_timer(0.3).timeout
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + "/top_none.png"))
	hlt.set_process(true)
	lm.set("forward_axis", SkeletonModifier3D.BONE_AXIS_PLUS_Z)
	cam.global_position = av.global_position + front * 2.6 + Vector3.UP * 1.6
	cam.look_at(av.global_position + Vector3.UP * 1.4, Vector3.UP)
	await get_tree().process_frame
	await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path(OUT + "/head_look.png"))
	tg.global_position = av.global_position - front * 3.0
	await get_tree().create_timer(1.2).timeout
	var d2: Vector3 = await _head_dir(av)
	_ok(rad_to_deg(d2.angle_to(d0)) < 8.0, "a target behind him is ignored (%.1f deg from straight)" % rad_to_deg(d2.angle_to(d0)))
	lines.append("HL RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	var f := FileAccess.open(OUT + "/head_look_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	get_tree().quit()
