extends Node
## God mode (Claude, Oct 11, 2026): G lets the player fly anywhere, straight through everything.
##   W / S       forward / back (the way the camera faces, kept level)
##   A / D       turn, as when walking (mouse drag still looks around)
##   Space       up            Ctrl   down            Shift   4x faster
##   G again     land on the ground below (held still until the ground's collision exists, so you never
##               fall through the terrain); if there is no ground below you keep flying.
## player.gd adds it as a child, so it works in the hub and in every region. While flying the player's own
## physics is paused, so walking code, gravity and collisions stay out of the way; `flying` tells other
## systems (combat, life) to leave the player alone.

const SPEED := 14.0          ## metres per second
const FAST := 4.0            ## Shift multiplier
const TURN := 2.6            ## radians per second for A / D

const ROOM_PULL_KEY := KEY_COMMA    ## void hall god mode (was J; J opens the Guild window since the Oct 14 WoW keys)
const LATTICE_KEY := KEY_PERIOD     ## void hall god mode (was H; H opens the Housing window since the Oct 14 WoW keys)
var player: CharacterBody3D
var flying: bool = false
var _mask: int = 1
var _hold := Vector3.ZERO
var _hold_t: float = -1.0


func _ready() -> void:
	player = get_parent() as CharacterBody3D
	name = "god_mode"


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var k := event as InputEventKey
	# v4.0 (bugs40): the void hall's switches were on V and L, which are the magic bolt and the skill book; they are on
	# J and H now (free keys, reserved in Keybinds.RESERVED_KEYS so no action can be bound to them)
	if k.pressed and not k.echo and k.physical_keycode == ROOM_PULL_KEY and flying:
		_cycle_room_pull()   # voidroom (Oct 12): while flying, cycles the void hall's pull 0 / 0.5 / 1
		get_viewport().set_input_as_handled()
		return
	if k.pressed and not k.echo and k.physical_keycode == LATTICE_KEY and flying:
		_cycle_floor_lattice()   # voidroom: while flying, steps the faint lattice under the hall's floor 0 / 0.35 / 0.7 / 1
		get_viewport().set_input_as_handled()
		return
	if not k.pressed or k.echo or k.keycode != KEY_G:
		return
	if player == null or (not flying and not bool(player.get("controls_enabled"))):
		return
	set_flying(not flying)
	get_viewport().set_input_as_handled()


## The "Room pull" switch (voidroom, Oct 12): in a scene with a void room (group "void_room"), J in god mode steps
## the pull of every glass surface through 0, 0.5 and 1 (the "enrage" swirl). Does nothing elsewhere.
func _cycle_room_pull() -> void:
	var room := get_tree().get_first_node_in_group(&"void_room")
	if room == null or not room.has_method("set_pull"):
		return
	var cur := float(room.get("pull_goal"))
	var nxt := 0.5 if cur < 0.25 else (1.0 if cur < 0.75 else 0.0)
	room.call("set_pull", nxt)
	_flash("Room pull: %s" % ("off" if nxt == 0.0 else str(nxt)), 2.0)


## The "Floor lattice" switch (voidroom, Oct 12): H in god mode steps the faint lattice under the void hall's floor
## through 0, 0.35 (the default), 0.7 and 1, so it can be tuned on any GPU. Does nothing elsewhere.
func _cycle_floor_lattice() -> void:
	var room := get_tree().get_first_node_in_group(&"void_room")
	if room == null or not room.has_method("set_floor_lattice"):
		return
	var cur := float(room.get("floor_lattice"))
	var nxt := 0.35 if cur < 0.1 else (0.7 if cur < 0.5 else (1.0 if cur < 0.85 else 0.0))
	room.call("set_floor_lattice", nxt)
	_flash("Floor lattice: %s" % ("off" if nxt == 0.0 else str(nxt)), 2.0)


func set_flying(on: bool) -> void:
	if on == flying or player == null:
		return
	if on and _campaign_active():   # build-1-40 A2: no god mode during the adventure
		return
	if on:
		flying = true
		_hold_t = -1.0
		_mask = player.collision_mask
		player.collision_mask = 0
		player.velocity = Vector3.ZERO
		player.set_physics_process(false)
		var in_room := get_tree().get_first_node_in_group(&"void_room") != null
		_flash("God mode: fly anywhere. Space up, Ctrl down, Shift fast, G lands" + ("; comma: room pull, period: floor lattice" if in_room else ""), 4.0)
	else:
		var y := _ground_below(player.global_position)
		if is_nan(y):
			_flash("No ground below: keep flying", 2.5)
			return
		flying = false
		player.collision_mask = _mask
		_hold = Vector3(player.global_position.x, y + 0.1, player.global_position.z)
		player.global_position = _hold
		player.velocity = Vector3.ZERO
		_hold_t = 0.0
		_flash("Landed", 1.5)


func _physics_process(delta: float) -> void:
	if player == null:
		return
	if flying:
		if not bool(player.get("controls_enabled")):
			return
		var fwd := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
		var lr := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		player.rotate_y(-lr * TURN * delta)
		var up := (1.0 if Input.is_action_pressed("jump") else 0.0) - (1.0 if Input.is_key_pressed(KEY_CTRL) else 0.0)
		var look := -player.global_transform.basis.z
		var cam: Camera3D = player.call("active_camera") if player.has_method("active_camera") else null
		if cam:
			look = -cam.global_transform.basis.z
		look.y = 0.0
		look = look.normalized() if look.length() > 0.01 else Vector3.FORWARD
		var spd := SPEED * (FAST if Input.is_action_pressed("run") else 1.0)
		player.global_position += (look * fwd + Vector3.UP * up) * spd * delta
	elif _hold_t >= 0.0:
		_hold_t += delta
		player.global_position = _hold
		player.velocity = Vector3.ZERO
		var ground := false
		if _hold_t > 0.15:
			var q := PhysicsRayQueryParameters3D.create(_hold + Vector3.UP * 1.5, _hold + Vector3.DOWN * 3.0, 1)
			ground = not player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()
		if ground or _hold_t > 2.5:
			_hold_t = -1.0
			player.set_physics_process(true)


## Height of the ground under p: the first collision straight down, else the terrain's own height data.
func _ground_below(p: Vector3) -> float:
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 0.5, p + Vector3.DOWN * 4000.0, 1)
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		return (hit["position"] as Vector3).y
	var scene := get_tree().current_scene
	if scene:
		for t: Node in scene.find_children("*", "Terrain3D", true, false):
			var data: Object = t.get("data")
			if data and data.has_method("get_height"):
				var h: Variant = data.call("get_height", Vector3(p.x, 0.0, p.z))
				if h != null and not is_nan(float(h)) and float(h) > -1000.0 and float(h) < 5000.0 and float(h) < p.y + 0.5:
					return float(h)
	return NAN


func _flash(text: String, seconds: float) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var hud := scene.get_node_or_null(^"Hud")
	if hud == null:
		hud = scene.find_child("Hud", true, false)
	if hud and hud.has_method("flash"):
		hud.call("flash", text, seconds)


## build-1-40 A2: true while an adventure profile is entered (Campaign autoload).
func _campaign_active() -> bool:
	var c := get_node_or_null(^"/root/Campaign")
	return c != null and bool(c.call("is_active"))
