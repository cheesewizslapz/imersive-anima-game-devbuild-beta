extends Node3D
## Campaign NPCs, provisional objects and escorts (build-1-40 B3, Claude, 2026-10-20, PROVISIONAL). One hub module:
## scripts/hub_main.gd _ready mounts it with one line, after the homestead (its floor colliders must exist):
##   add_child(load("res://scripts/campaign/npc_spawner.gd").new())   # build-1-40 B3: story NPCs, quest objects, escorts
## It does nothing outside an adventure (Campaign inactive) and builds everything when a profile is entered.
## Reads res://data/campaign/placements.json (made by gen_placements.py from terrain_fit, the stage scripts and the
## bindings) and spawns:
##   - every story NPC the stage scripts name up to level 40 (giver, talk / choose / escort target, turn-in) plus the
##     origin family (standin_actor.family_binding(origin, ROLE_*)), as story_npc.gd interactables with labelled
##     stand-in bodies. Each NPC has stations; the last station whose "after" requirements hold is where it stands
##     (none = hidden). A station change walks the NPC along a terrain_fit route while the player is near, else moves it.
##   - the provisional MK_* markers and OBJ_* objects (D3's 26 + 38, plus the main-stage OBJ_MQ*/OBJ_QRIDE*/OBJ_D04*):
##     Interactables whose kind follows the active record (interact, collect, choose); goto markers are map pins and
##     complete their goto record here when the player reaches the marker itself.
##   - escorts: Bartle's wagon (OPEN_WAGON, canon CONTRACT_OPEN14: bay A then bay B at 2.2 m/s, waits while the player
##     is more than 18 m away), and any NPC an active escort record names; arrival reports QuestRunner.notify("escort").
##     A director (C1) takes the wagon over by setting meta "director_owned" on escort_actor("OPEN_WAGON").
## Every position is settled at runtime: snapped to Terrain3D (or the authored floor), not in water (the installed
## water meshes, and not below the water level terrain_fit measured inside a wet site's footprint), not steeper than MAX_SLOPE_DEG, not under or inside a collider, at least MIN_GAP_M from another
## placement; otherwise the nearest spot on rings up to SETTLE_MAX_M passes.

const PLACEMENTS := "res://data/campaign/placements.json"
const FAMILY_CAST := "res://data/canon/opening_family_cast.json"
const StoryNpcScript := preload("res://scripts/campaign/story_npc.gd")
const RouteFollowerScript := preload("res://scripts/campaign/route_follower.gd")
const StandIn := preload("res://scripts/campaign/standin_actor.gd")
const InteractionScript := preload("res://scripts/campaign/interaction.gd")
const DEFAULT_ORIGIN := "ORIGIN_HUMAN"
const TICK_S := 0.25
const SETTLE_MAX_M := 60.0
const SETTLE_STEP_M := 1.5
const MIN_GAP_M := 1.0
const MAX_SLOPE_DEG := 32.0
## Canon CONTRACT_OPEN14 numbers, used for every escort that has no row of its own (PROVISIONAL).
const ESCORT_SPEED := 2.2
const ESCORT_WAIT_M := 18.0
const ESCORT_RESUME_M := 15.0
const KIND_FOR := {"interact": "interact", "collect": "collect", "choose": "choose", "rest": "rest", "talk": "talk"}

var doc: Dictionary = {}
var npcs: Dictionary = {}          ## id -> story_npc.gd node
var npc_rows: Dictionary = {}      ## id -> placements npcs row
var objects: Dictionary = {}       ## id -> Interactable (or story_npc.gd for a stand-in person)
var object_rows: Dictionary = {}   ## id -> placements objects row
var escorts: Dictionary = {}       ## id -> escort actor (Node3D with a "Route" RouteFollower)
var escort_rows: Dictionary = {}   ## id -> placements escorts row
var escort_station: Dictionary = {}   ## id -> station index
var helpers: Dictionary = {}       ## escort id -> Array of follower Node3D (pack animal)
var settled: Dictionary = {}       ## "<id>#<station>" -> settle result
var escorting: Dictionary = {}     ## record id -> {target, site, actor, radius}
var built: bool = false
var settled_all: bool = false
var origin: String = DEFAULT_ORIGIN
var last_error: String = ""

