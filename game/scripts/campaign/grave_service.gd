extends Node
## Campaign graves and defeat recovery (build-1-40 B7, 2026-10-20, PROVISIONAL). One node, /root/GraveService, made on
## first use by GraveService.service(any_node) (it is not an autoload). It does nothing outside an adventure profile:
## player_combat._wake asks it only while Campaign.is_active().
##
## Canon used (docs/review/full-game-design, read-only copies in res://data/canon/):
##   death_recovery_rules PVE_DEATH: respawn at 25% health outside combat; keep inventory, equipment and XP, no currency
##     loss or repair bill; remove active buffs, food/drink bonuses, toggled auras, temporary shields, summoned combat
##     effects and unconsumed combo advantages; persist the original cooldown deadlines; the nearest eligible safe grave
##     by traversable return distance in the same world/instance layer (ties by stable id); reset the active encounter
##     and temporary enemy damage while keeping completed rescues, deliveries and committed rewards.
##   ch43 save fields: death_event_id, character_revision, grave_id, instance_id, respawn_transform, health, cooldown
##     deadlines (and the quest flags and receipts, which stay in the campaign state as they are).
##   gravesite_candidates + opening_grave_candidates, positions from terrain_fit.json survey_xyz (never the old
##     candidate offsets). Graves of this build (levels 1-40): OPEN_GRAVE_HOME/CAMP/ROAD, GRAVE_R01-R03 and the
##     waygraves of the dungeons whose level band ends at 40 or below (D13, D01, D02, D03).
##   A grave is eligible only when its terrain_fit grave_return route is a heightfield corridor (a route that
##     "requires_engineering" is a sealed return). Inside a dungeon instance the memorials are its checkpoint rest
##     slots: the entrance one always, the inner ones once secured ("Entrance is fallback; secured inner memorials
##     shorten return once their passage is open").
##   Dungeon reset (dungeons.json "reset"): "Active room only" (D01-D03): when the last active participant is defeated
##     the active room resets; "Failed room on wipe" (D13): when the party wipes, the room it failed in resets.
##     Resolved individuals stay resolved (they live in the Campaign "encounters" section), so narrative facts,
##     records, opened routes and claimed receipts are never undone. Solo, both rules reset one room.
##
## Walking distance (PROVISIONAL, there is no navmesh): outdoors, the length of RouteFollower.path_between (the
## terrain_fit corridors joined at their site ends, straight sampled lines where none connects), measured flat; the
## straight distance is a lower bound, so graves are tried nearest first and the search stops once the next one is
## already straight-line farther than the best walk. Inside an instance, a room graph: straight lines inside a room,
## the authored passage paths between sockets, one-way edges walked only their own way (grave towards the fall).
##
## Recovery is stored in Campaign section "recovery" (one batch, one revision, one critical checkpoint save):
##   last      {death_event_id, character_revision, grave_id, layer, dungeon_id, instance_id, respawn_transform
##              [x, y, z, yaw_deg], health, max_health, health_fraction, cooldown_ready_utc_ms, cleared, reset, at_ms}
##   count     defeats so far in this run
##   memorials {dungeon id: [secured checkpoint ids]}
## The player's inventory, equipment, XP and copper are never touched here.

signal defeated(record: Dictionary)
## Living campaign individuals put back by a defeat (healed to full, walking back to their posts).
signal encounter_reset(individual_ids: Array)
## A dungeon room the defeat resets (the dungeon instance, B8, respawns its unresolved individuals).
signal room_reset(dungeon_id: String, room_id: String)

