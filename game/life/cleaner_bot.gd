class_name CleanerBot
extends Node3D
## A small cleaning robot with a quirky chore routine (Claude, Oct 11, 2026). It picks a dirty spot, drives
## there, "cleans" (spins its brush, wobbles, scrubs in a little circle), sometimes bumps into things and
## backs up, sometimes gets stuck and wiggles free, and never quite finishes (spots get dirty again, and it
## often goes back for a bit it missed). When its battery runs low it drives home to its dock and charges.
## It talks through a ProximityTrigger child ("cleaner_bot" or "mop_bot" lines: bump, stuck, low battery...).
##
## Set up: a Node3D with this script; the model as children. A child named "brush" spins while cleaning;
## a child named "body" wobbles (else the first child with a mesh). Pieces from Blender face +Z in Godot.
## Dock: set `dock` (a Marker3D on a charging pad), or `dock_position`; if neither is set it looks for the
## hub's station_bot_dock and takes a free pad, else it uses where it started.
## Driving: follows the navigation mesh with a NavigationAgent3D when the level has one, otherwise drives in
## straight lines (with one detour around `avoid_center` / `avoid_radius`, e.g. the pit) and feels for
## obstacles with a short ray.

signal state_changed(state: int)
signal docked
signal battery_low

enum State { PICK, DRIVE, CLEAN, BUMP, STUCK, RETURN, CHARGE, PAUSE }
const STATE_NAMES: PackedStringArray = ["pick", "drive", "clean", "bump", "stuck", "return", "charge", "pause"]

## Charging pads of the hub's station_bot_dock, in the dock's own space (Godot, metres). From its manifest.
const HUB_DOCK_PADS: Array[Vector3] = [Vector3(-1.36, 0.17, -0.17), Vector3(-0.36, 0.17, -0.17), Vector3(0.64, 0.17, -0.17)]

## Sayings kind ("cleaner_bot" or "mop_bot").
@export var kind: String = "cleaner_bot"

@export_group("Dock")
@export var dock: Node3D
@export var dock_position: Vector3 = Vector3.ZERO
## Which pad of the hub dock to use (-1 = the first free one).
@export var dock_pad: int = -1
## Facing while charging (it parks facing +Z: out of the dock, toward the room).
@export var dock_facing: Vector3 = Vector3(0.0, 0.0, 1.0)

@export_group("Work")
## Where it cleans: random spots within work_radius of work_center (unless dirty spots are given).
@export var work_center: Vector3 = Vector3.ZERO
## Use where it starts as the work centre.
@export var work_center_is_spawn: bool = true
@export var work_radius: float = 7.0
## Fixed dirty spots in world coordinates. Nodes in group "dirty_spots" are used too.
@export var dirty_spots: Array[Vector3] = []
## How many random spots to make when none are given.
@export var random_spot_count: int = 8
## A round area it keeps out of (the pit: Godot (0, 0, 1), radius 5.6). Radius 0 = none.
@export var avoid_center: Vector3 = Vector3.ZERO
@export var avoid_radius: float = 0.0
@export var clean_time: Vector2 = Vector2(3.0, 7.0)
## Chance it decides it missed a bit and scrubs right next to the spot again.
@export_range(0.0, 1.0) var missed_bit_chance: float = 0.35

@export_group("Driving")
@export var drive_speed: float = 0.9
@export var turn_speed: float = 3.5
@export_flags_3d_physics var bump_mask: int = 7
@export_flags_3d_physics var ground_mask: int = 1
@export var bump_distance: float = 0.45
@export var bump_probe_height: float = 0.15
## Chance per trip of getting stuck for a moment (it wiggles free).
@export_range(0.0, 1.0) var stuck_chance: float = 0.12
@export var stuck_time: Vector2 = Vector2(1.5, 3.5)
@export var use_navigation: bool = true

@export_group("Battery")
## Start charge (0..1). Negative = random 0.5..1.
@export var start_battery: float = -1.0
## Battery used per second while driving / cleaning / standing.
@export var drain_drive: float = 0.008
@export var drain_clean: float = 0.012
@export var drain_idle: float = 0.002
@export var charge_rate: float = 0.06
@export_range(0.0, 1.0) var low_battery: float = 0.2

