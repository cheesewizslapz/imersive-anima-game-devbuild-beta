class_name TravelArrival
extends Node
## Puts the player down at an arrival point and keeps them there until there is solid ground under their feet
## (travel helper, Oct 11, 2026).
## Big terrains (Terrain3D) build their collision a few frames after the scene starts, so the player is held still
## (physics off) at the spot while a ray looks straight down for the ground every physics frame. Once the ground is
## there, the spot is checked: the ground must be walkable, near the expected height (not the top of a beacon or a
## roof) and the player's capsule must fit. If not, nearby spots (ahead first, then to the sides) are tried, so a
## beacon or a crate standing on the arrival point never traps the traveller. If no ground turns up within
## `timeout` seconds it falls back to Terrain3D's own height there. Emits `settled` once the player stands.
##
## Use: TravelArrival.place(player, transform, parent)   (parent = the scene; the node frees itself with it)

signal settled(on_ground: bool, info: String)

const LAYER_WORLD := 1
## Spots tried around the arrival point, in its own frame (x = right, z = back; forward is -z), in metres.
const NEARBY: Array[Vector2] = [Vector2(0, 0), Vector2(0, -1.5), Vector2(0, -3.0), Vector2(1.5, 0), Vector2(-1.5, 0),
	Vector2(1.5, -1.5), Vector2(-1.5, -1.5), Vector2(0, 1.5), Vector2(0, -4.5), Vector2(3.0, 0), Vector2(-3.0, 0),
	Vector2(3.0, -3.0), Vector2(-3.0, -3.0), Vector2(0, 3.0), Vector2(0, -6.0)]

var player: CharacterBody3D
## Feet position + facing (yaw only).
var target: Transform3D = Transform3D.IDENTITY
## Look for ground from this far above a spot (keeps roofs and canopies above it out of the way).
var probe_up: float = 2.5
var probe_down: float = 80.0
## Ground more than this above the arrival point's height is something standing on it, not the ground.
var max_rise: float = 1.2
var timeout: float = 6.0
var done: bool = false
var on_ground: bool = false
var info: String = ""
## What the feet ended up on, how far from the asked spot, and how long it took (for tests and the README).
var ground_name: String = ""
var moved_by: float = 0.0
var seconds: float = 0.0

var _t: float = 0.0
var _found: bool = false
var _frames_after: int = 0
var _asked: Vector3 = Vector3.ZERO
var _capsule: CapsuleShape3D


## Starts an arrival: the player is moved at once and held until the ground is found.
static func place(p: CharacterBody3D, xf: Transform3D, parent: Node) -> TravelArrival:
	var a := TravelArrival.new()
	a.name = "TravelArrival"
	a.player = p
	a.target = xf
	AnimaTravel.arrival = a
	parent.add_child(a)
	return a


func _ready() -> void:
	process_physics_priority = -10
	_asked = target.origin
	_capsule = CapsuleShape3D.new()
	_capsule.radius = 0.32
	_capsule.height = 1.8
	if player == null or not is_instance_valid(player):
		_finish(false, "no player")
		return
	player.set_physics_process(false)
	_put(target.origin + Vector3.UP * 0.05)


func _physics_process(delta: float) -> void:
	if done:
		return
	if player == null or not is_instance_valid(player):
		_finish(false, "player gone")
		return
	_t += delta
	if not _found:
		var hit := _ground_at(_asked)
		if not hit.is_empty():
			var spot := _best_spot(hit)
			var p: Vector3 = spot["position"]
			var col: Object = spot.get("collider")
			ground_name = str((col as Node).get_path()) if col is Node else (col.get_class() if col else "?")
			moved_by = Vector2(p.x - _asked.x, p.z - _asked.z).length()
			target.origin = p
			_land(p + Vector3.UP * 0.02)
		elif _t > timeout:
			var h := _terrain_height(_asked)
			if not is_nan(h):
				target.origin.y = h
			ground_name = "(no collision found: terrain height)"
			info = "no ground collision after %.1f s" % timeout
			_land(target.origin + Vector3.UP * 0.05)
		else:
			_put(target.origin + Vector3.UP * 0.05)
		return
	_frames_after += 1
	if player.is_on_floor() and _frames_after > 3:
		_finish(true, info if info != "" else "on ground after %.2f s" % _t)
	elif _frames_after > 240:
		_finish(player.is_on_floor(), "not on the floor 2 s after landing")


## The asked spot if it is good ground with room for the player, else the first good spot nearby, else the asked
## spot's own hit.
func _best_spot(first_hit: Dictionary) -> Dictionary:
	var turn := Basis(Vector3.UP, target.basis.get_euler().y)
	for off: Vector2 in NEARBY:
		var at := _asked + turn * Vector3(off.x, 0.0, off.y)
		var hit := first_hit if off == Vector2.ZERO else _ground_at(at)
		if hit.is_empty():
			continue
		var p: Vector3 = hit["position"]
		var n: Vector3 = hit["normal"]
		if n.y < 0.7 or p.y - _asked.y > max_rise or _asked.y - p.y > max_rise * 3.0:
			continue
		if _room_at(p):
			if off != Vector2.ZERO:
				info = "arrival spot blocked; moved %.1f m" % off.length()
			return hit
	info = "no clear spot near the arrival point; used it anyway"
	return first_hit


func _land(at: Vector3) -> void:
	_found = true
	_put(at)
	player.set_physics_process(true)


func _put(at: Vector3) -> void:
	var yaw := target.basis.get_euler().y
	player.global_transform = Transform3D(Basis(Vector3.UP, yaw), at)
	player.velocity = Vector3.ZERO
	var head := player.get_node_or_null(^"head") as Node3D
	if head:
		head.rotation.y = 0.0


func _ground_at(spot: Vector3) -> Dictionary:
	var space := player.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(spot + Vector3.UP * probe_up, spot - Vector3.UP * probe_down,
		1 << (LAYER_WORLD - 1), [player.get_rid()])
	return space.intersect_ray(q)


## True if the player's capsule fits standing at these feet.
func _room_at(feet: Vector3) -> bool:
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = _capsule
	q.transform = Transform3D(Basis.IDENTITY, feet + Vector3.UP * (0.9 + 0.1))
	q.collision_mask = 1 << (LAYER_WORLD - 1)
	q.exclude = [player.get_rid()]
	return player.get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()


## Terrain3D's own height under a point (NAN if there is no Terrain3D or no data there).
func _terrain_height(at: Vector3) -> float:
	var scene: Node = get_tree().current_scene if is_inside_tree() else null
	if scene == null:
		scene = get_parent()
	if scene == null:
		return NAN
	for t: Node in scene.find_children("*", "Terrain3D", true, false):
		var data: Object = t.get("data")
		if data and data.has_method("get_height"):
			var h: float = data.call("get_height", at)
			if not is_nan(h):
				return h
	return NAN


func _finish(ok: bool, why: String) -> void:
	if done:
		return
	done = true
	on_ground = ok
	info = why
	seconds = _t
	if player and is_instance_valid(player):
		player.set_physics_process(true)
	settled.emit(ok, why)
