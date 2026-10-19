class_name Pet
extends Wanderer
## The hub pet (Claude, Oct 11, 2026): a Wanderer with a soft spot for the player.
##  - loosely follows the player around the hub (never glued to your heels; it wanders off to sniff things),
##  - runs to the door to greet you when you come home (a door ProximityTrigger sends the "home" event),
##  - sleeps in its pet bed at night (the nearest bed on the same floor level),
##  - sometimes hops up on the pit bench and sits there while you're idle,
##  - does a happy spin when the terminal celebrates.
## Beds: nodes in group "pet_bed", or any node named prop_pet_bed* (the hub's pet bed props), or `beds`.
## Bench spots: nodes in group "pet_perch" (put Marker3Ds on the pit bench seat), or `perch_points`.

@export_group("Pet")
@export var follow_player: bool = true
## How close it likes to stay (random gap between x and y metres).
@export var follow_gap: Vector2 = Vector2(1.4, 2.8)
## Each time it decides what to do: chance it goes after the player (otherwise it potters about).
@export_range(0.0, 1.0) var follow_chance: float = 0.7
## Runs instead of walks when the player is further than this.
@export var run_when_further_than: float = 5.0
## Extra beds (node paths). Beds in group "pet_bed" or named prop_pet_bed* are found by themselves.
@export var beds: Array[NodePath] = []
## How high the sleeping pet sits above the bed's origin.
@export var bed_height: float = 0.1
## Extra bench spots in world coordinates (the seat surface).
@export var perch_points: Array[Vector3] = []
## Chance (each decision while the player is idle) to go sit on a bench spot.
@export_range(0.0, 1.0) var perch_chance: float = 0.2
@export var perch_time: Vector2 = Vector2(10.0, 25.0)
@export var greet_at_door: bool = true
## The pet waits this far inside the door (metres, against the door's outside direction).
@export var door_inside_offset: float = 1.8
@export var celebrate_spin: bool = true

var greeting: bool = false
var current_bed: Node3D

var _pending_perch: Vector3 = Vector3.ZERO
var _going_to_perch: bool = false
var _going_to_bed: bool = false


func _init() -> void:
	# pet defaults (different from a shy creature)
	kind = "pet"
	home_radius = 18.0
	look_radius = 0.0
	walk_speed = 1.3
	run_speed = 3.6
	nap_chance = 0.04
	talk_cooldown = 16.0
	talk_chance = 0.8


func _ready() -> void:
	super._ready()
	LifeEvents.bus().happened.connect(_on_life_event)


# --- decisions -----------------------------------------------------------------------------------------

func _decide() -> void:
	if sleeps_at_night and night >= night_threshold:
		_go_sleep()
		return
	var player := LifeUtil.player(get_tree())
	if player and _player_at_home(player):
		var idle_p := float(player.get(&"idle_time")) if "idle_time" in player else 0.0
		if idle_p > 4.0 and rng.randf() < perch_chance and _try_perch():
			return
		if follow_player and rng.randf() < follow_chance:
			_follow(player)
			return
	super._decide()


func _player_at_home(player: Node3D) -> bool:
	return LifeUtil.flat_distance(player.global_position, home) <= home_radius


func _follow(player: Node3D) -> void:
	var from_player := LifeUtil.flat(global_position - player.global_position)
	if from_player.length() < 0.01:
		from_player = Vector3.BACK
	var gap := rng.randf_range(follow_gap.x, follow_gap.y)
	var spot := player.global_position + from_player.normalized().rotated(Vector3.UP, rng.randf_range(-0.9, 0.9)) * gap
	var far := LifeUtil.flat_distance(spot, global_position)
	if far < 0.6:
		_enter(State.LOOK, rng.randf_range(1.0, 3.0))   # already close: just watch
		return
	go_to(spot, far > run_when_further_than, State.LOOK, State.GOTO)


