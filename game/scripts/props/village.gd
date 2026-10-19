extends Node3D
## A village built from the town kit as data (world-build, Oct 13 2026; collision and ground fit added Oct 14 2026).
## Reads one layout from data/world8k/villages.json (by village_id) and places the kit pieces under this node.
## Kit materials (M_Kit_*) become toon materials with an ink outline; one shared material per kit colour (cheap to draw).
## snap_to_ground: set each piece on the ground below it. Uses terrain_data (Terrain3D data, get_height) when set,
## else a physics ray. Each piece is checked at its centre and the four corners of its footprint and sits at the
## lowest of them, so no edge floats on a slope (the kit's stone feet sink a little into the high side instead;
## pieces with feet below their origin are lifted by most of that depth, so the low-side foot just touches).
## A piece with "on": <index of another piece> sits on that piece (its "y" is the height above that piece's base),
## so stacks stay together; "y" on its own lifts a piece above the ground. Off in flat test scenes.
## Collision: one StaticBody3D for the whole village on the world layer (layer 1), with simple boxes per piece from
## data/world8k/town_kit_collision.json (shapes are shared between pieces of the same kit). Built once, no per-frame work.
## clear_plants: hide hub plants inside clear_radius_m (like the Sparring Grounds).

const KIT_DIR := "res://assets/props_v4/town_kit/"
const TOON := "res://look/anima_toon/toon_default.tres"
const COLLISION_FILE := "res://data/world8k/town_kit_collision.json"
const WORLD_LAYER := 1

@export var village_id := "village_01"
@export var snap_to_ground := false
@export var ray_from_m := 60.0
@export var clear_plants := false
@export var clear_radius_m := 16.0
@export var collision := true
var terrain_data: Object = null
var plants_hidden := 0
var shapes_made := 0

static var _mats: Dictionary = {}
static var _kit_rules: Dictionary = {}      # kit -> rule from town_kit_collision.json
static var _kit_shapes: Dictionary = {}     # kit -> Array of [Transform3D, Shape3D] (shared)
static var _kit_aabb: Dictionary = {}       # kit -> AABB of the kit's meshes in kit space

var _pieces: Array[Node3D] = []
var _layout: Array = []


func _ready() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/villages.json"))
	if not (data is Dictionary):
		push_warning("village: villages.json missing or broken")
		return
	for v: Dictionary in (data as Dictionary).get("villages", []):
		if str(v.get("id")) == village_id:
			_build(v)
			return
	push_warning("village: no layout called %s" % village_id)


func _build(v: Dictionary) -> void:
	var scenes := {}
	var n := 0
	_layout = v.get("pieces", [])
	for p: Dictionary in _layout:
		var kit := str(p.get("kit"))
		if not scenes.has(kit):
			var path := KIT_DIR + kit + ".glb"
			scenes[kit] = load(path) if ResourceLoader.exists(path) else null
		var ps: PackedScene = scenes[kit]
		if ps == null:
			_pieces.append(null)
			continue
		var inst := ps.instantiate() as Node3D
		var pos: Array = p.get("pos", [0, 0])
		inst.position = Vector3(float(pos[0]), float(p.get("y", 0.0)), float(pos[1]))
		inst.rotation_degrees.y = float(p.get("rot_y", 0.0))
		inst.name = "%s_%d" % [kit, n]
		inst.set_meta(&"kit", kit)
		add_child(inst)
		_toon(inst)
		_pieces.append(inst)
		n += 1
	if snap_to_ground and terrain_data:
		_fit_ground(_terrain_height)
		_finish()
	elif snap_to_ground:
		_snap_ray_then_finish.call_deferred()
	else:
		_stack()
		_finish()


func _finish() -> void:
	if collision:
		_build_collision()
	if clear_plants:
		_clear_plants.call_deferred()


func _snap_ray_then_finish() -> void:
	_fit_ground(_ray_height)
	_finish()


## Ground height under a world point from Terrain3D, or NAN.
func _terrain_height(g: Vector3) -> float:
	var h: Variant = terrain_data.call("get_height", Vector3(g.x, 0.0, g.z))
	if h == null or is_nan(float(h)) or float(h) <= -1000.0:
		return NAN
	return float(h)


## Ground height under a world point from a physics ray, or NAN.
func _ray_height(g: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(g.x, global_position.y + ray_from_m, g.z), Vector3(g.x, global_position.y - ray_from_m, g.z))
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	return (hit["position"] as Vector3).y if hit else NAN


## Put every ground piece at the lowest ground point under its footprint (+ its own "y"), then stack the rest.
func _fit_ground(height: Callable) -> void:
	for i in _pieces.size():
		var inst := _pieces[i]
		if inst == null or (_layout[i] as Dictionary).has("on"):
			continue
		var box := _aabb_for(str(inst.get_meta(&"kit")), inst)
		var low := INF
		var xf := inst.global_transform
		var c := box.get_center()
		var hx := box.size.x * 0.42      # a little inside the edge: the stone feet are rounded
		var hz := box.size.z * 0.42
		for o: Vector2 in [Vector2.ZERO, Vector2(hx, hz), Vector2(-hx, hz), Vector2(hx, -hz), Vector2(-hx, -hz)]:
			var w := xf * Vector3(c.x + o.x, 0.0, c.z + o.y)
			var h: float = height.call(w)
			if not is_nan(h):
				low = minf(low, h)
		if low < INF:
			var feet := maxf(0.0, -box.position.y) * 0.8   # kit stone feet reach 0.1 m below the origin: keep most of that buried
			inst.global_position.y = low + feet + float((_layout[i] as Dictionary).get("y", 0.0))
			inst.set_meta(&"ground_y", low)
	_stack()