const SELF_PATH := "res://scripts/campaign/grave_service.gd"
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const TERRAIN_FIT := "res://data/canon/terrain_fit.json"
const RULES := "res://data/canon/death_recovery_rules.json"
const CANDIDATES := "res://data/canon/gravesite_candidates.json"
const OPENING := "res://data/canon/opening_grave_candidates.json"
const DUNGEONS := "res://data/canon/dungeons.json"
const DUNGEON_DIR := "res://data/dungeons/canon/"
const SECTION := "recovery"
const RULE_ID := "PVE_DEATH"
const LEVEL_CAP := 40
## PROVISIONAL: the regions of levels 1-40 (canon content 1-40 lies in R01-R03).
const REGIONS: Array[String] = ["R01", "R02", "R03"]
## PROVISIONAL: living campaign individuals within this distance of the fall belong to the failed encounter.
const RESET_M := 60.0
const AMBIENT_PREFIX := "AMB:"

## Grave id -> {id, name, kind (opening|region|dungeon), region, dungeon, pos: Vector3, yaw_deg, route_id, eligible}
var graves: Dictionary = {}
## The PVE_DEATH row.
var rules: Dictionary = {}
## Dungeon id -> {id, levels, reset_text, rule (active_room | failed_room_on_wipe), grave_id}
var dungeons: Dictionary = {}
## The dungeon instance the player is in (set by the dungeon instance, B8): {dungeon_id, instance_id, origin, active_room}
var instance: Dictionary = {}
## Co-op hook: other active participants still standing (solo = 0, so every defeat is a wipe).
var others_alive: int = 0
## The last plan and record (tests).
var last_plan: Dictionary = {}
var last_record: Dictionary = {}
var last_error: String = ""

var _root: Node = null
var _layouts: Dictionary = {}   ## dungeon id -> runner JSON (rooms, edges, checkpoints)
var _loaded: bool = false
static var _inst: Node = null


## The one grave service (made on first use under the root; usable at once, it joins the tree a frame later).
static func service(from: Node) -> Node:
	if _inst != null and is_instance_valid(_inst):
		return _inst
	if from == null or not from.is_inside_tree():
		return null
	var root: Node = from.get_tree().root
	var have := root.get_node_or_null(^"GraveService")
	if have:
		_inst = have
		return have
	var gs: Node = (load(SELF_PATH) as GDScript).new()
	gs.name = "GraveService"
	gs.set("_root", root)
	root.add_child.call_deferred(gs)
	_inst = gs
	return gs


func _ready() -> void:
	if _root == null:
		_root = get_tree().root
	ensure_loaded()


static func _json(p: String) -> Variant:
	if not FileAccess.file_exists(p):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(p))


static func _v3(a: Variant) -> Variant:
	if a is Array and (a as Array).size() >= 3 and (a as Array)[1] != null:
		return Vector3(float((a as Array)[0]), float((a as Array)[1]), float((a as Array)[2]))
	return null


