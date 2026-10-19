extends RefCounted
## Physical surface climbing, restricted to tagged tree wood and island rock.
var active := false
var normal := Vector3.ZERO
var cooldown := 0.0
var _snap := 0.45
var last_exit := ""
const SPEED := 4.0

func release(body: CharacterBody3D, reason := "released") -> void:
	if active: body.floor_snap_length = _snap
	active = false
	body.set_meta("tree_climbing", false)
	last_exit = reason

func step(body: CharacterBody3D, delta: float, held: bool, axes: Vector2, jump: bool) -> bool:
	cooldown = maxf(0.0, cooldown - delta)
	if not held or cooldown > 0.0:
		release(body)
		return false
	if active and jump:
		var push := normal * 4.0 + Vector3.UP * 5.0
		release(body, "jumped")
		cooldown = 0.3
		body.velocity = push
		body.move_and_slide()
		return true
	var hit := _probe(body)
	if hit.is_empty():
		if active and axes.y > 0.1 and _mantle(body):
			release(body, "mantled")
			body.velocity = Vector3.ZERO
			cooldown = 0.15
			return true
		release(body, "lost grip")
		return false
	var surface_normal: Vector3 = hit.normal
	if surface_normal.y > 0.78 or surface_normal.y < -0.3:
		release(body, "walkable surface")
		return false
	if not active:
		_snap = body.floor_snap_length
		active = true
		normal = surface_normal
	else:
		normal = normal.lerp(surface_normal, minf(1.0, delta * 12.0)).normalized()
	body.floor_snap_length = 0.0
	body.set_meta("tree_climbing", true)
	var up := (Vector3.UP - normal * Vector3.UP.dot(normal)).normalized()
	var right := Vector3.UP.cross(normal).normalized()
	body.velocity = (up * axes.y + right * axes.x).limit_length(1.0) * SPEED - normal * 1.5
	body.move_and_slide()
	return true

func _dimensions(body: CharacterBody3D) -> Vector2:
	var capsule := body.get_node_or_null("capsule") as CollisionShape3D
	if capsule and capsule.shape is CapsuleShape3D:
		return Vector2(capsule.shape.radius, capsule.shape.height)
	return Vector2(0.4, 1.8)

func _probe(body: CharacterBody3D) -> Dictionary:
	var size := _dimensions(body)
	var origin := body.global_position + Vector3.UP * size.y * 0.6
	var facing := -normal if active else -body.global_basis.z
	var space := body.get_world_3d().direct_space_state
	for direction: Vector3 in [facing, (facing + body.global_basis.x * 0.3).normalized(), (facing - body.global_basis.x * 0.3).normalized()]:
		var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * (size.x + 0.9), 1)
		query.exclude = [body.get_rid()]
		var hit := space.intersect_ray(query)
		if not hit.is_empty() and hit.collider is Node and hit.collider.is_in_group("tree_climbable"):
			return hit
	return {}

func _mantle(body: CharacterBody3D) -> bool:
	var size := _dimensions(body)
	var origin := body.global_position + Vector3.UP * (size.y + 0.8) - normal * (size.x + 0.75)
	var query := PhysicsRayQueryParameters3D.create(origin, origin - Vector3.UP * (size.y + 1.1), 1)
	query.exclude = [body.get_rid()]
	var hit := body.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty() or not hit.collider is Node or not hit.collider.is_in_group("tree_climbable") or hit.normal.y < 0.7:
		return false
	var target: Vector3 = hit.position + Vector3.UP * 0.06
	var lift := Vector3.UP * maxf(0.0, target.y - body.global_position.y)
	if body.test_move(body.global_transform, lift): return false
	var above := body.global_transform.translated(lift)
	var across := target - above.origin
	if body.test_move(above, across): return false
	body.global_position = target
	return true
