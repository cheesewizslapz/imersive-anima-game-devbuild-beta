class_name HolotableTravel
extends Node3D
## E at the hub's holotable opens the travel view (travel helper, Oct 11, 2026).
## The camera glides in beside the table, the table's map folds away and the hologram planet
## (planet_view/globe_holo.tscn) rises over it; the travel panel (TravelPanel) slides in on the right. Choosing a
## place turns the globe so that place faces you; pick, confirm, and the portal (AnimaTravel.go) takes over.
## Esc backs out: the globe sinks, the map comes back and the camera returns to the player.
##
## HolotableTravel.attach(hub_scene) finds the holotable (the parent of the node named "holotable_map"), adds this
## node there and takes over E at the table: the table's StationAnimator keeps animating but no longer swaps map
## and globe on E (its map_globe_toggle is turned off).
## holo (Oct 12): the table now carries the big hologram (scripts/holo/holo_map.gd) and E enters holo mode
## (scripts/holo/holo_mode.gd): turn, tilt, zoom, disc <-> globe, click a marker or pin, TRAVEL. This view (the
## travel list) opens from holo mode (L, X or TRAVEL LIST) and hands the table back to it when it closes; open()
## still opens it straight. Set `holo_enabled` false to get the old E (straight to this list) back.

signal opened
signal closed
signal travel_started(region_id: String)

const GLOBE_SCENE := "res://planet_view/globe_holo.tscn"

## The gazebo's roof comes down to about 2.7 m at 1.75 m from the table, so the globe and the camera stay low.
@export var globe_radius: float = 0.42
## Height of the globe's bottom above the table's map.
@export var globe_lift: float = 0.06
@export var camera_fov: float = 50.0
@export var camera_distance: float = 1.65
## Camera eye height relative to the globe's centre.
@export var camera_height: float = -0.1
## Sideways shift of the camera (metres, to its right) so the globe sits left of the panel.
@export var camera_shift: float = 0.48
@export var camera_time: float = 0.7

## holo (Oct 12): E enters holo mode when the hologram is built (false: E opens this travel list, as in v3.1).
@export var holo_enabled: bool = true

var map: Node3D
var model_globe: Node3D
## holo (Oct 12): the big hologram and its hands-on mode
var holo_map: HoloMap
var holo_mode: HoloMode
var _from_holo: HoloMode
var panel: TravelPanel
var globe: Node3D
var pivot: Node3D
var cam: Camera3D
var player: Player
var is_open: bool = false
## The region the globe is turning to.
var focus_region: String = ""

var _map_rest: Transform3D = Transform3D.IDENTITY
var _model_rest: Transform3D = Transform3D.IDENTITY
var _spin_target: float = 0.0
var _tilt_target: float = 0.0
var _tw: Tween
var _cam_tw: Tween


## Finds the holotable in a scene and gives it travel. Returns the HolotableTravel (null if there is no table).
static func attach(scene: Node) -> HolotableTravel:
	var maps := scene.find_children("holotable_map", "Node3D", true, false)
	if maps.is_empty():
		return null
	var table := maps[0].get_parent()
	for c: Node in table.get_children():
		if c is HolotableTravel:
			return c as HolotableTravel
	var h := HolotableTravel.new()
	h.name = "HolotableTravel"
	table.add_child(h)
	return h


func _ready() -> void:
	var table := get_parent()
	map = table.find_child("holotable_map", false, false) as Node3D
	model_globe = table.find_child("holotable_globe", false, false) as Node3D
	if map:
		_map_rest = map.transform
	if model_globe:
		_model_rest = model_globe.transform
	add_to_group(&"usable")
	for c: Node in table.get_children():
		if c is StationAnimator:
			_tame(c as StationAnimator)
	get_tree().node_added.connect(_on_node_added)
	set_process(false)
	if holo_enabled:
		_attach_holo(table)


## holo (Oct 12): mounts the hologram on this table and gives it a holo mode.
func _attach_holo(table: Node) -> void:
	holo_map = HoloMap.attach(table)
	if holo_map == null:
		return
	holo_mode = HoloMode.new()
	holo_mode.name = "HoloMode"
	holo_mode.map = holo_map
	holo_mode.holotable = self
	add_child(holo_mode)


## The table's own animator keeps spinning and glowing, but E belongs to travel now.
func _tame(a: StationAnimator) -> void:
	a.map_globe_toggle = false
	if a.is_in_group(&"usable"):
		a.remove_from_group(&"usable")


func _on_node_added(n: Node) -> void:
	if n is StationAnimator and n.get_parent() == get_parent():
		_tame(n as StationAnimator)


# --- the Player's E-to-use (group "usable") ---------------------------------------------------------------------

func use() -> void:
	if holo_enabled and holo_mode and holo_mode.can_enter():
		holo_mode.enter()   # holo (Oct 12)
		return
	open()