## Pieces with "on": sit on their parent piece (same height as its base + their own "y").
func _stack() -> void:
	for i in _pieces.size():
		var p: Dictionary = _layout[i]
		if _pieces[i] == null or not p.has("on"):
			continue
		var j := int(p["on"])
		if j >= 0 and j < _pieces.size() and _pieces[j]:
			_pieces[i].position.y = _pieces[j].position.y + float(p.get("y", 0.0))


## One static body for the whole village, with each piece's simple shapes placed where the piece stands.
func _build_collision() -> void:
	var body := StaticBody3D.new()
	body.name = "VillageCollision"
	body.collision_layer = 1 << (WORLD_LAYER - 1)
	body.collision_mask = 0
	add_child(body)
	for inst in _pieces:
		if inst == null:
			continue
		for pair: Array in _shapes_for(str(inst.get_meta(&"kit")), inst):
			var cs := CollisionShape3D.new()
			cs.shape = pair[1]
			cs.transform = inst.transform * (pair[0] as Transform3D)
			body.add_child(cs)
			shapes_made += 1


## The kit's shapes in kit space, made once per kit and shared by every piece of that kit.
static func _shapes_for(kit: String, inst: Node3D) -> Array:
	if _kit_shapes.has(kit):
		return _kit_shapes[kit]
	var rule: Dictionary = _rules().get(kit, {})
	var out := []
	if rule.get("none", false):
		pass
	elif rule.has("boxes"):
		for b: Array in rule["boxes"]:
			var s := BoxShape3D.new()
			s.size = Vector3(float(b[3]), float(b[4]), float(b[5]))
			out.append([Transform3D(Basis(), Vector3(float(b[0]), float(b[1]), float(b[2]))), s])
	elif rule.has("hull_of"):
		var pts := PackedVector3Array()
		var part := "_" + str(rule["hull_of"])
		for mi: Node in inst.find_children("*", "MeshInstance3D", true, false):
			if not str(mi.name).ends_with(part):
				continue
			var m := mi as MeshInstance3D
			var to_kit := inst.global_transform.affine_inverse() * m.global_transform
			for si in m.mesh.get_surface_count():
				for p: Vector3 in m.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]:
					pts.append(to_kit * p)
		if pts.size() >= 4:
			var s := ConvexPolygonShape3D.new()
			s.points = pts
			out.append([Transform3D.IDENTITY, s])
	if out.is_empty() and not rule.get("none", false):
		var box := _aabb_for(kit, inst)
		var s := BoxShape3D.new()
		s.size = box.size
		out.append([Transform3D(Basis(), box.get_center()), s])
	_kit_shapes[kit] = out
	return out


## The kit's mesh bounds in kit space (made once per kit).
static func _aabb_for(kit: String, inst: Node3D) -> AABB:
	if _kit_aabb.has(kit):
		return _kit_aabb[kit]
	var box := AABB()
	var first := true
	var inv := inst.global_transform.affine_inverse()
	for mi: Node in inst.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var b := (inv * m.global_transform) * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	_kit_aabb[kit] = box
	return box


static func _rules() -> Dictionary:
	if _kit_rules.is_empty():
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(COLLISION_FILE))
		if d is Dictionary:
			_kit_rules = (d as Dictionary).get("kits", {})
		else:
			push_warning("village: town_kit_collision.json missing or broken, using mesh boxes")
			_kit_rules = {"_": {}}
	return _kit_rules


## Hide hub plants (FloraChunk MultiMeshes) inside the village: shrink their instances and switch off trunk colliders.
## Only this run changes; the plant data files stay as they are (same method as the Sparring Grounds).
func _clear_plants() -> void:
	var root := get_tree().current_scene if get_tree() else null
	if root == null:
		return
	var c := global_position
	for n: Node in root.find_children("*", "MultiMeshInstance3D", true, false):
		if not ("data_file" in n) or is_ancestor_of(n):
			continue
		var mmi := n as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm == null or mm.instance_count == 0:
			continue
		var xf := mmi.global_transform
		var near := xf.origin - c
		near.y = 0.0
		if near.length() > 260.0:
			continue
		var body: Variant = n.get("_body")
		var shapes := 0
		if body is RID and (body as RID).is_valid():
			shapes = PhysicsServer3D.body_get_shape_count(body)
		for i in mm.instance_count:
			var it := mm.get_instance_transform(i)
			var w := xf * it.origin
			if Vector2(w.x - c.x, w.z - c.z).length() < clear_radius_m:
				mm.set_instance_transform(i, Transform3D(it.basis.scaled(Vector3.ONE * 0.0001), it.origin))
				plants_hidden += 1
				if i < shapes:
					PhysicsServer3D.body_set_shape_disabled(body, i, true)


static func _toon(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh:
			for i in mi.mesh.get_surface_count():
				var src := mi.mesh.surface_get_material(i)
				if src and src.resource_name.begins_with("M_Kit_"):
					mi.set_surface_override_material(i, _mat_for(src))
	for c in n.get_children():
		_toon(c)


static func _mat_for(src: Material) -> Material:
	var key := src.resource_name
	if _mats.has(key):
		return _mats[key]
	var col := Color(0.8, 0.8, 0.8)
	if src is BaseMaterial3D:
		col = (src as BaseMaterial3D).albedo_color
	var m: ShaderMaterial = (load(TOON) as ShaderMaterial).duplicate()
	m.set_shader_parameter("albedo", col)
	_mats[key] = m
	return m
