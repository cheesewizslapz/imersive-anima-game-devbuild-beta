extends Node
## Polyline steering for campaign actors (build-1-40 B3, Claude, 2026-10-20, PROVISIONAL). There is no navmesh since the
## garage went, so story NPC walks, escorts (Bartle's wagon) and the leash of a guarding actor move kinematically along
## a polyline: flat (X/Z) motion at a fixed speed, Y taken from the authored floor under the actor (a collider within
## FLOOR_PROBE_M of the expected height, such as the homestead floor) or else from Terrain3D's height data. No gravity
## and no physics body, so an actor never falls; it can stand in shallow water if a route crosses it (canon routes
## from terrain_fit are dry heightfield corridors).
## Add as a child of the actor (or set `actor`). Routes come from res://data/canon/terrain_fit.json "routes"
## (heightfield_corridor only; requires_engineering legs are skipped); path_between() joins them through their
## from_id / to_id site ids and falls back to a straight line sampled every STRAIGHT_STEP_M.
##   follow(points, speed)           walk the polyline; emits arrived at the end
##   wait_for / wait_m / resume_m    escort rule: hold while that node is more than wait_m away (flat), go again
##                                   inside resume_m (canon CONTRACT_OPEN14: 2.2 m/s, wait at 18 m ahead or behind)
##   set_leash(anchor, radius)       beyond radius from anchor the actor drops what it was doing and walks back
##   blocked                         no progress for blocked_s while not waiting (canon: show Regroup wagon after 8 s)

signal arrived
signal waiting_changed(waiting: bool)
signal moving_changed(moving: bool)
signal blocked
signal leash_returned

const TERRAIN_FIT := "res://data/canon/terrain_fit.json"
const FLOOR_PROBE_M := 1.2
const STRAIGHT_STEP_M := 8.0
## A route end counts as a graph node for a point within this distance.
const NODE_REACH_M := 90.0
const TURN_RATE := 8.0

## The node moved (defaults to the parent).
var actor: Node3D = null
var points: PackedVector3Array = PackedVector3Array()
var speed_mps: float = 1.4
var wait_for: Node3D = null
var wait_m: float = 0.0
var resume_m: float = 0.0
## Distance at which a polyline point counts as reached.
var reach_m: float = 0.25
var face_motion: bool = true
var blocked_s: float = 8.0
var index: int = 0
var active: bool = false
var waiting: bool = false
var moving: bool = false
var leash_on: bool = false
var leash_anchor: Vector3 = Vector3.ZERO
var leash_radius: float = 0.0
var leash_speed: float = 3.0
var returning: bool = false
## Metres walked since follow() (tests read it).
var travelled_m: float = 0.0

var _stuck_t: float = 0.0
var _stuck_from: Vector3 = Vector3.ZERO
var _saved: Dictionary = {}

static var _routes: Array[Dictionary] = []   # {id, from, to, pts: PackedVector3Array, len}
static var _wet: Array[Dictionary] = []      # {id, at: Vector3 (x, 0, z), water: float, half_m: float}
static var _terrain_id: int = 0


func _ready() -> void:
	if actor == null:
		actor = get_parent() as Node3D


## Start walking `pts` from the actor's current position (speed < 0 keeps speed_mps).
func follow(pts: PackedVector3Array, speed: float = -1.0) -> void:
	if actor == null:
		actor = get_parent() as Node3D
	points = pts
	if speed > 0.0:
		speed_mps = speed
	index = 0
	travelled_m = 0.0
	active = points.size() > 0
	returning = false
	_stuck_t = 0.0
	if actor:
		_stuck_from = actor.global_position
	if waiting:
		waiting = false
		waiting_changed.emit(false)


func stop() -> void:
	active = false
	returning = false
	_set_moving(false)


func set_leash(anchor: Vector3, radius: float, speed: float = 3.0) -> void:
	leash_on = true
	leash_anchor = anchor
	leash_radius = radius
	leash_speed = speed


func clear_leash() -> void:
	leash_on = false
	returning = false


## Metres left on the current polyline.
func remaining_m() -> float:
	if not active or actor == null or index >= points.size():
		return 0.0
	var d := _flat(actor.global_position, points[index])
	for i in range(index, points.size() - 1):
		d += _flat(points[i], points[i + 1])
	return d