var _cast: Dictionary = {}         ## origin -> role -> actor id
var _taken: Array[Vector3] = []
var _tick: float = 0.0
var _phys: int = 0
var _goto_sent: Dictionary = {}

static var _water: Array[Dictionary] = []
static var _water_scene: int = 0


func _ready() -> void:
	name = "CampaignNpcs"
	var c := _camp()
	if c == null:
		return
	c.connect("profile_entered", func(_p: String) -> void: _rebuild())
	c.connect("profile_left", func(_p: String) -> void: clear())
	c.connect("state_changed", func(_r: int) -> void: refresh())
	if bool(c.call("is_active")):
		_build()


func _camp() -> Node:
	return get_node_or_null(^"/root/Campaign")


func _qr() -> Node:
	return get_node_or_null(^"/root/QuestRunner")


func _player() -> Node3D:
	return get_tree().get_first_node_in_group(&"player") as Node3D if is_inside_tree() else null


func is_settled() -> bool:
	return built and settled_all


func _rebuild() -> void:
	clear()
	_build()


## Frees every spawned node (profile left).
func clear() -> void:
	for d: Dictionary in [npcs, objects, escorts]:
		for k: Variant in d:
			var n := d[k] as Node
			if n != null and is_instance_valid(n):
				n.queue_free()
		d.clear()
	for k: Variant in helpers:
		for h: Variant in helpers[k]:
			if is_instance_valid(h):
				(h as Node).queue_free()
	helpers.clear()
	settled.clear()
	escorting.clear()
	_goto_sent.clear()
	_taken.clear()
	built = false
	settled_all = false