func use_hint() -> String:
	if is_open or AnimaTravel.is_busy():
		return ""
	if holo_enabled and holo_mode:
		if holo_mode.state != "off":
			return ""
		if holo_mode.can_enter():
			return "explore the holo map and travel"   # holo (Oct 12)
	return "travel the planet"


## holo (Oct 12): holo mode's TRAVEL LIST: this view takes the table, then hands it back to holo mode.
func open_from_holo(hm: HoloMode) -> void:
	_from_holo = hm
	if holo_map:
		holo_map.set_shown(false)
	open()
	if not is_open:
		_back_to_holo()


## holo (Oct 12): a region pin's TRAVEL on the globe: the same portal as the list.
func travel_to(region_id: String) -> bool:
	if AnimaTravel.is_busy():
		return false
	var ok := AnimaTravel.go(get_tree(), region_id)
	if ok:
		travel_started.emit(region_id)
	return ok


func _back_to_holo() -> void:
	var hm := _from_holo
	_from_holo = null
	if holo_map:
		holo_map.set_shown(true)
	if hm and is_instance_valid(hm):
		hm.resume_from_list()
		_mute_table(true)


func interact_position() -> Vector3:
	return map.global_position if map else global_position


# --- open / close ---------------------------------------------------------------------------------------------

func open() -> void:
	if is_open or AnimaTravel.is_busy():
		return
	player = get_tree().get_first_node_in_group(&"player") as Player
	is_open = true
	if player:
		player.controls_enabled = false
		player.release_mouse_buttons()
	_mute_table(true)
	_show_globe()
	_camera_in()
	panel = TravelPanel.new()
	panel.name = "TravelPanel"
	panel.current_region = AnimaTravel.current_region(get_tree())
	panel.selection_changed.connect(focus)
	panel.confirmed.connect(_go)
	panel.cancelled.connect(close)
	add_child(panel)
	set_process(true)
	opened.emit()


## Back out: panel away, globe down, map back, camera back to the player.
func close() -> void:
	if not is_open:
		return
	is_open = false
	if panel and is_instance_valid(panel):
		panel.close()
	panel = null
	_hide_globe()
	_camera_out()
	_mute_table(false)
	closed.emit()


## Turns the hologram so a region faces the viewer.
func focus(region_id: String) -> void:
	var r := AnimaTravelPoints.get_region(region_id)
	if r.is_empty():
		return
	focus_region = region_id
	var planet: Dictionary = r.get("planet", {})
	_spin_target = -deg_to_rad(float(planet.get("lon", 0.0)))
	_tilt_target = deg_to_rad(float(planet.get("lat", 0.0)))
	_highlight(str(r.get("place_id", "")))


func _go(region_id: String) -> void:
	if panel and is_instance_valid(panel):
		panel.close()
	panel = null
	if AnimaTravel.go(get_tree(), region_id):
		is_open = false
		AnimaTravel.portal.finished.connect(_on_portal_finished)
		travel_started.emit(region_id)
	else:
		is_open = true
		close()


## The portal could not open the way (the scene failed to load): give the view back to the player.
func _on_portal_finished(_region_id: String, ok: bool) -> void:
	if not ok and is_inside_tree():
		is_open = true
		close()


## The table's talking (its ProximityTrigger and speech bubble) pauses while the travel view is open: the bubble
## would float right between the camera and the globe.
func _mute_table(mute: bool) -> void:
	for t: Node in get_parent().find_children("*", "ProximityTrigger", true, false):
		var trig := t as ProximityTrigger
		trig.enabled = not mute
		if mute and trig.bubble and is_instance_valid(trig.bubble):
			trig.bubble.hide_now()


# --- the hologram globe ---------------------------------------------------------------------------------------

func _globe_centre() -> Vector3:
	var top := global_position + Vector3.UP * 1.4
	if map is VisualInstance3D:
		var aabb := (map as VisualInstance3D).get_aabb()
		var gt := map.global_transform
		top = gt * aabb.get_center()
		top.y = (gt * (aabb.position + Vector3(0.0, aabb.size.y, 0.0))).y
	elif map:
		top = map.global_position
	return top + Vector3.UP * (globe_lift + globe_radius)


func _show_globe() -> void:
	var centre := _globe_centre()
	if pivot == null:
		pivot = Node3D.new()
		pivot.name = "GlobePivot"
		add_child(pivot)
		var ps := load(GLOBE_SCENE) as PackedScene
		if ps:
			globe = ps.instantiate() as Node3D
			globe.set("radius", globe_radius)
			globe.set("spinning", false)
			globe.set("start_focus", "")
			pivot.add_child(globe)
	pivot.global_position = centre
	# face the travel camera's eye, so the chosen place sits dead centre in the view
	var to_cam := _view_transform().origin - centre
	to_cam.y = 0.0
	pivot.global_basis = Basis.looking_at(-to_cam.normalized(), Vector3.UP)
	pivot.visible = true
	pivot.scale = Vector3.ONE * 0.01
	if _tw:
		_tw.kill()
	_tw = create_tween().set_parallel(true)
	_tw.tween_property(pivot, "scale", Vector3.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.12)
	if map:
		_tw.tween_property(map, "transform", Transform3D(_map_rest.basis.scaled_local(Vector3.ONE * 0.01), _map_rest.origin), 0.3).set_trans(Tween.TRANS_CUBIC)
	if model_globe:
		_tw.tween_property(model_globe, "scale", _model_rest.basis.get_scale() * 0.01, 0.25)
	# start facing where we are, so the first turn to the destination is visible
	var here := AnimaTravelPoints.get_region(AnimaTravel.current_region(get_tree()))
	if globe and not here.is_empty():
		var pl: Dictionary = here.get("planet", {})
		_spin(-deg_to_rad(float(pl.get("lon", 0.0))))
		globe.rotation.x = deg_to_rad(float(pl.get("lat", 0.0)))


