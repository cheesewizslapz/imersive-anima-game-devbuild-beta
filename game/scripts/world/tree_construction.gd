extends Node
## Saved player platforms anchored to stable tree/rock surface IDs.
const SIZE := Vector3(4.0, 0.28, 4.0)
const REACH := 8.0
const LIMIT := 256
var records: Array[Dictionary] = []
var protected_zones: Array = []
var _pieces := {}
var _next_id := 1
var _refresh := 0.0
var _material: ShaderMaterial

func _ready() -> void:
	var policy: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/tree_build_policy.json"))
	if policy is Dictionary: protected_zones = policy.get("protected_zones", [])

func _process(delta: float) -> void:
	_refresh -= delta
	if _refresh <= 0.0 and not records.is_empty():
		_refresh = 0.5
		_rebuild()

func _anchor(id: String) -> Node3D:
	for node in get_tree().get_nodes_in_group("tree_build_surface"):
		if str(node.get_meta("tree_anchor_id", "")) == id: return node as Node3D
	return null

func is_protected(xform: Transform3D, size := SIZE) -> bool:
	var half := size * 0.5
	var extent := xform.basis.x.abs() * half.x + xform.basis.y.abs() * half.y + xform.basis.z.abs() * half.z
	var bounds := AABB(xform.origin - extent, extent * 2.0)
	for zone in protected_zones:
		if not zone is Dictionary: continue
		var center: Array = zone.get("center", [])
		var dimensions: Array = zone.get("size", [])
		if center.size() != 3 or dimensions.size() != 3: continue
		var c := Vector3(float(center[0]), float(center[1]), float(center[2]))
		var s := Vector3(float(dimensions[0]), float(dimensions[1]), float(dimensions[2]))
		if bounds.intersects(AABB(c - s * 0.5, s)): return true
	return false

func validate(hit: Dictionary, yaw: float, player_position: Vector3) -> Dictionary:
	if records.size() >= LIMIT: return {"ok": false, "reason": "Platform limit reached"}
	if not hit.has("collider") or not is_instance_valid(hit.collider): return {"ok": false, "reason": "Aim at tree wood or island rock"}
	var anchor := hit.collider as Node3D
	if anchor == null or not anchor.is_in_group("tree_build_surface"): return {"ok": false, "reason": "Aim at tree wood or island rock"}
	var point: Vector3 = hit.position
	if point.distance_to(player_position) > REACH: return {"ok": false, "reason": "Move closer to build"}
	if hit.normal.y < 0.7: return {"ok": false, "reason": "Choose a flatter branch or island top"}
	var up: Vector3 = hit.normal.normalized()
	var orientation := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, yaw)
	var xform := Transform3D(orientation, point + up * (SIZE.y * 0.5 + 0.02))
	if is_protected(xform): return {"ok": false, "reason": "Building is protected here"}
	var space := anchor.get_world_3d().direct_space_state
	var supports := 0
	for offset: Vector3 in [Vector3.ZERO, Vector3(-1.5, 0, -1.5), Vector3(1.5, 0, -1.5), Vector3(-1.5, 0, 1.5), Vector3(1.5, 0, 1.5)]:
		var p := point + xform.basis * offset
		var query := PhysicsRayQueryParameters3D.create(p + Vector3.UP, p - Vector3.UP * 1.1, 1)
		var support := space.intersect_ray(query)
		if not support.is_empty() and support.collider == anchor and support.normal.y >= 0.65:
			supports += 1
	if supports < 3: return {"ok": false, "reason": "The platform needs more branch support"}
	var box := BoxShape3D.new()
	box.size = SIZE - Vector3(0.08, 0.06, 0.08)
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = box
	query.transform = xform.translated(up * 0.02)
	query.collision_mask = 3
	query.margin = 0.001
	if not space.intersect_shape(query, 1).is_empty(): return {"ok": false, "reason": "Something is in the way"}
	return {"ok": true, "reason": "Ready to place", "transform": xform, "anchor": anchor}

