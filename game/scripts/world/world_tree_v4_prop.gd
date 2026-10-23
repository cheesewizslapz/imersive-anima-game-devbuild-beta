extends Node3D
## World Tree v4 as a world prop. Place it with a layout entry whose model is res://scenes/props/world_tree_v4_prop.tscn.
## Builds the tree, 31 floating islands, flora and landing collision at run time from res://assets/world_tree_v4/.
## Set meta "no_islands" or "no_flora" on the node before _ready to switch parts off. Drift only moves the islands, not the tree.

const DIR := "res://assets/world_tree_v4/"
const ISLAND_EXPORT_ELEVATION := 322.72
const WalkingCollision := preload("res://scripts/world/world_tree_collision.gd")
const IslandBlendShader := preload("res://shaders/world_tree/island_rock_moss.gdshader")
const WtFlora := preload("res://scripts/tests/wt_flora.gd")
@export var walking_collision_enabled := true
const GLASS := [
	"res://materials/void_glass.tres",
	"res://materials/void_glass_violet.tres",
	"res://materials/void_glass_teal.tres",
]
var drift: Array = []
var island_nodes := {}
## Gameplay islands and their waterfalls stay fixed so landing and building can be reliable.
var drift_on := false
var t_total := 0.0

func _flag(_n: String) -> bool:
	return false

func _ready() -> void:
	var n := _load_scene(DIR + "world_tree_v4.glb")
	if n != null:
		n.name = "WorldTree"
		add_child(n)
		_restyle(n)
		if not has_meta("no_flora"):
			_build_tree_canopy(n)
		_finish_grounded_tree.call_deferred(n)
	if has_meta("no_islands"):
		return
	var isl := _load_scene(DIR + "world_tree_v4_islands_base_lod1.glb")
	if isl == null:
		return
	isl.name = "Islands"
	add_child(isl)
	# The exported waterfall endpoints use this map elevation. Grounding the
	# trunk must not move the islands or their receiving pools vertically.
	_anchor_island_elevation.call_deferred(isl)
	_restyle(isl)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	_collect_islands(isl, rng)
	_build_island_collision()
	if not has_meta("no_flora"):
		var fl := WtFlora.new()
		fl.build(island_nodes, DIR + "island_flora_instances_lod1.json")
	_build_anima_contacts.call_deferred()

func _build_tree_canopy(tree: Node3D) -> void:
	var path := DIR + "tree_canopy_instances_lod1.json"
	if not FileAccess.file_exists(path): return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not data is Dictionary: return
	var chunks := {}
	for key: String in (data as Dictionary):
		var host := Node3D.new()
		host.name = key
		tree.add_child(host)
		chunks[key] = host
	WtFlora.new().build(chunks, path)

func _build_anima_contacts() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(DIR + "waterfalls_lod1.json"))
	if not data is Array: return
	var islands := get_node("Islands") as Node3D
	for fall: Dictionary in (data as Array):
		var pool: Array = fall["pool"]
		var p := Vector3(float(pool[0]), float(fall["terrain_y"]) - ISLAND_EXPORT_ELEVATION, -float(pool[1]))
		preload("res://scripts/world/anima_contact.gd").make(self, islands.to_global(p))

func _anchor_island_elevation(islands: Node3D) -> void:
	# Layout placement assigns the prop transform after add_child triggers _ready.
	islands.position.y = ISLAND_EXPORT_ELEVATION - global_position.y

func _finish_grounded_tree(tree: Node3D) -> void:
	# Layout transforms are available now. Fit only the outer low root sections;
	# the chamber and upper limbs keep their exported shape.
	var terrain_data: Object
	var scene := get_tree().current_scene
	if scene:
		for terrain in scene.find_children("*", "Terrain3D", true, false):
			terrain_data = terrain.get("data")
			break
	if terrain_data:
		for node in tree.find_children("*", "MeshInstance3D", true, false):
			if str(node.name) not in ["WT4_Roots", "WT4_Glow", "WT4_Cables", "WT4_VoidGlass"]: continue
			var roots := node as MeshInstance3D
			var source := roots.mesh
			var fitted := ArrayMesh.new()
			for surface in source.get_surface_count():
				var arrays := source.surface_get_arrays(surface)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				for i in vertices.size():
					var world := roots.to_global(vertices[i])
					var height := world.y - global_position.y
					var radius := Vector2(world.x - global_position.x, world.z - global_position.z).length()
					var weight := (1.0 - smoothstep(60.0, 180.0, height)) * smoothstep(300.0, 450.0, radius)
					if weight < 0.001: continue
					var ground := float(terrain_data.call("get_height", world))
					if not is_finite(ground): continue
					world.y += clampf(ground - global_position.y, -180.0, 180.0) * weight
					vertices[i] = roots.to_local(world)
				arrays[Mesh.ARRAY_VERTEX] = vertices
				fitted.add_surface_from_arrays(source.surface_get_primitive_type(surface), arrays)
				fitted.surface_set_material(surface, source.surface_get_material(surface))
			roots.mesh = fitted
	if walking_collision_enabled:
		WalkingCollision.build(tree)

func _load_scene(path: String) -> Node:
	var ps := load(path) as PackedScene
	if ps == null:
		push_error("missing " + path)
		return null
	return ps.instantiate()