static func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	for r: Variant in _rows(RULES):
		if str((r as Dictionary).get("id", "")) == RULE_ID:
			rules = r
	for r: Variant in _rows(DUNGEONS):
		var d: Dictionary = r
		var lv: Array = d.get("levels", []) if d.get("levels") is Array else []
		if lv.size() < 2 or int(lv[1]) > LEVEL_CAP:
			continue
		var did := str(d.get("id", ""))
		var text := str(d.get("reset", ""))
		var rule := "failed_room_on_wipe" if text.to_lower().begins_with("failed room on wipe") else "active_room"
		dungeons[did] = {"id": did, "levels": lv, "reset_text": text, "rule": rule, "grave_id": "GRAVE_" + did}
	var want: Dictionary = {}   # grave id -> {kind, name, region, dungeon}
	for r: Variant in _rows(OPENING):
		var o: Dictionary = r
		want[str(o["id"])] = {"kind": "opening", "name": str(o.get("purpose", "")), "region": "R01", "dungeon": ""}
	for r: Variant in _rows(CANDIDATES):
		var g: Dictionary = r
		var gid := str(g.get("id", ""))
		var dun := str(g.get("dungeon", ""))
		if dun != "" and dungeons.has(dun):
			want[gid] = {"kind": "dungeon", "name": str(g.get("name", "")), "region": str(g.get("region", "")), "dungeon": dun}
		elif dun == "" and REGIONS.has(str(g.get("region", ""))):
			want[gid] = {"kind": "region", "name": str(g.get("name", "")), "region": str(g.get("region", "")), "dungeon": ""}
	var fit: Variant = _json(TERRAIN_FIT)
	if not (fit is Dictionary):
		last_error = "no terrain_fit"
		return
	var returns: Dictionary = {}   # grave id -> eligible heightfield route
	for rt: Dictionary in RouteFollower.routes():
		if str(rt["id"]).begins_with("RETURN_"):
			returns[str(rt["from"])] = rt
	for rec: Variant in (fit as Dictionary).get("records", []):
		var rd: Dictionary = rec
		var gid := str(rd.get("id", ""))
		if not want.has(gid) or str(rd.get("kind", "")) != "grave":
			continue
		var pos: Variant = _v3(rd.get("survey_xyz"))
		if not (pos is Vector3):
			continue
		var w: Dictionary = want[gid]
		var yaw := 0.0
		var route_id := ""
		if returns.has(gid):
			var pts: PackedVector3Array = (returns[gid] as Dictionary)["pts"]
			route_id = str((returns[gid] as Dictionary)["id"])
			var dir := pts[1] - pts[0]
			if Vector2(dir.x, dir.z).length() > 0.01:
				yaw = rad_to_deg(atan2(-dir.x, -dir.z))   # face along the return route, towards the site
		graves[gid] = {"id": gid, "name": str(w["name"]), "kind": str(w["kind"]), "region": str(w["region"]),
			"dungeon": str(w["dungeon"]), "pos": pos, "yaw_deg": yaw, "route_id": route_id, "eligible": route_id != ""}


func _rows(p: String) -> Array:
	var v: Variant = _json(p)
	if v is Array:
		return v
	if v is Dictionary and (v as Dictionary).get("rows") is Array:
		return (v as Dictionary)["rows"]
	return []


func _node(path: String) -> Node:
	var r: Node = _root if _root != null else (get_tree().root if is_inside_tree() else null)
	return r.get_node_or_null(NodePath(path)) if r else null


func _camp() -> Node:
	return _node("Campaign")


func active() -> bool:
	var c := _camp()
	return c != null and bool(c.call("is_active"))


## The respawn health share (canon 0.25).
func health_fraction() -> float:
	ensure_loaded()
	return float(rules.get("respawn_health_fraction", 0.25))


func grave_ids() -> Array[String]:
	ensure_loaded()
	var out: Array[String] = []
	for k: String in graves.keys():
		out.append(k)
	out.sort()
	return out


func grave(id: String) -> Dictionary:
	ensure_loaded()
	return graves.get(id, {})


# --- the world layer ------------------------------------------------------------------------------------------------

## Flat walking length from `from` to a grave (INF when it is not an eligible grave).
func walking_distance(from: Vector3, grave_id: String) -> float:
	var g := grave(grave_id)
	if g.is_empty() or not bool(g["eligible"]):
		return INF
	return path_length(RouteFollower.path_between(from, g["pos"] as Vector3))


static func path_length(pts: PackedVector3Array) -> float:
	var t := 0.0
	for i: int in range(1, pts.size()):
		t += _flat(pts[i - 1], pts[i])
	return t


