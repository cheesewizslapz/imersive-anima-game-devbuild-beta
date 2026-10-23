extends Node3D
## World Tree v4 TEST scene. Builds everything at run time from the GLBs. Not placed in the world.
## Fly: WASD, Q/E down/up, Shift = fast, mouse look (click to capture), Esc releases the mouse.
## Keys: 1..6 jump to viewpoints, G toggle glow, F toggle fog, T toggle island drift.
## Run with user arg --shots to save screenshots of every viewpoint into res://captures/ and quit.

const DIR := "res://assets/world_tree_v4/"
const GLASS := [
	"res://materials/void_glass.tres",
	"res://materials/void_glass_violet.tres",
	"res://materials/void_glass_teal.tres",
]

var cam: Camera3D
var env: Environment
var sun: DirectionalLight3D
var drift: Array = []
var island_nodes := {}
var views: Array = []
var drift_on := true
var yaw := 0.0
var pitch := 0.0
var fly_speed := 600.0
var shots_mode := false
var shot_i := 0
var t_total := 0.0

# viewpoints in Godot axes (Y up). The tree entrance faces +Z.
const VIEWS := [
	["base", Vector3(0, 70, 1500), Vector3(0, 380, 0)],
	["mid", Vector3(0, 1800, 4600), Vector3(0, 1800, 0)],
	["far", Vector3(0, 2200, 12000), Vector3(0, 2400, 0)],
	["sky", Vector3(0, 5200, 2600), Vector3(0, 4200, 0)],
	["south_islands", Vector3(-1500, 3300, 6200), Vector3(0, 4300, 11800)],
	["crown", Vector3(0, 3900, 2200), Vector3(0, 4400, -400)],
	["bark_close", Vector3(0, 700, 420), Vector3(0, 700, 0)],
	["bark_mid2", Vector3(0, 1100, 800), Vector3(0, 1100, 0)],
]

func _flag(n: String) -> bool:
	return FileAccess.file_exists(ProjectSettings.globalize_path("res://captures/" + n))

func _log(m: String) -> void:
	var f := FileAccess.open(ProjectSettings.globalize_path("res://captures/wt_log.txt"), FileAccess.READ_WRITE if FileAccess.file_exists("res://captures/wt_log.txt") else FileAccess.WRITE)
	f.seek_end()
	f.store_line("%.1f %s" % [Time.get_ticks_msec() / 1000.0, m])
	f.close()

func _ready() -> void:
	var f0 := FileAccess.open(ProjectSettings.globalize_path("res://captures/wt_log.txt"), FileAccess.WRITE)
	f0.store_line("start")
	f0.close()
	views = VIEWS.duplicate()
	shots_mode = OS.get_cmdline_user_args().has("--shots") or _flag("_wt_shots.flag")
	_make_env(); _log("env")
	_load_tree(); _log("tree")
	_load_islands(); _log("islands")
	_make_ground(); _log("ground")
	_make_cam(); _log("cam")
	_goto(0)
	if shots_mode:
		_run_shots()

func _make_env() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.16, 0.30, 0.62)
	psm.sky_horizon_color = Color(0.62, 0.74, 0.92)
	psm.ground_horizon_color = Color(0.45, 0.55, 0.62)
	psm.ground_bottom_color = Color(0.12, 0.16, 0.2)
	sky.sky_material = psm
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.0
	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.12
	env.glow_hdr_threshold = 0.85
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_SCREEN
	env.ssao_enabled = true
	env.ssao_radius = 14.0
	env.ssao_intensity = 2.2
	env.ssao_power = 1.6
	env.ssao_detail = 0.6
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.72, 0.9)
	env.fog_density = 0.000018
	env.fog_sky_affect = 0.25
	env.fog_aerial_perspective = 0.35
	env.adjustment_enabled = true
	env.adjustment_saturation = 0.95
	env.adjustment_contrast = 1.05
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -35, 0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.shadow_enabled = not _flag("_wt_noshadow.flag")
	sun.directional_shadow_max_distance = 4000.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	add_child(sun)