func _physics_process(delta: float) -> void:
	if actor == null or not actor.is_inside_tree():
		return
	if leash_on and not returning and _flat(actor.global_position, leash_anchor) > leash_radius:
		_saved = {"points": points, "index": index, "active": active, "speed": speed_mps}
		returning = true
		points = PackedVector3Array([leash_anchor])
		index = 0
		active = true
	if not active:
		_set_moving(false)
		return
	if not returning and wait_for != null and is_instance_valid(wait_for) and wait_m > 0.0:
		var d := _flat(actor.global_position, wait_for.global_position)
		var resume := resume_m if resume_m > 0.0 else wait_m
		if waiting and d <= resume:
			waiting = false
			waiting_changed.emit(false)
		elif not waiting and d > wait_m:
			waiting = true
			waiting_changed.emit(true)
	if waiting and not returning:
		_set_moving(false)
		_stuck_t = 0.0
		return
	var step := (leash_speed if returning else speed_mps) * delta
	var pos := actor.global_position
	var dir := Vector3.ZERO
	while step > 0.0 and index < points.size():
		var target := points[index]
		var to := Vector3(target.x - pos.x, 0.0, target.z - pos.z)
		var dist := to.length()
		if dist <= reach_m or dist <= step:
			var adv := minf(dist, step)
			if dist > 0.0001:
				dir = to / dist
			pos = Vector3(target.x, pos.y, target.z)
			step -= adv
			travelled_m += adv
			index += 1
		else:
			dir = to / dist
			pos += dir * step
			travelled_m += step
			step = 0.0
	var hint := points[mini(index, points.size() - 1)].y
	pos.y = ground_y(actor, pos.x, pos.z, maxf(actor.global_position.y, hint) if is_finite(hint) else actor.global_position.y)
	actor.global_position = pos
	if face_motion and dir != Vector3.ZERO:
		var yaw := atan2(dir.x, dir.z)
		actor.rotation.y = lerp_angle(actor.rotation.y, yaw, clampf(TURN_RATE * delta, 0.0, 1.0))
	_set_moving(true)
	if index >= points.size():
		_finish()
		return
	_stuck_t += delta
	if _stuck_t >= blocked_s:
		if _flat(actor.global_position, _stuck_from) < 0.5:
			blocked.emit()
		_stuck_t = 0.0
		_stuck_from = actor.global_position


func _finish() -> void:
	if returning:
		returning = false
		active = false
		_set_moving(false)
		var s := _saved
		_saved = {}
		leash_returned.emit()
		if bool(s.get("active", false)):
			points = s["points"]
			index = int(s["index"])
			speed_mps = float(s["speed"])
			active = true
		return
	active = false
	_set_moving(false)
	arrived.emit()


func _set_moving(on: bool) -> void:
	if moving == on:
		return
	moving = on
	moving_changed.emit(on)


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


# --- ground ----------------------------------------------------------------------------------------------------------

## Terrain3D's data object in the running scene (null when there is no Terrain3D, e.g. bare tests).
static func terrain_data(n: Node) -> Object:
	if n == null or not n.is_inside_tree():
		return null
	if _terrain_id != 0:
		var t := instance_from_id(_terrain_id) as Node
		if t != null and is_instance_valid(t) and t.is_inside_tree():
			return t.get("data") as Object
		_terrain_id = 0
	var scene := n.get_tree().current_scene
	if scene == null:
		return null
	for t: Node in scene.find_children("*", "Terrain3D", true, false):
		var d := t.get("data") as Object
		if d != null and d.has_method("get_height"):
			_terrain_id = t.get_instance_id()
			return d
	return null


## Terrain3D height at (x, z); NAN without terrain or in a hole.
static func terrain_y(n: Node, x: float, z: float) -> float:
	var d := terrain_data(n)
	if d == null:
		return NAN
	var h: Variant = d.call("get_height", Vector3(x, 0.0, z))
	if h == null:
		return NAN
	var f := float(h)
	return f if is_finite(f) and f > -1000.0 else NAN


## Where an actor stands at (x, z): an authored floor (any collider other than Terrain3D) within FLOOR_PROBE_M of
## `near_y`, else the terrain height, else near_y.
static func ground_y(n: Node, x: float, z: float, near_y: float) -> float:
	var t := terrain_y(n, x, z)
	var f := floor_hit(n, Vector3(x, near_y, z), FLOOR_PROBE_M)
	if not f.is_empty():
		var fy := (f["position"] as Vector3).y
		if not is_finite(t) or fy >= t - 0.05:
			return fy
	return t if is_finite(t) else near_y