func _read(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		last_error = "cannot open " + path
		push_error("npc_spawner: " + last_error)
		return null
	return JSON.parse_string(f.get_as_text())


func _build() -> void:
	if built:
		return
	var d: Variant = _read(PLACEMENTS)
	if not d is Dictionary:
		return
	doc = d
	var cast: Variant = _read(FAMILY_CAST)
	if cast is Array:
		for r: Variant in cast:
			var row := r as Dictionary
			if row == null:
				continue
			var o := str(row.get("origin", ""))
			if not _cast.has(o):
				_cast[o] = {}
			var by_role: Dictionary = _cast[o]
			by_role[str(row.get("role", ""))] = str(row.get("actor", ""))
	var c := _camp()
	origin = str((c.get("state") as Dictionary).get("origin", "")) if c else ""
	if origin == "" or not _cast.has(origin):
		origin = DEFAULT_ORIGIN
	for r: Variant in doc.get("npcs", []):
		_make_npc(r as Dictionary)
	for r: Variant in doc.get("objects", []):
		_make_object(r as Dictionary)
	var esc: Dictionary = doc.get("escorts", {})
	for k: Variant in esc:
		_make_escort(str(k), esc[k] as Dictionary)
	built = true
	_phys = 0
	settled_all = false


func _make_npc(row: Dictionary) -> void:
	var id := str(row.get("id", ""))
	var fam := bool(row.get("family", false))
	var brow: Dictionary = StandIn.family_binding_or_default(origin, id) if fam else StandIn.binding(str(row.get("binding", id)))
	var actor_id := str((_cast.get(origin, {}) as Dictionary).get(id, "")) if fam else id
	var n: Node3D = StoryNpcScript.new()
	n.call("configure", id, actor_id, "talk", "", brow)
	n.set("family", fam)
	n.visible = false
	npcs[id] = n
	npc_rows[id] = row
	add_child(n)


func _make_object(row: Dictionary) -> void:
	var id := str(row.get("id", ""))
	var person := str(row.get("kind", "")) == "person"
	var use := str(KIND_FOR.get(str(row.get("use", "")), "interact"))
	var n: Node3D
	if person:
		n = StoryNpcScript.new()
		n.call("configure", id, "", use, str(row.get("display_name", id)), StandIn.binding(str(row.get("binding", ""))))
		n.set("person", true)
	else:
		n = InteractionScript.Interactable.new(id, use, str(row.get("display_name", id)))
		n.set("enabled", str(row.get("spawn", "")) == "use")
	n.set_meta(&"campaign_owned", true)
	n.set_meta(&"placement", row)
	n.visible = false
	objects[id] = n
	object_rows[id] = row
	add_child(n)


func _make_escort(id: String, row: Dictionary) -> void:
	var n := Node3D.new()
	n.name = "Escort_" + id
	n.set_meta(&"campaign_owned", true)
	n.set_meta(&"escort_id", id)
	n.visible = false
	var body := StandIn.create(str(row.get("binding", id)))
	if body != null:
		body.name = "Body"
		n.add_child(body)
	var f: Node = RouteFollowerScript.new()
	f.name = "Route"
	f.set("actor", n)
	n.add_child(f)
	escorts[id] = n
	escort_rows[id] = row
	escort_station[id] = -1
	add_child(n)
	var hs: Array = []
	for fr: Variant in row.get("followers", []):
		var fd := fr as Dictionary
		if fd == null or str(fd.get("binding", "")) == "":
			continue
		var h := StandIn.create(str(fd["binding"]))
		if h == null:
			continue
		h.set_meta(&"campaign_owned", true)
		h.set_meta(&"follow", fd)
		h.visible = false
		add_child(h)
		hs.append(h)
	helpers[id] = hs


# --- stations --------------------------------------------------------------------------------------------------------

## True when every requirement holds (flag ids, or class_level>=N).
func req_ok(after: Array) -> bool:
	var c := _camp()
	if c == null:
		return false
	for t: Variant in after:
		var tok := str(t)
		if tok.begins_with("class_level>="):
			if int(c.call("level_of_class")) < int(tok.substr(13)):
				return false
		elif not bool(c.call("flag", tok)):
			return false
	return true


## The station an NPC (or escort) row should stand at now; -1 when none applies.
func pick_station(row: Dictionary) -> int:
	var st: Array = row.get("stations", [])
	var best := -1
	for i in st.size():
		if req_ok((st[i] as Dictionary).get("after", [])):
			best = i
	return best


static func _v3(a: Variant) -> Vector3:
	var arr := a as Array
	if arr == null or arr.size() < 3:
		return Vector3.ZERO
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


## Settled world position of station i of an NPC or escort row (cached).
func station_pos(id: String, row: Dictionary, i: int) -> Vector3:
	var key := "%s#%d" % [id, i]
	if not settled.has(key):
		var s: Dictionary = (row.get("stations", []) as Array)[i]
		var r := settle(_v3(s.get("pos")), str(s.get("floor", "")) == "authored")
		settled[key] = r
	return (settled[key] as Dictionary)["pos"]


func object_pos(id: String) -> Vector3:
	var key := id + "#obj"
	if not settled.has(key):
		var row: Dictionary = object_rows[id]
		settled[key] = settle(_v3(row.get("pos")), str(row.get("floor", "")) == "authored")
	return (settled[key] as Dictionary)["pos"]


## Re-reads the campaign state: stations, object kinds. Safe to call often (Campaign.state_changed).
func refresh() -> void:
	if not built or not settled_all or not is_inside_tree():
		return
	var p := _player()
	var walk: Dictionary = doc.get("walk", {})
	var near_m := float(walk.get("walk_if_player_within_m", 80.0))
	var riding := _riders()
	for id: Variant in npcs:
		var n: Node3D = npcs[id]
		if riding.has(str(id)) or _escort_busy(str(id)):
			continue
		var row: Dictionary = npc_rows[id]
		var i := pick_station(row)
		var cur := int(n.get("station"))
		if i == cur:
			continue
		if i < 0:
			n.set("station", -1)
			n.visible = false
			continue
		var to := station_pos(str(id), row, i)
		var walked := false
		if cur >= 0 and p != null and (p.global_position.distance_to(n.global_position) <= near_m or p.global_position.distance_to(to) <= near_m):
			n.call("walk", RouteFollowerScript.path_between(n.global_position, to), float(walk.get("speed_mps", 1.4)))
			walked = true
		if not walked:
			n.global_position = to
			_face(n, (row.get("stations", []) as Array)[i])
		n.set("station", i)
	for id: Variant in escorts:
		if _escort_busy(str(id)):
			continue
		var row: Dictionary = escort_rows[id]
		var i := pick_station(row)
		if i == int(escort_station[id]):
			continue
		escort_station[id] = i
		var e: Node3D = escorts[id]
		if i >= 0:
			e.global_position = station_pos(str(id), row, i)
		_place_helpers(str(id))
	_refresh_kinds()


func _face(n: Node3D, station: Dictionary) -> void:
	var f := station.get("face") as Array
	if f == null or f.size() < 2:
		return
	var dx := float(f[0]) - n.global_position.x
	var dz := float(f[1]) - n.global_position.z
	if absf(dx) + absf(dz) > 0.01:
		n.rotation.y = atan2(dx, dz)


## Object kinds follow the active record that targets them (S18_RECIPIENT is interact in S17_3, choose in S18_2).
func _refresh_kinds() -> void:
	var qr := _qr()
	if qr == null:
		return
	var records: Dictionary = qr.get("records")
	var want: Dictionary = {}
	for rid: String in qr.call("active_records"):
		var ob: Dictionary = (records[rid] as Dictionary).get("objective", {})
		for t: Variant in ob.get("targets", []):
			if objects.has(str(t)):
				want[str(t)] = str(ob.get("type", ""))
	for id: Variant in objects:
		var row: Dictionary = object_rows[id]
		var typ := str(want.get(id, row.get("use", "")))
		if KIND_FOR.has(typ):
			objects[id].set("kind", KIND_FOR[typ])


# --- per frame -------------------------------------------------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	if not built:
		return
	if not settled_all:
		_phys += 1
		if _phys >= 3:   # colliders added this frame (the homestead floor) are in the space by now
			_settle_initial()
		return
	for id: Variant in escorts:
		if _escort_busy(str(id)):
			_place_helpers(str(id))


func _settle_initial() -> void:
	for id: Variant in objects:
		var n: Node3D = objects[id]
		n.global_position = object_pos(str(id))
		var row: Dictionary = object_rows[id]
		var fr: Variant = row.get("face")
		if fr == null:
			var site: Variant = _site_pos(str(row.get("anchor", "")))
			if site != null:
				var dx := (site as Vector3).x - n.global_position.x
				var dz := (site as Vector3).z - n.global_position.z
				if absf(dx) + absf(dz) > 0.5:
					n.rotation.y = atan2(dx, dz)
	settled_all = true
	refresh()
	_tick = TICK_S


func _process(delta: float) -> void:
	if not built or not settled_all:
		return
	_tick += delta
	if _tick < TICK_S:
		return
	_tick = 0.0
	var p := _player()
	if p == null:
		return
	var show_m := float((doc.get("walk", {}) as Dictionary).get("show_within_m", 260.0))
	var pp := p.global_position
	for id: Variant in npcs:
		var n: Node3D = npcs[id]
		var shown := int(n.get("station")) >= 0 and n.global_position.distance_to(pp) <= show_m
		if not shown and bool(n.call("is_walking")):
			var f: Node = n.get("follower")
			var pts: PackedVector3Array = f.get("points")
			f.call("stop")
			n.global_position = pts[pts.size() - 1]
		_show(n, shown, true)
	for id: Variant in objects:
		var n: Node3D = objects[id]
		_show(n, n.global_position.distance_to(pp) <= show_m, false)
	for id: Variant in escorts:
		var e: Node3D = escorts[id]
		var on := int(escort_station[id]) >= 0 and (e.global_position.distance_to(pp) <= show_m or _escort_busy(str(id)))
		e.visible = on
		for h: Variant in helpers.get(id, []):
			(h as Node3D).visible = on
	_tick_escorts(p)
	_tick_gotos(pp)


func _show(n: Node3D, on: bool, is_npc: bool) -> void:
	if on and not n.has_meta(&"shown_once"):
		n.set_meta(&"shown_once", true)
		if is_npc or n.has_method("ensure_model"):
			n.call("ensure_model")
		else:
			_object_visual(n)
	n.visible = on


## A labelled stand-in for a provisional object or marker: a bound model (the young scavenger) or a small crate / post.
func _object_visual(n: Node3D) -> void:
	var row: Dictionary = n.get_meta(&"placement", {})
	var label := str(row.get("label", "STAND-IN: " + str(row.get("id", ""))))
	var top := 1.0
	var b := str(row.get("binding", ""))
	var body: Node3D = StandIn.create(b) if b != "" else null
	if body != null:
		body.scale *= 0.6
		body.name = "Body"
		n.add_child(body)
		top = 1.6
	else:
		var mi := MeshInstance3D.new()
		mi.name = "Body"
		var mat := StandardMaterial3D.new()
		if str(row.get("kind", "")) == "marker":
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.06
			cyl.bottom_radius = 0.08
			cyl.height = 1.3
			mi.mesh = cyl
			mi.position = Vector3(0, 0.65, 0)
			mat.albedo_color = Color(0.95, 0.75, 0.2)
			top = 1.35
		else:
			var box := BoxMesh.new()
			box.size = Vector3(0.6, 0.45, 0.45)
			mi.mesh = box
			mi.position = Vector3(0, 0.225, 0)
			mat.albedo_color = Color(0.55, 0.42, 0.28)
			top = 0.5
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(mi)
	var l := Label3D.new()
	l.name = "StandInLabel"
	l.text = label
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.004
	l.font_size = 40
	l.outline_size = 10
	l.modulate = Color(1.0, 0.85, 0.2)
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.visibility_range_end = 40.0
	l.position = Vector3(0, top + 0.3, 0)
	n.add_child(l)


# --- escorts ---------------------------------------------------------------------------------------------------------

func _escort_busy(id: String) -> bool:
	for rid: Variant in escorting:
		if str((escorting[rid] as Dictionary).get("target", "")) == id:
			return true
	return false


## NPC ids riding with a moving escort (Bartle beside his wagon).
func _riders() -> Dictionary:
	var out: Dictionary = {}
	for rid: Variant in escorting:
		var t := str((escorting[rid] as Dictionary).get("target", ""))
		for fr: Variant in (escort_rows.get(t, {}) as Dictionary).get("followers", []):
			var rider := str((fr as Dictionary).get("npc", ""))
			if rider != "":
				out[rider] = t
	return out


## The actor an escort target id moves: the wagon, or a story NPC.
func escort_actor(id: String) -> Node3D:
	if escorts.has(id):
		return escorts[id]
	if npcs.has(id):
		return npcs[id]
	return null


func _follower_of(a: Node3D) -> Node:
	return a.get_node_or_null(^"Route")


## World position of a canon site (terrain_fit through QuestRunner) or of a placed object/marker; null when unknown.
func _site_pos(site: String) -> Variant:
	if objects.has(site):
		return (objects[site] as Node3D).global_position
	var qr := _qr()
	if qr != null:
		var p: Variant = qr.call("site_position", site)
		if p != null:
			return p
	return null


## The polyline an escort walks from where its actor stands to `site` (through the row's "via" sites).
func escort_path(id: String, site: String) -> PackedVector3Array:
	var a := escort_actor(id)
	var dest: Variant = _site_pos(site)
	if a == null or dest == null:
		return PackedVector3Array()
	var via: Array[Vector3] = []
	for v: Variant in (escort_rows.get(id, {}) as Dictionary).get("via", []):
		var vp: Variant = _site_pos(str(v))
		if vp != null:
			via.append(vp as Vector3)
	return RouteFollowerScript.path_between(a.global_position, dest as Vector3, via)


func _tick_escorts(p: Node3D) -> void:
	var qr := _qr()
	if qr == null:
		return
	var records: Dictionary = qr.get("records")
	var active: Array = qr.call("active_records")
	for rid: Variant in escorting.keys():
		if not active.has(rid):
			_end_escort(str(rid), false)
	for rid: String in active:
		if escorting.has(rid):
			_check_arrival(rid)
			continue
		var ob: Dictionary = (records[rid] as Dictionary).get("objective", {})
		if str(ob.get("type", "")) != "escort":
			continue
		for t: Variant in ob.get("targets", []):
			var a := escort_actor(str(t))
			if a == null or a.has_meta(&"director_owned"):
				continue
			var site := str(ob.get("site_id", ""))
			var path := escort_path(str(t), site)
			if path.size() < 2:
				continue
			var row: Dictionary = escort_rows.get(str(t), {})
			var f := _follower_of(a)
			if f == null:
				continue
			f.set("wait_for", p)
			f.set("wait_m", float(row.get("wait_m", ESCORT_WAIT_M)))
			f.set("resume_m", float(row.get("resume_m", ESCORT_RESUME_M)))
			f.set("blocked_s", float(row.get("blocked_s", 8.0)))
			f.call("follow", path, float(row.get("speed_mps", ESCORT_SPEED)))
			escorting[rid] = {"target": str(t), "site": site, "radius": float(ob.get("radius_m", 6.0))}
			a.visible = true
			if a.has_method("ensure_model"):
				a.call("ensure_model")
			break


func _check_arrival(rid: String) -> void:
	var e: Dictionary = escorting[rid]
	var a := escort_actor(str(e["target"]))
	var dest: Variant = _site_pos(str(e["site"]))
	if a == null or dest == null:
		return
	var f := _follower_of(a)
	var done := RouteFollowerScript._flat(a.global_position, dest as Vector3) <= float(e["radius"])
	if f != null and not bool(f.get("active")) and not bool(f.get("returning")):
		done = true
	if done:
		_end_escort(rid, true)


func _end_escort(rid: String, arrived: bool) -> void:
	var e: Dictionary = escorting[rid]
	escorting.erase(rid)
	var a := escort_actor(str(e["target"]))
	if a != null:
		var f := _follower_of(a)
		if f != null:
			f.call("stop")
			f.set("wait_for", null)
	if arrived:
		var qr := _qr()
		if qr != null:
			qr.call("notify", "escort", {"target": str(e["target"]), "site": str(e["site"])})
	if escorts.has(str(e["target"])):
		escort_station[str(e["target"])] = -2   # re-placed by the next refresh once the record's flags land
	refresh()


## Public (build-1-40 C0): places escort `id`'s helpers now (the pack animal behind the wagon, the rider beside it).
func place_helpers(id: String) -> void:
	_place_helpers(id)


## Public (build-1-40 C0): this spawner stops running its own escort of record `record_id` (a director took it over).
func yield_escort(record_id: String) -> void:
	escorting.erase(record_id)


## Keeps the pack animal behind the wagon and the riding NPC beside it.
func _place_helpers(id: String) -> void:
	var e: Node3D = escorts.get(id)
	if e == null:
		return
	var fwd := Vector3(sin(e.rotation.y), 0.0, cos(e.rotation.y))
	var right := Vector3(fwd.z, 0.0, -fwd.x)
	var f := _follower_of(e)
	var moving := f != null and bool(f.get("moving"))
	for h: Variant in helpers.get(id, []):
		var hn := h as Node3D
		var fd: Dictionary = hn.get_meta(&"follow", {})
		var at := e.global_position - fwd * float(fd.get("behind_m", 4.0)) + right * float(fd.get("side_m", 0.0))
		at.y = RouteFollowerScript.ground_y(self, at.x, at.z, e.global_position.y)
		hn.global_position = at
		hn.rotation.y = e.rotation.y
		hn.call("set_moving", moving)
	if not _escort_busy(id):
		return
	for fr: Variant in (escort_rows.get(id, {}) as Dictionary).get("followers", []):
		var fd := fr as Dictionary
		var rider := str(fd.get("npc", ""))
		if rider == "" or not npcs.has(rider):
			continue
		var n: Node3D = npcs[rider]
		var at := e.global_position - fwd * float(fd.get("behind_m", 1.5)) + right * float(fd.get("side_m", 1.4))
		at.y = RouteFollowerScript.ground_y(self, at.x, at.z, e.global_position.y)
		n.global_position = at
		n.rotation.y = e.rotation.y
		n.visible = true
		n.call("ensure_model")
		var body := n.get("body") as Node3D
		if body != null:
			body.call("set_moving", moving)


# --- goto markers ----------------------------------------------------------------------------------------------------

## A goto record whose target is a placed marker completes at the marker itself (QuestRunner's own goto poll only
## knows terrain_fit sites, so it falls back to the record's site).
func _tick_gotos(pp: Vector3) -> void:
	var qr := _qr()
	if qr == null:
		return
	var records: Dictionary = qr.get("records")
	for rid: String in qr.call("active_records"):
		var ob: Dictionary = (records[rid] as Dictionary).get("objective", {})
		if str(ob.get("type", "")) != "goto" or _goto_sent.has(rid):
			continue
		var targets: Array = ob.get("targets", [])
		if targets.is_empty() or not objects.has(str(targets[0])):
			continue
		var at: Vector3 = (objects[str(targets[0])] as Node3D).global_position
		var radius := float(ob.get("radius_m", 8.0))
		if RouteFollowerScript._flat(pp, at) <= radius and absf(pp.y - at.y) <= maxf(radius, 6.0):
			_goto_sent[rid] = true
			qr.call("notify", "goto", {"site": str(ob.get("site_id", "")), "marker": str(targets[0])})


# --- placement checks ------------------------------------------------------------------------------------------------

## The nearest acceptable spot to `hint` on rings of SETTLE_STEP_M up to SETTLE_MAX_M:
## {ok, pos, floor, wet, why, moved_m}. ok = false keeps the hint snapped to the ground.
func settle(hint: Vector3, authored: bool) -> Dictionary:
	var r := 0.0
	var first: Dictionary = {}
	while r <= SETTLE_MAX_M + 0.001:
		var count := 1 if r == 0.0 else clampi(int(TAU * r / SETTLE_STEP_M), 8, 48)
		for k in count:
			var a := TAU * float(k) / float(count)
			var c := check_spot(Vector3(hint.x + cos(a) * r, hint.y, hint.z + sin(a) * r), authored)
			if first.is_empty():
				first = c
			if bool(c["ok"]) and _free(c["pos"] as Vector3):
				c["moved_m"] = r
				_taken.append(c["pos"] as Vector3)
				return c
		r += SETTLE_STEP_M
	first["ok"] = false
	first["moved_m"] = -1.0
	push_warning("npc_spawner: no acceptable spot within %d m of %s (%s)" % [int(SETTLE_MAX_M), str(hint), str(first.get("why", ""))])
	return first


func _free(p: Vector3) -> bool:
	for t: Vector3 in _taken:
		if t.distance_to(p) < MIN_GAP_M:
			return false
	return true


## Is this a place a person can stand? {ok, pos (snapped), floor, wet, why}.
func check_spot(p: Vector3, authored: bool) -> Dictionary:
	var out := {"ok": false, "pos": p, "floor": false, "wet": false, "why": ""}
	if authored:
		var fh := RouteFollowerScript.floor_hit(self, p, 1.5)
		if not fh.is_empty() and absf((fh["position"] as Vector3).y - p.y) <= 0.6:
			out["pos"] = fh["position"]
			out["floor"] = true
	var pos: Vector3 = out["pos"]
	if not bool(out["floor"]):
		var t := RouteFollowerScript.terrain_y(self, p.x, p.z)
		if not is_finite(t):
			out["why"] = "no terrain"
			return out
		pos = Vector3(p.x, t, p.z)
		out["pos"] = pos
		var hx := RouteFollowerScript.terrain_y(self, p.x + 0.75, p.z) - RouteFollowerScript.terrain_y(self, p.x - 0.75, p.z)
		var hz := RouteFollowerScript.terrain_y(self, p.x, p.z + 0.75) - RouteFollowerScript.terrain_y(self, p.x, p.z - 0.75)
		if is_finite(hx) and is_finite(hz) and rad_to_deg(atan(maxf(absf(hx), absf(hz)) / 1.5)) > MAX_SLOPE_DEG:
			out["why"] = "steep"
			return out
		var wy := water_y(self, p.x, p.z)
		if is_finite(wy) and wy > t + 0.1:
			out["wet"] = true
			out["why"] = "water %.2f m deep" % (wy - t)
			return out
		if RouteFollowerScript.below_canon_water(p.x, p.z, t):
			out["wet"] = true
			out["why"] = "below the water level canon measured at this site"
			return out
		if _covered(pos):
			out["why"] = "under or inside a collider"
			return out
	if _blocked(pos):
		out["why"] = "a collider fills the standing space"
		return out
	out["ok"] = true
	return out


## Something other than terrain overhead (a roof, a rock, a building): the spot is under or inside geometry.
func _covered(pos: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(pos + Vector3(0, 25.0, 0), pos + Vector3(0, 0.3, 0))
	var excl: Array[RID] = _player_rids()
	for _i in 6:
		q.exclude = excl
		var hit := space.intersect_ray(q)
		if hit.is_empty():
			return false
		if RouteFollowerScript.is_terrain(hit.get("collider") as Object):
			excl.append(hit["rid"] as RID)
			continue
		return true
	return false


## A standing capsule (0.3 m radius, 0.35-1.75 m above the feet) overlaps a non-terrain collider.
func _blocked(pos: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var cap := CapsuleShape3D.new()
	cap.radius = 0.3
	cap.height = 1.4
	var q := PhysicsShapeQueryParameters3D.new()
	q.shape = cap
	q.transform = Transform3D(Basis.IDENTITY, pos + Vector3(0, 1.05, 0))
	q.exclude = _player_rids()
	for hit: Dictionary in space.intersect_shape(q, 8):
		if not RouteFollowerScript.is_terrain(hit.get("collider") as Object):
			return true
	return false


func _player_rids() -> Array[RID]:
	var out: Array[RID] = []
	var p := _player() as CollisionObject3D
	if p != null:
		out.append(p.get_rid())
	return out


## Height of the installed water surface over (x, z) (Terrain/Water8k and any visible Terrain/Water mesh), NAN when dry.
## Triangle meshes are built per water tile on first use and cached for the scene.
static func water_y(n: Node, x: float, z: float) -> float:
	if n == null or not n.is_inside_tree():
		return NAN
	var scene := n.get_tree().current_scene
	if scene == null:
		return NAN
	if _water_scene != scene.get_instance_id():
		_water.clear()
		_water_scene = scene.get_instance_id()
		for path: String in ["Terrain/Water8k", "Terrain/Water"]:
			var w := scene.get_node_or_null(NodePath(path)) as Node3D
			if w == null or not w.is_visible_in_tree():
				continue
			for m: Node in w.find_children("*", "MeshInstance3D", true, false):
				var mi := m as MeshInstance3D
				if mi.mesh == null or not mi.is_visible_in_tree():
					continue
				_water.append({"mesh": mi.mesh, "xf": mi.global_transform, "box": mi.global_transform * mi.get_aabb(), "tm": null})
	var best := NAN
	for wr: Dictionary in _water:
		var box: AABB = wr["box"]
		if x < box.position.x - 0.5 or x > box.end.x + 0.5 or z < box.position.z - 0.5 or z > box.end.z + 0.5:
			continue
		if wr["tm"] == null:
			wr["tm"] = (wr["mesh"] as Mesh).generate_triangle_mesh()
		var tm := wr["tm"] as TriangleMesh
		if tm == null:
			continue
		var xf: Transform3D = wr["xf"]
		var inv := xf.affine_inverse()
		var hit: Dictionary = tm.intersect_segment(inv * Vector3(x, box.end.y + 1.0, z), inv * Vector3(x, box.position.y - 1.0, z))
		if hit.is_empty():
			continue
		var wy := (xf * (hit["position"] as Vector3)).y
		if not is_finite(best) or wy > best:
			best = wy
	return best


# --- reports (tests and tools) ---------------------------------------------------------------------------------------

func npc(id: String) -> Node3D:
	return npcs.get(id)


func object_node(id: String) -> Node3D:
	return objects.get(id)


## Every station of an NPC, settled: [{index, site, anchor, hint, pos, ok, floor, wet, why, moved_m}].
func station_report(id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var row: Dictionary = npc_rows.get(id, {})
	var st: Array = row.get("stations", [])
	for i in st.size():
		station_pos(id, row, i)
		var r: Dictionary = (settled["%s#%d" % [id, i]] as Dictionary).duplicate()
		var s: Dictionary = st[i]
		r["index"] = i
		r["site"] = str(s.get("site", ""))
		r["anchor"] = str(s.get("anchor", ""))
		r["hint"] = _v3(s.get("pos"))
		out.append(r)
	return out


func object_report(id: String) -> Dictionary:
	if not object_rows.has(id):
		return {}
	object_pos(id)
	var r: Dictionary = (settled[id + "#obj"] as Dictionary).duplicate()
	var row: Dictionary = object_rows[id]
	r["site"] = str(row.get("site", ""))
	r["anchor"] = str(row.get("anchor", ""))
	r["hint"] = _v3(row.get("pos"))
	return r
