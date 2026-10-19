class_name HoloMode
extends Node3D
## Hands on the holotable's hologram (holo, Oct 12, 2026). E at the table enters; the camera eases to an orbit view
## of the HoloMap and these work until E or Esc gives the camera and controls back:
##   mouse: drag turns the map, right-drag or Shift+drag tilts the view, wheel zooms (the disc zooms into the
##          region around the mouse; the globe comes closer), Shift+wheel raises or flattens the relief (x1 .. x8),
##          click a marker or pin: a small card with TRAVEL
##   keys:  Space (or the MAP / GLOBE button) switches disc <-> globe, A/D or arrows turn, W/S tilt, Q/Z zoom,
##          Tab picks the next marker, Enter travels from the open card, L opens the travel list (the older panel)
##   pad:   left stick turns, right stick (or left up/down) tilts, triggers zoom, A selects / travels,
##          B closes the card / leaves, Y switches disc <-> globe, D-pad left/right picks the next marker
## TRAVEL: a place on the disc fast travels there (the M map's own fast travel); a region pin on the globe goes
## through the holotable's portal (AnimaTravel.go). Tests can swap `travel_handler` for a stub.
## While on: the player is frozen, the M map and the Esc menu stay shut (Esc leaves holo mode first), the table's
## speech bubble is muted. Nothing here is saved.

signal entered
signal left
signal card_opened(marker: Dictionary)
signal travel_requested(kind: String, id: String)

const HINT_MOUSE := "Drag: turn    Right-drag / Shift+drag: tilt    Wheel: zoom    Shift+wheel: relief    Space: globe / map    Click a marker    L: travel list    E / Esc: leave"
const HINT_PAD := "Left stick: turn    Right stick: tilt    Triggers: zoom    Y: globe / map    D-pad: next marker    A: select    B: leave"

@export var fov: float = 52.0
@export var tilt_min: float = 12.0
@export var tilt_max: float = 72.0
@export var dist_disc: float = 3.1
@export var dist_globe: float = 4.2
@export var dist_min: float = 1.8
@export var dist_max: float = 5.5
@export var ease_rate: float = 7.0
@export var turn_per_px: float = 0.008
@export var tilt_per_px: float = 0.25

var map: HoloMap
var holotable: Node   ## HolotableTravel (the portal and the older travel list)
var player: Node3D
var cam: Camera3D
var active: bool = false
## "off", "on", "leaving", "list" (the older travel list has the table)
var state: String = "off"
## The first look at the map: a lower angle than before, so the tiny models show some of their sides.
const TILT_START := 30.0
var tilt: float = TILT_START
var dist: float = 3.1
var selected: Dictionary = {}
## Callable(kind: String, id: String) -> bool. Default: fast travel (place) or the portal (region).
var travel_handler: Callable

var _dir: Vector3 = Vector3.BACK
var _lmb: bool = false
var _rmb: bool = false
var _press: Vector2 = Vector2.ZERO
var _dragged: bool = false
var _pad: bool = false
var _leave_t: float = 0.0
var _ui: CanvasLayer
var _hint: Label
var _card: PanelContainer
var _card_name: Label
var _card_info: Label
var _card_go: Button
var _switch_btn: Button
var _cycle: int = -1
var _muted_map: Node
var _map_mode: int = Node.PROCESS_MODE_INHERIT
## Roof pieces hidden from the holo camera (render layer 20) while holo mode is on: [[node, old layers], ...]
var _xray: Array = []

const XRAY_LAYER := 1 << 19


func _ready() -> void:
	set_process(false)
	set_process_input(false)
	if not travel_handler.is_valid():
		travel_handler = _default_travel


# --- in and out -----------------------------------------------------------------------------------------------

func can_enter() -> bool:
	return state == "off" and map != null and map.is_built and not AnimaTravel.is_busy()


