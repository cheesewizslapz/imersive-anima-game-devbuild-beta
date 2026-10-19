extends Node
## Saved locations (menus_v1, Oct 11, 2026). Autoload "Waypoints".
##  - Touch to unlock: every place on every region's map (data/map/<region>_places.json) is a waypoint. Walk within
##    TOUCH_RADIUS (8 m) of one and it unlocks for good ("Saved location found: Clearing"). The hub's Clearing is
##    unlocked from the start.
##  - The mark key (F6 by default) adds a custom waypoint where you stand, named "<region> <x>, <z>" (rename it on
##    the M map's Waypoints tab).
##  - Every waypoint has a stable id ("waypoint.hub.clearing", "mark.3"), its world_id and region_id, and travel
##    flags (all off in v1) so limits like "no travel out of a fight" can be data later.
##  - Respawn: after a knockout the player wakes at the nearest unlocked waypoint in the same region (indoor places
##    are left out: their "no_respawn" flag is on, because the giant doesn't fit indoors).
##  - The unlocked set and the marks belong to a save: SaveManager calls discoveries_state() / marks_state() and
##    set_state(). Touches are reported by `touched` (the save manager autosaves on them, with a cooldown).

signal unlocked(id: String)
signal touched(id: String)
signal marks_changed

const TOUCH_RADIUS := 8.0
const TOUCH_HEIGHT := 6.0                       ## vertical reach when the place's height is known
const CHECK_EVERY := 0.25                       ## seconds between touch checks
const FIRST_UNLOCKED: Array[String] = ["waypoint.hub.clearing"]
const WORLD_ID := "anima"                       ## every region is on the one planet for now
const MAX_MARKS := 40
const FLAGS: Dictionary = {"no_travel": false, "no_travel_in_combat": false, "no_respawn": false}

## region -> Array[Dictionary] of the map's waypoints.
var places: Dictionary = {}
## id -> true for every unlocked waypoint (places and marks).
var unlocked_ids: Dictionary = {}
## The player's own marks (waypoint dictionaries with "kind": "mark").
var marks: Array[Dictionary] = []
## Touch checks on/off (tests turn them off to set things up by hand).
var touch_enabled: bool = true

var _clock: float = 0.0
var _inside: Dictionary = {}
var _next_mark: int = 1


func _ready() -> void:
	_load_places()
	reset_state()


func _load_places() -> void:
	places.clear()
	for region: String in AnimaTravelPoints.region_ids():
		var path := "res://data/map/%s_places.json" % region
		var list: Array[Dictionary] = []
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if d is Dictionary:
				for p: Variant in (d as Dictionary).get("places", []):
					if not (p is Dictionary):
						continue
					var pd: Dictionary = p
					var y: float = NAN
					if pd.has("y"):
						y = float(pd["y"])
					elif pd.has("ground_y"):
						y = float(pd["ground_y"])
					var flags: Dictionary = FLAGS.duplicate()
					# indoor places are not respawn points (the giant doesn't fit through the garage door)
					flags["no_respawn"] = bool(pd.get("interior", false))
					list.append({"id": "waypoint.%s.%s" % [region, str(pd.get("id", ""))], "name": str(pd.get("name", "?")),
						"kind": "place", "type": str(pd.get("type", "view")), "world_id": WORLD_ID, "region_id": region,
						"x": float(pd.get("x", 0.0)), "y": y, "z": float(pd.get("z", 0.0)),
						"interior": bool(pd.get("interior", false)), "flags": flags})
		places[region] = list


## Back to a new game: only the first waypoints unlocked, no marks.
func reset_state() -> void:
	unlocked_ids.clear()
	for id: String in FIRST_UNLOCKED:
		unlocked_ids[id] = true
	marks.clear()
	_next_mark = 1
	_inside.clear()
	marks_changed.emit()


func discoveries_state() -> Dictionary:
	var ids := PackedStringArray()
	for id: String in unlocked_ids:
		ids.append(id)
	ids.sort()
	return {"waypoints": Array(ids)}


func marks_state() -> Dictionary:
	return {"custom": marks.duplicate(true), "next_mark": _next_mark}