## The nearest eligible grave of the world layer by walking distance: {id, walk_m, straight_m, pos, yaw_deg} or {}.
func nearest_grave(from: Vector3) -> Dictionary:
	ensure_loaded()
	var cands: Array = []
	for g: Dictionary in graves.values():
		if bool(g["eligible"]):
			cands.append([_flat(from, g["pos"] as Vector3), str(g["id"])])
	cands.sort_custom(func(a: Array, b: Array) -> bool:
		return float(a[0]) < float(b[0]) or (is_equal_approx(float(a[0]), float(b[0])) and str(a[1]) < str(b[1])))
	var best := ""
	var best_m := INF
	var best_straight := 0.0
	for c: Array in cands:
		if float(c[0]) > best_m:
			break   # a walk is never shorter than the straight line: nothing farther can win
		var w := walking_distance(from, str(c[1]))
		if w < best_m - 0.01 or (absf(w - best_m) <= 0.01 and str(c[1]) < best):
			best_m = w
			best = str(c[1])
			best_straight = float(c[0])
	if best == "":
		return {}
	var g: Dictionary = graves[best]
	return {"id": best, "walk_m": best_m, "straight_m": best_straight, "pos": g["pos"], "yaw_deg": g["yaw_deg"]}


# --- dungeon instances (called by the dungeon instance, B8) ----------------------------------------------------------

## The player entered a dungeon instance whose local frame (the runner JSON frame) sits at `origin` in the world.
func enter_instance(dungeon_id: String, origin: Transform3D, instance_id: String = "") -> bool:
	ensure_loaded()
	if layout(dungeon_id).is_empty():
		return false
	instance = {"dungeon_id": dungeon_id, "instance_id": instance_id if instance_id != "" else dungeon_id, "origin": origin, "active_room": ""}
	return true


func leave_instance() -> void:
	instance = {}


## The room whose encounter is active (the "Active room only" rule resets this one).
func set_active_room(room_id: String) -> void:
	if not instance.is_empty():
		instance["active_room"] = room_id


## Opens an inner memorial (a checkpoint id of the dungeon, e.g. "secured mid-route") for this run; saved in Campaign.
func secure_memorial(dungeon_id: String, checkpoint_id: String) -> bool:
	if _checkpoint(dungeon_id, checkpoint_id).is_empty():
		return false
	var have := secured_memorials(dungeon_id)
	if have.has(checkpoint_id):
		return true
	var camp := _camp()
	if camp == null or not active():
		return false
	var mem: Variant = (camp.call("section", SECTION) as Dictionary).get("memorials", {})
	var all: Dictionary = (mem as Dictionary).duplicate(true) if mem is Dictionary else {}
	have.append(checkpoint_id)
	all[dungeon_id] = have
	var r: Dictionary = camp.call("submit_now", "memorial:%s:%s:%s" % [str(camp.call("run_id")), dungeon_id, checkpoint_id],
		{"type": "set", "section": SECTION, "key": "memorials", "value": all})
	return bool(r.get("ok", false))


func secured_memorials(dungeon_id: String) -> Array[String]:
	var out: Array[String] = []
	var camp := _camp()
	if camp == null or not active():
		return out
	var m: Variant = (camp.call("section", SECTION) as Dictionary).get("memorials", {})
	if m is Dictionary and (m as Dictionary).get(dungeon_id) is Array:
		for v: Variant in (m as Dictionary)[dungeon_id]:
			out.append(str(v))
	return out


## The dungeon's runner JSON (rooms, edges, checkpoints), cached ({} when unknown).
func layout(dungeon_id: String) -> Dictionary:
	if not _layouts.has(dungeon_id):
		var v: Variant = _json(DUNGEON_DIR + dungeon_id + ".json")
		_layouts[dungeon_id] = v if v is Dictionary else {}
	return _layouts[dungeon_id]


func reset_rule(dungeon_id: String) -> String:
	ensure_loaded()
	return str((dungeons.get(dungeon_id, {}) as Dictionary).get("rule", ""))


