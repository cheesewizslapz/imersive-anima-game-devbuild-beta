class_name Wanderer
extends Node3D
## Pets and small creatures pottering about (Claude, Oct 11, 2026): idle, wander within a home radius, look at
## the player, flee (optional), sleep at night or nap now and then. Snaps to the ground with a ray, steps
## around obstacles with a few short rays, and plays animations by name when it has an AnimationPlayer
## (idle-loop / walk-loop / sleep-loop, with sensible fallbacks); without one it bobs, breathes and curls up
## in code so plain placeholder meshes still look alive.
##
## Set up: a Node3D with this script, the creature model as a child. It never leaves `home_radius` around
## where it started. Facing: pieces from Blender face +Z in Godot (`model_faces_plus_z`).
## Talks through a ProximityTrigger child (made automatically when sayings.json has its `kind`).
## Uses the navigation mesh when the level has one (paths around walls, up the stairs), else straight lines.

signal state_changed(state: int)
signal arrived(where: Vector3)

enum State { IDLE, WANDER, LOOK, FLEE, SLEEP, GOTO, SIT }
const STATE_NAMES: PackedStringArray = ["idle", "wander", "look", "flee", "sleep", "goto", "sit"]

## Sayings kind for its trigger and how others recognise it ("creature", "pet", "npc"...).
@export var kind: String = "creature"

@export_group("Home")
## Home is where it stands when the game starts; untick to use home_position instead.
@export var home_is_spawn: bool = true
@export var home_position: Vector3 = Vector3.ZERO
## It never goes further than this from home (metres, measured flat).
@export var home_radius: float = 6.0

@export_group("Speed")
@export var walk_speed: float = 1.0
@export var run_speed: float = 3.0
@export var acceleration: float = 6.0
@export var turn_speed: float = 7.0
## Pieces from Blender face -Y there, which is +Z in Godot. Untick for models that face Godot's -Z.
@export var model_faces_plus_z: bool = true

@export_group("Behaviour")
## Seconds it stands around between walks (random between x and y).
@export var idle_time: Vector2 = Vector2(1.5, 5.0)
## How far one little walk goes (random between x and y metres).
@export var wander_distance: Vector2 = Vector2(1.5, 4.5)
## Turns to watch the player inside this distance (0 = never).
@export var look_radius: float = 3.5
@export var look_time: Vector2 = Vector2(1.5, 4.0)
## Runs away when the player comes this close (0 = never flees).
@export var flee_radius: float = 0.0
@export var flee_distance: float = 3.5
@export var sleeps_at_night: bool = true
## night_amount at or above this means bedtime.
@export_range(0.0, 1.0) var night_threshold: float = 0.65
## Chance that a pause turns into a nap (day or night).
@export_range(0.0, 1.0) var nap_chance: float = 0.05
@export var nap_time: Vector2 = Vector2(8.0, 20.0)

@export_group("Ground and obstacles")
@export_flags_3d_physics var ground_mask: int = 1
@export_flags_3d_physics var obstacle_mask: int = 1
@export var snap_to_ground: bool = true
## Ground ray starts this far above the feet, so it climbs steps up to this height (pit steps are 0.3 m).
@export var step_height: float = 0.6
## Obstacle rays run at this height (above a step, below a table top).
@export var probe_height: float = 0.45
@export var look_ahead: float = 0.7
@export var use_navigation: bool = true

@export_group("Animation")
@export var anim_idle: PackedStringArray = PackedStringArray(["idle-loop", "idle"])
@export var anim_walk: PackedStringArray = PackedStringArray(["walk-loop", "walk", "move", "run"])
@export var anim_run: PackedStringArray = PackedStringArray(["run-loop", "run", "walk-loop", "walk"])
@export var anim_sleep: PackedStringArray = PackedStringArray(["sleep-loop", "sleep", "rest", "lie", "idle-loop", "idle"])
@export var anim_sit: PackedStringArray = PackedStringArray(["sit-loop", "sit", "idle-loop", "idle"])
## The part that bobs and squashes in code (when no animation fits). Empty = the first child with a mesh.
@export var visual: Node3D
@export var procedural_motion: bool = true
@export var hop_height: float = 0.05

