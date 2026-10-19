@tool
class_name FloraChunk
extends AnimaPlantPatch
## One species in one square chunk of ground, drawn as a single MultiMesh (an AnimaPlantPatch).
## Plants as data (assembly, Oct 11, 2026): the positions live in a shared JSON file per species
## (data/flora/<set>_<species>.json, written by tools/build_hub.gd) and are read when the chunk enters the
## scene, so nothing is baked into the .tscn. Rows are [x, y, z, turn_degrees, scale] relative to this node.
## Optional: a collision shape per plant (tree trunks, big rocks), added straight to the physics server
## (no nodes), so thousands of trunks cost almost nothing.
##
## Knobs for the whole game (set before the hub scene enters the tree; hub_main.gd does it):
##   FloraChunk.density     0..1 share of plants kept (1 = all; the --preview run uses 0.25)
##   FloraChunk.max_radius  chunks whose centre is further than this from the clearing are skipped

static var density: float = 1.0
static var max_radius: float = 100000.0
static var centre: Vector3 = Vector3(0.0, 0.0, 26.0)
static var near_keep: float = 0.45       # share of jungle undergrowth kept right by the garage (Oct 13)
static var near_thin_m: float = 250.0    # full thinning inside this distance from the clearing
static var _files: Dictionary = {}          # path -> parsed {"chunks": {...}}
static var built_count: int = 0             # instances built this session (for stats)
static var keep_outs: Array = []             # [x, z, radius] circles with no plants (layout v2 pads, Oct 14)
static var _keep_loaded: bool = false
const WorldGrid := preload("res://scripts/world/world_grid.gd")
static var road_clear: Image = null          # Oct 14: no trees, rocks or undergrowth on the roads (grass stays)

@export_file("*.json") var data_file: String = ""
@export var chunk_key: String = ""
## Collision shape for each plant (from the model's collider), and its offset inside the model.
@export var collision_shape: Shape3D
@export var collision_offset: Transform3D = Transform3D.IDENTITY
@export_flags_3d_physics var collision_layer_bits: int = 1

var _body: RID = RID()
var instance_total: int = 0


func _init() -> void:
	count = 0          # never fall back to a random scatter


func _rows() -> Array:
	if data_file == "" or chunk_key == "":
		return []
	# Editor (Oct 11 fix): building all ~56,000 plants inside the editor as well as in the running game
	# doubled the memory use and froze a 16 GB laptop. Plants show in the editor only when the project
	# setting anima/editor/show_plants is on (Project Settings > Anima > Editor, advanced view).
	if Engine.is_editor_hint() and not bool(ProjectSettings.get_setting("anima/editor/show_plants", false)):
		return []
	if not Engine.is_editor_hint() and global_position.distance_to(centre) > max_radius:
		return []
	var d: Dictionary = _load(data_file)
	var chunks: Dictionary = d.get("chunks", {})
	var rows: Array = chunks.get(chunk_key, [])
	# Tyler (Oct 13): less undergrowth around the garage. Jungle undergrowth, small plants and grass thin out to
	# near_keep (45 %) within near_thin_m of the clearing and come back to full by near_thin_m + 400 m. Trees and rocks stay.
	rows = _drop_keep_outs(rows)
	var dens := density
	if not Engine.is_editor_hint() and str(d.get("set", "")) == "jungle" and str(d.get("class", "")) in ["under", "small", "grass"]:
		var dist := Vector2(global_position.x - centre.x, global_position.z - centre.z).length()
		dens *= lerpf(near_keep, 1.0, clampf((dist - near_thin_m) / 400.0, 0.0, 1.0))
	if dens >= 0.999 or Engine.is_editor_hint():
		return rows
	var kept: Array = []
	for i in rows.size():
		# deterministic thinning: the same plants survive every run
		if fposmod(float(i) * 0.6180339887, 1.0) < dens:
			kept.append(rows[i])
	return kept