func _process(dt: float) -> void:
	t_total += dt
	if drift_on:
		for d: Dictionary in drift:
			var n: Node3D = d["n"]
			var t: float = t_total * d["sp"] + d["ph"]
			n.position = d["p"] + Vector3(sin(t) * d["amp"], sin(t * 1.3 + 1.0) * d["amp"] * 0.7, cos(t * 0.8) * d["amp"])

func _collect_islands(n: Node, rng: RandomNumberGenerator) -> void:
	for c in n.get_children():
		if c is Node3D and String(c.name).begins_with("ISLAND"):
			island_nodes[String(c.name).replace("_base", "")] = c
			drift.append({"n": c, "p": (c as Node3D).position, "ph": rng.randf() * TAU, "amp": rng.randf_range(2.0, 5.0), "sp": rng.randf_range(0.05, 0.12)})
		else:
			_collect_islands(c, rng)

func _build_island_collision() -> void:
	for id: String in island_nodes:
		var island := island_nodes[id] as Node3D
		var faces := PackedVector3Array()
		for mi: MeshInstance3D in _meshes(island):
			var transform_to_island: Transform3D = island.global_transform.affine_inverse() * mi.global_transform
			var mesh: Mesh = mi.mesh
			for surface in mesh.get_surface_count():
				var material := mesh.surface_get_material(surface)
				if material == null or str(material.resource_name) not in ["M_Rock", "M_RockDark", "M_Moss", "M_LeafLight", "M_Bark", "M_BarkDeep", "M_BarkLight"]: continue
				if mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES: continue
				var arrays := mesh.surface_get_arrays(surface)
				var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
				var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
				var count := indices.size() if not indices.is_empty() else vertices.size()
				for i in range(0, count - 2, 3):
					var a := transform_to_island * vertices[indices[i] if not indices.is_empty() else i]
					var b := transform_to_island * vertices[indices[i + 1] if not indices.is_empty() else i + 1]
					var c := transform_to_island * vertices[indices[i + 2] if not indices.is_empty() else i + 2]
					if (b - a).cross(c - a).length_squared() > 0.000001:
						faces.append_array(PackedVector3Array([a, b, c]))
		if faces.is_empty():
			push_error("Missing island rock surfaces: " + id)
			continue
		var body := StaticBody3D.new()
		body.name = "IslandLandingCollision"
		body.add_to_group("tree_climbable")
		body.add_to_group("tree_build_surface")
		body.set_meta("tree_anchor_id", "world_tree:island:" + str(id))
		body.collision_layer = 1
		body.collision_mask = 0
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(faces)
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		island.add_child(body)

func _emissive(col: Color, energy: float, dark := 0.1) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col * dark
	m.emission_enabled = true
	m.emission = col
	m.emission_energy_multiplier = energy
	m.roughness = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _water() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/world_tree/falling_anima.gdshader")
	return m

func _island_ground() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = IslandBlendShader
	m.set_shader_parameter("rock_texture", load(DIR + "world_tree_v4_islands_base_lod1_g_rock.jpg"))
	m.set_shader_parameter("moss_texture", load(DIR + "world_tree_v4_islands_base_lod1_g_moss.jpg"))
	return m

func _living_bark() -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/world_tree/living_bark.gdshader")
	m.set_shader_parameter("bark_texture", load(DIR + "world_tree_v4_g_bark.jpg"))
	m.set_shader_parameter("bark_normal", load(DIR + "world_tree_v4_n_bark.jpg"))
	m.set_shader_parameter("moss_texture", load(DIR + "world_tree_v4_g_moss.jpg"))
	return m

func _restyle(root: Node) -> void:
	var cache := {}
	for mi: MeshInstance3D in _meshes(root):
		var m: Mesh = mi.mesh
		if m == null: continue
		for s in m.get_surface_count():
			var mat: Material = mi.get_active_material(s)
			var nm := ""
			if mat != null: nm = String(mat.resource_name)
			var rep: Material = null
			if root.name == "WorldTree" and nm in ["M_Bark", "M_BarkDeep", "M_BarkLight", "M_Moss"]:
				rep = _cached(cache, "living_bark", _living_bark)
				mi.set_surface_override_material(s, rep)
				continue
			if root.name == "Islands" and nm in ["M_Rock", "M_RockDark", "M_Moss", "M_LeafLight"]:
				rep = _cached(cache, "island_ground", _island_ground)
				mi.set_surface_override_material(s, rep)
				continue
			match nm:
				"M_Anima": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.25, 0.82, 0.65), 0.85))
				"M_AnimaViolet": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.52, 0.32, 0.82), 0.75))
				"M_Bloom": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(1.0, 0.4, 0.85), 2.6, 0.2))
				"M_VineIndigo": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.25, 0.2, 0.55), 1.0 if root.name == "Islands" else 0.35, 0.65))
				"M_VineViolet": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.4, 0.25, 0.65), 1.3 if root.name == "Islands" else 0.4, 0.65))
				"M_VineTeal": rep = _cached(cache, nm, func() -> Material: return _emissive(Color(0.18, 0.6, 0.45), 1.5 if root.name == "Islands" else 0.45, 0.65))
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