func _go_sleep() -> void:
	var bed := _nearest_bed()
	if bed == null:
		super._go_sleep()
		return
	current_bed = bed
	_going_to_bed = true
	go_to(bed.global_position, false, State.SLEEP, State.GOTO)


func _try_perch() -> bool:
	var spots := _perch_spots()
	if spots.is_empty():
		return false
	var best := spots[rng.randi_range(0, spots.size() - 1)]
	_pending_perch = best
	_going_to_perch = true
	go_to(best, false, State.SIT, State.GOTO)
	return true


func _on_arrived() -> void:
	if _going_to_bed:
		_going_to_bed = false
		_start_sleep(0.0, true)
		if current_bed:
			# settle into the middle of the bed, on the cushion
			global_position = Vector3(current_bed.global_position.x, global_position.y, current_bed.global_position.z)
			_perch_y = current_bed.global_position.y + bed_height
		return
	if _going_to_perch:
		_going_to_perch = false
		_enter(State.SIT, rng.randf_range(perch_time.x, perch_time.y))
		_perch_y = _pending_perch.y
		happy_spin()
		_spin = 0.0   # just the hop up onto the seat
		if trigger:
			trigger.say_event("sit", 20.0)
		return
	if greeting:
		greeting = false
		happy_spin()
		if trigger:
			trigger.say_event("greet", 0.0)
		_enter(State.LOOK, 3.0)
		return


func _check_bedtime() -> void:
	if greeting:
		return
	super._check_bedtime()


func _wake() -> void:
	current_bed = null
	super._wake()


# --- events ---------------------------------------------------------------------------------------------

func _on_life_event(what: StringName, source: Node, _data: Dictionary) -> void:
	if not is_inside_tree():
		return
	match what:
		&"home":
			if greet_at_door and source is ProximityTrigger:
				_greet(source as ProximityTrigger)
		&"celebrate":
			if celebrate_spin and state != State.SLEEP and source is Node3D:
				if global_position.distance_to((source as Node3D).global_position) < 14.0:
					happy_spin()
					if trigger:
						trigger.say_event("celebrate", 2.0)


## Runs to just inside the door, then spins, chirps and looks at the player.
func _greet(door: ProximityTrigger) -> void:
	var out := door.outside_direction.normalized() if door.outside_direction.length() > 0.001 else Vector3.BACK
	var spot := door.global_position - LifeUtil.flat(out).normalized() * door_inside_offset
	sleeping_for_night = false
	_going_to_bed = false
	_going_to_perch = false
	greeting = true
	go_to(spot, true, State.LOOK, State.GOTO)


# --- places -------------------------------------------------------------------------------------------

## Nearest bed on the same floor level (a bed up on the loft doesn't count while it is downstairs).
func _nearest_bed() -> Node3D:
	var best: Node3D = null
	var best_d := INF
	for b: Node3D in _all_beds():
		if absf(b.global_position.y - global_position.y) > 1.2:
			continue
		if LifeUtil.flat_distance(b.global_position, home) > home_radius:
			continue
		var d := b.global_position.distance_to(global_position)
		if d < best_d:
			best_d = d
			best = b
	return best


func _all_beds() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for p: NodePath in beds:
		var n := get_node_or_null(p) as Node3D
		if n:
			out.append(n)
	for n: Node in get_tree().get_nodes_in_group(&"pet_bed"):
		if n is Node3D and not out.has(n):
			out.append(n as Node3D)
	if out.is_empty():
		for n: Node in get_tree().root.find_children("prop_pet_bed*", "Node3D", true, false):
			out.append(n as Node3D)
	return out


func _perch_spots() -> Array[Vector3]:
	var out: Array[Vector3] = []
	out.append_array(perch_points)
	for n: Node in get_tree().get_nodes_in_group(&"pet_perch"):
		if n is Node3D:
			out.append((n as Node3D).global_position)
	var keep: Array[Vector3] = []
	for p: Vector3 in out:
		if LifeUtil.flat_distance(p, home) <= home_radius and absf(p.y - global_position.y) < 1.5:
			keep.append(p)
	return keep
