extends Node3D
## Preview harness (Claude, Oct 11, 2026): renders a model or scene in the real anime look, saves PNGs, quits.
## Run (see tools/preview.sh):  godot --path <proj> res://preview/preview.tscn -- --target res://x.glb --out /abs/prefix
##   --views front,three_quarter,side,back,top,low   (default three_quarter)
##   --ground 0|1 (default 1)   --night 0|1   --anim <name or "first">   --dist <multiplier, default 1.0>
##   --center x,y,z and --radius r  (frame a fixed region instead of the whole model)   --time <seconds to wait>

const DIRS := {
	"front": Vector3(0, 0.25, 1), "three_quarter": Vector3(0.75, 0.45, 0.85), "side": Vector3(1, 0.2, 0),
	"back": Vector3(0, 0.3, -1), "top": Vector3(0.001, 1, 0.001), "low": Vector3(0.6, 0.08, 0.8),
	"left": Vector3(-1, 0.25, 0.2), "inside": Vector3(0.2, 0.15, 1),
}


func _ready() -> void:
	var args := _args()
	var out: String = args.get("out", "/tmp/preview")
	var target: String = args.get("target", "")
	if target == "":
		push_error("PREVIEW no --target given")
		get_tree().quit(1)
		return
	var res := load(target)
	var inst: Node
	if res is PackedScene:
		inst = (res as PackedScene).instantiate()
	else:
		push_error("PREVIEW could not load " + target)
		get_tree().quit(1)
		return
	add_child(inst)
	if args.get("night", "0") == "1":
		$ShaderGlobals.night_override = 1.0
		$Sun.light_energy = 0.3
		$Sun.light_color = Color(0.55, 0.62, 0.95)
		var env: Environment = $WorldEnvironment.environment
		env.ambient_light_color = Color(0.22, 0.24, 0.42)
		env.background_energy_multiplier = 0.25
	var anim: String = args.get("anim", "first")
	for ap: Node in _all(inst):
		if ap is AnimationPlayer and anim != "none":
			var list := (ap as AnimationPlayer).get_animation_list()
			if list.size() > 0:
				(ap as AnimationPlayer).play(list[0] if anim == "first" or not list.has(anim) else anim)
	await _frames(3)
	var box := _aabb(inst)
	var center := box.get_center()
	var radius := box.size.length() * 0.5
	if args.has("center"):
		var c: PackedStringArray = str(args["center"]).split(",")
		center = Vector3(float(c[0]), float(c[1]), float(c[2]))
	if args.has("radius"):
		radius = float(args["radius"])
	var ground: MeshInstance3D = $Ground
	ground.visible = args.get("ground", "1") == "1"
	var gm: ShaderMaterial = (load("res://look/anima_toon/toon_default.tres") as ShaderMaterial).duplicate()
	gm.next_pass = null
	gm.set_shader_parameter("albedo", Color(0.55, 0.62, 0.52))
	ground.material_override = gm
	ground.position.y = box.position.y - 0.002
	var cam: Camera3D = $Camera
	var dist := radius / sin(deg_to_rad(cam.fov * 0.5)) * float(args.get("dist", "1.0")) * 1.05
	cam.far = maxf(dist * 4.0, 200.0)
	await get_tree().create_timer(float(args.get("time", "0.6"))).timeout
	print("PREVIEW size ", box.size, " tris ", _tris(inst))
	for view: String in str(args.get("views", "three_quarter")).split(","):
		var d: Vector3 = DIRS.get(view, DIRS["three_quarter"])
		cam.look_at_from_position(center + d.normalized() * dist, center, Vector3.UP if absf(d.normalized().y) < 0.99 else Vector3.FORWARD)
		await _frames(4)
		await RenderingServer.frame_post_draw
		var path := "%s_%s.png" % [out, view]
		get_viewport().get_texture().get_image().save_png(path)
		print("PREVIEW saved ", path)
	get_tree().quit()


func _args() -> Dictionary:
	var a := {}
	var raw := OS.get_cmdline_user_args()
	var i := 0
	while i < raw.size():
		if raw[i].begins_with("--") and i + 1 < raw.size():
			a[raw[i].substr(2)] = raw[i + 1]
			i += 2
		else:
			i += 1
	return a


func _frames(n: int) -> void:
	for i in n:
		await get_tree().process_frame


func _all(n: Node) -> Array:
	var out: Array = [n]
	for c: Node in n.get_children():
		out.append_array(_all(c))
	return out


func _aabb(n: Node) -> AABB:
	var box := AABB()
	var first := true
	for v: Node in _all(n):
		if v is VisualInstance3D and (v as Node3D).is_visible_in_tree():
			var b: AABB = (v as VisualInstance3D).global_transform * (v as VisualInstance3D).get_aabb()
			box = b if first else box.merge(b)
			first = false
	return box if not first else AABB(Vector3(-1, 0, -1), Vector3(2, 2, 2))


func _tris(n: Node) -> int:
	var t := 0
	for v: Node in _all(n):
		if v is MeshInstance3D and (v as MeshInstance3D).mesh:
			var m := (v as MeshInstance3D).mesh
			for s in m.get_surface_count():
				var arr := m.surface_get_arrays(s)
				var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				t += idx.size() / 3 if idx.size() > 0 else (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3
	return t