@export_group("Talk")
## Makes a ProximityTrigger child (if it has none) that talks with this kind's lines and greets others.
@export var auto_trigger: bool = true
@export var talk_cooldown: float = 14.0
@export_range(0.0, 1.0) var talk_chance: float = 0.7
## 0 = random every run; any other number gives the same behaviour every run (tests).
@export var rng_seed: int = 0

var state: State = State.IDLE
var target: Vector3 = Vector3.ZERO
var home: Vector3 = Vector3.ZERO
var night: float = 0.0
var speed_now: float = 0.0
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var anim_player: AnimationPlayer
var trigger: ProximityTrigger
## Own clock in seconds (tests step it by hand through step()).
var clock: float = 0.0
## Set while sleeping because it is night (as opposed to a nap).
var sleeping_for_night: bool = false

var _timer: float = 0.0
var _night_timer: float = 0.0
var _look_cooldown: float = 0.0
var _path: PackedVector3Array = PackedVector3Array()
var _path_i: int = 0
var _then: State = State.IDLE
var _run: bool = false
var _visual_base: Transform3D = Transform3D.IDENTITY
var _base_rot: Basis = Basis.IDENTITY
var _base_scale: Vector3 = Vector3.ONE
var _vis_pos: Vector3 = Vector3.ZERO
var _vis_scale: Vector3 = Vector3.ONE
var _vis_tilt: float = 0.0
var _blocked: float = 0.0
var _y_target: float = NAN
var _perch_y: float = NAN
var _ground_timer: float = 0.0
var _exclude: Array[RID] = []
var _anim_state: int = -1
var _anim_found: bool = false
var _spin: float = 0.0
var _hop: float = 0.0
var _side: float = 1.0
var _avoid_timer: float = 0.0
var _raw_dir: Vector3 = Vector3.ZERO
var _steer_dir: Vector3 = Vector3.ZERO


func _ready() -> void:
	if rng_seed != 0:
		rng.seed = rng_seed
	else:
		rng.randomize()
	_side = 1.0 if rng.randf() < 0.5 else -1.0
	home = global_position if home_is_spawn else home_position
	LifeUtil.register_actor(self, kind)
	anim_player = LifeUtil.find_animation_player(self)
	if visual == null:
		visual = _guess_visual()
	if visual:
		_visual_base = visual.transform
		_base_rot = _visual_base.basis.orthonormalized()
		_base_scale = _visual_base.basis.get_scale()
		_vis_pos = _visual_base.origin
	_exclude = LifeUtil.own_rids(self)
	trigger = LifeUtil.trigger_of(self)
	if trigger == null and auto_trigger and SayingsBook.shared().has_kind(kind):
		trigger = ProximityTrigger.new()
		trigger.name = "Talk"
		trigger.kind = kind
		trigger.radius = 2.2
		trigger.cooldown = talk_cooldown
		trigger.say_chance = talk_chance
		trigger.listen_groups = PackedStringArray([String(LifeUtil.ACTOR_GROUP)])
		add_child(trigger)
	night = LifeUtil.night_amount(get_tree())
	_enter(State.IDLE, rng.randf_range(0.2, idle_time.y))


func _physics_process(delta: float) -> void:
	step(delta)


