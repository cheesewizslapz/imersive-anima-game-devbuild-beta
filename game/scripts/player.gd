class_name Player
extends CharacterBody3D
## The player (adapted from the test bed's Player, Oct 11, 2026): a third/first-person walker.
## W/S forward and back, A/D turn (strafe while the right mouse button is held), mouse drag to look,
## wheel to zoom (all the way in = first person), C first/third person, Shift run, Space jump, E use.
## On physics layer 2 ("player"), collides with layer 1 ("world"), in group "player".
## Steps up ledges up to STEP_HEIGHT (the pit steps are 0.3 m), snaps down them, climbs the spiral ramp.
## Tests and the capture tour can drive it with `auto_dir` (a world direction) instead of the keys.
## avatar (Oct 11): the playable character (scripts/avatar/avatar_controller.gd, K switches) sets the speeds, capsule,
## eye height and camera scale from its record; the combat test bed (scripts/combat/player_combat.gd) adds F/R/Ctrl/Q,
## health, take_hit(hit) and is_alive(). Shift held forward for 1 s sprints.

signal used(target: Node)
signal view_changed(third_person: bool)
signal use_hint_changed(text: String)

const WALK := 4.2
const RUN := 6.5
const TURN_SPEED := 2.6
## Oct 14 (Tyler: big landmarks must be seen across the map): how far the player cameras draw. Was 1,500 m, which
## cut off the World Tree, the volcano and Asgard in play. 12 km reaches the World Tree top from the far corner.
const VIEW_FAR := 12000.0
const JUMP := 4.2
const EYE := 1.7
const USE_RANGE := 3.2
const AVATAR_LAYER := 2
const STEP_HEIGHT := 0.42
const LAYER_WORLD := 1
const LAYER_PLAYER := 2
const TreeClimber := preload("res://scripts/world/tree_climber.gd")
const Interaction := preload("res://scripts/campaign/interaction.gd")
var tree_climber := TreeClimber.new()

var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
var third_person: bool = false
## The game starts behind the avatar; C switches to first person and back.
@export var start_third_person: bool = true
var controls_enabled: bool = true
var idle_time: float = 0.0
## Set by tests / the capture tour: walk this way (world space, y ignored). Zero = use the keys.
var auto_dir: Vector3 = Vector3.ZERO
var auto_run: bool = false
var auto_speed: float = 0.0     ## > 0 overrides the walking speed while auto_dir is set
var steps_taken: int = 0
# avatar (Oct 11): the character record sets these (avatar_controller.gd); the defaults are the old constants
var walk_speed: float = WALK
var run_speed: float = RUN
var sprint_speed: float = RUN
var backpedal: float = 0.55
var jump_speed: float = JUMP
var step_height: float = STEP_HEIGHT
var cam_scale: float = 1.0          ## camera distance and zoom range multiplier (the giant's is ~4)
var move_scale: float = 1.0         ## combat slows or stops walking during moves (0 = rooted)
var forced_velocity: Vector3 = Vector3.ZERO   ## a roll or a knockback pushes the player this way
var forced_left: float = 0.0
## Oct 15 (build lead; Tyler: "double jump ... a lot more movement ... that god feel"): jumps in the air before
## landing (the record's "air_jumps", default 1), and a gravity multiplier combat moves use for hang time.
var air_jumps: int = 1
var gravity_scale: float = 1.0
var _air_jumps_left: int = 0
signal air_jumped(pos: Vector3)
var sprinting: bool = false
var _run_held: float = 0.0
var _shake: float = 0.0

var head: Node3D
var camera: Camera3D
var boom: SpringArm3D
var tp_camera: Camera3D
var avatar_slot: Node3D
var _hint: String = ""
var _pitch: float = -0.12
var _cam_yaw: float = 0.0
var _lmb: bool = false
var _rmb: bool = false
var _autorun: bool = false
var _press_pos: Vector2 = Vector2.ZERO
var _dragging: bool = false