@export_group("Parts")
@export var brush_name: String = "brush"
@export var body_name: String = "body"
@export var brush_speed: float = 18.0
@export var auto_trigger: bool = true
@export var rng_seed: int = 0

var state: State = State.PICK
var battery: float = 1.0
var target: Vector3 = Vector3.ZERO
var dock_point: Vector3 = Vector3.ZERO
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var trigger: ProximityTrigger
var agent: NavigationAgent3D
var brush: Node3D
var body: Node3D
## Own clock (seconds); tests step it by hand through step().
var clock: float = 0.0
## Counters, handy for tests and debugging.
var bumps: int = 0
var stucks: int = 0
var cleans: int = 0
var charges: int = 0

var _spots: Array[Vector3] = []
var _dirt: PackedFloat32Array = PackedFloat32Array()
var _spot_i: int = -1
var _timer: float = 0.0
var _waypoints: Array[Vector3] = []
var _stuck_at: float = -1.0
var _progress_d: float = INF
var _progress_t: float = 0.0
var _back_dir: Vector3 = Vector3.ZERO
var _turn_to: float = 0.0
var _exclude: Array[RID] = []
var _body_base: Transform3D = Transform3D.IDENTITY
var _wobble: float = 0.0
var _y_target: float = NAN
var _using_nav: bool = false
var _scrub_angle: float = 0.0
var _probe_timer: float = 0.0
var _ground_timer: float = 0.0


func _ready() -> void:
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	LifeUtil.register_actor(self, kind)
	battery = start_battery if start_battery >= 0.0 else rng.randf_range(0.5, 1.0)
	if work_center_is_spawn:
		work_center = global_position
	brush = LifeUtil.find_part(self, brush_name)
	body = LifeUtil.find_part(self, body_name)
	if body == null:
		for c: Node in get_children():
			if c is Node3D and c != brush and not (c is ProximityTrigger) and not LifeUtil.meshes_under(c, 3).is_empty():
				body = c as Node3D
				break
	if body:
		_body_base = body.transform
	_exclude = LifeUtil.own_rids(self)
	trigger = LifeUtil.trigger_of(self)
	if trigger == null and auto_trigger and SayingsBook.shared().has_kind(kind):
		trigger = ProximityTrigger.new()
		trigger.name = "Talk"
		trigger.kind = kind
		trigger.radius = 2.0
		trigger.cooldown = 12.0
		trigger.say_chance = 0.6
		trigger.listen_groups = PackedStringArray([String(LifeUtil.ACTOR_GROUP)])
		add_child(trigger)
	_find_dock()
	_make_spots()
	_enter(State.PICK, rng.randf_range(0.3, 1.5))


func _physics_process(delta: float) -> void:
	step(delta)


## Advances the bot by `delta` seconds (called every physics frame; tests call it by hand).
func step(delta: float) -> void:
	clock += delta
	_timer -= delta
	_regrow_dirt(delta)
	match state:
		State.PICK:
			_drain(drain_idle, delta)
			if _timer <= 0.0:
				_pick_spot()
		State.DRIVE, State.RETURN:
			_drain(drain_drive, delta)
			_drive(delta)
		State.CLEAN:
			_drain(drain_clean, delta)
			_clean(delta)
		State.BUMP:
			_drain(drain_idle, delta)
			_back_up(delta)
		State.STUCK:
			_drain(drain_idle, delta)
			_wiggle(delta)
		State.CHARGE:
			_charge(delta)
		State.PAUSE:
			if _timer <= 0.0:
				_enter(State.PICK, 0.2)
	if battery < low_battery and state in [State.PICK, State.DRIVE, State.CLEAN, State.PAUSE]:
		_go_home()
	_spin_brush(delta)
	_ground(delta)


func state_name() -> String:
	return STATE_NAMES[state]


## The dirty spots it knows about (world positions) and how dirty each is (0..1).
func spots() -> Array[Vector3]:
	return _spots


func dirt() -> PackedFloat32Array:
	return _dirt


# --- chores ---------------------------------------------------------------------------------------------