func enter() -> bool:
	if not can_enter():
		return false
	player = get_tree().get_first_node_in_group(&"player") as Node3D
	if player:
		player.set("controls_enabled", false)
		if player.has_method("release_mouse_buttons"):
			player.call("release_mouse_buttons")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var c := map.view_centre()
	var from := player.global_position if player else c + Vector3.BACK * 3.0
	_dir = Vector3(from.x - c.x, 0.0, from.z - c.z)
	if _dir.length() < 0.2:
		_dir = Vector3.BACK
	_dir = _dir.normalized()
	map.face_hero(_dir)
	tilt = TILT_START
	dist = dist_globe if map.showing_globe else dist_disc
	_mute(true)
	var cur := get_viewport().get_camera_3d()
	cam = Camera3D.new()
	cam.name = "HoloCamera"
	cam.near = 0.05
	cam.far = 1500.0
	cam.cull_mask = 0xFFFFF & ~(1 << 1) & ~XRAY_LAYER   # the player's own body (layer 2) and the roof stay out of the way
	_roof_xray(true)
	add_child(cam)
	if cur:
		cam.global_transform = cur.global_transform
		cam.fov = cur.fov
	else:
		cam.global_transform = _view_transform()
	cam.make_current()
	_build_ui()
	state = "on"
	active = true
	set_process(true)
	set_process_input(true)
	entered.emit()
	return true


## Gives the camera and controls back (eased; `instant` skips the ease, e.g. right before a travel).
func leave(instant: bool = false) -> void:
	if state == "off":
		return
	_close_card()
	if _ui:
		_ui.queue_free()
		_ui = null
	active = false
	set_process_input(false)
	_mute(false)
	map.set_highlight({})
	if map.showing_globe:
		map.set_globe(false, not instant)   # the table goes back to its relief map
	map.turn = 0.0
	if instant or player == null or not player.has_method("active_camera"):
		_give_back()
		return
	state = "leaving"
	_leave_t = 0.0


func _give_back() -> void:
	_roof_xray(false)
	state = "off"
	active = false
	set_process(false)
	set_process_input(false)
	if player and is_instance_valid(player):
		if player.has_method("active_camera"):
			(player.call("active_camera") as Camera3D).make_current()
		player.set("controls_enabled", true)
	if cam:
		cam.queue_free()
		cam = null
	left.emit()


## The roof over the table (anything of the gazebo that sits wholly above the disc) is moved to a render layer
## only the holo camera skips, so the orbit view sees the map from above; put back on leaving.
func _roof_xray(on: bool) -> void:
	if not on:
		for e: Array in _xray:
			if is_instance_valid(e[0]):
				(e[0] as VisualInstance3D).layers = int(e[1])
		_xray.clear()
		return
	if map.table == null:
		return
	var disc_y := map.global_position.y
	for n: Node in map.table.find_children("*", "GeometryInstance3D", true, false):
		if map.is_ancestor_of(n) or (holotable and holotable.is_ancestor_of(n)):
			continue
		var g := n as GeometryInstance3D
		if not g.visible or g is Label3D:
			continue
		var a := g.global_transform * g.get_aabb()
		# wholly above the disc (the thatch), or mostly above it and not standing on the floor (lanterns, ties);
		# a new gazebo can also tag pieces with the group "holo_xray"
		var high := a.position.y > disc_y + 0.3 or (a.get_center().y > disc_y + 0.9 and a.position.y > disc_y - 0.5)
		if high or g.is_in_group(&"holo_xray"):
			_xray.append([g, g.layers])
			g.layers = XRAY_LAYER


## While on: the M map sleeps (its M/T/Esc would fight this) and the table's speech bubble pauses.
func _mute(on: bool) -> void:
	if holotable and holotable.has_method("_mute_table"):
		holotable.call("_mute_table", on)
	if on:
		_muted_map = null
		var scene := get_tree().current_scene
		if scene:
			for c: Node in scene.get_children():
				if c is CanvasLayer and c.has_method("travel_to_region"):
					_muted_map = c
					_map_mode = c.process_mode
					c.process_mode = Node.PROCESS_MODE_DISABLED
	elif _muted_map and is_instance_valid(_muted_map):
		_muted_map.process_mode = _map_mode as Node.ProcessMode
		_muted_map = null


# --- the view -------------------------------------------------------------------------------------------------