func _ready() -> void:
	add_to_group("player")
	collision_layer = 1 << (LAYER_PLAYER - 1)
	collision_mask = 1 << (LAYER_WORLD - 1)
	var col := CollisionShape3D.new()
	col.name = "capsule"
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.8
	col.shape = cap
	col.position = Vector3(0, 0.9, 0)
	add_child(col)
	floor_snap_length = 0.45
	floor_max_angle = deg_to_rad(46.0)
	safe_margin = 0.02
	head = Node3D.new()
	head.name = "head"
	head.position = Vector3(0, EYE, 0)
	add_child(head)
	camera = Camera3D.new()
	camera.name = "fp_camera"
	camera.near = 0.05
	camera.far = VIEW_FAR
	camera.cull_mask = 0xFFFFF & ~(1 << (AVATAR_LAYER - 1))
	head.add_child(camera)
	boom = SpringArm3D.new()
	boom.name = "boom"
	boom.spring_length = 3.2
	boom.margin = 0.15
	boom.collision_mask = 1 << (LAYER_WORLD - 1)
	boom.position = Vector3(0.4, 0.1, 0)
	boom.add_excluded_object(get_rid())
	head.add_child(boom)
	head.rotation.x = _pitch
	tp_camera = Camera3D.new()
	tp_camera.name = "tp_camera"
	tp_camera.near = 0.05
	tp_camera.far = VIEW_FAR
	boom.add_child(tp_camera)
	avatar_slot = get_node_or_null(^"avatar_slot") as Node3D
	if avatar_slot == null:
		avatar_slot = Node3D.new()
		avatar_slot.name = "avatar_slot"
		add_child(avatar_slot)
	if avatar_slot.get_child_count() == 0:
		avatar_slot.add_child(_stand_in_body())
	_apply_settings()
	Settings.changed.connect(_apply_settings)
	set_third_person(start_third_person)
	add_child(load("res://scripts/god_mode.gd").new())   # god mode (Oct 11): G flies anywhere
	# avatar (Oct 11): the playable characters (K switches) and the combat test bed (F, R, Ctrl, Q)
	var ctl: Node = load("res://scripts/avatar/avatar_controller.gd").new()
	ctl.name = "avatar_controller"
	add_child(ctl)
	var cmb: Node = load("res://scripts/combat/player_combat.gd").new()
	cmb.name = "combat"
	add_child(cmb)
	var builder: Node = load("res://scripts/world/tree_builder.gd").new()
	builder.name = "tree_builder"
	add_child(builder)


## A simple stand-in body until the final avatar exists: capsule, backpack and a glowing visor.
func _stand_in_body() -> Node3D:
	var root := Node3D.new()
	root.name = "stand_in_body"
	var base: ShaderMaterial = load("res://look/anima_toon/toon_default.tres")
	var parts: Array = [
		["torso", CapsuleMesh.new(), Vector3(0, 0.95, 0), Color(0.86, 0.47, 0.25), Vector3(0.3, 1.5, 0.3)],
		["head", SphereMesh.new(), Vector3(0, 1.62, 0), Color(0.93, 0.78, 0.62), Vector3(0.22, 0.22, 0.22)],
		["pack", BoxMesh.new(), Vector3(0, 1.15, 0.25), Color(0.27, 0.36, 0.4), Vector3(0.38, 0.5, 0.18)],
		["visor", BoxMesh.new(), Vector3(0, 1.64, -0.17), Color(0.25, 0.94, 0.85), Vector3(0.3, 0.07, 0.1)],
	]
	for p: Array in parts:
		var mi := MeshInstance3D.new()
		mi.name = p[0]
		var m: Mesh = p[1]
		var sz: Vector3 = p[4]
		if m is CapsuleMesh:
			(m as CapsuleMesh).radius = sz.x
			(m as CapsuleMesh).height = sz.y
		elif m is SphereMesh:
			(m as SphereMesh).radius = sz.x
			(m as SphereMesh).height = sz.x * 2.0
		elif m is BoxMesh:
			(m as BoxMesh).size = sz
		mi.mesh = m
		mi.position = p[2]
		var mat: ShaderMaterial = base.duplicate()
		mat.set_shader_parameter("albedo", p[3])
		if p[0] == "visor":
			mat.set_shader_parameter("emission", p[3])
			mat.set_shader_parameter("emission_energy", 3.0)
			mat.next_pass = null
		mi.material_override = mat
		mi.layers = 1 << (AVATAR_LAYER - 1)
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		root.add_child(mi)
	return root


func _apply_settings() -> void:
	camera.fov = Settings.fov
	tp_camera.fov = Settings.fov
	boom.spring_length = float(Settings.get_v("cam_distance")) * cam_scale


func active_camera() -> Camera3D:
	return tp_camera if third_person else camera


func set_third_person(on: bool) -> void:
	third_person = on
	if on:
		tp_camera.make_current()
	else:
		camera.make_current()
	view_changed.emit(on)


