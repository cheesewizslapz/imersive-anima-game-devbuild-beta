class_name RegionShell
extends Node3D
## The shell every walkable region of the planet is built on (travel helper, Oct 11, 2026).
## scenes/regions/region_shell.tscn holds what every region needs: the alien sky (WorldEnvironment), the sun on a
## pivot (so each region can turn the sun's compass direction), the day/night controller, the shader globals driver,
## the world mood, the Player and the HUD. A region scene inherits it and puts its world under `World`
## (see scenes/regions/nile_main.tscn). This script then, when the scene starts:
##  - puts the player down: where the portal asked (AnimaTravelPoints.pending_arrival()), else at the region's
##    arrival point from travel_points.gd, else at an "ArrivalPoint" marker; snapped onto the ground (TravelArrival)
##  - makes every travel beacon usable ("E: travel home"): nodes in group "travel_beacon" and ReactZones whose
##    react kind is "travel"; a stand-in beacon (group "travel_beacon_stand_in") steps aside when a real one exists
##  - gives Terrain3D the player's camera (its collision and detail follow it)
##  - wires the HUD: use hints, Esc menu (pauses), F2 settings (shadows, bloom, render scale, FPS cap, V-Sync)
## Adding a region: one entry in planet_view/travel_points.gd + one scene that inherits region_shell.tscn.

signal arrived(on_ground: bool, info: String)

## Which region this is (its id in planet_view/travel_points.gd).
@export var region_id: String = ""
## Turns the sun's compass direction for this region (degrees, added to the day/night controller's own turn).
@export var sun_yaw_offset_deg: float = 0.0:
	set(v):
		sun_yaw_offset_deg = v
		_apply_sun_yaw()
## Give this scene its own copy of the Environment, so day/night never edits a resource another scene shares.
@export var own_environment: bool = true
## Off for a scene with no map of its own (the void hall, voidroom Oct 12): no M map is added.
@export var has_map: bool = true
## Seconds the welcome line stays on screen after arriving (0 = no line).
@export var welcome_seconds: float = 6.0
## Used only when the region has no travel_points entry and the scene is started on its own (empty = the first
## node named "ArrivalPoint" under World, else the Player where it stands in the scene).
@export var fallback_marker: NodePath

var player: Player
var hud: Hud
var sun: DirectionalLight3D
var world_env: WorldEnvironment
var day_night: DayNightController
var world: Node3D
var arrival: TravelArrival
## Every usable beacon in this region (TravelBeacon nodes).
var beacons: Array[TravelBeacon] = []
## Region the player came from ("" when the scene was started on its own).
var arrived_from: String = ""
## Where the arrival came from: "travel", "region arrival point", "marker" or "scene start".
var arrival_source: String = ""


func _enter_tree() -> void:
	if region_id != "":
		set_meta(&"region_id", region_id)
	world_env = get_node_or_null(^"Sky/WorldEnvironment") as WorldEnvironment
	if own_environment and world_env and world_env.environment and not world_env.has_meta(&"own_copy"):
		world_env.environment = world_env.environment.duplicate()
		world_env.set_meta(&"own_copy", true)


func _ready() -> void:
	player = get_node_or_null(^"Player") as Player
	hud = get_node_or_null(^"Hud") as Hud
	sun = get_node_or_null(^"Sky/SunPivot/Sun") as DirectionalLight3D
	day_night = get_node_or_null(^"Sky/DayNight") as DayNightController
	world = get_node_or_null(^"World") as Node3D
	_apply_sun_yaw()
	# this scene puts its own player down; the portal only waits for it
	AnimaTravel.arrival_handled = true
	_hook_hud()
	Settings.changed.connect(_apply_settings)
	_apply_settings()
	if player:
		player.view_changed.connect(func(_tp: bool) -> void: _follow_camera())
	_follow_camera()
	_arrive()
	_find_beacons()
	get_tree().node_added.connect(_on_node_added)
	if has_map:
		add_child(load("res://scripts/world_map_ui.gd").new())   # map v2 (Oct 11): M opens this region's map, fast travel and TRAVEL


# --- arrival ---------------------------------------------------------------------------------------------------

func _arrive() -> void:
	if player == null:
		return
	var xf := Transform3D(Basis(Vector3.UP, player.global_rotation.y), player.global_position)
	var pend := AnimaTravelPoints.pending_arrival()
	if not pend.is_empty() and str(pend.get("region", "")) == region_id and pend.get("transform") is Transform3D:
		xf = pend["transform"]
		arrival_source = "travel"
		arrived_from = str(pend.get("from", ""))
	elif AnimaTravelPoints.has_region(region_id):
		xf = AnimaTravelPoints.arrival_transform(region_id)
		arrival_source = "region arrival point"
	else:
		var m := _fallback_marker()
		if m:
			xf = Transform3D(Basis(Vector3.UP, m.global_rotation.y), m.global_position)
			arrival_source = "marker"
		else:
			arrival_source = "scene start"
	arrival = TravelArrival.place(player, xf, self)
	arrival.settled.connect(_on_settled)


func _fallback_marker() -> Node3D:
	if not fallback_marker.is_empty():
		return get_node_or_null(fallback_marker) as Node3D
	var root: Node = world if world else self
	return root.find_child("ArrivalPoint", true, false) as Node3D


func _on_settled(on_ground: bool, info: String) -> void:
	_follow_camera()
	if hud and welcome_seconds > 0.0:
		var nm := str(AnimaTravelPoints.get_region(region_id).get("name", region_id.capitalize()))
		var tip := "Welcome to %s." % nm
		if not beacons.is_empty():
			tip += "  Find the travel beacon and press E to go home."
		hud.flash(tip, welcome_seconds)
	arrived.emit(on_ground, info)