## The first non-terrain collider straight below (from near_y + up_m to near_y - 2 m) with an upward face, or {}.
static func floor_hit(n: Node, at: Vector3, up_m: float) -> Dictionary:
	var n3 := n as Node3D
	if n3 == null or not n3.is_inside_tree():
		return {}
	var space := n3.get_world_3d().direct_space_state
	if space == null:
		return {}
	var q := PhysicsRayQueryParameters3D.create(at + Vector3(0, up_m, 0), at - Vector3(0, 2.0, 0))
	var excl: Array[RID] = []
	for _i in 4:
		q.exclude = excl
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			return {}
		if is_terrain(hit.get("collider") as Object) or (hit["normal"] as Vector3).y < 0.6:
			excl.append(hit["rid"] as RID)
			continue
		return hit
	return {}


## True for Terrain3D's own collision (its collider is the Terrain3D node or a body under it).
static func is_terrain(o: Object) -> bool:
	var n := o as Node
	var hops := 0
	while n != null and hops < 4:
		if n.is_class("Terrain3D"):
			return true
		n = n.get_parent()
		hops += 1
	return o != null and o.is_class("Terrain3D")


# --- routes ----------------------------------------------------------------------------------------------------------

## terrain_fit heightfield corridors: [{id, from, to, pts, len}] (cached).
static func routes() -> Array[Dictionary]:
	if not _routes.is_empty():
		return _routes
	var f := FileAccess.open(TERRAIN_FIT, FileAccess.READ)
	if f == null:
		push_error("route_follower: cannot open " + TERRAIN_FIT)
		return _routes
	var doc: Variant = JSON.parse_string(f.get_as_text())
	if not doc is Dictionary:
		return _routes
	for rec: Variant in (doc as Dictionary).get("records", []):
		var rd := rec as Dictionary
		if rd == null or not rd.get("measurement") is Dictionary or not rd.get("survey_xyz") is Array:
			continue
		var m: Dictionary = rd["measurement"]
		var sx: Array = rd["survey_xyz"]
		if m.get("water_y") == null or m.get("wet_fraction") == null or float(m["wet_fraction"]) <= 0.3 or sx.size() != 3:
			continue
		var half := 24.0
		if m.get("footprint_m") is Array and (m["footprint_m"] as Array).size() == 2:
			half = maxf(float((m["footprint_m"] as Array)[0]), float((m["footprint_m"] as Array)[1])) * 0.5
		_wet.append({"id": str(rd.get("id", "")), "at": Vector3(float(sx[0]), 0.0, float(sx[2])), "water": float(m["water_y"]), "half_m": half})
	for r: Variant in (doc as Dictionary).get("routes", []):
		var d := r as Dictionary
		if d == null or str(d.get("status", "")) != "heightfield_corridor":
			continue
		var pts := PackedVector3Array()
		for p: Variant in d.get("points_xyz", []):
			var a := p as Array
			if a != null and a.size() == 3 and a[1] != null:
				pts.append(Vector3(float(a[0]), float(a[1]), float(a[2])))
		if pts.size() >= 2:
			_routes.append({"id": str(d.get("id", "")), "from": str(d.get("from_id", "")), "to": str(d.get("to_id", "")),
				"pts": pts, "len": float(d.get("length_m", 0.0))})
	return _routes


## Sites canon measured as mostly wet (terrain_fit wet_fraction > 0.3: P01, W01, ...): {id, at, water, half_m}.
static func canon_wet_sites() -> Array[Dictionary]:
	routes()
	return _wet


## True when (x, z) lies in a canon wet site's footprint and the ground there is below that site's measured water.
static func below_canon_water(x: float, z: float, ground: float) -> bool:
	for w: Dictionary in canon_wet_sites():
		var at: Vector3 = w["at"]
		if Vector2(x - at.x, z - at.z).length() <= float(w["half_m"]) and ground < float(w["water"]) - 0.05:
			return true
	return false


## One terrain_fit route's points by id (empty when unknown).
static func route_points(route_id: String) -> PackedVector3Array:
	for r: Dictionary in routes():
		if str(r["id"]) == route_id:
			return r["pts"]
	return PackedVector3Array()


