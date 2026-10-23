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
##
## build-1-40 C4 (2026-10-20, PROVISIONAL) - the adventure branch. While Campaign.is_active() the hub's places are the
## adventure's own map file (data/map/hub_places_campaign.json: campaign sites and every world-layer waygrave of levels
## 1-40), not hub_places.json; other regions keep their files (region travel is closed in the adventure anyway).
##  - Discover to unlock: touching a place (8 m) discovers it; places marked start_discovered (the homestead) are open
##    from the start. A Campaign flag "discovered:<waypoint id>" opens a place too (Campaign.can_fast_travel), and every
##    such flag is mirrored into the unlocked set. Discoveries are saved with the profile's own saves (discoveries).
##  - Fast travel (travel_to) only between discovered campaign places, never out of the hub, under the existing
##    loading screen (Loader) while TravelArrival lands the player. PROVISIONAL, OPEN-QUESTIONS (canon has no 1-40 rule).
##  - Graves are waypoints: only waygraves (kind "waygrave") are respawn spots; sites are not.
##  - Routes: the file's "routes" (ROUTE01 R01->R02, ROUTE02 R02->R03, surveyed polylines). route_points(id) gives the
##    polyline with Terrain3D heights; steer_route(actor, id) walks an actor along it with RouteFollower (story NPCs,
##    escorts such as MQ07_05 with Bartle); route_progress(id, at) says where a point is along it; route_revealed(id)
##    whether the map shows it.
## Outside an adventure nothing here changes: the legacy places, the Clearing and the travel rules are as before.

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
## build-1-40 C4: the adventure's map file and the region it replaces.
const CAMPAIGN_PLACES := "res://data/map/hub_places_campaign.json"
const CAMPAIGN_REGION := "hub"
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")

## region -> Array[Dictionary] of the map's waypoints.
var places: Dictionary = {}
## build-1-40 C4: the adventure's places (waypoint dictionaries as in `places`, plus kind, grave_ids, site_id,
## reveal_class_level, start_discovered) and its routes (id -> {id, name, from, to, from_place, to_place, length_m,
## reveal_class_level, points: PackedVector3Array}).
var campaign_places: Array[Dictionary] = []
var campaign_routes: Dictionary = {}
## The last fast trip's result for tests: {id, ok, on_ground, info}.
var last_trip: Dictionary = {}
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
	_load_campaign()
	reset_state()
	_hook_campaign.call_deferred()   # the Campaign autoload comes after this one


func _load_places() -> void:
	places.clear()
	for region: String in AnimaTravelPoints.region_ids():
		var path := "res://data/map/%s_places.json" % region
		var list: Array[Dictionary] = []
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if d is Dictionary:
				for p: Variant in (d as Dictionary).get("places", []):
					if p is Dictionary:
						list.append(_waypoint_of(region, p as Dictionary))
		places[region] = list


## One map place as a waypoint dictionary.
func _waypoint_of(region: String, pd: Dictionary) -> Dictionary:
	var y: float = NAN
	if pd.has("y"):
		y = float(pd["y"])
	elif pd.has("ground_y"):
		y = float(pd["ground_y"])
	var flags: Dictionary = FLAGS.duplicate()
	# indoor places are not respawn points (the giant doesn't fit through the garage door)
	flags["no_respawn"] = bool(pd.get("interior", false))
	return {"id": "waypoint.%s.%s" % [region, str(pd.get("id", ""))], "name": str(pd.get("name", "?")),
		"kind": "place", "type": str(pd.get("type", "view")), "world_id": WORLD_ID, "region_id": region,
		"x": float(pd.get("x", 0.0)), "y": y, "z": float(pd.get("z", 0.0)),
		"interior": bool(pd.get("interior", false)), "flags": flags}