func _pick_spot() -> void:
	if _spots.is_empty():
		_enter(State.PAUSE, 2.0)
		return
	# dirtier spots win more often; never the one it just did (unless it's the only one)
	var total := 0.0
	for i: int in _spots.size():
		if i != _spot_i or _spots.size() == 1:
			total += _dirt[i] + 0.05
	var r := rng.randf() * total
	var pick := 0
	for i: int in _spots.size():
		if i == _spot_i and _spots.size() > 1:
			continue
		r -= _dirt[i] + 0.05
		pick = i
		if r <= 0.0:
			break
	_spot_i = pick
	_drive_to(_spots[pick], State.DRIVE)


func _drive_to(p: Vector3, as_state: State) -> void:
	target = p
	_plan_route()
	_progress_d = INF
	_progress_t = clock
	_stuck_at = clock + rng.randf_range(1.0, 6.0) if rng.randf() < stuck_chance else -1.0
	_enter(as_state)


func _clean(delta: float) -> void:
	_wobble = 1.0
	# scrub in a little circle around the spot
	_scrub_angle += delta * 2.2
	var c := target + Vector3(cos(_scrub_angle), 0.0, sin(_scrub_angle)) * 0.22
	var to := LifeUtil.flat(c - global_position)
	if to.length() > 0.02:
		global_position += to.normalized() * minf(drive_speed * 0.35 * delta, to.length())
		_face(to, delta)
	if _spot_i >= 0:
		_dirt[_spot_i] = maxf(_dirt[_spot_i] - delta * 0.25, 0.12)   # never quite spotless
	if _timer > 0.0:
		return
	cleans += 1
	if _spot_i >= 0 and rng.randf() < missed_bit_chance:
		# "missed a bit": scrub right next to it again
		_say("done", 0.4)
		var a := rng.randf() * TAU
		_drive_to(target + Vector3(cos(a), 0.0, sin(a)) * 0.6, State.DRIVE)
		return
	_say("done", 0.35)
	_enter(State.PAUSE, rng.randf_range(0.5, 2.0))


func _go_home() -> void:
	battery_low.emit()
	_say("low_battery", 1.0)
	_drive_to(dock_point, State.RETURN)


func _charge(delta: float) -> void:
	_wobble = 0.0
	battery = minf(battery + charge_rate * delta, 1.0)
	_face(dock_facing, delta)
	global_position = global_position.lerp(Vector3(dock_point.x, global_position.y, dock_point.z), 1.0 - exp(-4.0 * delta))
	if battery >= 0.999:
		_say("charged", 1.0)
		_enter(State.PICK, rng.randf_range(0.5, 2.0))


# --- driving --------------------------------------------------------------------------------------------

func _drive(delta: float) -> void:
	_wobble = 0.25
	var left := LifeUtil.flat_distance(global_position, target)
	if left < 0.25 or (_using_nav and agent.is_navigation_finished()):
		_arrived()
		return
	var goal := _next_point()
	var to := LifeUtil.flat(goal - global_position)
	var dist := to.length()
	if not _using_nav and dist < 0.25 and _waypoints.size() > 1:
		_waypoints.pop_front()
		return
	if dist < 0.01:
		to = LifeUtil.flat(target - global_position)
		dist = to.length()
	# random "stuck" moment
	if _stuck_at > 0.0 and clock >= _stuck_at:
		_stuck_at = -1.0
		_get_stuck()
		return
	# no progress for a while = really stuck
	if left < _progress_d - 0.15:
		_progress_d = left
		_progress_t = clock
	elif clock - _progress_t > 3.0:
		_progress_t = clock
		_get_stuck()
		return
	var dir := to / maxf(dist, 0.001)
	# feel for obstacles (not in the last stretch: spots by a wall, or the dock itself)
	_probe_timer -= delta
	if left > 0.9 and _probe_timer <= 0.0:
		_probe_timer = 0.05   # 20 feels a second
		if _bumped(dir):
			_bump(dir)
			return
	var slow := 0.5 if battery < 0.05 else 1.0
	var turn_ok := clampf(_forward().dot(dir), 0.0, 1.0)   # slows down for sharp turns, like a real little bot
	global_position += dir * drive_speed * slow * delta * (0.25 + 0.75 * turn_ok)
	_face(dir, delta)