func _view_transform() -> Transform3D:
	var c := map.view_centre()
	var t := deg_to_rad(tilt)
	var eye := c + (_dir * cos(t) + Vector3.UP * sin(t)) * dist
	eye = _keep_clear(c, eye)
	return Transform3D(Basis.IDENTITY, eye).looking_at(c, Vector3.UP)


## Pulls the camera in front of roofs and posts (the world's collision, layer 1) between it and the map.
func _keep_clear(c: Vector3, eye: Vector3) -> Vector3:
	if not is_inside_tree():
		return eye
	var space := get_world_3d().direct_space_state
	var from := c + (eye - c).normalized() * 0.6
	var q := PhysicsRayQueryParameters3D.create(from, eye, 1)
	if player is CollisionObject3D:
		q.exclude = [(player as CollisionObject3D).get_rid()]
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return eye
	var p: Vector3 = hit["position"]
	var d := maxf((p - c).length() - 0.25, dist_min * 0.7)
	return c + (eye - c).normalized() * d


func _process(delta: float) -> void:
	if cam == null:
		return
	var k := 1.0 - exp(-ease_rate * delta)
	if state == "leaving":
		_leave_t += delta
		var to := player.call("active_camera") as Camera3D if player and is_instance_valid(player) else null
		if to == null:
			_give_back()
			return
		cam.global_transform = cam.global_transform.interpolate_with(to.global_transform, k)
		cam.fov = lerpf(cam.fov, to.fov, k)
		if _leave_t > 0.6:
			_give_back()
		return
	if state != "on":
		return
	_pad_axes(delta)
	cam.global_transform = cam.global_transform.interpolate_with(_view_transform(), k)
	cam.fov = lerpf(cam.fov, fov, k)
	if _pad and _card == null:
		map.set_highlight(_centre_marker())
	_update_card_position()


func _pad_axes(delta: float) -> void:
	var lx := Input.get_joy_axis(0, JOY_AXIS_LEFT_X)
	var ly := Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)
	var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
	var lt := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	var rt := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT)
	var dz := 0.2
	var any := false
	if absf(lx) > dz:
		turn_by(lx * 1.8 * delta)
		any = true
	var tl := ry if absf(ry) > dz else (ly if absf(ly) > dz else 0.0)
	if tl != 0.0:
		tilt_by(-tl * 60.0 * delta)
		any = true
	if rt > dz or lt > dz:
		zoom_by((rt - lt) * 2.5 * delta)
		any = true
	# keys held: A/D or arrows turn, W/S tilt, Q/Z zoom
	var kt := float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var kw := float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)) - float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var kz := float(Input.is_physical_key_pressed(KEY_Q)) - float(Input.is_physical_key_pressed(KEY_Z))
	if kt != 0.0:
		turn_by(kt * 1.4 * delta)
	if kw != 0.0:
		tilt_by(kw * 45.0 * delta)
	if kz != 0.0:
		zoom_by(kz * 2.0 * delta)
	if any and not _pad:
		_set_pad(true)


## Turns the map (disc or globe) about its upright axis.
func turn_by(radians: float) -> void:
	map.turn = wrapf(map.turn + radians, -TAU, TAU)


func tilt_by(degrees: float) -> void:
	tilt = clampf(tilt + degrees, tilt_min, tilt_max)


## Zoom: + is closer. The disc zooms into the region (around `at`, a region (x, z), or the disc's centre); the
## globe brings the camera closer.
func zoom_by(amount: float, at: Variant = null) -> void:
	if map.showing_globe or map.morph > 0.5:
		dist = clampf(dist - amount * 1.2, dist_min, dist_max)
		return
	var z := map.zoom * exp(amount * 0.6)
	if at is Vector2:
		map.zoom_at(z, at as Vector2)
	else:
		map.set_zoom(z)
	_close_card()


## Raises (+) or flattens (-) the disc's relief by whole steps of the vertical scale (x1 .. x8), with a short note.
func relief_by(steps: float) -> void:
	if map.showing_globe:
		return
	map.set_relief_scale(roundf(map.relief_scale + steps))
	if _hint:
		_hint.text = "Relief x%d" % roundi(map.relief_scale)
		var tw := create_tween()
		tw.tween_interval(1.2)
		tw.tween_callback(func() -> void:
			if _hint:
				_hint.text = HINT_PAD if _pad else HINT_MOUSE)