func _make_ground() -> void:
	# stand-in terrain: a big dark-green disc with a faint noise so scale reads. The real land comes from the game map later.
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60000, 60000)
	mi.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.16, 0.24, 0.12)
	m.roughness = 1.0
	var nz := FastNoiseLite.new()
	nz.frequency = 0.0008
	var tx := NoiseTexture2D.new()
	tx.noise = nz
	tx.seamless = true
	tx.width = 1024
	tx.height = 1024
	m.albedo_texture = tx
	m.uv1_scale = Vector3(40, 40, 1)
	mi.material_override = m
	mi.position = Vector3(0, -2, 0)
	add_child(mi)

func _make_cam() -> void:
	cam = Camera3D.new()
	cam.near = 1.0
	cam.far = 60000.0
	cam.fov = 70.0
	add_child(cam)
	cam.current = true

func _load_scene(path: String) -> Node:
	var ps: Variant = load(path)
	if ps == null:
		push_error("missing " + path)
		return null
	return ps.instantiate()

func _load_tree() -> void:
	var n := _load_scene(DIR + "world_tree_v4.glb")
	if n == null: return
	n.name = "WorldTree"
	add_child(n)
	_restyle(n)

func _load_islands() -> void:
	var f := "world_tree_v4_islands_base_lod1.glb"
	if OS.get_cmdline_user_args().has("--full") or _flag("_wt_full.flag"):
		f = "world_tree_v4_islands_base.glb"
	var n := _load_scene(DIR + f)
	if n == null: return
	n.name = "Islands"
	add_child(n)
	_restyle(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for c in n.get_children():
		# the importer may nest the island nodes one level down
		pass
	_collect_islands(n, rng)
	_log("island nodes " + str(island_nodes.size()))
	var best_n: Node3D = null
	var best_r := 420.0
	for k: Variant in island_nodes.keys():
		var nd: Node3D = island_nodes[k]
		_log("island " + str(k) + " at " + str(nd.global_position))
		if k == "ISLAND_03": best_n = nd
	if best_n != null:
		var c := best_n.global_position
		views.append(["island_top", c + Vector3(best_r * 0.35, best_r * 0.55, best_r * 0.75), c + Vector3(0, best_r * 0.12, 0)])
		views.append(["island_under", c + Vector3(best_r * 0.3, -best_r * 0.35, best_r * 0.7), c + Vector3(0, -best_r * 0.2, 0)])
	if not _flag("_wt_noflora.flag"):
		var fl: Variant = preload("res://scripts/tests/wt_flora.gd").new()
		var jf := "island_flora_instances_lod1.json"
		if f == "world_tree_v4_islands_base.glb": jf = "island_flora_instances.json"
		_log("flora " + str(fl.build(island_nodes, DIR + jf)))

func _collect_islands(n: Node, rng: RandomNumberGenerator) -> void:
	for c in n.get_children():
		if c is Node3D and String(c.name).begins_with("ISLAND"):
			island_nodes[String(c.name).replace("_base", "")] = c
			drift.append({"n": c, "p": (c as Node3D).position, "ph": rng.randf() * TAU, "amp": rng.randf_range(2.0, 5.0), "sp": rng.randf_range(0.05, 0.12)})
		else:
			_collect_islands(c, rng)

# ---- materials -------------------------------------------------------------
func _emissive(col: Color, energy: float, dark := 0.1) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col * dark
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	m.roughness = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _water() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(0.7, 0.9, 1.0, 0.28)
	m.roughness = 0.05
	m.metallic_specular = 0.9
	m.emission_enabled = true
	m.emission = Color(0.5, 0.8, 1.0)
	m.emission_energy_multiplier = 0.25
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _restyle(root: Node) -> void:
	var cache := {}
	for mi: Variant in _meshes(root):
		var m: Mesh = mi.mesh
		if m == null: continue
		for s in m.get_surface_count():
			var mat: Material = mi.get_active_material(s)
			var nm := ""
			if mat != null: nm = String(mat.resource_name)
			var rep: Material = null
			match nm:
				"M_Anima": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.25, 0.95, 0.85), 3.2))
				"M_AnimaViolet": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.62, 0.38, 1.0), 2.8))
				"M_Bloom": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(1.0, 0.4, 0.85), 2.6, 0.2))
				"M_VineIndigo": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.25, 0.2, 0.9), 1.4, 0.15))
				"M_VineViolet": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.5, 0.3, 0.95), 1.6, 0.15))
				"M_VineTeal": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.2, 0.85, 0.8), 1.8, 0.15))
				"M_Water": rep = _cached(cache, nm, func() -> Material: return _water())
				"M_VoidGlass":
					var gi := int(abs(hash(String(mi.get_path())))) % GLASS.size()
					if ResourceLoader.exists(GLASS[gi]) and not _flag("_wt_noglass.flag"):
						rep = load(GLASS[gi])
					else:
						rep = _emissive(Color(0.3, 0.2, 0.8), 1.2, 0.05)
				_:
					if mat is BaseMaterial3D:
						var b: BaseMaterial3D = (mat as BaseMaterial3D).duplicate()
						b.roughness = 1.0
						if nm == "M_Moss": b.albedo_color = Color(0.5, 0.62, 0.46)
						elif nm == "M_Leaf" or nm == "M_LeafLight" or nm == "M_LeafLime" or nm == "M_LeafTeal": b.albedo_color = Color(0.72, 0.85, 0.68)
						elif nm == "M_Rock" or nm == "M_RockDark": b.albedo_color = Color(0.85, 0.85, 0.9)
						b.metallic_specular = 0.12
						b.cull_mode = BaseMaterial3D.CULL_DISABLED
						if b.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
							b.alpha_scissor_threshold = 0.5
						rep = _cached(cache, String(mat.resource_path) + nm + str(mat.get_instance_id()), func() -> Material: return b)
			if rep != null:
				mi.set_surface_override_material(s, rep)