## Which rooms a defeat resets: {rule, rule_text, rooms: [room ids]}. others: participants still standing.
func reset_plan(dungeon_id: String, death_room: String, active_room: String, others: int = 0) -> Dictionary:
	ensure_loaded()
	var d: Dictionary = dungeons.get(dungeon_id, {})
	var rule := str(d.get("rule", ""))
	var rooms: Array[String] = []
	if others <= 0:
		var room := ""
		if rule == "active_room":
			room = active_room if active_room != "" else death_room   # the encounter the party was in
		elif rule == "failed_room_on_wipe":
			room = death_room if death_room != "" else active_room    # the room the wipe happened in
		if room != "":
			rooms.append(room)
	return {"dungeon_id": dungeon_id, "rule": rule, "rule_text": str(d.get("reset_text", "")), "rooms": rooms}


func _room(lay: Dictionary, room_id: String) -> Dictionary:
	for r: Variant in lay.get("rooms", []):
		if str((r as Dictionary).get("id", "")) == room_id:
			return r
	return {}


static func _rect(r: Dictionary) -> Rect2:
	var c: Array = r["c"]
	var s: Array = r["s"]
	return Rect2(float(c[0]) - float(s[0]) * 0.5, float(c[1]) - float(s[1]) * 0.5, float(s[0]), float(s[1]))


## The room a local point stands in (the nearest room when it is in a passage).
func room_at(dungeon_id: String, local: Vector3) -> String:
	var best := ""
	var bd := INF
	for r: Variant in layout(dungeon_id).get("rooms", []):
		var rd: Dictionary = r
		var rc := _rect(rd)
		var p := Vector2(local.x, local.z)
		var q := Vector2(clampf(p.x, rc.position.x, rc.end.x), clampf(p.y, rc.position.y, rc.end.y))
		var d := p.distance_to(q)
		if d < bd - 0.001:
			bd = d
			best = str(rd["id"])
	return best


func _checkpoint(dungeon_id: String, checkpoint_id: String) -> Dictionary:
	for c: Variant in layout(dungeon_id).get("checkpoints", []):
		if str((c as Dictionary).get("id", "")) == checkpoint_id:
			return c
	return {}


## A checkpoint memorial's point in the dungeon's local frame (null when unknown).
func memorial_local(dungeon_id: String, checkpoint_id: String) -> Variant:
	var cp := _checkpoint(dungeon_id, checkpoint_id)
	var r := _room(layout(dungeon_id), str(cp.get("room", "")))
	if r.is_empty():
		return null
	for s: Variant in r.get("slots", []):
		var sd: Dictionary = s
		if str(sd.get("id", "")) == str(cp.get("slot", "")):
			var c: Array = r["c"]
			var at: Array = sd.get("at", [0, 0])
			return Vector3(float(c[0]) + float(at[0]), float(r.get("y", 0.0)) + float(sd.get("y", 0.0)), float(c[1]) + float(at[1]))
	return null


func _socket(lay: Dictionary, ref: String) -> Dictionary:
	var parts := ref.split(".")
	if parts.size() != 2:
		return {}
	var r := _room(lay, parts[0])
	if r.is_empty():
		return {}
	for s: Variant in r.get("sockets", []):
		var sd: Dictionary = s
		if str(sd.get("id", "")) != parts[1]:
			continue
		var rc := _rect(r)
		var cc := rc.get_center()
		var off := float(sd.get("off", 0.0))
		var y := float(r.get("y", 0.0))
		var p := Vector3.ZERO
		match str(sd.get("side", "")):
			"E":
				p = Vector3(rc.end.x, y, cc.y + off)
			"W":
				p = Vector3(rc.position.x, y, cc.y + off)
			"N":
				p = Vector3(cc.x + off, y, rc.position.y)
			_:
				p = Vector3(cc.x + off, y, rc.end.y)
		return {"room": parts[0], "pos": p}
	return {}