func set_state(discoveries: Dictionary, waypoints: Dictionary) -> void:
	reset_state()
	for id: Variant in discoveries.get("waypoints", []):
		unlocked_ids[str(id)] = true
	marks.clear()
	for m: Variant in waypoints.get("custom", []):
		if m is Dictionary:
			var md: Dictionary = (m as Dictionary).duplicate(true)
			if not md.has("id") or not md.has("region_id"):
				continue
			md["kind"] = "mark"
			for k: String in ["x", "y", "z"]:
				md[k] = float(md.get(k, 0.0))
			if not md.has("flags"):
				md["flags"] = FLAGS.duplicate()
			if not md.has("world_id"):
				md["world_id"] = WORLD_ID
			marks.append(md)
			unlocked_ids[str(md["id"])] = true
	_next_mark = maxi(int(float(waypoints.get("next_mark", marks.size() + 1))), marks.size() + 1)
	marks_changed.emit()


# --- lookups ----------------------------------------------------------------------------------------------------

func is_unlocked(id: String) -> bool:
	return unlocked_ids.has(id)


func get_waypoint(id: String) -> Dictionary:
	for region: String in places:
		for w: Dictionary in places[region]:
			if w["id"] == id:
				return w
	for m: Dictionary in marks:
		if m["id"] == id:
			return m
	return {}


