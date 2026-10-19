class_name NightLife
extends Node3D
## Background creepy-crawlies that come out at night (Claude, Oct 11, 2026). When night_amount rises above
## `on_threshold` it spawns critters from `scenes` a few at a time (away from the player, grown in from
## nothing); when it drops below `off_threshold` (a little lower, so dusk doesn't flicker) they shrink away and
## are removed. Background only: their collision is switched off and they never react or talk.
## Each critter crawls slowly around its own spawn point (cheap: a slice of them moves their goal each frame).
##
## Where they appear: Marker3D nodes in `spawn_group` (their up axis is the surface, so a marker turned onto a
## wall makes wall crawlers), else random spots on the ground inside `area_size` around this node.

signal changed(active: int)

@export var scenes: Array[PackedScene] = []
@export var count: int = 12
@export var on_threshold: float = 0.5
@export var off_threshold: float = 0.42
## Critters spawned per second while filling up.
@export var spawn_rate: float = 4.0
@export var spawn_group: StringName = &"night_spawn"
@export var area_size: Vector3 = Vector3(20.0, 0.0, 20.0)
## Never pop in closer than this to the player.
@export var min_player_distance: float = 5.0
@export var crawl_radius: float = 1.2
@export var crawl_speed: float = 0.25
@export var model_faces_plus_z: bool = true
@export var grow_time: float = 0.8
@export_flags_3d_physics var ground_mask: int = 1
@export var check_interval: float = 0.5
## Animation played on critters that have an AnimationPlayer (first match wins).
@export var crawl_animations: PackedStringArray = PackedStringArray(["crawl-loop", "crawl", "walk-loop", "walk", "idle-loop", "idle"])
@export var rng_seed: int = 0

var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var active: bool = false
var night: float = 0.0
var critters: Array[Node3D] = []

var _anchor: Array[Transform3D] = []   # spawn spot (its basis = the surface it crawls on)
var _offset: PackedVector2Array = PackedVector2Array()
var _goal: PackedVector2Array = PackedVector2Array()
var _scale: PackedFloat32Array = PackedFloat32Array()
var _leaving: PackedByteArray = PackedByteArray()
var _check: float = 0.0
var _spawn_budget: float = 0.0
var _cursor: int = 0
var _spot_ok: bool = false


func _ready() -> void:
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()


func _process(delta: float) -> void:
	step(delta)