## Advances the creature by `delta` seconds (called every physics frame; tests call it by hand).
func step(delta: float) -> void:
	clock += delta
	_timer -= delta
	_look_cooldown -= delta
	_night_timer -= delta
	if _night_timer <= 0.0:
		_night_timer = 0.5
		night = LifeUtil.night_amount(get_tree())
		_check_bedtime()
	_react_to_player(LifeUtil.player(get_tree()))
	match state:
		State.IDLE:
			if _timer <= 0.0:
				_decide()
		State.WANDER, State.GOTO, State.FLEE:
			_move(delta)
		State.LOOK:
			var p := LifeUtil.player(get_tree())
			if p:
				_face_point(p.global_position, delta)
			if _timer <= 0.0 or p == null or LifeUtil.flat_distance(p.global_position, global_position) > maxf(look_radius, 3.0) + 3.0:
				_enter(State.IDLE, rng.randf_range(idle_time.x, idle_time.y))
		State.SLEEP:
			if (sleeping_for_night and night < night_threshold - 0.1) or (not sleeping_for_night and _timer <= 0.0):
				_wake()
		State.SIT:
			if _timer <= 0.0:
				_enter(State.IDLE, rng.randf_range(idle_time.x, idle_time.y))
	_ground(delta)
	_animate(delta)


func state_name() -> String:
	return STATE_NAMES[state]


## Walks (or runs) to `point` (kept inside the home radius), then switches to `then`.
func go_to(point: Vector3, run: bool = false, then: State = State.IDLE, as_state: State = State.GOTO) -> void:
	target = _clamp_home(point, 0.98)
	_avoid_timer = 0.0
	_then = then
	_run = run
	_plan_path()
	_blocked = 0.0
	_enter(as_state)


## Little celebratory spin and hop (pets do it when greeting; anyone can call it).
func happy_spin() -> void:
	_spin = TAU
	_hop = 1.0


# --- decisions (override in a subclass for other personalities) ----------------------------------------

func _decide() -> void:
	if sleeps_at_night and night >= night_threshold:
		_go_sleep()
		return
	if rng.randf() < nap_chance:
		_start_sleep(rng.randf_range(nap_time.x, nap_time.y), false)
		return
	var a := rng.randf() * TAU
	var d := rng.randf_range(wander_distance.x, wander_distance.y)
	var p := global_position + Vector3(cos(a), 0.0, sin(a)) * d
	# lean back toward home when near the edge, so it doesn't hug the boundary
	var off := LifeUtil.flat(p - home)
	if off.length() > home_radius * 0.85:
		p = home + off.normalized() * home_radius * rng.randf_range(0.2, 0.8)
	go_to(p, false, State.IDLE, State.WANDER)


## Bedtime: the default sleeps where it stands. Pet walks to its bed first.
func _go_sleep() -> void:
	_start_sleep(0.0, true)


func _check_bedtime() -> void:
	if not sleeps_at_night or night < night_threshold:
		return
	if state in [State.SLEEP, State.GOTO, State.FLEE]:
		return
	_go_sleep()


func _react_to_player(player: Node3D) -> void:
	if player == null:
		return
	var d := LifeUtil.flat_distance(player.global_position, global_position)
	if flee_radius > 0.0 and d < flee_radius and state != State.FLEE:
		# a sleeper only startles when you come really close
		if state == State.SLEEP and d > flee_radius * 0.5:
			return
		var away := LifeUtil.flat(global_position - player.global_position)
		if away.length() < 0.01:
			away = Vector3(rng.randf_range(-1, 1), 0.0, rng.randf_range(-1, 1))
		go_to(global_position + away.normalized() * flee_distance, true, State.IDLE, State.FLEE)
		return
	if state == State.IDLE and look_radius > 0.0 and d < look_radius and _look_cooldown <= 0.0:
		_look_cooldown = 8.0
		_enter(State.LOOK, rng.randf_range(look_time.x, look_time.y))


func _start_sleep(seconds: float, for_night: bool) -> void:
	sleeping_for_night = for_night
	_enter(State.SLEEP, seconds)
	if trigger:
		trigger.say_event("sleep", 10.0)


func _wake() -> void:
	sleeping_for_night = false
	_perch_y = NAN
	if trigger:
		trigger.say_event("wake", 10.0)
	_enter(State.IDLE, rng.randf_range(0.5, 2.0))


## Called when a walk ends. Subclasses can do something special first.
func _on_arrived() -> void:
	pass