## Every waypoint of a region (map places first, then marks); unlocked_only skips the ones not found yet.
func in_region(region: String, unlocked_only: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w: Dictionary in places.get(region, []):
		if not unlocked_only or unlocked_ids.has(w["id"]):
			out.append(w)
	for m: Dictionary in marks:
		if m["region_id"] == region:
			out.append(m)
	return out


func unlocked_count() -> int:
	return unlocked_ids.size()


func current_region() -> String:
	var scene := get_tree().current_scene
	if scene and scene.has_meta(&"region_id"):
		return str(scene.get_meta(&"region_id"))
	var r := AnimaTravel.current_region(get_tree())
	return r if r != "" else "hub"


func region_name(region: String) -> String:
	return str(AnimaTravelPoints.get_region(region).get("name", region.capitalize()))


## The name of the closest map place within `within` metres (for save cards), else "".
func nearest_place_name(region: String, at: Vector3, within: float = 150.0) -> String:
	var best := ""
	var bd := within
	for w: Dictionary in places.get(region, []):
		var d := Vector2(float(w["x"]) - at.x, float(w["z"]) - at.z).length()
		if d < bd:
			bd = d
			best = str(w["name"])
	return best


# --- touching ---------------------------------------------------------------------------------------------------

func _physics_process(delta: float) -> void:
	if not touch_enabled:
		return
	_clock -= delta
	if _clock > 0.0:
		return
	_clock = CHECK_EVERY
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null or not p.is_inside_tree():
		return
	check_touch(current_region(), p.global_position)


## Unlocks and reports the waypoints of a region within reach of `at` (also called by tests).
func check_touch(region: String, at: Vector3) -> Array[String]:
	var hit: Array[String] = []
	for w: Dictionary in in_region(region):
		var id := str(w["id"])
		var near := _within(w, at)
		if near and not _inside.has(id):
			_inside[id] = true
			hit.append(id)
			if not unlocked_ids.has(id):
				unlocked_ids[id] = true
				unlocked.emit(id)
				_flash("Saved location found: %s" % w["name"], 3.0)
			touched.emit(id)
		elif not near and _inside.has(id):
			_inside.erase(id)
	return hit


func _within(w: Dictionary, at: Vector3) -> bool:
	if Vector2(float(w["x"]) - at.x, float(w["z"]) - at.z).length() > TOUCH_RADIUS:
		return false
	var y := float(w["y"])
	return is_nan(y) or absf(at.y - y) < TOUCH_HEIGHT


# --- marks ------------------------------------------------------------------------------------------------------

## A custom waypoint at a spot (the mark key uses the player's feet). Returns it, or {} when the list is full.
func add_mark(region: String, at: Vector3, yaw_deg: float = 0.0, mark_name: String = "") -> Dictionary:
	if marks.size() >= MAX_MARKS:
		_flash("You have %d marked spots: delete one on the map's Waypoints tab first" % MAX_MARKS, 3.5)
		return {}
	var m := {"id": "mark.%d" % _next_mark, "kind": "mark", "type": "mark", "world_id": WORLD_ID, "region_id": region,
		"x": snappedf(at.x, 0.01), "y": snappedf(at.y, 0.01), "z": snappedf(at.z, 0.01), "yaw_deg": snappedf(yaw_deg, 0.1),
		"name": mark_name if mark_name != "" else "%s %d, %d" % [region_name(region), roundi(at.x), roundi(at.z)],
		"interior": false, "flags": FLAGS.duplicate(), "created_unix": Time.get_unix_time_from_system()}
	_next_mark += 1
	marks.append(m)
	unlocked_ids[str(m["id"])] = true
	_inside[str(m["id"])] = true   # standing on it: no "touch" until you leave and come back
	marks_changed.emit()
	return m


func mark_here() -> Dictionary:
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null:
		return {}
	var at := p.global_position
	var god := p.get_node_or_null(^"god_mode")
	if god and bool(god.get("flying")):
		at = ground_below(at)
	var m := add_mark(current_region(), at, rad_to_deg(p.global_rotation.y))
	if not m.is_empty():
		_flash("Marked: %s  (M map > Waypoints)" % m["name"], 3.0)
	return m


func rename_mark(id: String, new_name: String) -> bool:
	for m: Dictionary in marks:
		if m["id"] == id and new_name.strip_edges() != "":
			m["name"] = new_name.strip_edges().left(48)
			marks_changed.emit()
			return true
	return false


func delete_mark(id: String) -> bool:
	for i in marks.size():
		if marks[i]["id"] == id:
			marks.remove_at(i)
			unlocked_ids.erase(id)
			_inside.erase(id)
			marks_changed.emit()
			return true
	return false


# --- respawn and travel -----------------------------------------------------------------------------------------

## Where a waypoint puts you: feet transform (marks and indoor places: their own height; outdoor places: Terrain3D,
## else the data's height, else a ray), facing its look.
func waypoint_transform(w: Dictionary) -> Transform3D:
	var at := Vector3(float(w["x"]), 0.0, float(w["z"]))
	var y := float(w["y"])
	if (bool(w.get("interior", false)) or str(w.get("kind", "")) == "mark") and not is_nan(y):
		at.y = y
	else:
		var h := _terrain_height(at)
		at.y = h if not is_nan(h) else (y if not is_nan(y) else ground_below(Vector3(at.x, 3000.0, at.z)).y)
	var yaw := deg_to_rad(float(w.get("yaw_deg", 0.0)))
	return Transform3D(Basis(Vector3.UP, yaw), at + Vector3.UP * 0.05)


## The nearest unlocked waypoint of this region that allows respawning ({} if none):
## {"id", "name", "transform"}.
func respawn_spot(from: Vector3, region: String = "") -> Dictionary:
	if region == "":
		region = current_region()
	var best: Dictionary = {}
	var bd := INF
	for w: Dictionary in in_region(region, true):
		if bool((w.get("flags", {}) as Dictionary).get("no_respawn", false)):
			continue
		var d := Vector2(float(w["x"]) - from.x, float(w["z"]) - from.z).length()
		if d < bd:
			bd = d
			best = w
	if best.is_empty():
		return {}
	return {"id": best["id"], "name": best["name"], "transform": waypoint_transform(best)}


## Travel to an unlocked waypoint: in this region straight there (held until the ground exists), in another region
## through the portal (SaveManager.go_to). Returns false if it can't go now.
func travel_to(id: String) -> bool:
	var w := get_waypoint(id)
	if w.is_empty() or not unlocked_ids.has(id) or bool((w.get("flags", {}) as Dictionary).get("no_travel", false)):
		return false
	var sm := get_node_or_null(^"/root/SaveManager")
	if sm == null:
		return false
	_flash("Travelling to %s" % w["name"], 2.5)
	return bool(sm.call("go_to", str(w["region_id"]), waypoint_transform(w), Callable()))


# --- helpers ----------------------------------------------------------------------------------------------------

func _terrain_height(at: Vector3) -> float:
	var scene := get_tree().current_scene
	if scene == null:
		return NAN
	for t: Node in scene.find_children("*", "Terrain3D", true, false):
		var data: Object = t.get("data")
		if data and data.has_method("get_height"):
			var h: Variant = data.call("get_height", Vector3(at.x, 0.0, at.z))
			if h != null and not is_nan(float(h)) and float(h) > -3000.0 and float(h) < 6000.0:
				return float(h)
	return NAN


## The first world collision straight below a point (the point itself when nothing is there).
func ground_below(at: Vector3) -> Vector3:
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	var world: World3D = p.get_world_3d() if p else get_tree().root.find_world_3d()
	if world == null:
		return at
	var q := PhysicsRayQueryParameters3D.create(at + Vector3.UP * 0.5, at + Vector3.DOWN * 4000.0, 1)
	var hit := world.direct_space_state.intersect_ray(q)
	if hit.is_empty():
		var h := _terrain_height(at)
		return Vector3(at.x, h, at.z) if not is_nan(h) else at
	return hit["position"]


func _flash(text: String, seconds: float) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var hud := scene.get_node_or_null(^"Hud")
	if hud and hud.has_method("flash"):
		hud.call("flash", text, seconds)