func toggle_globe() -> void:
	var on := not map.showing_globe
	_close_card()
	map.set_highlight({})
	if on:
		# the region you are in turns to face you as the globe forms
		map.face_region(map.region_id, _dir)
	else:
		map.turn = 0.0
	map.set_globe(on)
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(self, "dist", dist_globe if on else dist_disc, map.morph_seconds)
	if _switch_btn:
		_switch_btn.text = "MAP" if on else "GLOBE"


# --- input ----------------------------------------------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if state != "on":
		return
	var vp := get_viewport()
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		_set_pad(false)
		if _ui_has(mb.position):
			return   # the buttons and the card take their own clicks
		match mb.button_index:
			MOUSE_BUTTON_LEFT:
				_lmb = mb.pressed
				if mb.pressed:
					_press = mb.position
					_dragged = false
				elif not _dragged:
					click(mb.position)
			MOUSE_BUTTON_RIGHT:
				_rmb = mb.pressed
			MOUSE_BUTTON_WHEEL_UP:
				if mb.pressed and mb.shift_pressed:
					relief_by(1.0)
				elif mb.pressed:
					zoom_by(0.35, map.world_under(cam, mb.position))
			MOUSE_BUTTON_WHEEL_DOWN:
				if mb.pressed and mb.shift_pressed:
					relief_by(-1.0)
				elif mb.pressed:
					zoom_by(-0.35, map.world_under(cam, mb.position))
		vp.set_input_as_handled()
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _lmb or _rmb:
			if not _dragged and mm.position.distance_to(_press) < 4.0 and not _rmb:
				return
			_dragged = true
			if _rmb or Input.is_key_pressed(KEY_SHIFT):
				tilt_by(mm.relative.y * tilt_per_px)
			else:
				turn_by(mm.relative.x * turn_per_px)
			vp.set_input_as_handled()
	elif event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var key := event as InputEventKey
		var code := key.physical_keycode if key.physical_keycode != KEY_NONE else key.keycode
		_set_pad(false)
		if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel") or code == KEY_ESCAPE:
			if _card:
				_close_card()
			else:
				leave()
		elif event.is_action_pressed("use"):
			leave()
		elif code == KEY_SPACE:
			toggle_globe()
		elif code == KEY_TAB:
			cycle(1)
		elif code == KEY_ENTER or code == KEY_KP_ENTER:
			if _card:
				_travel_selected()
		elif code == KEY_L:
			open_travel_list()
		elif code >= KEY_F1 and code <= KEY_F12 or code == KEY_N or code == KEY_BACKSLASH:
			return   # help, settings, saves, day/night still work
		vp.set_input_as_handled()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var jb := event as InputEventJoypadButton
		_set_pad(true)
		match jb.button_index:
			JOY_BUTTON_A:
				if _card:
					_travel_selected()
				else:
					var m := _centre_marker()
					if not m.is_empty():
						_open_card(m)
			JOY_BUTTON_B:
				if _card:
					_close_card()
				else:
					leave()
			JOY_BUTTON_Y:
				toggle_globe()
			JOY_BUTTON_X:
				open_travel_list()
			JOY_BUTTON_DPAD_RIGHT:
				cycle(1)
			JOY_BUTTON_DPAD_LEFT:
				cycle(-1)
			JOY_BUTTON_START:
				leave()
		vp.set_input_as_handled()
	elif event is InputEventJoypadMotion:
		vp.set_input_as_handled()


func _set_pad(on: bool) -> void:
	if on == _pad:
		return
	_pad = on
	if _hint:
		_hint.text = HINT_PAD if on else HINT_MOUSE
	if not on and _card == null:
		map.set_highlight({})


func _ui_has(p: Vector2) -> bool:
	if _ui == null:
		return false
	for c: Control in [_card, _switch_btn.get_parent() as Control if _switch_btn else null]:
		if c and c.visible and c.get_global_rect().has_point(p):
			return true
	return false


