extends RefCounted
## Collision in the source inn's glTF coordinates (x, source z, -source y).
## The caller places the root 0.72 m below the site and rotates it with the visual.

func _box(body: StaticBody3D, size: Vector3, center: Vector3) -> void:
	var c := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	c.shape = shape
	c.position = center
	body.add_child(c)

func camera_obstacles(visual: Node) -> void:
	# Camera-only triangles include the awning and roof. Player motion continues to
	# use the simplified layer-1 collision, avoiding snagging on decorative mesh.
	for part in visual.find_children("*", "MeshInstance3D", true, false):
		if part.mesh == null:
			continue
		var body := StaticBody3D.new()
		body.name = "InnCameraObstacle"
		body.collision_layer = 2
		body.collision_mask = 0
		var col := CollisionShape3D.new()
		var shape: ConcavePolygonShape3D = part.mesh.create_trimesh_shape()
		if shape == null:
			continue
		shape.backface_collision = true
		col.shape = shape
		body.add_child(col)
		part.add_child(body)

func build(parent: Node3D) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.name = "InnCollision"
	parent.add_child(body)
	# Ground floor, and four upper-floor rectangles around the stair opening.
	_box(body, Vector3(12.0, 0.12, 8.0), Vector3(-0.16, 1.20, -0.78))
	_box(body, Vector3(10.56, 0.12, 8.0), Vector3(-0.88, 3.66, -0.78))
	_box(body, Vector3(0.04, 0.12, 8.0), Vector3(5.82, 3.66, -0.78))
	_box(body, Vector3(1.40, 0.12, 3.58), Vector3(5.10, 3.66, -3.01))
	_box(body, Vector3(1.40, 0.12, 0.32), Vector3(5.10, 3.66, 3.06))
	# Perimeter; door opening is x -0.70..0.39 on the front (positive z).
	_box(body, Vector3(12.0, 5.3, 0.2), Vector3(-0.16, 3.91, -4.67))
	_box(body, Vector3(0.2, 5.3, 8.0), Vector3(-6.06, 3.91, -0.78))
	_box(body, Vector3(0.2, 5.3, 8.0), Vector3(5.74, 3.91, -0.78))
	_box(body, Vector3(5.46, 5.3, 0.2), Vector3(-3.43, 3.91, 3.10))
	_box(body, Vector3(5.45, 5.3, 0.2), Vector3(3.12, 3.91, 3.10))
	_box(body, Vector3(1.09, 3.10, 0.2), Vector3(-0.155, 5.05, 3.10))
	# Plane follows the measured treads and meets both floors; no stair riser snagging.
	var slope := CollisionShape3D.new()
	var mesh := ConcavePolygonShape3D.new()
	var a := Vector3(4.54, 1.26, 2.74)
	var b := Vector3(5.64, 1.26, 2.74)
	var c := Vector3(4.54, 3.72, -0.63)
	var d := Vector3(5.64, 3.72, -0.63)
	mesh.set_faces(PackedVector3Array([a, c, b, b, c, d]))
	mesh.backface_collision = true
	slope.shape = mesh
	body.add_child(slope)
	return body
