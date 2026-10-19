@tool
class_name AnimaPlantPatch
extends MultiMeshInstance3D
## Plants as data (Claude, Oct 11, 2026): one plant model drawn many times in a single draw call.
## Positions come from a JSON list (written by a Blender script or by hand) or, with no list, from a
## seeded random scatter inside `area`. Nothing is baked into the scene, so the patch can be re-scattered
## or streamed in chunks later without rebuilding anything.
## JSON format: [[x, y, z, turn_degrees, scale], ...] in this node's local space. Rows with fewer than five
## numbers are skipped (one warning per rebuild).
## The MultiMesh is rebuilt on load and never saved into the scene file, so scenes stay small.

@export var plant_mesh: Mesh:
	set(v):
		plant_mesh = v
		_rebuild()
@export_file("*.json") var positions_json := "":
	set(v):
		positions_json = v
		_rebuild()
@export var count := 300:
	set(v):
		count = v
		_rebuild()
@export var area := Vector2(12.0, 6.0):
	set(v):
		area = v
		_rebuild()
@export var scale_range := Vector2(0.6, 1.25):
	set(v):
		scale_range = v
		_rebuild()
@export var scatter_seed := 11:
	set(v):
		scatter_seed = v
		_rebuild()


func _ready() -> void:
	_rebuild()


func _validate_property(property: Dictionary) -> void:
	# The MultiMesh is generated from the settings above, so keep it out of saved .tscn files.
	if property.name == "multimesh":
		property.usage &= ~PROPERTY_USAGE_STORAGE


func _rebuild() -> void:
	if not is_inside_tree() or plant_mesh == null:
		return
	var rows := _rows()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true                      # x = random phase so plants don't sway in sync
	mm.mesh = plant_mesh
	mm.instance_count = rows.size()
	var rng := RandomNumberGenerator.new()
	rng.seed = scatter_seed + 1
	for i in rows.size():
		var r: Array = rows[i]
		var b := Basis(Vector3.UP, deg_to_rad(float(r[3]))).scaled(Vector3.ONE * float(r[4]))
		mm.set_instance_transform(i, Transform3D(b, Vector3(float(r[0]), float(r[1]), float(r[2]))))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0, 0))
	multimesh = mm


func _rows() -> Array:
	if positions_json != "" and FileAccess.file_exists(positions_json):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(positions_json))
		if data is Array:
			return _valid_rows(data as Array)
		push_warning("AnimaPlantPatch: %s is not a list; using random scatter" % positions_json)
	var rng := RandomNumberGenerator.new()
	rng.seed = scatter_seed
	var rows := []
	for i in count:
		rows.append([rng.randf_range(-area.x * 0.5, area.x * 0.5), 0.0, rng.randf_range(-area.y * 0.5, area.y * 0.5),
			rng.randf() * 360.0, rng.randf_range(scale_range.x, scale_range.y)])
	return rows


func _valid_rows(data: Array) -> Array:
	# Keep rows of at least five numbers: x, y, z, turn in degrees, scale. Warn once about the rest.
	var rows: Array = []
	var skipped := 0
	for r: Variant in data:
		if r is Array and (r as Array).size() >= 5 and _numbers(r as Array, 5):
			rows.append(r)
		else:
			skipped += 1
	if skipped > 0:
		push_warning("AnimaPlantPatch: skipped %d of %d rows in %s (each needs 5 numbers: x, y, z, turn, scale)" % [skipped, data.size(), positions_json])
	return rows


func _numbers(r: Array, n: int) -> bool:
	for i in n:
		if not (r[i] is float or r[i] is int):
			return false
	return true
