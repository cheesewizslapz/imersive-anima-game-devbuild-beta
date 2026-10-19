class_name NileTownsfolk
extends Node3D
## The townsfolk of Sefarrun going about their day (nile assembly, Oct 11, 2026).
## Its children are the people the builder made (one Wanderer per person, the model inside, colours merged and
## tinted per palette). This node reads data/nile/routines.json (the people helper's day plan) and, for the
## current phase of the day (dawn, day, dusk, night, from the day/night controller), sends each kind's people to
## their groups: an area (plaza, bazaar, quay...), guard posts, fishing spots, field or beach points, or a route.
## Anyone not listed for the phase is at home: hidden and not thinking. People far from the camera stop thinking too
## (`active_radius`), and their models are only drawn within ~70 m (ViewRange), so a city of 66 costs little.
## Their lines come from data/nile/sayings_nile.json (merged into the sayings book by the region's script).

@export var routines_path: String = "res://data/nile/routines.json"
@export var active_radius: float = 150.0

var routines: Dictionary = {}
var phase: String = ""
var people: Dictionary = {}          # kind -> Array of Node3D (Wanderers)
var out_count: int = 0
var _terrain_data: Object
var _rng := RandomNumberGenerator.new()
var _check: float = 0.0
var _assigned_once: bool = false


func _ready() -> void:
	_rng.seed = 1011
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(routines_path))
	if v is Dictionary:
		routines = v
	for c: Node in get_children():
		if c is Node3D and c.has_meta(&"kind"):
			var k := str(c.get_meta(&"kind"))
			if not people.has(k):
				people[k] = []
			(people[k] as Array).append(c)
	var n: Node = get_parent()
	while n and _terrain_data == null:
		var t := n.find_child("Terrain3D", true, false)
		if t:
			_terrain_data = t.get("data")
		n = n.get_parent()
	_assign_later.call_deferred()


func _assign_later() -> void:
	# one physics frame, so the city's collision (added straight to the physics server) answers ray queries
	await get_tree().physics_frame
	apply_phase(current_phase(), true)
	_assigned_once = true


## dawn / day / dusk / night from the day/night controller (its mood, plus the clock for dawn vs dusk).
func current_phase() -> String:
	var dn := get_tree().get_first_node_in_group(&"day_night")
	var mood := 0.0
	var manual := false
	if dn:
		mood = float(dn.get("mood"))
		manual = bool(dn.get("manual"))
	if mood >= 0.75:
		return "night"
	if mood <= 0.25:
		return "day"
	var hour := float(Time.get_time_dict_from_system()["hour"])
	return "dusk" if manual or hour >= 12.0 else "dawn"


func _process(delta: float) -> void:
	if not _assigned_once:
		return
	_check -= delta
	if _check > 0.0:
		return
	_check = 1.0
	var ph := current_phase()
	if ph != phase:
		apply_phase(ph, false)
	# thinking only near the camera
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	if cam == null:
		return
	for k: String in people:
		for w: Node3D in people[k]:
			if not w.visible:
				continue
			var near := cam.global_position.distance_to(w.global_position) < active_radius
			w.process_mode = Node.PROCESS_MODE_INHERIT if near else Node.PROCESS_MODE_DISABLED


func apply_phase(ph: String, first: bool) -> void:
	phase = ph
	out_count = 0
	var kinds: Dictionary = routines.get("kinds", {})
	for k: String in people:
		var list: Array = people[k]
		var used := 0
		var groups: Array = ((kinds.get(k, {}) as Dictionary).get("schedule", {}) as Dictionary).get(ph, [])
		for g: Dictionary in groups:
			var n := int(g.get("count", 0))
			var spots := _spots_for(g, n)
			for i: int in n:
				if used >= list.size():
					break
				_send(list[used] as Node3D, spots[i] if i < spots.size() else spots[0], g, first)
				used += 1
		for j: int in range(used, list.size()):
			var w := list[j] as Node3D
			w.visible = false
			w.process_mode = Node.PROCESS_MODE_DISABLED
		out_count += used