## Advances by `delta` seconds (called every frame; tests call it by hand).
func step(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = check_interval
		night = LifeUtil.night_amount(get_tree())
		if not active and night > on_threshold:
			active = true
			LifeEvents.send(&"night", self, {"on": true})
		elif active and night < off_threshold:
			active = false
			LifeEvents.send(&"night", self, {"on": false})
			for i: int in critters.size():
				_leaving[i] = 1
	if active and _alive() < count and not scenes.is_empty():
		_spawn_budget += spawn_rate * delta
		while _spawn_budget >= 1.0 and _alive() < count:
			_spawn_budget -= 1.0
			_spawn_one()
	else:
		_spawn_budget = 0.0
	_crawl(delta)


## Critters on screen (including ones fading out).
func active_count() -> int:
	return critters.size()


func _alive() -> int:
	var n := 0
	for i: int in critters.size():
		if _leaving[i] == 0:
			n += 1
	return n


func _spawn_one() -> void:
	var spot := _pick_spot()
	if not _spot_ok:
		return
	var scene := scenes[rng.randi_range(0, scenes.size() - 1)]
	var c := scene.instantiate() as Node3D
	if c == null:
		return
	_make_background(c)
	c.top_level = true
	add_child(c)
	var ap := LifeUtil.find_animation_player(c)
	if ap and not ap.is_playing():
		LifeUtil.play_best(ap, crawl_animations)
	critters.append(c)
	_anchor.append(spot)
	_offset.append(Vector2.ZERO)
	_goal.append(_random_goal())
	_scale.append(0.0)
	_leaving.append(0)
	c.global_transform = spot.scaled_local(Vector3.ONE * 0.01)
	changed.emit(critters.size())


func _crawl(delta: float) -> void:
	if critters.is_empty():
		return
	# a slice picks new goals
	for k: int in mini(3, critters.size()):
		_cursor = (_cursor + 1) % critters.size()
		if _offset[_cursor].distance_to(_goal[_cursor]) < 0.05 and rng.randf() < 0.3:
			_goal[_cursor] = _random_goal()
	var i := 0
	var removed := false
	while i < critters.size():
		var c := critters[i]
		if not is_instance_valid(c):
			_remove(i)
			removed = true
			continue
		if _leaving[i] == 1:
			_scale[i] = maxf(_scale[i] - delta / maxf(grow_time, 0.01), 0.0)
			if _scale[i] <= 0.0:
				c.queue_free()
				_remove(i)
				removed = true
				continue
		else:
			_scale[i] = minf(_scale[i] + delta / maxf(grow_time, 0.01), 1.0)
		var to := _goal[i] - _offset[i]
		var moved := Vector2.ZERO
		if to.length() > 0.01:
			moved = to.normalized() * minf(crawl_speed * delta, to.length())
			_offset[i] += moved
		var a := _anchor[i]
		var local := Vector3(_offset[i].x, 0.0, _offset[i].y)
		var t := a
		t.origin = a * local
		if moved.length() > 0.0001:
			var yaw := LifeUtil.yaw_for(Vector3(moved.x, 0.0, moved.y), model_faces_plus_z)
			t.basis = a.basis * Basis(Vector3.UP, yaw)
		else:
			t.basis = c.global_transform.basis.orthonormalized()
		c.global_transform = Transform3D(t.basis.orthonormalized().scaled_local(Vector3.ONE * maxf(_scale[i], 0.01)), t.origin)
		i += 1
	if removed:
		changed.emit(critters.size())


func _remove(i: int) -> void:
	critters.remove_at(i)
	_anchor.remove_at(i)
	_offset.remove_at(i)
	_goal.remove_at(i)
	_scale.remove_at(i)
	_leaving.remove_at(i)


func _random_goal() -> Vector2:
	var a := rng.randf() * TAU
	return Vector2(cos(a), sin(a)) * sqrt(rng.randf()) * crawl_radius


## A spawn spot away from the player: a marker of the spawn group, else the ground in the area.
func _pick_spot() -> Transform3D:
	_spot_ok = false
	var player := LifeUtil.player(get_tree())
	var markers := get_tree().get_nodes_in_group(spawn_group)
	for attempt: int in 8:
		var t := Transform3D()
		if not markers.is_empty():
			var m := markers[rng.randi_range(0, markers.size() - 1)] as Node3D
			if m == null:
				continue
			t = m.global_transform.orthonormalized()
		else:
			var h := area_size * 0.5
			var p := global_position + Vector3(rng.randf_range(-h.x, h.x), 0.0, rng.randf_range(-h.z, h.z))
			var g := LifeUtil.ground_height(self, p, 2.0, 4.0, ground_mask)
			p.y = g if not is_nan(g) else global_position.y
			t = Transform3D(Basis.IDENTITY, p)
		if player and player.global_position.distance_to(t.origin) < min_player_distance:
			continue
		_spot_ok = true
		return t
	return Transform3D()


## Background only: no collision, no talking, no use prompts.
func _make_background(n: Node) -> void:
	if n is CollisionObject3D:
		(n as CollisionObject3D).collision_layer = 0
		(n as CollisionObject3D).collision_mask = 0
	if n is Area3D:
		(n as Area3D).monitoring = false
		(n as Area3D).monitorable = false
	for g: StringName in [&"usable", &"reactors", LifeUtil.ACTOR_GROUP, &"player"]:
		if n.is_in_group(g):
			n.remove_from_group(g)
	if n is ProximityTrigger:
		(n as ProximityTrigger).enabled = false
	for c: Node in n.get_children():
		_make_background(c)