func try_place(hit: Dictionary, yaw: float, player_position: Vector3) -> Dictionary:
	var result := validate(hit, yaw, player_position)
	if not result.ok: return result
	var anchor := result.anchor as Node3D
	var xform: Transform3D = anchor.global_transform.affine_inverse() * result.transform
	var id := "platform_%06d" % _next_id
	_next_id += 1
	var record := {"id": id, "anchor": str(anchor.get_meta("tree_anchor_id")), "transform": _pack(xform)}
	records.append(record)
	_make_piece(record, anchor)
	return {"ok": true, "id": id, "reason": "Platform placed"}

func remove_piece(id: String, player_position: Vector3) -> bool:
	if not _pieces.has(id) or not is_instance_valid(_pieces[id]): return false
	var piece := _pieces[id] as Node3D
	if piece.global_position.distance_to(player_position) > REACH + 2.0: return false
	for i in records.size():
		if str(records[i].id) == id:
			records.remove_at(i)
			break
	piece.queue_free()
	_pieces.erase(id)
	return true

func _make_piece(record: Dictionary, anchor: Node3D) -> void:
	var piece := StaticBody3D.new()
	piece.name = str(record.id)
	piece.collision_layer = 1
	piece.collision_mask = 0
	piece.set_meta("tree_piece_id", str(record.id))
	piece.add_to_group("tree_climbable")
	var box := BoxShape3D.new()
	box.size = SIZE
	var shape := CollisionShape3D.new()
	shape.shape = box
	piece.add_child(shape)
	var mesh := BoxMesh.new()
	mesh.size = SIZE
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	if _material == null:
		_material = ShaderMaterial.new()
		_material.shader = load("res://shaders/world_tree/platform_wood.gdshader")
	visual.material_override = _material
	piece.add_child(visual)
	piece.transform = _unpack(record.transform)
	anchor.add_child(piece)
	_pieces[str(record.id)] = piece

func _rebuild() -> void:
	for record in records:
		var id := str(record.id)
		if _pieces.has(id) and is_instance_valid(_pieces[id]): continue
		var anchor := _anchor(str(record.anchor))
		if anchor and not is_protected(anchor.global_transform * _unpack(record.transform)):
			_make_piece(record, anchor)

func save_state() -> Dictionary:
	return {"version": 1, "next_id": _next_id, "pieces": records.duplicate(true)}

func load_state(data: Dictionary) -> void:
	for piece in _pieces.values():
		if is_instance_valid(piece): piece.queue_free()
	_pieces.clear()
	records.clear()
	_next_id = maxi(1, int(data.get("next_id", 1)))
	var seen := {}
	for entry in data.get("pieces", []):
		if records.size() >= LIMIT: break
		if not entry is Dictionary: continue
		var id := str(entry.get("id", ""))
		var anchor := str(entry.get("anchor", ""))
		var values: Variant = entry.get("transform", [])
		if id.is_empty() or id.length() > 80 or seen.has(id) or anchor.is_empty() or anchor.length() > 160: continue
		if not values is Array or values.size() != 12: continue
		var valid := true
		for value in values:
			if not (value is float or value is int) or not is_finite(float(value)): valid = false
		if not valid: continue
		var xform := _unpack(values)
		if absf(xform.basis.determinant() - 1.0) > 0.01: continue
		if xform.origin.length() > 30000.0: continue
		seen[id] = true
		if id.begins_with("platform_"): _next_id = maxi(_next_id, int(id.trim_prefix("platform_")) + 1)
		records.append({"id": id, "anchor": anchor, "transform": values.duplicate()})
	_rebuild.call_deferred()

func _pack(t: Transform3D) -> Array:
	return [t.basis.x.x, t.basis.x.y, t.basis.x.z, t.basis.y.x, t.basis.y.y, t.basis.y.z, t.basis.z.x, t.basis.z.y, t.basis.z.z, t.origin.x, t.origin.y, t.origin.z]

func _unpack(a: Array) -> Transform3D:
	return Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[3], a[4], a[5]), Vector3(a[6], a[7], a[8])), Vector3(a[9], a[10], a[11]))