## Spots for one group: [position, yaw or NAN].
func _spots_for(g: Dictionary, n: int) -> Array:
	var area := str(g.get("area", "plaza"))
	var areas: Dictionary = routines.get("areas", {})
	var out: Array = []
	if area == "posts":
		for p: Dictionary in ((routines.get("posts", {}) as Dictionary).get("guard", []) as Array):
			out.append([_v3(p["at"]), float(p.get("rot_y", 0.0))])
	elif areas.has(area) and (areas[area] as Dictionary).has("spots"):
		for p: Dictionary in (areas[area]["spots"] as Array):
			out.append([_v3(p["at"]), float(p.get("rot_y", 0.0))])
	elif areas.has(area) and (areas[area] as Dictionary).has("points"):
		for p: Dictionary in (areas[area]["points"] as Array):
			out.append([_v3(p["at"]), NAN])
	elif (routines.get("routes", {}) as Dictionary).has(area):
		var pts: Array = routines["routes"][area]["points"]
		for i: int in maxi(n, 1):
			var f := (float(i) + 0.5) / float(maxi(n, 1)) * float(pts.size() - 1)
			var a := _v3(pts[int(floor(f))])
			var b := _v3(pts[mini(int(floor(f)) + 1, pts.size() - 1)])
			out.append([a.lerp(b, f - floor(f)), NAN])
	else:
		var a: Dictionary = areas.get(area, areas.get("plaza", {}))
		var c := _v3(a.get("centre", [0.0, 0.0, 0.0]))
		var r := float(a.get("radius", 20.0)) * 0.8
		var keep := 11.0 if area == "plaza" else (6.0 if area == "arrival_pad" else 0.0)
		for i: int in maxi(n, 1):
			out.append([_free_spot(c, r, keep), NAN])
	if out.is_empty():
		out.append([Vector3.ZERO, NAN])
	# spread the people over the spots (the same spot list serves several groups)
	var shuffled: Array = out.duplicate()
	for i: int in range(shuffled.size() - 1, 0, -1):
		var j := _rng.randi_range(0, i)
		var t: Variant = shuffled[i]
		shuffled[i] = shuffled[j]
		shuffled[j] = t
	return shuffled


## A point in the disc that is on open ground: not inside a stall, house or wall (ray from above meets the
## ground first), not in water.
func _free_spot(c: Vector3, r: float, keep_centre: float) -> Vector3:
	var best := c
	for _try: int in 24:
		var a := _rng.randf() * TAU
		var d := sqrt(_rng.randf()) * r
		if d < keep_centre:
			d = keep_centre + _rng.randf() * maxf(r - keep_centre, 0.5)
		var p := c + Vector3(cos(a), 0.0, sin(a)) * d
		var g := _ground(p)
		if is_nan(g) or g < -7.6:
			continue
		p.y = g
		var hit := _ray_top(p)
		if is_nan(hit) or hit < g + 0.4:
			return p
		best = p
	return best


func _send(w: Node3D, spot: Array, g: Dictionary, first: bool) -> void:
	var p: Vector3 = spot[0]
	var yaw: float = spot[1]
	var g_h := _ground(p)
	if not is_nan(g_h):
		var top := _ray_top(p)
		p.y = top if (not is_nan(top) and top < g_h + 1.2) else g_h
	w.visible = true
	w.process_mode = Node.PROCESS_MODE_INHERIT
	w.global_position = p
	if not is_nan(yaw):
		w.rotation.y = deg_to_rad(yaw)
	var still := not is_nan(yaw)
	var wr := float(g.get("wander_radius", 3.0))
	w.set("home", p)
	w.set("home_position", p)
	w.set("home_radius", 0.05 if still else maxf(wr, 0.5))
	w.set("look_radius", 0.0 if still else 3.0)
	w.set("wander_distance", Vector2(0.0, 0.0) if still else Vector2(1.0, maxf(1.5, wr * 0.6)))
	w.set("_y_target", p.y)
	var clip := _main_clip(g.get("activity", {}) as Dictionary)
	w.set("anim_idle", PackedStringArray([clip, "idle"]))
	var walk_share := float((g.get("activity", {}) as Dictionary).get("walk-loop", 0.0))
	w.set("idle_time", Vector2(2.0, 6.0) if walk_share >= 0.4 else Vector2(6.0, 16.0))
	if w.has_method("_enter"):
		w.call("_enter", 0, _rng.randf_range(0.5, 4.0) if not first else _rng.randf_range(0.2, 6.0))
		w.set("_anim_state", -1)


## The clip that best shows what the group is doing (walking is the Wanderer's own business).
func _main_clip(activity: Dictionary) -> String:
	var best := "idle"
	var share := -1.0
	for c: String in activity:
		var nm := c.trim_suffix("-loop")
		if nm in ["walk", "run", "sit", "drive"]:
			continue
		if float(activity[c]) > share:
			share = float(activity[c])
			best = nm
	return best


func _ground(p: Vector3) -> float:
	if _terrain_data == null:
		return p.y
	var h := float(_terrain_data.call("get_height", Vector3(p.x, 0.0, p.z)))
	return h


## Height of the first thing (city collision or ground) straight below a point 8 m above p; NAN if nothing.
func _ray_top(p: Vector3) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 8.0, p + Vector3.DOWN * 3.0, 1)
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return NAN
	var hp: Vector3 = hit["position"]
	return hp.y


func _v3(a: Variant) -> Vector3:
	var arr: Array = a
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


## Everyone out right now (visible), for tests and the capture tour.
func out_people() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for k: String in people:
		for w: Node3D in people[k]:
			if w.visible:
				out.append(w)
	return out