## Camera controls (MMO style): cursor stays free. Left-drag orbits the camera around the
## avatar; right-drag turns the avatar and looks. Both buttons run forward.
func _unhandled_input(event: InputEvent) -> void:
	if not controls_enabled:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT) and not (_lmb or _rmb):
			_press_pos = mb.position
		match mb.button_index:
			MOUSE_BUTTON_LEFT:
				_lmb = mb.pressed
			MOUSE_BUTTON_RIGHT:
				_rmb = mb.pressed
				if mb.pressed:
					rotate_y(_cam_yaw)
					_cam_yaw = 0.0
					head.rotation.y = 0.0
			MOUSE_BUTTON_WHEEL_UP:
				if mb.pressed:
					_zoom(-0.3)
			MOUSE_BUTTON_WHEEL_DOWN:
				if mb.pressed:
					_zoom(0.3)
		if mb.button_index == MOUSE_BUTTON_LEFT and not mb.pressed and not _dragging:
			# build-1-40 B6 (ch39, in an adventure): a left release without a drag only SELECTS what is under the cursor
			# (no new attack); outside one it acts on the current target as before. Nothing handled: the old click pick
			var sk := get_node_or_null(^"skills")
			if not (sk and bool(sk.call("left_click", mb.position))):
				_click_pick(mb.position)
		if mb.button_index == MOUSE_BUTTON_RIGHT and not mb.pressed and not _dragging:
			# build-1-40 B6 (ch39, in an adventure): a right release without a drag selects and ACTS (auto-attack on a
			# hostile, a friendly service, an object); empty ground does nothing. Outside one it only targets, as before.
			# A right drag steers and never counts.
			var sk2 := get_node_or_null(^"skills")
			if sk2:
				sk2.call("right_click", mb.position)
		if not (_lmb or _rmb) and _dragging:
			_dragging = false
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			get_viewport().warp_mouse(_press_pos)   # menus_v1: the 2D now stretches (canvas_items); this takes viewport units
	elif event is InputEventMouseMotion and (_lmb or _rmb):
		var m := event as InputEventMouseMotion
		if not _dragging:
			if m.position.distance_to(_press_pos) < 4.0:
				return
			_dragging = true
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		var sens := Settings.mouse_sensitivity
		if _rmb:
			rotate_y(-m.relative.x * sens)
		else:
			_cam_yaw -= m.relative.x * sens
			head.rotation.y = _cam_yaw
		var inv := -1.0 if bool(Settings.get_v("invert_y")) else 1.0
		_pitch = clampf(_pitch - m.relative.y * sens * inv, deg_to_rad(-80), deg_to_rad(80))
		head.rotation.x = _pitch
	elif event.is_action_pressed("use"):
		# build-1-40 A3: the single 'use' owner first (scripts/campaign/interaction.gd: the homestead gathering, later
		# campaign interactables); then skills (Oct 12): the current target in reach, the nearest gathering node, drop or chest
		if Interaction.use_pressed(self):
			return
		var sk := get_node_or_null(^"skills")
		if sk and bool(sk.call("use_pressed")):
			return
		var t := _find_usable()
		if t:
			t.call("use")
			used.emit(t)
	elif event.is_action_pressed("third_person"):
		set_third_person(not third_person)
	elif event.is_action_pressed("autorun"):
		_autorun = not _autorun


## Click on things in the world: ray from the camera through the cursor.
func _click_pick(screen_pos: Vector2) -> void:
	var cam := active_camera()
	var from := cam.project_ray_origin(screen_pos)
	var q := PhysicsRayQueryParameters3D.create(from, from + cam.project_ray_normal(screen_pos) * 12.0)
	q.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return
	var body: Node = hit["collider"]
	var n: Node = body
	while n and not n.has_method("click"):
		n = n.get_parent()
	if n:
		n.call("click", body)
		used.emit(n)


## Let go of any held mouse buttons (menu opened, window lost focus).
func release_mouse_buttons() -> void:
	_lmb = false
	_rmb = false
	_dragging = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_PAUSED:
		release_mouse_buttons()


## Wheel zoom; zooming all the way in drops to first person, zooming out returns.
func _zoom(step: float) -> void:
	if not third_person:
		if step > 0.0:
			set_third_person(true)
		return
	boom.spring_length = boom.spring_length + step * cam_scale
	if boom.spring_length < 1.0 * cam_scale:
		boom.spring_length = 1.2 * cam_scale
		set_third_person(false)
	boom.spring_length = clampf(boom.spring_length, 1.2 * cam_scale, 6.0 * cam_scale)