func _enter(s: State, seconds: float = 0.0) -> void:
	if s != State.SLEEP and s != State.SIT:
		_perch_y = NAN
	var changed := s != state
	state = s
	_timer = seconds
	if s in [State.IDLE, State.LOOK, State.SLEEP, State.SIT]:
		speed_now = 0.0
	if changed:
		state_changed.emit(s)


# --- moving -------------------------------------------------------------------------------------------

func _move(delta: float) -> void:
	var goal := _path[_path_i] if _path_i < _path.size() else target
	var to := LifeUtil.flat(goal - global_position)
	var dist := to.length()
	if dist < 0.2:
		if _path_i < _path.size() - 1:
			_path_i += 1
			return
		_arrive()
		return
	# feel for obstacles, except on the last stretch (the goal itself may be a bench or a bed).
	# The rays run ten times a second (or at once if the way ahead turns), not every physics tick.
	var raw := to / dist
	var dir := raw
	if dist > look_ahead + 0.3:
		_avoid_timer -= delta
		if _avoid_timer <= 0.0 or raw.dot(_raw_dir) < 0.94:
			_avoid_timer = 0.1
			_raw_dir = raw
			_steer_dir = _avoid(raw)
		dir = _steer_dir
	if dir == Vector3.ZERO:
		_blocked += delta
		speed_now = 0.0
		if _blocked > 0.8:
			# boxed in: turn away and rest a moment
			_blocked = 0.0
			rotation.y += PI * 0.5 * _side
			_enter(State.IDLE, rng.randf_range(0.5, 1.5))
		return
	_blocked = 0.0
	var top := run_speed if _run else walk_speed
	speed_now = move_toward(speed_now, top, acceleration * delta)
	var p := global_position + dir * minf(speed_now * delta, dist)
	p = _clamp_home(p, 1.0)
	global_position = Vector3(p.x, global_position.y, p.z)
	_face_dir(dir, delta)


func _arrive() -> void:
	arrived.emit(target)
	_on_arrived()
	if state != State.GOTO and state != State.WANDER and state != State.FLEE:
		return   # _on_arrived already chose something
	match _then:
		State.SLEEP:
			_start_sleep(0.0, true)
		State.SIT:
			_enter(State.SIT, rng.randf_range(10.0, 25.0))
		State.LOOK:
			_enter(State.LOOK, rng.randf_range(look_time.x, look_time.y))
		_:
			_enter(State.IDLE, rng.randf_range(idle_time.x, idle_time.y))


## Steers around things in the way: straight on if clear, else the nearest clear angle.
func _avoid(dir: Vector3) -> Vector3:
	if obstacle_mask == 0 or look_ahead <= 0.0 or not is_inside_tree():
		return dir
	if _clear(dir):
		return dir
	for a: float in [0.6, -0.6, 1.2, -1.2, 1.9, -1.9]:
		var d2 := dir.rotated(Vector3.UP, a * _side)
		if _clear(d2):
			return d2
	return Vector3.ZERO


func _clear(dir: Vector3) -> bool:
	var from := global_position + Vector3.UP * probe_height
	return LifeUtil.ray(self, from, from + dir * look_ahead, obstacle_mask, _exclude).is_empty()


func _plan_path() -> void:
	_path = PackedVector3Array()
	_path_i = 0
	if not use_navigation or not is_inside_tree():
		return
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) == 0 or NavigationServer3D.map_get_regions(map).is_empty():
		return
	var p := NavigationServer3D.map_get_path(map, global_position, target, true)
	if p.size() >= 2:
		_path = p
		_path_i = 1


func _clamp_home(p: Vector3, k: float) -> Vector3:
	var off := LifeUtil.flat(p - home)
	var limit := home_radius * k
	if off.length() > limit:
		off = off.normalized() * limit
		return Vector3(home.x + off.x, p.y, home.z + off.z)
	return p


func _face_dir(dir: Vector3, delta: float) -> void:
	if dir.length() < 0.001:
		return
	rotation.y = lerp_angle(rotation.y, LifeUtil.yaw_for(dir, model_faces_plus_z), 1.0 - exp(-turn_speed * delta))