## build-1-40 C4: the adventure's places and routes (hub_places_campaign.json).
func _load_campaign() -> void:
	campaign_places.clear()
	campaign_routes.clear()
	if not FileAccess.file_exists(CAMPAIGN_PLACES):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(CAMPAIGN_PLACES))
	if not (d is Dictionary):
		push_warning("Waypoints: %s does not parse" % CAMPAIGN_PLACES)
		return
	for p: Variant in (d as Dictionary).get("places", []):
		if not (p is Dictionary):
			continue
		var pd: Dictionary = p
		var w := _waypoint_of(CAMPAIGN_REGION, pd)
		var grave := str(pd.get("kind", "")) == "waygrave"
		(w["flags"] as Dictionary)["no_respawn"] = bool(pd.get("interior", false)) or not grave   # graves only
		w["campaign"] = true
		w["site_kind"] = str(pd.get("kind", "site"))
		w["grave_ids"] = (pd.get("grave_ids", []) as Array).duplicate() if pd.get("grave_ids") is Array else []
		w["site_id"] = str(pd.get("site_id", ""))
		w["note"] = str(pd.get("note", ""))
		w["reveal_class_level"] = int(pd.get("reveal_class_level", 0))
		w["start_discovered"] = bool(pd.get("start_discovered", false))
		if pd.get("look") is Array and (pd["look"] as Array).size() >= 3:
			var lk: Array = pd["look"]
			var dir := Vector2(float(lk[0]) - float(w["x"]), float(lk[2]) - float(w["z"]))
			if dir.length() > 0.1:
				w["yaw_deg"] = rad_to_deg(atan2(-dir.x, -dir.y))
		campaign_places.append(w)
	var rs: Variant = (d as Dictionary).get("routes", {})
	if rs is Dictionary:
		for rid: Variant in rs:
			var rd: Dictionary = (rs as Dictionary)[rid]
			var pts := PackedVector3Array()
			for a: Variant in rd.get("points_xyz", []):
				var arr: Array = a
				if arr.size() == 3:
					pts.append(Vector3(float(arr[0]), float(arr[1]), float(arr[2])))
			if pts.size() < 2:
				continue
			campaign_routes[str(rid)] = {"id": str(rid), "name": str(rd.get("name", rid)), "from": str(rd.get("from", "")),
				"to": str(rd.get("to", "")), "from_place": str(rd.get("from_place", "")), "to_place": str(rd.get("to_place", "")),
				"length_m": float(rd.get("length_m", 0.0)), "reveal_class_level": int(rd.get("reveal_class_level", 0)), "points": pts}


func _hook_campaign() -> void:
	var c := _campaign()
	if c == null:
		return
	for sig: StringName in [&"profile_entered", &"profile_left"]:
		if c.has_signal(sig) and not c.is_connected(sig, _on_campaign_profile):
			c.connect(sig, _on_campaign_profile)
	if c.has_signal(&"state_changed") and not c.is_connected(&"state_changed", _on_campaign_state):
		c.connect(&"state_changed", _on_campaign_state)


func _on_campaign_profile(_profile_name: String) -> void:
	_inside.clear()
	_sync_campaign_flags()
	marks_changed.emit()


func _on_campaign_state(_revision: int) -> void:
	_sync_campaign_flags()


## Campaign "discovered:<waypoint id>" flags open those places (one authority may grant a discovery by command).
func _sync_campaign_flags() -> void:
	if not campaign_active():
		return
	var c := _campaign()
	for w: Dictionary in campaign_places:
		var id := str(w["id"])
		if not unlocked_ids.has(id) and bool(c.call("flag", "discovered:" + id)):
			unlocked_ids[id] = true


func _campaign() -> Node:
	return get_node_or_null(^"/root/Campaign") if is_inside_tree() else null


## True while an adventure profile is entered (the C4 branch is on).
func campaign_active() -> bool:
	var c := _campaign()
	return c != null and bool(c.call("is_active"))


## The waypoints of a region's map: the adventure's places for the hub during an adventure, else the region's file.
func _region_places(region: String) -> Array:
	if region == CAMPAIGN_REGION and campaign_active() and not campaign_places.is_empty():
		return campaign_places
	return places.get(region, [])


func _is_open(w: Dictionary) -> bool:
	return unlocked_ids.has(str(w["id"])) or (bool(w.get("start_discovered", false)) and campaign_active())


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
	if unlocked_ids.has(id):
		return true
	if campaign_active():
		var w := _campaign_place(id)
		return not w.is_empty() and _is_open(w)
	return false


