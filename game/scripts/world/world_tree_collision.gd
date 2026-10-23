extends RefCounted
## Walking collision for all v4 wood and interior, including the upper branches.
## Foliage, glow and glass remain decorative.
const WALKING_HEIGHT := 10000.0
const STRUCTURAL_MESHES := ["WT4_Trunk", "WT4_Roots", "WT4_Interior", "WT4_Branches", "WT4_Cables"]
const SOLID_MATERIALS := ["M_Bark", "M_BarkDeep", "M_BarkLight", "M_Moss"]

static func build(root: Node3D) -> Dictionary:
	var result := {"bodies": 0, "triangles": 0}
	_build_entrance_floor(root)
	for child in root.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if not String(mi.name) in STRUCTURAL_MESHES or mi.mesh == null:
			continue
		if mi.has_node("WalkingCollision"):
			continue
		var faces := PackedVector3Array()
		var to_root := root.global_transform.affine_inverse() * mi.global_transform
		for surface in mi.mesh.get_surface_count():
			var mat := mi.mesh.surface_get_material(surface)
			if mat == null or not String(mat.resource_name) in SOLID_MATERIALS:
				continue
			if mi.mesh.surface_get_primitive_type(surface) != Mesh.PRIMITIVE_TRIANGLES:
				continue
			var arrays := mi.mesh.surface_get_arrays(surface)
			var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
			var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
			var count := indices.size() if not indices.is_empty() else vertices.size()
			for i in range(0, count - 2, 3):
				var a := vertices[indices[i] if not indices.is_empty() else i]
				var b := vertices[indices[i + 1] if not indices.is_empty() else i + 1]
				var c := vertices[indices[i + 2] if not indices.is_empty() else i + 2]
				if minf((to_root * a).y, minf((to_root * b).y, (to_root * c).y)) > WALKING_HEIGHT:
					continue
				if (b - a).cross(c - a).length_squared() < 0.000001:
					continue
				faces.append_array(PackedVector3Array([a, b, c]))
		if faces.is_empty():
			continue
		var shape := ConcavePolygonShape3D.new()
		shape.backface_collision = true
		shape.set_faces(faces)
		var body := StaticBody3D.new()
		body.name = "WalkingCollision"
		body.add_to_group("tree_climbable")
		body.add_to_group("tree_build_surface")
		body.set_meta("tree_anchor_id", "world_tree:wood:" + str(mi.name))
		body.collision_layer = 1
		body.collision_mask = 0
		var collider := CollisionShape3D.new()
		collider.shape = shape
		body.add_child(collider)
		mi.add_child(body)
		result["bodies"] += 1
		result["triangles"] += int(faces.size() / 3.0)
	return result


static func _build_entrance_floor(root: Node3D) -> void:
	if root.has_node("EntranceFloor"):
		return
	# The v4 trunk now meets the existing plaza ground. A half-metre transition
	# joins the terrain at the entrance to the chamber floor without a step.
	var vertices := PackedVector3Array([
		Vector3(-60, 0.05, 645), Vector3(60, 0.05, 645),
		Vector3(60, 0.3, 350), Vector3(-60, 0.3, 350),
		Vector3(60, 0.3, 325), Vector3(-60, 0.3, 325),
	])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	var normal := (vertices[1] - vertices[0]).cross(vertices[2] - vertices[0]).normalized()
	arrays[Mesh.ARRAY_NORMAL] = PackedVector3Array([normal, normal, normal, normal, Vector3.UP, Vector3.UP])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(3, 0), Vector2(3, 7.4), Vector2(0, 7.4), Vector2(3, 8), Vector2(0, 8)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3, 3, 2, 4, 3, 4, 5])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var floor_mi := MeshInstance3D.new()
	floor_mi.name = "EntranceFloor"
	floor_mi.mesh = mesh
	# The terrain supplies the visible ground; this shallow support is only collision.
	floor_mi.visible = false
	for child in root.find_children("WT4_Interior", "MeshInstance3D", true, false):
		var interior := child as MeshInstance3D
		for surface in interior.mesh.get_surface_count():
			var material := interior.get_active_material(surface)
			if material != null and String(material.resource_name) == "M_Moss":
				floor_mi.material_override = material.duplicate()
				if floor_mi.material_override is BaseMaterial3D:
					(floor_mi.material_override as BaseMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	var body := StaticBody3D.new()
	body.name = "WalkingCollision"
	body.collision_layer = 1
	body.collision_mask = 0
	var collider := CollisionShape3D.new()
	var shape := mesh.create_trimesh_shape()
	shape.backface_collision = true
	collider.shape = shape
	body.add_child(collider)
	floor_mi.add_child(body)
	root.add_child(floor_mi)