func _face_point(p: Vector3, delta: float) -> void:
	_face_dir(LifeUtil.flat(p - global_position), delta)


func _ground(delta: float) -> void:
	if not is_nan(_perch_y):
		global_position.y = lerpf(global_position.y, _perch_y, 1.0 - exp(-10.0 * delta))
		return
	if not snap_to_ground:
		return
	_ground_timer -= delta
	var moving := state in [State.WANDER, State.GOTO, State.FLEE]
	if _ground_timer <= 0.0:
		_ground_timer = 0.05 if moving else 0.5   # 20 rays a second while walking, 2 while still
		var h := LifeUtil.ground_height(self, global_position, step_height, 3.0, ground_mask, _exclude)
		if not is_nan(h):
			_y_target = h
	if is_nan(_y_target):
		return
	if absf(global_position.y - _y_target) > 0.8:
		global_position.y = _y_target   # dropped a level (pit edge): no slow slide
	else:
		global_position.y = lerpf(global_position.y, _y_target, 1.0 - exp(-14.0 * delta))


# --- looks -------------------------------------------------------------------------------------------

func _animate(delta: float) -> void:
	var key := state * 2 + (1 if _run else 0)
	if anim_player and key != _anim_state:
		_anim_state = key
		var wanted := anim_idle
		match state:
			State.WANDER, State.GOTO:
				wanted = anim_run if _run else anim_walk
			State.FLEE:
				wanted = anim_run
			State.SLEEP:
				wanted = anim_sleep
			State.SIT:
				wanted = anim_sit
		_anim_found = LifeUtil.play_best(anim_player, wanted) != ""
	if not procedural_motion or visual == null:
		return
	if anim_player and _anim_found and _spin <= 0.0 and _hop <= 0.0:
		return
	# code motion: hop while walking, breathe while still, curl up asleep, squish down when sitting
	var pos := _visual_base.origin
	var scl := Vector3.ONE
	var tilt := 0.0
	var t := clock
	match state:
		State.WANDER, State.GOTO, State.FLEE:
			var rate := 6.0 + speed_now * 5.0
			pos.y += absf(sin(t * rate)) * hop_height * clampf(speed_now / maxf(walk_speed, 0.01), 0.0, 1.6)
			tilt = sin(t * rate) * 0.06
		State.SLEEP:
			var b := sin(t * 1.3) * 0.03
			scl = Vector3(1.14 + b, 0.7 - b, 1.14 + b)
		State.SIT:
			scl = Vector3(1.05, 0.88 + sin(t * 2.0) * 0.015, 1.05)
		State.LOOK:
			tilt = sin(t * 1.7) * 0.12
			scl = Vector3(1.0, 1.0 + sin(t * 2.4) * 0.025, 1.0)
		_:
			scl = Vector3(1.0, 1.0 + sin(t * 2.4) * 0.025, 1.0)
	var k := 1.0 - exp(-12.0 * delta)
	_vis_pos = _vis_pos.lerp(pos, k)
	_vis_scale = _vis_scale.lerp(scl, k)
	_vis_tilt = lerpf(_vis_tilt, tilt, k)
	var lift := 0.0
	if _hop > 0.0:
		_hop = maxf(_hop - delta * 1.6, 0.0)
		lift = sin((1.0 - _hop) * PI) * 0.35
	var spin_y := 0.0
	if _spin > 0.0:
		_spin = maxf(_spin - delta * 9.0, 0.0)
		spin_y = TAU - _spin
	var rot := _base_rot.rotated(Vector3.UP, spin_y).rotated(Vector3.FORWARD, _vis_tilt)
	visual.transform = Transform3D(rot * Basis.from_scale(_base_scale * _vis_scale), _vis_pos + Vector3.UP * lift)


func _guess_visual() -> Node3D:
	for c: Node in get_children():
		if c is ProximityTrigger or c is AnimationPlayer or c is CollisionShape3D:
			continue
		if c is Node3D and not LifeUtil.meshes_under(c, 4).is_empty():
			return c as Node3D
	return null