## A click at a screen point: a marker opens its card (a group of close places zooms in on them instead).
func click(screen_pos: Vector2) -> Dictionary:
	var m := map.pick(cam, screen_pos)
	if m.is_empty():
		_close_card()
		return m
	if str(m["kind"]) == "place" and int(m["members"]) > 0 and map.zoom < map.max_zoom * 0.99:
		map.zoom_at(map.zoom * 2.5, Vector2(float(m["x"]), float(m["z"])))
		return m
	_open_card(m)
	return m


## Picks the next marker (by angle round the view) and opens its card.
func cycle(step: int) -> void:
	var ms := map.markers()
	if ms.is_empty():
		return
	ms.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return _screen_angle(a) < _screen_angle(b))
	_cycle = posmod(_cycle + step, ms.size())
	_open_card(ms[_cycle])


func _screen_angle(m: Dictionary) -> float:
	var p := cam.unproject_position(HoloMap.marker_head(m)) - get_viewport().get_visible_rect().size * 0.5
	return atan2(p.y, p.x)


func _centre_marker() -> Dictionary:
	var sz := get_viewport().get_visible_rect().size
	return map.pick(cam, sz * 0.5, sz.y * 0.22)


# --- the card -------------------------------------------------------------------------------------------------

func _open_card(m: Dictionary) -> void:
	selected = m
	map.set_highlight(m)
	if _ui == null:
		return
	_close_card(false)
	_card = PanelContainer.new()
	_card.name = "HoloCard"
	_card.add_theme_stylebox_override("panel", TravelStyle.box(Color(0.012, 0.022, 0.055, 0.97), TravelStyle.TEAL, 2, [10, 10, 10, 10], 0.0, 14.0))   # round 3: darker plate
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	_card.add_child(v)
	_card_name = TravelStyle.label(str(m["name"]), 26, TravelStyle.PAPER, 0.6, 0.12, 1, 6)
	v.add_child(_card_name)
	_card_info = TravelStyle.label(card_info(m), 17, TravelStyle.MUTED, 0.2)
	v.add_child(_card_info)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	_card_go = _button("TRAVEL", _travel_selected)
	_card_go.disabled = _is_here(m)
	row.add_child(_card_go)
	row.add_child(_button("CLOSE", _close_card))
	_ui.add_child(_card)
	_update_card_position()
	card_opened.emit(m)


func card_info(m: Dictionary) -> String:
	if str(m["kind"]) == "region":
		var here := map.region_id
		if str(m["id"]) == here:
			return "Region  ·  you are here"
		return "Region  ·  %s km away" % _thousands(roundi(AnimaTravel.distance_km(here, str(m["id"]))))
	var kind: String = HoloMap.TYPE_NAME.get(str(m.get("type", "")), "Place")
	if _is_here(m):
		return "%s  ·  you are here" % kind
	var d := Vector2(float(m["x"]), float(m["z"])).distance_to(Vector2(player.global_position.x, player.global_position.z)) if player else 0.0
	return "%s  ·  %s away" % [kind, ("%d m" % roundi(d)) if d < 1000.0 else ("%.1f km" % (d / 1000.0))]


func _is_here(m: Dictionary) -> bool:
	if str(m["kind"]) == "region":
		return str(m["id"]) == map.region_id
	if player == null:
		return false
	return Vector2(float(m["x"]), float(m["z"])).distance_to(Vector2(player.global_position.x, player.global_position.z)) < 12.0