func _physics_process(delta: float) -> void:
	var climb_held := controls_enabled and forced_left <= 0.0 and move_scale > 0.5 and not bool(get_meta("tree_building", false)) and Input.is_action_pressed("tree_climb")
	var climb_axes := Vector2(Input.get_action_strength("move_right") - Input.get_action_strength("move_left"), Input.get_action_strength("move_forward") - Input.get_action_strength("move_back"))
	var was_climbing := tree_climber.active
	var climbing_move := tree_climber.step(self, delta, climb_held, climb_axes, Input.is_action_just_pressed("jump"))
	if tree_climber.active and not was_climbing:
		var combat := get_node_or_null("combat")
		if combat: combat.call("cancel_for_tree_activity")
		var skills := get_node_or_null("skills")
		if skills: skills.set("auto_attack", false)
	for avatar in avatar_slot.get_children():
		if avatar.has_method("set_tree_climbing"):
			avatar.call("set_tree_climbing", tree_climber.active, velocity.length() > 0.2, delta)
	if climbing_move:
		idle_time = 0.0
		var climb_hint := "Climbing — W/S up/down, A/D sideways, %s to push off; release %s to let go" % [Keybinds.key_text("jump"), Keybinds.key_text("tree_climb")]
		if climb_hint != _hint:
			_hint = climb_hint
			use_hint_changed.emit(_hint)
		return
	if not is_on_floor():
		velocity.y -= gravity * gravity_scale * delta
	else:
		_air_jumps_left = air_jumps
	var fwd := 0.0
	var side := 0.0
	var dir := Vector3.ZERO
	var speed := walk_speed
	if auto_dir.length_squared() > 0.0001:
		var flat := Vector3(auto_dir.x, 0.0, auto_dir.z)
		if flat.length() > 0.001:
			dir = flat.normalized()
			var target_yaw := atan2(-dir.x, -dir.z)
			rotation.y = lerp_angle(rotation.y, target_yaw, 1.0 - exp(-12.0 * delta))
		speed = auto_speed if auto_speed > 0.0 else (run_speed if auto_run else walk_speed)
		fwd = 1.0
	elif controls_enabled:
		fwd = Input.get_action_strength("move_forward") - Input.get_action_strength("move_back")
		var lr := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
		if _rmb:
			side = lr
		else:
			rotate_y(-lr * TURN_SPEED * delta)
		if _lmb and _rmb:
			fwd = 1.0
		if _autorun:
			if fwd < 0.0:
				_autorun = false
			fwd = maxf(fwd, 1.0) if _autorun else fwd
		if Input.is_action_just_pressed("jump") and move_scale > 0.5:
			if is_on_floor():
				velocity.y = jump_speed
			elif _air_jumps_left > 0:
				_air_jumps_left -= 1
				velocity.y = jump_speed * 1.08
				air_jumped.emit(global_position)
				for c: Node in avatar_slot.get_children():
					if c.has_method("on_air_jump"):
						c.call("on_air_jump")
		# moving re-aligns the avatar with the camera (unless left-drag is held to look around)
		if (absf(fwd) > 0.05 or absf(side) > 0.05) and not _lmb and absf(_cam_yaw) > 0.001:
			var step := _cam_yaw * (1.0 - exp(-10.0 * delta))
			rotate_y(step)
			_cam_yaw -= step
			if absf(_cam_yaw) < 0.01:
				rotate_y(_cam_yaw)
				_cam_yaw = 0.0
			head.rotation.y = _cam_yaw
		var input := Vector2(side, -fwd)
		if input.length() > 1.0:
			input = input.normalized()
		dir = transform.basis * Vector3(input.x, 0, input.y)
		# Shift runs; keep running forward for a second and it becomes a sprint (avatar, Oct 11)
		_run_held = _run_held + delta if Input.is_action_pressed("run") and fwd > 0.5 else 0.0
		sprinting = _run_held > 1.0
		speed = (sprint_speed if sprinting else run_speed) if Input.is_action_pressed("run") else walk_speed
		if fwd < 0.0:
			speed *= backpedal  # backpedal
	var accel := 12.0 if is_on_floor() else 3.0
	speed *= move_scale
	if forced_left > 0.0:
		forced_left -= delta
		dir = Vector3(forced_velocity.x, 0, forced_velocity.z)
		speed = dir.length()
		dir = dir / maxf(speed, 0.001)
		accel = 30.0
	velocity.x = lerpf(velocity.x, dir.x * speed, clampf(accel * delta, 0, 1))
	velocity.z = lerpf(velocity.z, dir.z * speed, clampf(accel * delta, 0, 1))
	var was_on_floor := is_on_floor()
	move_and_slide()
	if was_on_floor and dir.length() > 0.1 and is_on_wall():
		_try_step_up(dir, delta, speed)
	var lv := global_transform.basis.inverse() * velocity
	for c: Node in avatar_slot.get_children():
		if c.has_method("set_motion"):
			c.call("set_motion", Vector2(lv.x, -lv.z), is_on_floor(), delta)
	if absf(fwd) > 0.05 or absf(side) > 0.05 or not is_on_floor():
		idle_time = 0.0
	else:
		idle_time += delta
	_update_hint()