func _hide_globe() -> void:
	set_process(false)
	if _tw:
		_tw.kill()
	_tw = create_tween().set_parallel(true)
	if pivot:
		_tw.tween_property(pivot, "scale", Vector3.ONE * 0.01, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	if map:
		_tw.tween_property(map, "transform", _map_rest, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(0.15)
	if model_globe:
		_tw.tween_property(model_globe, "scale", _model_rest.basis.get_scale(), 0.4).set_delay(0.15)
	_tw.chain().tween_callback(func() -> void:
		if pivot and not is_open:
			pivot.visible = false)


func _highlight(place_id: String) -> void:
	if globe == null:
		return
	for m: Node in globe.find_children("Place_*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if not mi.has_meta(&"travel_energy"):
			var e: Variant = mi.get_instance_shader_parameter("energy")
			mi.set_meta(&"travel_energy", float(e) if e != null else 3.0)
		var is_it := str(mi.get_meta(&"place_id", "")) == place_id
		mi.set_instance_shader_parameter("energy", 7.5 if is_it else float(mi.get_meta(&"travel_energy")))


func _process(delta: float) -> void:
	if globe == null:
		return
	var k := 1.0 - exp(-4.5 * delta)
	var s := _spin_node()
	if s:
		s.rotation.y = lerp_angle(s.rotation.y, _spin_target, k)
	globe.rotation.x = lerp_angle(globe.rotation.x, _tilt_target, k)


func _spin_node() -> Node3D:
	if globe == null:
		return null
	return globe.get_node_or_null(^"Tilt/Spin") as Node3D


func _spin(angle: float) -> void:
	var s := _spin_node()
	if s:
		s.rotation.y = angle


# --- the camera -----------------------------------------------------------------------------------------------

## Flat direction from the globe toward the viewer (the player's side of the table).
func _view_dir() -> Vector3:
	var c := _globe_centre()
	var from := player.global_position if player else c + Vector3(1, 0, 0)
	var d := Vector3(from.x - c.x, 0.0, from.z - c.z)
	if d.length() < 0.2:
		d = -global_transform.basis.z
		d.y = 0.0
	return d.normalized()


func _view_transform() -> Transform3D:
	var c := _globe_centre()
	var d := _view_dir()
	var eye := c + d * camera_distance + Vector3.UP * camera_height
	var xf := Transform3D(Basis.IDENTITY, eye).looking_at(c, Vector3.UP)
	return xf.translated_local(Vector3.RIGHT * camera_shift)


func _camera_in() -> void:
	var from := get_viewport().get_camera_3d()
	cam = Camera3D.new()
	cam.name = "TravelCamera"
	cam.near = 0.05
	cam.far = 1500.0
	cam.cull_mask = 0xFFFFF & ~(1 << (Player.AVATAR_LAYER - 1))
	add_child(cam)
	if from:
		cam.global_transform = from.global_transform
		cam.fov = from.fov
	else:
		cam.global_transform = _view_transform()
	cam.make_current()
	if _cam_tw:
		_cam_tw.kill()
	_cam_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_cam_tw.tween_property(cam, "global_transform", _view_transform(), camera_time)
	_cam_tw.tween_property(cam, "fov", camera_fov, camera_time)


func _camera_out() -> void:
	if cam == null:
		_give_back()
		return
	var to := player.active_camera() if player else null
	if _from_holo and is_instance_valid(_from_holo) and _from_holo.cam:
		to = _from_holo.cam   # holo (Oct 12): back to holo mode's view
	if _cam_tw:
		_cam_tw.kill()
	if to == null:
		_give_back()
		return
	_cam_tw = create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_cam_tw.tween_property(cam, "global_transform", to.global_transform, camera_time * 0.8)
	_cam_tw.tween_property(cam, "fov", to.fov, camera_time * 0.8)
	_cam_tw.chain().tween_callback(_give_back)


func _give_back() -> void:
	if _from_holo:
		if cam:
			cam.queue_free()
			cam = null
		_back_to_holo()
		return
	if player:
		player.active_camera().make_current()
		player.controls_enabled = true
	if cam:
		cam.queue_free()
		cam = null