## Walking length inside an instance from a memorial to the fall (room graph; one-way passages only their own way).
func instance_distance(dungeon_id: String, from_local: Vector3, to_local: Vector3) -> float:
	var lay := layout(dungeon_id)
	var nodes: Array = [{"room": room_at(dungeon_id, from_local), "pos": from_local}, {"room": room_at(dungeon_id, to_local), "pos": to_local}]
	var links: Array = []   # [from index, to index, metres]
	for e: Variant in lay.get("edges", []):
		var ed: Dictionary = e
		var a := _socket(lay, str(ed.get("a", "")))
		var b := _socket(lay, str(ed.get("b", "")))
		if a.is_empty() or b.is_empty():
			continue
		var length := 0.0
		var path: Array = ed.get("path", []) if ed.get("path") is Array else []
		var prev: Vector3 = a["pos"]
		for p: Variant in path:
			var q := Vector3(float((p as Array)[0]), 0.0, float((p as Array)[1]))
			length += _flat(prev, q)
			prev = q
		length += _flat(prev, b["pos"] as Vector3)
		nodes.append(a)
		nodes.append(b)
		var ia := nodes.size() - 2
		links.append([ia, ia + 1, length])
		if str(ed.get("kind", "")) != "oneway":
			links.append([ia + 1, ia, length])
	for i: int in nodes.size():   # inside a room every point reaches every other in a straight line
		for j: int in nodes.size():
			if i != j and str((nodes[i] as Dictionary)["room"]) == str((nodes[j] as Dictionary)["room"]):
				links.append([i, j, _flat((nodes[i] as Dictionary)["pos"] as Vector3, (nodes[j] as Dictionary)["pos"] as Vector3)])
	var dist: Array = []
	dist.resize(nodes.size())
	dist.fill(INF)
	dist[0] = 0.0
	var done: Dictionary = {}
	while true:
		var cur := -1
		for i: int in nodes.size():
			if not done.has(i) and float(dist[i]) < INF and (cur < 0 or float(dist[i]) < float(dist[cur])):
				cur = i
		if cur < 0 or cur == 1:
			break
		done[cur] = true
		for l: Array in links:
			if int(l[0]) == cur and float(dist[cur]) + float(l[2]) < float(dist[int(l[1])]):
				dist[int(l[1])] = float(dist[cur]) + float(l[2])
	return float(dist[1])


## The nearest open memorial of the instance to a local point: {checkpoint_id, local, walk_m} or {}.
func nearest_memorial(dungeon_id: String, local: Vector3) -> Dictionary:
	var open := secured_memorials(dungeon_id)
	var best: Dictionary = {}
	for c: Variant in layout(dungeon_id).get("checkpoints", []):
		var cid := str((c as Dictionary).get("id", ""))
		if cid != "entrance" and not open.has(cid):
			continue
		var at: Variant = memorial_local(dungeon_id, cid)
		if not (at is Vector3):
			continue
		var w := instance_distance(dungeon_id, at as Vector3, local)
		var slot := str((c as Dictionary).get("slot", cid))
		if best.is_empty() or w < float(best["walk_m"]) - 0.01 or (absf(w - float(best["walk_m"])) <= 0.01 and slot < str(best["slot"])):
			best = {"checkpoint_id": cid, "slot": slot, "local": at, "walk_m": w}
	return best


# --- the defeat -----------------------------------------------------------------------------------------------------