func _thousands(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out


func _close_card(clear: bool = true) -> void:
	if _card:
		_card.queue_free()
		_card = null
	if clear:
		selected = {}
		if map:
			map.set_highlight({})


func is_card_open() -> bool:
	return _card != null


## The card sits beside its marker on screen (kept inside the screen).
func _update_card_position() -> void:
	if _card == null or selected.is_empty() or cam == null:
		return
	var at := HoloMap.marker_head(selected)
	var sz := get_viewport().get_visible_rect().size
	var p := cam.unproject_position(at) + Vector2(28, -40)
	var cs := _card.get_combined_minimum_size()
	_card.size = cs
	_card.position = Vector2(clampf(p.x, 12.0, sz.x - cs.x - 12.0), clampf(p.y, 60.0, sz.y - cs.y - 70.0))


func _travel_selected() -> void:
	if selected.is_empty() or _is_here(selected):
		return
	var kind := str(selected["kind"])
	var id := str(selected["id"])
	travel_requested.emit(kind, id)
	travel_handler.call(kind, id)


## Fast travel to a place of this region (the M map's own), or through the portal to a region.
func _default_travel(kind: String, id: String) -> bool:
	leave(true)
	if kind == "region":
		return bool(holotable.call("travel_to", id)) if holotable and holotable.has_method("travel_to") else AnimaTravel.go(get_tree(), id)
	var scene := get_tree().current_scene
	if scene:
		for c: Node in scene.get_children():
			if c is CanvasLayer and c.has_method("travel_to_region"):
				var ps: Array = c.get("places")
				for i: int in ps.size():
					if str((ps[i] as Dictionary).get("id", "")) == id:
						c.call("_travel", i)
						return true
	return false


## The older travel list (TravelPanel) takes the table; holo mode comes back when it closes.
func open_travel_list() -> void:
	if holotable == null or not holotable.has_method("open_from_holo"):
		return
	_close_card()
	state = "list"
	set_process_input(false)
	if _ui:
		_ui.visible = false
	holotable.call("open_from_holo", self)


## Called by HolotableTravel when its list closes without travelling.
func resume_from_list() -> void:
	if state != "list":
		return
	state = "on"
	map.set_shown(true)
	if cam:
		cam.make_current()
	if _ui:
		_ui.visible = true
	set_process_input(true)


# --- HUD bits -------------------------------------------------------------------------------------------------

func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.name = "HoloUI"
	_ui.layer = 40
	add_child(_ui)
	_hint = TravelStyle.label(HINT_PAD if _pad else HINT_MOUSE, 16, TravelStyle.PAPER, 0.15, 0.0, 0, 9)
	_hint.name = "Hint"
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_hint.anchor_left = 0.0
	_hint.anchor_right = 1.0
	_hint.offset_left = 0.0
	_hint.offset_right = 0.0
	_hint.offset_top = -84.0
	_hint.offset_bottom = -58.0
	_ui.add_child(_hint)
	var bar := HBoxContainer.new()
	bar.name = "Buttons"
	bar.add_theme_constant_override("separation", 8)
	bar.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	bar.offset_left = -380.0
	bar.offset_right = -18.0
	bar.offset_top = 18.0
	bar.alignment = BoxContainer.ALIGNMENT_END
	_ui.add_child(bar)
	_switch_btn = _button("MAP" if map.showing_globe else "GLOBE", toggle_globe)
	_switch_btn.name = "Switch"
	bar.add_child(_switch_btn)
	bar.add_child(_button("TRAVEL LIST", open_travel_list))
	bar.add_child(_button("LEAVE", leave))


func _button(text: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", TravelStyle.font(0.5, 0.1, 1))
	b.add_theme_font_size_override("font_size", 16)
	b.add_theme_color_override("font_color", TravelStyle.INK)
	b.add_theme_color_override("font_hover_color", TravelStyle.INK)
	b.add_theme_color_override("font_disabled_color", Color(0.2, 0.25, 0.3))
	b.add_theme_stylebox_override("normal", TravelStyle.box(TravelStyle.TEAL, Color(0, 0, 0, 0), 0, [6, 6, 6, 6], 0.0, 8.0))
	b.add_theme_stylebox_override("hover", TravelStyle.box(TravelStyle.TEAL.lightened(0.3), Color(0, 0, 0, 0), 0, [6, 6, 6, 6], 0.0, 8.0))
	b.add_theme_stylebox_override("pressed", TravelStyle.box(TravelStyle.VIOLET, Color(0, 0, 0, 0), 0, [6, 6, 6, 6], 0.0, 8.0))
	b.add_theme_stylebox_override("disabled", TravelStyle.box(TravelStyle.MUTED.darkened(0.3), Color(0, 0, 0, 0), 0, [6, 6, 6, 6], 0.0, 8.0))
	b.pressed.connect(func() -> void: on_press.call())
	return b