func _cached(cache: Dictionary, key: String, mk: Callable) -> Material:
	if not cache.has(key):
		cache[key] = mk.call()
	return cache[key]

func _first_mi(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D: return n
	for c in n.get_children():
		var r := _first_mi(c)
		if r != null: return r
	return null

func _meshes(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D: out.append(n)
	for c in n.get_children():
		out.append_array(_meshes(c))
	return out

# ---- camera / input --------------------------------------------------------
func _goto(i: int) -> void:
	var v: Variant = views[i]
	cam.global_position = v[1]
	cam.look_at(v[2], Vector3.UP)
	yaw = cam.rotation.y
	pitch = cam.rotation.x

func _process(dt: float) -> void:
	t_total += dt
	if drift_on:
		for d: Variant in drift:
			var n: Node3D = d["n"]
			var t: float = t_total * d["sp"] + d["ph"]
			n.position = d["p"] + Vector3(sin(t) * d["amp"], sin(t * 1.3 + 1.0) * d["amp"] * 0.7, cos(t * 0.8) * d["amp"])
	RenderingServer.global_shader_parameter_set("anima_time", t_total)
	RenderingServer.global_shader_parameter_set("night_amount", 0.0)
	if shots_mode: return
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir -= cam.global_transform.basis.z
	if Input.is_key_pressed(KEY_S): dir += cam.global_transform.basis.z
	if Input.is_key_pressed(KEY_A): dir -= cam.global_transform.basis.x
	if Input.is_key_pressed(KEY_D): dir += cam.global_transform.basis.x
	if Input.is_key_pressed(KEY_E): dir += Vector3.UP
	if Input.is_key_pressed(KEY_Q): dir -= Vector3.UP
	var sp := fly_speed * (4.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0)
	cam.global_position += dir * sp * dt

func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= e.relative.x * 0.003
		pitch = clamp(pitch - e.relative.y * 0.003, -1.5, 1.5)
		cam.rotation = Vector3(pitch, yaw, 0)
	elif e is InputEventKey and e.pressed:
		match e.keycode:
			KEY_ESCAPE: Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_1: _goto(0)
			KEY_2: _goto(1)
			KEY_3: _goto(2)
			KEY_4: _goto(3)
			KEY_5: _goto(4)
			KEY_6: _goto(5)
			KEY_G: env.glow_enabled = not env.glow_enabled
			KEY_F: env.fog_enabled = not env.fog_enabled
			KEY_T: drift_on = not drift_on

func _run_shots() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures"))
	_log("shots start")
	for i in views.size():
		_goto(i)
		for k in 8:
			await get_tree().process_frame
			_log("frame " + str(k))
		await get_tree().create_timer(0.6).timeout
		var img := get_viewport().get_texture().get_image()
		img.save_png(ProjectSettings.globalize_path("res://captures/wt_" + views[i][0] + ".png"))
		_log("shot " + views[i][0] + " fps=" + str(Engine.get_frames_per_second()))
	get_tree().quit()