func _arrived() -> void:
	if state == State.RETURN:
		charges += 1
		docked.emit()
		_enter(State.CHARGE)
		return
	_scrub_angle = rng.randf() * TAU
	_enter(State.CLEAN, rng.randf_range(clean_time.x, clean_time.y))


func _bumped(dir: Vector3) -> bool:
	var from := global_position + Vector3.UP * bump_probe_height
	var hit := LifeUtil.ray(self, from, from + dir * bump_distance, bump_mask, _exclude)
	return not hit.is_empty()


func _bump(dir: Vector3) -> void:
	bumps += 1
	_say("bump", 0.6)
	LifeEvents.send(&"bump", self, {"bot": self})
	_back_dir = -dir
	_turn_to = rotation.y + rng.randf_range(1.0, 2.1) * (1.0 if rng.randf() < 0.5 else -1.0)
	_wobble = 1.0
	_enter(State.BUMP, rng.randf_range(0.6, 0.9))


func _back_up(delta: float) -> void:
	global_position += _back_dir * drive_speed * 0.6 * delta
	rotation.y = lerp_angle(rotation.y, _turn_to, 1.0 - exp(-4.0 * delta))
	if _timer > 0.0:
		return
	# detour: a short leg sideways, then carry on to where it was going
	var side := Vector3.BACK.rotated(Vector3.UP, _turn_to)   # +Z is "forward" for pieces from Blender
	if not _bumped(side):
		_waypoints.push_front(global_position + side * 0.9)
	_progress_d = INF
	_progress_t = clock
	_enter(State.RETURN if target.is_equal_approx(dock_point) else State.DRIVE)


func _get_stuck() -> void:
	stucks += 1
	_say("stuck", 0.7)
	_enter(State.STUCK, rng.randf_range(stuck_time.x, stuck_time.y))


func _wiggle(delta: float) -> void:
	_wobble = 1.0
	rotation.y += sin(clock * 16.0) * 1.6 * delta
	global_position += _forward() * sin(clock * 11.0) * 0.12 * delta
	if _timer > 0.0:
		return
	# free! re-plan from here
	_plan_route()
	_progress_d = INF
	_progress_t = clock
	_enter(State.RETURN if target.is_equal_approx(dock_point) else State.DRIVE)


func _next_point() -> Vector3:
	if _using_nav and agent:
		return agent.get_next_path_position()
	return _waypoints[0] if not _waypoints.is_empty() else target