# --- travel beacons --------------------------------------------------------------------------------------------

func _find_beacons() -> void:
	for n: Node in get_tree().get_nodes_in_group(&"travel_beacon"):
		if is_ancestor_of(n) and n is Node3D:
			_wire_beacon(n as Node3D, float(n.get_meta(&"travel_radius", 0.0)))
	for z: Node in get_tree().get_nodes_in_group(&"reactors"):
		if is_ancestor_of(z) and z is Area3D and str(z.get_meta(&"react", "")) == "travel":
			_wire_beacon(z as Node3D, _zone_radius(z as Area3D))
	_drop_stand_ins()


func _on_node_added(n: Node) -> void:
	if not is_ancestor_of(n):
		return
	if n.is_in_group(&"travel_beacon") or (n is Area3D and n.is_in_group(&"reactors")):
		_late_beacon.call_deferred(n)


func _late_beacon(n: Node) -> void:
	if not is_instance_valid(n) or not n.is_inside_tree():
		return
	if n.is_in_group(&"travel_beacon") and n is Node3D:
		_wire_beacon(n as Node3D, float(n.get_meta(&"travel_radius", 0.0)))
	elif n is Area3D and str(n.get_meta(&"react", "")) == "travel":
		_wire_beacon(n as Node3D, _zone_radius(n as Area3D))
	_drop_stand_ins()


func _wire_beacon(n: Node3D, radius: float) -> void:
	for b: TravelBeacon in beacons:
		if is_instance_valid(b) and (b.get_parent() == n or b.global_position.distance_to(n.global_position) < 1.5):
			if radius > b.radius:
				b.radius = radius
			return
	var b := TravelBeacon.attach(n, radius)
	beacons.append(b)


## A real beacon (not inside a stand-in) takes over: the stand-ins are removed.
func _drop_stand_ins() -> void:
	var stand_ins := get_tree().get_nodes_in_group(&"travel_beacon_stand_in")
	if stand_ins.is_empty():
		return
	var has_real := false
	for b: TravelBeacon in beacons:
		if is_instance_valid(b) and not _inside_any(b, stand_ins):
			has_real = true
			break
	if not has_real:
		return
	var keep: Array[TravelBeacon] = []
	for b: TravelBeacon in beacons:
		if is_instance_valid(b) and not _inside_any(b, stand_ins):
			keep.append(b)
	beacons = keep
	for s: Node in stand_ins:
		if is_ancestor_of(s):
			s.queue_free()


func _inside_any(n: Node, roots: Array[Node]) -> bool:
	for r: Node in roots:
		if r == n or r.is_ancestor_of(n):
			return true
	return false


func _zone_radius(zone: Area3D) -> float:
	for c: Node in zone.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is SphereShape3D:
			return ((c as CollisionShape3D).shape as SphereShape3D).radius * zone.global_transform.basis.get_scale().x
	return 0.0


# --- sky, camera, HUD, settings ----------------------------------------------------------------------------------

func _apply_sun_yaw() -> void:
	if not is_inside_tree():
		return
	var pivot := get_node_or_null(^"Sky/SunPivot") as Node3D
	if pivot:
		pivot.rotation.y = deg_to_rad(sun_yaw_offset_deg)


## Terrain3D keeps its detail and collision around one camera: give every terrain in the region the player's.
func _follow_camera() -> void:
	if player == null:
		return
	var cam := player.active_camera()
	for t: Node in find_children("*", "Terrain3D", true, false):
		t.call("set_camera", cam)


func _hook_hud() -> void:
	if hud == null:
		return
	if player:
		player.use_hint_changed.connect(func(text: String) -> void: hud.set_hint(("E: " + text) if text != "" else ""))
	hud.resume_pressed.connect(set_menu.bind(false))
	hud.quit_pressed.connect(get_tree().quit)
	hud.menu_requested.connect(func() -> void: set_menu(not hud.is_menu_open()))
	if day_night:
		day_night.mood_changed.connect(func(m: float, manual: bool) -> void:
			hud.flash("%s (%s)" % ["Night" if m > 0.5 else "Day", "manual - \\ for the real clock" if manual else "real clock"]))
	# the help panel names this region and its beacon instead of the hub's holotable
	var help: Label = null
	if hud.help_panel and hud.help_panel.get_child_count() > 0:
		help = hud.help_panel.get_child(0) as Label
	if help:
		var nm := str(AnimaTravelPoints.get_region(region_id).get("name", region_id.capitalize()))
		help.text = help.text.replace("IMMERSIVE ANIMA: the hub", "IMMERSIVE ANIMA: " + nm).replace("(holotable: travel)", "(travel beacon: home)")


func _apply_settings() -> void:
	if sun:
		sun.shadow_enabled = bool(Settings.get_v("shadows"))
	if world_env and world_env.environment:
		world_env.environment.glow_enabled = bool(Settings.get_v("glow"))
	var rscale := float(Settings.get_v("render_scale"))
	get_viewport().scaling_3d_scale = rscale
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if rscale < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR
	Engine.max_fps = int(float(Settings.get_v("max_fps")))
	if DisplayServer.get_name() != "headless":
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(Settings.get_v("vsync")) else DisplayServer.VSYNC_DISABLED)


## Esc: open/close the menu. The world pauses while it is open.
func set_menu(open: bool) -> void:
	if player:
		player.release_mouse_buttons()
	get_tree().paused = open
	if hud:
		if open:
			hud.open_menu()
		else:
			hud.close_menu()
