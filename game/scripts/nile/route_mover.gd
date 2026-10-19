class_name NileRouteMover
extends Node3D
## Walks or flies a model along a route of points (nile assembly, Oct 11, 2026): the caravans of lantern-backs on the
## causeway and the processional road, and the sky leviathans on their drift loop high over the dunes.
##  - `points`: the route in Godot world coordinates. `closed`: loop forever; otherwise walk to the end and back.
##  - The path is smoothed (Catmull-Rom), the model turns to face where it goes (front = +Z, like every piece here).
##  - `ground_follow`: y comes from the region's Terrain3D heights (no physics needed, works anywhere in the region)
##    plus `height_offset`; otherwise y comes from the points (flyers).
##  - `start_offset`: metres along the route where this one starts (so a caravan's beasts walk in a line).
##  - Plays `move_clip` while moving; at each end it rests `rest_time` seconds playing `rest_clip`.
## Far from the camera (beyond `sleep_radius`) it still moves, but only every 10th frame (cheap).

@export var points: PackedVector3Array = PackedVector3Array()
@export var closed: bool = false
@export var speed: float = 0.6
@export var start_offset: float = 0.0
@export var ground_follow: bool = true
@export var height_offset: float = 0.0
@export var bob_amount: float = 0.0
@export var move_clip: PackedStringArray = PackedStringArray(["walk"])
@export var rest_clip: PackedStringArray = PackedStringArray(["sit", "idle"])
@export var rest_time: float = 20.0
@export var sleep_radius: float = 400.0
@export var turn_rate: float = 2.0

var distance: float = 0.0            ## metres travelled along the route (position = distance mod length)
var direction: float = 1.0
var length: float = 0.0
var anim: AnimationPlayer
var _cum: PackedFloat32Array = PackedFloat32Array()
var _rest: float = 0.0
var _terrain_data: Object
var _skip: int = 0
var _acc: float = 0.0
var _resting: bool = false


func _ready() -> void:
	anim = _find_anim(self)
	_build()
	distance = clampf(start_offset, 0.0, length) if not closed else fposmod(start_offset, maxf(length, 0.001))
	var t: Node = _find_up_terrain()
	if t:
		_terrain_data = t.get("data")
	_place(0.0, true)
	_play(move_clip)


func _find_up_terrain() -> Node:
	var n: Node = get_parent()
	while n:
		var t := n.find_child("Terrain3D", true, false)
		if t:
			return t
		n = n.get_parent()
	return null


func _build() -> void:
	_cum.resize(points.size())
	length = 0.0
	for i: int in points.size():
		if i > 0:
			length += points[i].distance_to(points[i - 1])
		_cum[i] = length
	if closed and points.size() > 1:
		length += points[points.size() - 1].distance_to(points[0])


func _physics_process(delta: float) -> void:
	_acc += delta
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	if cam and cam.global_position.distance_to(global_position) > sleep_radius:
		_skip += 1
		if _skip < 10:
			return
	_skip = 0
	var dt := _acc
	_acc = 0.0
	if points.size() < 2:
		return
	if _rest > 0.0:
		_rest -= dt
		if _rest <= 0.0:
			_resting = false
			_play(move_clip)
		return
	distance += speed * dt * direction
	if not closed:
		if distance >= length or distance <= 0.0:
			distance = clampf(distance, 0.0, length)
			direction = -direction
			_rest = rest_time
			_resting = true
			_play(rest_clip)
	_place(dt, false)


## Point and heading at `d` metres along the (smoothed) route.
func sample(d: float) -> Vector3:
	var n := points.size()
	if n == 0:
		return global_position
	if closed:
		d = fposmod(d, length)
	else:
		d = clampf(d, 0.0, length)
	var i := 0
	while i < n - 1 and _cum[i + 1] < d:
		i += 1
	var a := points[i]
	var b := points[(i + 1) % n] if (closed or i + 1 < n) else points[i]
	var seg_len := maxf(a.distance_to(b), 0.001)
	var t := clampf((d - _cum[i]) / seg_len, 0.0, 1.0)
	var p0 := points[(i - 1 + n) % n] if (closed or i > 0) else a
	var p3 := points[(i + 2) % n] if (closed or i + 2 < n) else b
	var tt := t * t
	var ttt := tt * t
	return 0.5 * ((2.0 * a) + (-p0 + b) * t + (2.0 * p0 - 5.0 * a + 4.0 * b - p3) * tt + (-p0 + 3.0 * a - 3.0 * b + p3) * ttt)


func _place(dt: float, snap: bool) -> void:
	var p := sample(distance)
	var ahead := sample(distance + 2.0 * direction)
	if ground_follow and _terrain_data:
		var h := float(_terrain_data.call("get_height", Vector3(p.x, 0.0, p.z)))
		if not is_nan(h):
			p.y = h + height_offset
	else:
		p.y += height_offset
	if bob_amount > 0.0:
		p.y += sin(float(Time.get_ticks_msec()) * 0.0007 + start_offset) * bob_amount
	global_position = p
	var fwd := Vector3(ahead.x - p.x, 0.0, ahead.z - p.z)
	if fwd.length() > 0.01:
		var yaw := atan2(fwd.x, fwd.z)
		rotation.y = yaw if snap else lerp_angle(rotation.y, yaw, 1.0 - exp(-turn_rate * maxf(dt, 0.0)))


func _play(names: PackedStringArray) -> void:
	if anim == null:
		return
	for n: String in names:
		if anim.has_animation(n):
			if anim.current_animation != n:
				anim.play(n, 0.4)
				anim.seek(randf() * anim.get_animation(n).length, true)
			return


func is_resting() -> bool:
	return _resting


func _find_anim(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var a := _find_anim(c)
		if a:
			return a
	return null
