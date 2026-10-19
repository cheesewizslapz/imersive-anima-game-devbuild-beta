class_name DemoWalker
extends CharacterBody3D
## Stand-in player for the life demo (Claude, Oct 11, 2026): walks a loop of waypoints, pauses at each one,
## and presses "use" where a waypoint asks for it. It has what the life pieces read from the real Player:
## group "player", physics layer 2 (so ReactZones fire), `velocity`, `idle_time`, and the `used` signal.

signal used(target: Node)
## Reached waypoint `index` (the demo uses it to celebrate at the terminal).
signal reached(index: int)

## The loop, in world coordinates. Each point: x, y, z = where; the walker pauses there.
@export var waypoints: Array[Vector3] = []
## Seconds to stand at each waypoint.
@export var pause_time: float = 2.5
## Waypoint indexes where it presses E (uses the nearest usable thing).
@export var use_at: PackedInt32Array = PackedInt32Array()
@export var speed: float = 2.6
@export var running: bool = true

var idle_time: float = 0.0
var index: int = 0
var laps: int = 0

var _pause: float = 0.0
var _gravity: float = 9.8


func _ready() -> void:
	add_to_group(&"player")
	collision_layer = (1 << (LifeUtil.LAYER_WORLD - 1)) | (1 << (LifeUtil.LAYER_PLAYER - 1))
	collision_mask = 1 << (LifeUtil.LAYER_WORLD - 1)
	_gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
	if get_child_count() == 0 or not _has_shape():
		var col := CollisionShape3D.new()
		var cap := CapsuleShape3D.new()
		cap.radius = 0.3
		cap.height = 1.8
		col.shape = cap
		col.position = Vector3(0, 0.9, 0)
		add_child(col)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	var flat := Vector3.ZERO
	if running and not waypoints.is_empty():
		if _pause > 0.0:
			_pause -= delta
		else:
			var goal := waypoints[index]
			var to := LifeUtil.flat(goal - global_position)
			if to.length() < 0.25:
				_pause = pause_time
				reached.emit(index)
				if use_at.has(index):
					_use_nearest()
				index = (index + 1) % waypoints.size()
				if index == 0:
					laps += 1
			else:
				flat = to.normalized() * speed
				rotation.y = lerp_angle(rotation.y, atan2(-flat.x, -flat.z), 1.0 - exp(-8.0 * delta))
	velocity.x = flat.x
	velocity.z = flat.z
	move_and_slide()
	if flat.length() > 0.05:
		idle_time = 0.0
	else:
		idle_time += delta


## The same pick as the Player: the closest node in group "usable" (with a use() method) within 3.2 m.
func _use_nearest() -> void:
	var best: Node = null
	var best_d := 3.2
	for n: Node in get_tree().get_nodes_in_group(&"usable"):
		var n3 := n as Node3D
		if n3 == null or not n.has_method("use"):
			continue
		var p: Vector3 = n.call("interact_position") if n.has_method("interact_position") else n3.global_position
		var d := p.distance_to(global_position + Vector3(0, 1.0, 0))
		if d < best_d:
			best_d = d
			best = n
	if best:
		best.call("use")
		used.emit(best)


func _has_shape() -> bool:
	for c: Node in get_children():
		if c is CollisionShape3D:
			return true
	return false