## Climb a ledge up to STEP_HEIGHT: lift, move on, settle back down onto walkable ground.
func _try_step_up(dir: Vector3, delta: float, speed: float) -> void:
	var t := global_transform
	var motion := dir.normalized() * maxf(0.14, speed * delta * 1.5)
	if test_move(t, Vector3.UP * step_height):
		return
	var up_t := t.translated(Vector3.UP * step_height)
	if test_move(up_t, motion):
		return
	var fwd_t := up_t.translated(motion)
	var col := KinematicCollision3D.new()
	if test_move(fwd_t, Vector3.DOWN * (step_height + 0.06), col):
		if col.get_normal().y >= cos(floor_max_angle) and col.get_travel().length() > 0.005:
			global_transform = fwd_t.translated(col.get_travel())
			velocity.y = 0.0
			steps_taken += 1


func _find_usable() -> Node:
	var best: Node = null
	# Oct 15: wider bodies stand further out from solid things (Warrior Orange's capsule pushed him 0.05 m past a
	# region beacon's reach), so the reach grows with the capsule beyond the original 0.34 m radius
	var best_d := USE_RANGE + _extra_reach()
	for n: Node in get_tree().get_nodes_in_group("usable"):
		var n3 := n as Node3D
		if n3 == null or not n.has_method("use"):
			continue
		var p: Vector3 = n.call("interact_position") if n.has_method("interact_position") else n3.global_position
		var d := p.distance_to(global_position + Vector3(0, 1.0, 0))
		if d < best_d:
			best_d = d
			best = n
	return best


func _extra_reach() -> float:
	var cs := get_node_or_null(^"capsule") as CollisionShape3D
	if cs and cs.shape is CapsuleShape3D:
		return maxf((cs.shape as CapsuleShape3D).radius - 0.34, 0.0) + 0.3
	return 0.3


func _update_hint() -> void:
	var t := _find_usable()
	var text := ""
	if t and t.has_method("use_hint"):
		text = t.call("use_hint")
	if text != _hint:
		_hint = text
		use_hint_changed.emit(text)


# --- avatar (Oct 11): health and feel, handled by the combat node (scripts/combat/player_combat.gd) ---------

## The combat contract: enemies hurt the player only through this.
func take_hit(hit: Dictionary) -> void:
	var c := get_node_or_null(^"combat")
	if c:
		c.call("take_hit", hit)


func is_alive() -> bool:
	var c := get_node_or_null(^"combat")
	return c == null or bool(c.call("is_alive"))


## Camera shake (0..1), decays by itself.
func shake(amount: float) -> void:
	# Oct 15: Reduce Motion (Settings) keeps a hint of the hit, not the full jolt
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg != null and bool(reg.call("get_value", "reduce_motion")):
		amount *= 0.3
	_shake = clampf(maxf(_shake, amount), 0.0, 1.0)


func _process(delta: float) -> void:
	if _shake > 0.001:
		_shake = maxf(_shake - delta * 2.2, 0.0)
		var a := _shake * _shake * 0.35 * maxf(cam_scale, 1.0)
		tp_camera.h_offset = randf_range(-a, a)
		tp_camera.v_offset = randf_range(-a, a)
		camera.h_offset = tp_camera.h_offset * 0.3
		camera.v_offset = tp_camera.v_offset * 0.3
	elif tp_camera.h_offset != 0.0 or tp_camera.v_offset != 0.0:
		tp_camera.h_offset = 0.0
		tp_camera.v_offset = 0.0
		camera.h_offset = 0.0
		camera.v_offset = 0.0