func _plan_route() -> void:
	_waypoints.clear()
	_using_nav = false
	if use_navigation and is_inside_tree() and _has_navmesh():
		if agent == null:
			agent = NavigationAgent3D.new()
			agent.name = "Nav"
			agent.path_desired_distance = 0.3
			agent.target_desired_distance = 0.25
			agent.avoidance_enabled = false
			add_child(agent)
		agent.target_position = target
		_using_nav = true
		return
	# straight line, with one detour around the keep-out circle if the line crosses it
	if avoid_radius > 0.0:
		var a := LifeUtil.flat(global_position)
		var b := LifeUtil.flat(target)
		var c := LifeUtil.flat(avoid_center)
		var ab := b - a
		var t := clampf((c - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
		var closest := a + ab * t
		if closest.distance_to(c) < avoid_radius and t > 0.0 and t < 1.0:
			var side := (closest - c)
			if side.length() < 0.01:
				side = Vector3(-ab.z, 0.0, ab.x)
			var around := c + side.normalized() * (avoid_radius + 0.8)
			_waypoints.append(Vector3(around.x, global_position.y, around.z))
	_waypoints.append(target)


func _has_navmesh() -> bool:
	var map := get_world_3d().navigation_map
	return NavigationServer3D.map_get_iteration_id(map) > 0 and not NavigationServer3D.map_get_regions(map).is_empty()


# --- looks and small helpers -------------------------------------------------------------------------------

func _spin_brush(delta: float) -> void:
	if brush:
		var spd := brush_speed if state == State.CLEAN else (brush_speed * 0.35 if state in [State.DRIVE, State.RETURN] else 0.0)
		brush.rotate_y(spd * delta)
	if body:
		var w := _wobble * (0.05 if state != State.STUCK else 0.12)
		var t := clock
		body.transform = _body_base * Transform3D(Basis.from_euler(Vector3(sin(t * 9.0) * w, 0.0, sin(t * 13.0) * w)), Vector3(0.0, absf(sin(t * 7.0)) * w * 0.3, 0.0))


func _ground(delta: float) -> void:
	var near_dock := LifeUtil.flat_distance(global_position, dock_point) < 0.7 and state in [State.RETURN, State.CHARGE]
	if near_dock:
		_y_target = dock_point.y
	else:
		_ground_timer -= delta
		if _ground_timer <= 0.0:
			_ground_timer = 0.05
			var h := LifeUtil.ground_height(self, global_position, 0.5, 2.0, ground_mask, _exclude)
			if not is_nan(h):
				_y_target = h
	if not is_nan(_y_target):
		global_position.y = lerpf(global_position.y, _y_target, 1.0 - exp(-12.0 * delta))


func _drain(rate: float, delta: float) -> void:
	battery = maxf(battery - rate * delta, 0.0)


func _regrow_dirt(delta: float) -> void:
	for i: int in _dirt.size():
		if i != _spot_i or state != State.CLEAN:
			_dirt[i] = minf(_dirt[i] + delta * 0.004, 1.0)


func _face(dir: Vector3, delta: float) -> void:
	var d := LifeUtil.flat(dir)
	if d.length() < 0.001:
		return
	rotation.y = lerp_angle(rotation.y, LifeUtil.yaw_for(d, true), 1.0 - exp(-turn_speed * delta))


func _forward() -> Vector3:
	return global_transform.basis.z.normalized()


func _say(event: String, chance: float) -> void:
	if trigger and rng.randf() < chance:
		trigger.say_event(event)


func _enter(s: State, seconds: float = 0.0) -> void:
	var changed := s != state
	state = s
	_timer = seconds
	if changed:
		state_changed.emit(s)


func _find_dock() -> void:
	if dock:
		dock_point = dock.global_position
		return
	if dock_position != Vector3.ZERO:
		dock_point = dock_position
		return
	# the hub's dock station: take a free pad
	var stations := get_tree().root.find_children("station_bot_dock*", "Node3D", true, false)
	if not stations.is_empty():
		var st := stations[0] as Node3D
		var taken: Array[int] = []
		for n: Node in get_tree().get_nodes_in_group(&"life_bots"):
			if n != self and n.has_meta(&"dock_pad"):
				taken.append(int(n.get_meta(&"dock_pad")))
		var pad := dock_pad
		if pad < 0:
			pad = 0
			while taken.has(pad) and pad < HUB_DOCK_PADS.size() - 1:
				pad += 1
		pad = clampi(pad, 0, HUB_DOCK_PADS.size() - 1)
		set_meta(&"dock_pad", pad)
		add_to_group(&"life_bots")
		dock_point = st.global_transform * HUB_DOCK_PADS[pad]
		dock_facing = st.global_transform.basis.z
		return
	dock_point = global_position


func _make_spots() -> void:
	_spots.clear()
	_spots.append_array(dirty_spots)
	for n: Node in get_tree().get_nodes_in_group(&"dirty_spots"):
		if n is Node3D:
			_spots.append((n as Node3D).global_position)
	if _spots.is_empty():
		var tries := 0
		while _spots.size() < random_spot_count and tries < random_spot_count * 20:
			tries += 1
			var a := rng.randf() * TAU
			var r := sqrt(rng.randf()) * work_radius
			var p := work_center + Vector3(cos(a) * r, 0.0, sin(a) * r)
			if avoid_radius > 0.0 and LifeUtil.flat_distance(p, avoid_center) < avoid_radius + 0.5:
				continue
			_spots.append(p)
	_dirt.resize(_spots.size())
	for i: int in _spots.size():
		_dirt[i] = rng.randf_range(0.4, 1.0)