func get_waypoint(id: String) -> Dictionary:
	for region: String in places:
		for w: Dictionary in _region_places(region):
			if w["id"] == id:
				return w
	for m: Dictionary in marks:
		if m["id"] == id:
			return m
	if campaign_active():
		# a legacy hub place is still known by id (a Campaign "discovered:" flag is the only way to travel to one; real
		# play never sets one; test_campaign_gates does)
		for w: Dictionary in places.get(CAMPAIGN_REGION, []):
			if w["id"] == id:
				return w
	return {}


func _campaign_place(id: String) -> Dictionary:
	for w: Dictionary in campaign_places:
		if w["id"] == id:
			return w
	return {}


## Every waypoint of a region (map places first, then marks); unlocked_only skips the ones not found yet.
func in_region(region: String, unlocked_only: bool = false) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for w: Dictionary in _region_places(region):
		if not unlocked_only or _is_open(w):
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
	for w: Dictionary in _region_places(region):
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
				if bool(w.get("campaign", false)):
					if not bool(w.get("start_discovered", false)):   # the homestead is home from the start: no news
						unlocked.emit(id)
						_flash("%s found: %s  (M map: fast travel)" % ["Waygrave" if str(w.get("site_kind", "")) == "waygrave" else "Place", w["name"]], 3.0)
				else:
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
	if w.is_empty() or not is_unlocked(id) or bool((w.get("flags", {}) as Dictionary).get("no_travel", false)):
		return false
	if campaign_active():
		return _campaign_trip(id, w)
	var sm := get_node_or_null(^"/root/SaveManager")
	if sm == null:
		return false
	_flash("Travelling to %s" % w["name"], 2.5)
	return bool(sm.call("go_to", str(w["region_id"]), waypoint_transform(w), Callable()))


## build-1-40 C4 (PROVISIONAL, OPEN-QUESTIONS): in the adventure, fast travel only to a discovered campaign place (or a
## place the Campaign flagged "discovered:<id>"), never out of the hub.
func can_fast_travel(id: String) -> bool:
	if not campaign_active():
		return not get_waypoint(id).is_empty() and is_unlocked(id)
	var c := _campaign()
	if c != null and bool(c.call("can_fast_travel", id)):
		return true
	var w := _campaign_place(id)
	return not w.is_empty() and _is_open(w) and not bool((w["flags"] as Dictionary).get("no_travel", false))


## The trip: the existing loading screen goes up, SaveManager.go_to lands the player in this region (TravelArrival
## holds them until the ground is there), the screen goes away once they stand. Returns false when it cannot start.
func _campaign_trip(id: String, w: Dictionary) -> bool:
	if not can_fast_travel(id) or str(w.get("region_id", "")) != CAMPAIGN_REGION:
		return false   # build-1-40 A2/C4: in the adventure, only between discovered campaign places in the hub
	var sm := get_node_or_null(^"/root/SaveManager")
	var ld := get_node_or_null(^"/root/Loader")
	var p := get_tree().get_first_node_in_group(&"player") as CharacterBody3D
	if sm == null or p == null or AnimaTravel.is_busy() or (ld != null and (bool(ld.get("showing")) or bool(ld.get("busy")))):
		return false
	last_trip = {"id": id, "ok": false, "on_ground": false, "info": "started"}
	_run_trip(id, w, sm, ld)
	return true


func _run_trip(id: String, w: Dictionary, sm: Node, ld: Node) -> void:
	if ld:
		var note := str(w.get("note", ""))
		await ld.call("show_screen", {"title": str(w["name"]), "caption": "Travelling to",
			"lore": (note.left(1).to_upper() + note.substr(1)) if note != "" else ""})
	var done := [false]
	var finish := func() -> void:
		if done[0]:
			return
		done[0] = true
		var arr: TravelArrival = AnimaTravel.arrival
		var have := arr != null and is_instance_valid(arr)
		last_trip = {"id": id, "ok": true, "on_ground": arr.on_ground if have else false, "info": arr.info if have else ""}
		if ld:
			ld.call("hide_screen")
	var ok := bool(sm.call("go_to", CAMPAIGN_REGION, waypoint_transform(w), finish))
	if not ok:
		last_trip = {"id": id, "ok": false, "on_ground": false, "info": "go_to refused"}
		done[0] = true
		if ld:
			ld.call("hide_screen")
		return
	_flash("Fast travel: %s" % w["name"], 2.5)
	await get_tree().create_timer(15.0).timeout   # safety: never leave the screen up
	if not done[0]:
		finish.call()