## Layout v2 (world-build, Oct 14): the hub, holds, camps, doors and the lair entrance get clear ground.
## Circles come from data/world8k/layout_v2_sites.json (pad_r, or a set radius for doors), plus a 6 m margin.
static func _load_keep_outs() -> void:
	_keep_loaded = true
	keep_outs.clear()
	var rp := "res://data/world8k/maps/road_clear_4m.png"
	if FileAccess.file_exists(rp):
		road_clear = Image.load_from_file(ProjectSettings.globalize_path(rp))
	var path := "res://data/world8k/layout_v2_sites.json"
	if not FileAccess.file_exists(path):
		return
	var s: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (s is Dictionary):
		return
	var extra := {"dwarf_great_gate": 70.0, "goblin_door": 25.0, "sentinel_lair_entrance": 45.0, "fish_town": 75.0, "asgard_citadel": 60.0}
	for k: String in (s as Dictionary).keys():
		var e: Variant = (s as Dictionary)[k]
		if e is Dictionary and (e as Dictionary).has("x"):
			var r := float((e as Dictionary).get("pad_r", extra.get(k, 0.0)))
			if r > 0.0:
				keep_outs.append([float(e["x"]), float(e["z"]), r + 6.0])


func _drop_keep_outs(rows: Array) -> Array:
	if Engine.is_editor_hint():
		return rows
	if not _keep_loaded:
		_load_keep_outs()
	var gp := global_position
	var near: Array = []
	for k: Array in keep_outs:
		if Vector2(gp.x - k[0], gp.z - k[1]).length() < float(k[2]) + 400.0:
			near.append(k)
	var roads_on := road_clear != null and str(_load(data_file).get("class", "")) != "grass"
	if near.is_empty() and not roads_on:
		return rows
	var kept: Array = []
	for r: Array in rows:
		var wx := gp.x + float(r[0]); var wz := gp.z + float(r[2])
		var hit := false
		if roads_on and WorldGrid.image_set(road_clear, wx, wz):
			continue
		for k: Array in near:
			if Vector2(wx - k[0], wz - k[1]).length() < float(k[2]):
				hit = true
				break
		if not hit:
			kept.append(r)
	return kept


static func _load(path: String) -> Dictionary:
	if _files.has(path):
		return _files[path]
	var out: Dictionary = {}
	if FileAccess.file_exists(path):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if v is Dictionary:
			out = v
	_files[path] = out
	return out


## Forget the cached JSON (the builder calls this after rewriting the files).
static func clear_cache() -> void:
	_files.clear()


func _ready() -> void:
	super._ready()
	if Engine.is_editor_hint():
		return
	var rows := _rows()
	instance_total = rows.size()
	built_count += rows.size()
	if collision_shape and not rows.is_empty():
		_make_collision(rows)


## The same transforms AnimaPlantPatch gives the drawn plants (read from the rows, not from the MultiMesh,
## so collision is right even without a renderer).
static func row_transform(r: Array) -> Transform3D:
	var b := Basis(Vector3.UP, deg_to_rad(float(r[3]))).scaled(Vector3.ONE * float(r[4]))
	return Transform3D(b, Vector3(float(r[0]), float(r[1]), float(r[2])))


func _make_collision(rows: Array) -> void:
	_body = PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(_body, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_space(_body, get_world_3d().space)
	PhysicsServer3D.body_set_state(_body, PhysicsServer3D.BODY_STATE_TRANSFORM, global_transform)
	PhysicsServer3D.body_set_collision_layer(_body, collision_layer_bits)
	PhysicsServer3D.body_set_collision_mask(_body, 0)
	PhysicsServer3D.body_attach_object_instance_id(_body, get_instance_id())
	var shape_rid := collision_shape.get_rid()
	for r: Array in rows:
		if r.size() >= 5:
			PhysicsServer3D.body_add_shape(_body, shape_rid, row_transform(r) * collision_offset)


func _exit_tree() -> void:
	if _body.is_valid():
		PhysicsServer3D.free_rid(_body)
		_body = RID()