## A walkable polyline from `from` to `to` (through each of `via` in order): the terrain_fit corridors joined at their
## site ends, trimmed to the nearest points, with a straight sampled line where no corridor connects.
static func path_between(from: Vector3, to: Vector3, via: Array[Vector3] = []) -> PackedVector3Array:
	var stops: Array[Vector3] = [from]
	stops.append_array(via)
	stops.append(to)
	var out := PackedVector3Array([from])
	for i in stops.size() - 1:
		var leg := _leg(stops[i], stops[i + 1])
		for p: Vector3 in leg:
			if _flat(out[out.size() - 1], p) > 0.05:
				out.append(p)
	return out


static func _leg(a: Vector3, b: Vector3) -> PackedVector3Array:
	var nodes := _graph_nodes()
	var na := _nearest_node(nodes, a)
	var nb := _nearest_node(nodes, b)
	var pts := PackedVector3Array()
	if na != "" and nb != "" and na != nb:
		var chain := _shortest(na, nb)
		for leg: Variant in chain:
			var seg: PackedVector3Array = leg
			for p: Vector3 in seg:
				if pts.is_empty() or _flat(pts[pts.size() - 1], p) > 0.05:
					pts.append(p)
	if pts.size() >= 2:
		var i0 := _closest_index(pts, a)
		var i1 := _closest_index(pts, b)
		if i1 > i0:
			var cut := pts.slice(i0, i1 + 1)
			var out := _straight(a, cut[0])
			out.append_array(cut.slice(1))
			var tail := _straight(cut[cut.size() - 1], b)
			out.append_array(tail.slice(1))
			return out
	return _straight(a, b)


static func _straight(a: Vector3, b: Vector3) -> PackedVector3Array:
	var out := PackedVector3Array([a])
	var d := _flat(a, b)
	var n := maxi(1, int(ceil(d / STRAIGHT_STEP_M)))
	for k in range(1, n + 1):
		out.append(a.lerp(b, float(k) / float(n)))
	return out


static func _closest_index(pts: PackedVector3Array, p: Vector3) -> int:
	var best := 0
	var bd := INF
	for i in pts.size():
		var d := _flat(pts[i], p)
		if d < bd:
			bd = d
			best = i
	return best


## Route end site id -> its point.
static func _graph_nodes() -> Dictionary:
	var nodes: Dictionary = {}
	for r: Dictionary in routes():
		var pts: PackedVector3Array = r["pts"]
		nodes[str(r["from"])] = pts[0]
		nodes[str(r["to"])] = pts[pts.size() - 1]
	return nodes


static func _nearest_node(nodes: Dictionary, p: Vector3) -> String:
	var best := ""
	var bd := NODE_REACH_M
	for k: Variant in nodes:
		var d := _flat(nodes[k] as Vector3, p)
		if d < bd:
			bd = d
			best = str(k)
	return best


## Dijkstra over route lengths; returns the legs in walking order (each reversed when walked backwards).
static func _shortest(a: String, b: String) -> Array:
	var dist: Dictionary = {a: 0.0}
	var prev: Dictionary = {}   # node -> [previous node, route dictionary, reversed]
	var open: Array[String] = [a]
	var done: Dictionary = {}
	while not open.is_empty():
		var cur := open[0]
		for o: String in open:
			if float(dist[o]) < float(dist[cur]):
				cur = o
		open.erase(cur)
		if cur == b:
			break
		done[cur] = true
		for r: Dictionary in routes():
			var other := ""
			var rev := false
			if str(r["from"]) == cur:
				other = str(r["to"])
			elif str(r["to"]) == cur:
				other = str(r["from"])
				rev = true
			if other == "" or done.has(other):
				continue
			var nd := float(dist[cur]) + maxf(float(r["len"]), 1.0)
			if not dist.has(other) or nd < float(dist[other]):
				dist[other] = nd
				prev[other] = [cur, r, rev]
				if not open.has(other):
					open.append(other)
	if not prev.has(b):
		return []
	var legs: Array = []
	var at := b
	while at != a:
		var pv: Array = prev[at]
		var seg: PackedVector3Array = (pv[1] as Dictionary)["pts"]
		if bool(pv[2]):
			seg = seg.duplicate()
			seg.reverse()
		legs.push_front(seg)
		at = str(pv[0])
	return legs
