extends Node3D
## Layout v2 blockout pass (world-build, Oct 14 2026): places every kingdom, hold, camp, quest site and the
## night kits (lost-kingdom ruins, the seal volcano, burned and ice-shattered land) from
## res://data/world8k/layout_v2_world.json. Placeholders only: real buildings replace the blocks later.
##   props:  a model (GLB) at a spot, turned and scaled, put on the live ground (minus its "sink")
##   blocks: a box / cylinder / cone with a colour, optional collision and a floating name label
## Work is spread over frames (PER_FRAME items each), so loading the hub doesn't stall. Labels show within 160 m.
## Turn it off without touching the hub: set "enabled": false in the data file.

const DATA_PATH := "res://data/world8k/layout_v2_world.json"
const TOON := "res://look/anima_toon/toon_default.tres"
const VOID_GLASS := "res://materials/void_glass.tres"
const PER_FRAME := 24
const LABEL_RANGE_M := 160.0

var _scenes: Dictionary = {}          # path -> PackedScene (or null when missing)
var _mats: Dictionary = {}            # colour string -> Material
var _queue: Array = []
var _terrain: Object = null           # Terrain3D data, when the hub has it
var placed_props: int = 0             # tests read these
var placed_blocks: int = 0
var missing_models: Array[String] = []


func _ready() -> void:
	var f := FileAccess.open(DATA_PATH, FileAccess.READ)
	if f == null:
		push_warning("layout_world: no %s" % DATA_PATH)
		return
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary) or not bool((d as Dictionary).get("enabled", true)):
		return
	_terrain = _find_terrain_data()
	for p: Variant in (d as Dictionary).get("props", []):
		_queue.append(["prop", p])
	for b: Variant in (d as Dictionary).get("blocks", []):
		_queue.append(["block", b])
	set_process(true)


func _process(_dt: float) -> void:
	var n := 0
	while n < PER_FRAME and not _queue.is_empty():
		var item: Array = _queue.pop_front()
		if item[0] == "prop":
			_place_prop(item[1] as Dictionary)
		else:
			_place_block(item[1] as Dictionary)
		n += 1
	if _queue.is_empty():
		set_process(false)
		if not missing_models.is_empty():
			push_warning("layout_world: %d models missing, first: %s" % [missing_models.size(), missing_models[0]])


## Live ground height at (x, z), or NAN when the terrain can't answer.
func ground_y(x: float, z: float) -> float:
	if _terrain and _terrain.has_method("get_height"):
		var h: Variant = _terrain.call("get_height", Vector3(x, 0.0, z))
		if h != null and not is_nan(float(h)) and float(h) > -3000.0 and float(h) < 6000.0:
			return float(h)
	return NAN


func _find_terrain_data() -> Object:
	var scene := get_tree().current_scene
	var root: Node = scene if scene else get_tree().root
	for t: Node in root.find_children("*", "Terrain3D", true, false):
		var data: Object = t.get("data")
		if data:
			return data
	return null


func _place_prop(p: Dictionary) -> void:
	var path := str(p.get("model", ""))
	if not _scenes.has(path):
		_scenes[path] = load(path) if ResourceLoader.exists(path) else null
	var ps: PackedScene = _scenes[path]
	if ps == null:
		if not missing_models.has(path):
			missing_models.append(path)
		return
	var pos: Array = p.get("pos", [0, 0, 0])
	var x := float(pos[0]); var z := float(pos[2]); var y := float(pos[1])
	var g := ground_y(x, z)
	# snap (Oct 14 evening): "near" (default) = onto the ground when it is within 25 m of the stored height;
	# "always" = onto the ground wherever it is; false = never (the stored height is the design, e.g. the World Tree)
	var snap_mode: Variant = p.get("snap", "near")
	if not is_nan(g) and snap_mode is String and (str(snap_mode) == "always" or (str(snap_mode) == "near" and absf(g - (y + float(p.get("sink", 0.15)))) < 25.0)):
		y = g - float(p.get("sink", 0.15))
	var node := ps.instantiate() as Node3D
	if node == null:
		return
	node.name = "%s_%d" % [str(p.get("group", "prop")), placed_props]
	add_child(node)
	var s := float(p.get("scale", 1.0))
	node.transform = Transform3D(Basis(Vector3.UP, deg_to_rad(float(p.get("yaw", 0.0)))).scaled(Vector3(s, s, s)), Vector3(x, y, z))
	var vis := float(p.get("vis_m", 900.0))
	if bool(p.get("keep_vis", false)):   # Oct 14: a prop with its own near/far versions (the World Tree) keeps its own ranges
		placed_props += 1
		return
	for gi: Node in node.find_children("*", "GeometryInstance3D", true, false):
		var gg := gi as GeometryInstance3D
		gg.visibility_range_end = vis
		gg.visibility_range_end_margin = vis * 0.1
		gg.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	placed_props += 1