## Where a defeat at `at` (world position) respawns, and what it resets. {} = no grave known (the legacy wake runs).
## {layer ("world" | dungeon id), grave_id, transform, walk_m, health_fraction, dungeon_id, instance_id, reset, at}
func plan_defeat(at: Vector3) -> Dictionary:
	ensure_loaded()
	var plan := {"at": at, "health_fraction": health_fraction(), "layer": "world", "dungeon_id": "", "instance_id": "", "reset": {}}
	var did := str(instance.get("dungeon_id", ""))
	if did != "" and instance.get("origin") is Transform3D:
		var origin: Transform3D = instance["origin"]
		var local := origin.affine_inverse() * at
		var m := nearest_memorial(did, local)
		if not m.is_empty():
			var death_room := room_at(did, local)
			plan.merge({"layer": did, "dungeon_id": did, "instance_id": str(instance.get("instance_id", did)),
				"grave_id": "%s:%s" % [did, str(m["checkpoint_id"])], "walk_m": float(m["walk_m"]),
				"transform": Transform3D(origin.basis, origin * (m["local"] as Vector3)), "death_room": death_room,
				"reset": reset_plan(did, death_room, str(instance.get("active_room", "")), others_alive)}, true)
			last_plan = plan
			return plan
	var g: Dictionary = {}
	if did != "" and graves.has("GRAVE_" + did) and bool((graves["GRAVE_" + did] as Dictionary)["eligible"]):
		g = graves["GRAVE_" + did]   # an instance with no placed geometry: its waygraves at the entrance
		g = {"id": g["id"], "walk_m": 0.0, "pos": g["pos"], "yaw_deg": g["yaw_deg"]}
		plan["dungeon_id"] = did
		plan["instance_id"] = str(instance.get("instance_id", did))
	else:
		g = nearest_grave(at)
	if g.is_empty():
		last_error = "no eligible grave"
		return {}
	plan["grave_id"] = str(g["id"])
	plan["walk_m"] = float(g["walk_m"])
	plan["transform"] = Transform3D(Basis(Vector3.UP, deg_to_rad(float(g["yaw_deg"]))), g["pos"] as Vector3)
	last_plan = plan
	return plan


## After the player stands at the planned grave: clears the active advantages, resets the encounter, then stores the
## recovery in Campaign (one batch, one critical checkpoint). Cooldown deadlines, inventory, gear and XP are kept.
## The player's own combat node clears its transient state (guard, combo, move) itself before calling this.
func commit_defeat(plan: Dictionary, health: float, max_health: float) -> Dictionary:
	var camp := _camp()
	var cleared := clear_advantages()
	var reset_ids := reset_encounters(plan)
	var sec: Dictionary = camp.call("section", SECTION) if camp and active() else {}
	var count := int(sec.get("count", 0)) + 1
	var run := str(camp.call("run_id")) if camp and active() else "local"
	var xf: Transform3D = plan.get("transform", Transform3D.IDENTITY)
	var cds := _cooldowns()
	var rec := {"death_event_id": "%s:death:%d" % [run, count], "character_revision": int(camp.call("revision")) if camp and active() else 0,
		"grave_id": str(plan.get("grave_id", "")), "layer": str(plan.get("layer", "world")), "dungeon_id": str(plan.get("dungeon_id", "")),
		"instance_id": str(plan.get("instance_id", "")),
		"respawn_transform": [xf.origin.x, xf.origin.y, xf.origin.z, rad_to_deg(xf.basis.get_euler().y)],
		"health": health, "max_health": max_health, "health_fraction": float(plan.get("health_fraction", 0.25)),
		"walk_m": float(plan.get("walk_m", 0.0)), "cooldown_ready_utc_ms": cds, "cleared": cleared,
		"reset": {"rule": str((plan.get("reset", {}) as Dictionary).get("rule", "")), "rooms": (plan.get("reset", {}) as Dictionary).get("rooms", []), "individuals": reset_ids},
		"at_ms": int(Time.get_unix_time_from_system() * 1000.0)}
	rec["stored"] = false
	if camp and active():
		var r: Dictionary = camp.call("submit_now", "defeat:" + str(rec["death_event_id"]), {"type": "batch", "commands": [
			{"type": "set", "section": SECTION, "key": "last", "value": rec.duplicate(true)},
			{"type": "set", "section": SECTION, "key": "count", "value": count}]})
		rec["stored"] = bool(r.get("ok", false))
		rec["saved"] = bool(r.get("saved", false))
		if not bool(rec["stored"]):
			last_error = "recovery not stored: " + str(r.get("reason", "?"))
			push_warning("GraveService: " + last_error)
	last_record = rec
	defeated.emit(rec)
	return rec