# --- campaign map and routes (build-1-40 C4) ----------------------------------------------------------------------

## The player's class level in the adventure (0 outside one).
func _class_level() -> int:
	var c := _campaign()
	return int(c.call("level_of_class")) if c != null and campaign_active() else 0


## A campaign place shows on the map: discovered, or from its reveal_class_level (the canon quest/dungeon band).
func place_revealed(w: Dictionary) -> bool:
	return _is_open(w) or _class_level() >= int(w.get("reveal_class_level", 0))


func route_ids() -> Array[String]:
	var out: Array[String] = []
	for k: String in campaign_routes:
		out.append(k)
	out.sort()
	return out


func route(id: String) -> Dictionary:
	return campaign_routes.get(id, {})


## A route shows on the map (adventure only): from its reveal_class_level, or once its end place is discovered.
func route_revealed(id: String) -> bool:
	var r := route(id)
	if r.is_empty() or not campaign_active():
		return false
	if _class_level() >= int(r["reveal_class_level"]):
		return true
	return is_unlocked("waypoint.%s.%s" % [CAMPAIGN_REGION, str(r["to_place"])])


## The route's polyline with each point's height from Terrain3D where the terrain is loaded (else the surveyed height).
func route_points(id: String, reverse: bool = false) -> PackedVector3Array:
	var r := route(id)
	if r.is_empty():
		return PackedVector3Array()
	var pts: PackedVector3Array = (r["points"] as PackedVector3Array).duplicate()
	for i: int in pts.size():
		var v := pts[i]
		var h := RouteFollower.terrain_y(self, v.x, v.z)
		if is_finite(h):
			v.y = h
			pts[i] = v
	if reverse:
		pts.reverse()
	return pts


## Where `at` is along a route: {index (nearest segment start), along_m, remaining_m, off_m (flat distance from the
## line), length_m}; {} for an unknown route.
func route_progress(id: String, at: Vector3, reverse: bool = false) -> Dictionary:
	var r := route(id)
	if r.is_empty():
		return {}
	var pts: PackedVector3Array = (r["points"] as PackedVector3Array).duplicate()
	if reverse:
		pts.reverse()
	var p := Vector2(at.x, at.z)
	var best := INF
	var bi := 0
	var b_along := 0.0
	var run := 0.0
	for i: int in pts.size() - 1:
		var a := Vector2(pts[i].x, pts[i].z)
		var b := Vector2(pts[i + 1].x, pts[i + 1].z)
		var seg := b - a
		var L := seg.length()
		var t := 0.0 if L < 0.0001 else clampf((p - a).dot(seg) / (L * L), 0.0, 1.0)
		var d := p.distance_to(a + seg * t)
		if d < best:
			best = d
			bi = i
			b_along = run + L * t
		run += L
	return {"index": bi, "along_m": b_along, "remaining_m": maxf(run - b_along, 0.0), "off_m": best, "length_m": run}


## Walks `actor` along a route with a RouteFollower (the actor's own, else a new child): from the nearest point of the
## route onward, at `speed` m/s; reverse walks it from its end. Returns the follower (null for an unknown route).
func steer_route(actor: Node3D, id: String, speed: float = 1.4, reverse: bool = false) -> Node:
	if actor == null or not actor.is_inside_tree() or route(id).is_empty():
		return null
	var f: Node = null
	for c: Node in actor.get_children():
		if c.get_script() == RouteFollower:
			f = c
			break
	if f == null:
		f = RouteFollower.new()
		f.name = "RouteFollower"
		f.set("actor", actor)
		actor.add_child(f)
	var pts := route_points(id, reverse)
	var at := route_progress(id, actor.global_position, reverse)
	var start_i := int(at.get("index", 0)) + 1
	var walk := PackedVector3Array([actor.global_position])
	walk.append_array(pts.slice(mini(start_i, pts.size() - 1)))
	f.call("follow", walk, speed)
	return f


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