func _material(col: String) -> Material:
	if _mats.has(col):
		return _mats[col]
	var m: Material
	if col == "void_glass" and ResourceLoader.exists(VOID_GLASS):
		m = load(VOID_GLASS)
	elif ResourceLoader.exists(TOON):
		var t := (load(TOON) as ShaderMaterial).duplicate() as ShaderMaterial
		t.set_shader_parameter("albedo", Color(col) if col.begins_with("#") else Color(0.6, 0.6, 0.6))
		m = t
	else:
		var s := StandardMaterial3D.new()
		s.albedo_color = Color(col) if col.begins_with("#") else Color(0.6, 0.6, 0.6)
		m = s
	_mats[col] = m
	return m


func _place_block(b: Dictionary) -> void:
	var shape := str(b.get("shape", "box"))
	var size: Array = b.get("size", [2, 2, 2])
	var sx := float(size[0]); var sy := float(size[1]); var sz := float(size[2])
	var pos: Array = b.get("pos", [0, 0, 0])
	var x := float(pos[0]); var z := float(pos[2]); var y := float(pos[1])
	if bool(b.get("snap", false)):
		var g := ground_y(x, z)
		if not is_nan(g) and absf(g + float(b.get("y_off", 0.0)) - y) < 25.0:
			y = g + float(b.get("y_off", 0.0))
	var mesh: Mesh
	var col_shape: Shape3D
	match shape:
		"cyl", "cone":
			var c := CylinderMesh.new()
			c.top_radius = 0.0 if shape == "cone" else sx
			c.bottom_radius = sx
			c.height = sy
			c.radial_segments = 20 if sx > 4.0 else 12
			mesh = c
			var cs := CylinderShape3D.new()
			cs.radius = sx
			cs.height = sy
			col_shape = cs
		_:
			var bm := BoxMesh.new()
			bm.size = Vector3(sx, sy, sz)
			mesh = bm
			var bs := BoxShape3D.new()
			bs.size = Vector3(sx, sy, sz)
			col_shape = bs
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _material(str(b.get("colour", "#888888")))
	mi.visibility_range_end = float(b.get("vis_m", 1800.0))
	var holder := Node3D.new()
	holder.name = "%s_%d" % [str(b.get("group", "block")), placed_blocks]
	add_child(holder)
	# "pitch" (Oct 14, for sloped pieces such as the Bifrost bridge): tilts the block's long (x) axis up by that many degrees
	var xb := Basis(Vector3.UP, deg_to_rad(float(b.get("yaw", 0.0)))) * Basis(Vector3(0, 0, 1), deg_to_rad(float(b.get("pitch", 0.0))))
	holder.transform = Transform3D(xb, Vector3(x, y, z))
	holder.add_child(mi)
	if bool(b.get("collide", true)):
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var cshape := CollisionShape3D.new()
		cshape.shape = col_shape
		body.add_child(cshape)
		holder.add_child(body)
	var label := str(b.get("label", ""))
	if label != "":
		var l := Label3D.new()
		l.text = label
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.font_size = 64
		l.pixel_size = 0.02
		l.outline_size = 12
		l.position = Vector3(0, sy * 0.5 + 2.5, 0)
		l.visibility_range_end = LABEL_RANGE_M
		l.no_depth_test = false
		holder.add_child(l)
	placed_blocks += 1