## The last stored recovery ({} when none).
func last_recovery() -> Dictionary:
	var camp := _camp()
	if camp == null or not active():
		return {}
	var v: Variant = (camp.call("section", SECTION) as Dictionary).get("last", {})
	return v if v is Dictionary else {}


func _authority() -> Node:
	var ads := _node("AdventureSkills")
	return ads.call("combat") as Node if ads and ads.has_method("combat") else null


func _cooldowns() -> Dictionary:
	var ads := _node("AdventureSkills")
	var au := _authority()
	if ads == null or au == null:
		return {}
	var c: Variant = (ads.call("class_record", str(au.call("_uid"))) as Dictionary).get("cooldown_ready_utc_ms", {})
	return (c as Dictionary).duplicate(true) if c is Dictionary else {}


## Canon PVE_DEATH active effects: buffs, statuses, temporary shields, summons, fields, primes, the queued and
## channelled cast and the toggled aura go; the class resource returns to its idle value (no death refund).
## Cooldown deadlines are not touched. Returns what was cleared.
func clear_advantages() -> Dictionary:
	var out := {"statuses": 0, "shield": 0.0, "aura": "", "summons": 0}
	var au := _authority()
	if au == null:
		return out
	var who: Node = au.call("caster_node")
	if who is Node3D:
		var st: Variant = (who as Node3D).get_meta(&"campaign_status", {})
		out["statuses"] = (st as Dictionary).size() if st is Dictionary else 0
		out["shield"] = float(au.call("shield_total", who))
	out["summons"] = int(au.call("summons", ""))
	au.call("clear_transient")
	var ads := _node("AdventureSkills")
	if ads:
		var crec: Dictionary = ads.call("class_record", str(au.call("_uid")))
		out["aura"] = str(crec.get("aura", ""))
		crec["aura"] = ""   # canon: a toggled aura is not restored on respawn
		var starts: Variant = (au.get_script() as Script).get_script_constant_map().get("RESOURCE_START", {})
		var idle := float((starts as Dictionary).get(str(au.call("resource_name")), 0.0)) if starts is Dictionary else 0.0
		au.call("set_resource", idle)
	return out


## Resets the failed encounter: in an instance the unresolved individuals of the plan's rooms, outdoors the unresolved
## campaign individuals within RESET_M of the fall, heal to full and walk back to their posts; room_reset tells the
## dungeon instance (B8) which rooms to restore. Resolved ones stay resolved.
func reset_encounters(plan: Dictionary) -> Array:
	var out: Array = []
	var drops := _node("Drops")
	var dir: Node = drops.call("encounters") as Node if drops and drops.has_method("encounters") else null
	var rooms: Array = (plan.get("reset", {}) as Dictionary).get("rooms", [])
	var at: Vector3 = plan.get("at", Vector3.ZERO)
	var did := str(plan.get("dungeon_id", ""))
	if dir:
		for iid: String in dir.call("live_ids"):
			var n: Node3D = dir.call("live_node", iid)
			if n == null or bool(dir.call("is_resolved", iid)):
				continue
			var in_room := false
			for room: Variant in rooms:
				if iid.begins_with(str(room) + "#"):
					in_room = true
			if str(plan.get("layer", "world")) != "world":
				if not in_room:
					continue
			elif _flat(n.global_position, at) > RESET_M:
				continue
			# PROVISIONAL: every unresolved individual of the failed fight heals to full and walks back to its post
			# (the creature runtime's leash). It is not freed: EncounterDirector.live_node tests a freed node with
			# "is" before is_instance_valid, which breaks --debug runs (reported to the B4 owner).
			if n.get("max_hp") != null:
				n.set("hp", float(n.get("max_hp")))
			if n.has_method("_start_leash"):
				n.call("_start_leash")
			out.append(iid)
	for room: Variant in rooms:
		room_reset.emit(did, str(room))
	if not out.is_empty():
		encounter_reset.emit(out)
	return out
