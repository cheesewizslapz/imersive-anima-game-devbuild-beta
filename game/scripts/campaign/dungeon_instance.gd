extends Node3D
## Dungeon instance (build-1-40 B8, 2026-10-20, PROVISIONAL). One canon dungeon (D13, D01, D02, D03) built from
## res://data/dungeons/canon/<ID>.json as a playable greybox interior, plus the hub module (Hub, below) that puts an
## entrance door at each canon entrance site and runs the instances.
##
## Where: the interiors are an instanced space OUTSIDE the 8 km terrain (BAND_ORIGIN + index * BAND_STEP), entered
## through a door at the canon entrance site (world_anchor.entrance_survey_xyz, snapped to the terrain) behind the
## existing loading screen (Loader.show_screen / hide_screen). PROVISIONAL: canon calls the interiors "local authored
## space; not a claim of carved live terrain". An underground placement was rejected: creatures notice and strike by
## flat (x, z) distance, so wildlife on the surface would attack a player in a room below it.
##
## Build: the layout helpers (load_data, room_rect, socket_world, edge_path, validate, room_at, slot_world) are copied
## from the retired _to_delete/scripts/dungeon/dungeon_runner.gd (the only part of it reused; the CDUNGEON test compiles
## this section). Rooms and passages are rasterised on a 0.5 m grid; walls stand on every walkable/void boundary, so
## each passage meets its room through a 6 m opening (canon entry width) under a lintel; passages slope smoothly from
## floor to floor. One mesh (floor, wall, ceiling and trim surfaces, theme material per dungeon: grotto D13, quarry D01,
## cistern D02 and D03) and one trimesh collider. Slots: entrance (way out), exit (needs the boss clear), objective,
## rest (the three canon checkpoints, reached on foot or with E) and lever (D13's clear-gated shortcut, which opens the
## one-way passage); each is a campaign Interactable (scripts/campaign/interaction.gd, canon 3 m range).
##
## Encounters: Drops.encounters().spawn_room(dungeon, room, centre) spawns a room's individuals (<room>#n, <room>#BOSS)
## when the player comes near the room; the instance moves each one onto its slot and gives it this interior's ground
## (DungeonHab). Slots with "wave" > 1 wait hidden until the earlier wave is resolved. Loot, kill XP and the "kill" and
## "survive" quest events stay with the director. The boss gets a BossPhases driver: phases from data.boss[id].phases
## (thresholds = each phase's "to"), its attack moves rotated so a heavy move never repeats without another action, rush
## moves (reach > 6 m) lunge along the facing, adds (phase "adds") and reinforcements (a move's "reinforcements") spawned
## through the director, and an authored end ("ends_at" + "end": "surrender") that resolves the boss as surrendered.
##
## Progress lives in the Campaign state section "dungeons" (one dictionary per dungeon: visited, cleared_rooms,
## checkpoint, levers, objectives, cleared, clears, first_clear_id), written only through Campaign.submit. Checkpoints,
## levers and the clear write the critical save. The first clear is paid once under the receipt
## character:run:dungeon_clear:<ID> (no class XP or items of its own: the boss loot roll is the director's).
## QuestRunner.notify("dungeon", {dungeon, room, site}) on the first visit of each room, and with target <ID>_CLEAR when
## cleared; notify("dungeon"/"interact", {target: slot}) when an objective slot is used.
##
## Use (the hub module, one line in hub_main._ready):  preload("res://scripts/campaign/dungeon_instance.gd").mount(self)
##   Hub.enter(id) / Hub.leave()            enter a dungeon through its door / back out to the surface
##   instance.start(resume) / leave_to_surface()   the same on one instance (resume: the player already stands inside,
##                                          e.g. a save made inside a dungeon was loaded; the hub notices this itself)
##   instance.checkpoint_world()            where a defeated player comes back (for the grave service, B7)
## Grave glue (build-1-40 C0): start() enters the GraveService instance (this node's transform is the runner frame),
## each room entered becomes its active room, an inner checkpoint rested at secures that memorial, leaving (or
## freeing the interior) leaves the instance, and GraveService.room_reset respawns the reset room's unresolved
## individuals through EncounterDirector.spawn_room (via _spawn_room).

signal started(id: String)
signal exited(id: String)
signal room_entered(room_id: String)
signal room_cleared(room_id: String)
signal checkpoint_reached(checkpoint_id: String)
signal boss_phase_changed(phase: int)
signal boss_defeated(first_clear: bool, outcome: String)
signal lever_pulled(slot_id: String)

const Interaction := preload("res://scripts/campaign/interaction.gd")
const GraveServiceScript := preload("res://scripts/campaign/grave_service.gd")
const SELF_PATH := "res://scripts/campaign/dungeon_instance.gd"
const SCENE_PATH := "res://scenes/campaign/dungeon_instance.tscn"
const DATA_DIR := "res://data/dungeons/canon/"
const IDS: Array[String] = ["D13", "D01", "D02", "D03"]
const SECTION := "dungeons"
const HUB_NAME := "CampaignDungeons"
## PROVISIONAL: the instanced space, outside the 8 km terrain (x and z within +-4096 m), one band per dungeon.
const BAND_ORIGIN := Vector3(6400.0, 200.0, -1500.0)
const BAND_STEP := Vector3(0.0, 0.0, 1000.0)
## A player inside this box around a band origin (local metres) belongs to that dungeon (a save loaded inside it).
const BAND_BOX := AABB(Vector3(-80.0, -120.0, -160.0), Vector3(420.0, 260.0, 320.0))
const CELL := 0.5
const OPEN_W := 6.0          ## canon entry_width_m (each edge may say width_m)
const OPEN_H := 6.0          ## PROVISIONAL passage and opening height
const WALL_T := 0.6
const FLOOR_T := 1.0
const EDGE_BASE := 1000      ## grid code of a passage cell: EDGE_BASE + edge index (rooms: room index + 1)
const CORRIDOR_RUN_CELLS := 32
const PASSAGE_SMOOTH := 60     ## relaxation passes over the passage floor heights
const SPAWN_NEAR_M := 6.0    ## a room's encounters spawn when the player is this close to its outline
const REST_M := 4.0          ## a checkpoint is reached on foot within this distance
const USE_Y := 1.0
const PROGRESS_KEYS: Array[String] = ["visited", "cleared_rooms", "levers", "objectives"]
## PROVISIONAL looks (logged): the canon names the quarry, the cisterns and the grotto, not their materials.
const THEMES := {
	"grotto": {"floor": Color(0.30, 0.24, 0.17), "wall": Color(0.36, 0.31, 0.21), "ceil": Color(0.22, 0.18, 0.13),
		"trim": Color(0.36, 0.47, 0.22), "rough": 0.95, "noise": 0.18},
	"quarry": {"floor": Color(0.66, 0.58, 0.45), "wall": Color(0.72, 0.62, 0.46), "ceil": Color(0.50, 0.44, 0.35),
		"trim": Color(0.46, 0.31, 0.18), "rough": 0.9, "noise": 0.12},
	"cistern": {"floor": Color(0.27, 0.32, 0.35), "wall": Color(0.40, 0.45, 0.48), "ceil": Color(0.25, 0.29, 0.32),
		"trim": Color(0.48, 0.40, 0.24), "rough": 0.4, "noise": 0.25},
}
const DUNGEON_THEME := {"D13": "grotto", "D01": "quarry", "D02": "cistern", "D03": "cistern"}

@export var dungeon_id: String = "D13"
## Tests: false keeps the loading screen away (the instance then starts and leaves at once).
var use_loader: bool = true
## Tests (or a scene whose player is not in the "player" group) set the player here.
var player_override: Node3D = null

# --- layout state (names used by the copied layout helpers below) ---
var data_path: String = ""
var data: Dictionary = {}
var rooms: Dictionary = {}            ## id -> room Dictionary (from the data)
var edges: Dictionary = {}            ## id -> edge Dictionary
var _lowest_y: float = 0.0
var run_seed: int = 1

var built: bool = false
var active: bool = false
var busy: bool = false
var current_room: String = ""
var progress: Dictionary = {}
var notified: Array = []              ## [[event_type, data]] sent to QuestRunner (tests)
var boss_node: Node3D = null
var boss_driver: Node = null
var last_error: String = ""
var walls_built: int = 0              ## wall and lintel boxes (tests, report)

var _gx0: float = 0.0
var _gz0: float = 0.0
var _nx: int = 0
var _nz: int = 0
var _kind: PackedInt32Array = PackedInt32Array()
var _cy: PackedFloat32Array = PackedFloat32Array()
var _room_list: Array[String] = []
var _edge_list: Array[String] = []
var _edge_pts: Dictionary = {}        ## edge id -> PackedVector3Array (local)
var _doors: Dictionary = {}           ## edge id -> Array of StaticBody3D blockers
var _uses: Dictionary = {}            ## slot id -> Interactable
var _lamps: Array[OmniLight3D] = []
var _lamp_t: float = 0.0
var _spawned: Dictionary = {}         ## room id -> true (spawned this visit)
var _held: Dictionary = {}            ## individual id -> wave (hidden until the earlier wave resolves)
var _slot_of: Dictionary = {}         ## individual id -> {room, slot, optional, wave}
var _adds: Array[String] = []
var _add_serial: int = 0
var _hab: DungeonHab = null
var _enc_rooms: Dictionary = {}       ## room id -> its row of dungeon_encounters.json
var _faces: PackedVector3Array = PackedVector3Array()   ## collision triangles while building
var _windows: Dictionary = {}         ## room grid code -> [{x_line: bool, line, lo, hi}]: its 6 m openings
var _mats: Dictionary = {}
var _connected: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var camp := _camp()
	if camp:
		camp.call("register_state_section", SECTION, {})


# --- data and layout (pure, no scene needed) -------------------------------------------------------------------------------

func load_data() -> bool:
	if not FileAccess.file_exists(data_path):
		push_warning("DungeonInstance: no data file " + data_path)
		return false
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_path))
	if not (v is Dictionary):
		push_warning("DungeonInstance: data file is not a JSON object")
		return false
	data = v
	rooms.clear()
	edges.clear()
	for r: Dictionary in data.get("rooms", []):
		rooms[str(r["id"])] = r
	for e: Dictionary in data.get("edges", []):
		edges[str(e["id"])] = e
	_lowest_y = 0.0
	for id: String in rooms:
		_lowest_y = minf(_lowest_y, float(rooms[id].get("y", 0.0)))
	return not rooms.is_empty()


func room_origin(room_id: String) -> Vector3:
	var r: Dictionary = rooms[room_id]
	var c: Array = r["c"]
	return Vector3(float(c[0]), float(r.get("y", 0.0)), float(c[1]))


## x0, z0, x1, z1 of the room's outline.
func room_rect(room_id: String) -> Rect2:
	var r: Dictionary = rooms[room_id]
	var c: Array = r["c"]
	var s: Array = r["s"]
	return Rect2(float(c[0]) - float(s[0]) * 0.5, float(c[1]) - float(s[1]) * 0.5, float(s[0]), float(s[1]))


## Local position and outward direction of a socket ("room.SOCKET").
func socket_world(ref: String) -> Dictionary:
	var parts := ref.split(".")
	if parts.size() != 2 or not rooms.has(parts[0]):
		return {}
	var r: Dictionary = rooms[parts[0]]
	for s: Dictionary in r.get("sockets", []):
		if str(s["id"]) != parts[1]:
			continue
		var rc := room_rect(parts[0])
		var cc := rc.get_center()
		var off := float(s.get("off", 0.0))
		var y := float(r.get("y", 0.0)) + float(s.get("y", 0.0))
		match str(s["side"]):
			"E":
				return {"pos": Vector3(rc.end.x, y, cc.y + off), "out": Vector3(1, 0, 0), "side": "E", "room": parts[0]}
			"W":
				return {"pos": Vector3(rc.position.x, y, cc.y + off), "out": Vector3(-1, 0, 0), "side": "W", "room": parts[0]}
			"N":
				return {"pos": Vector3(cc.x + off, y, rc.position.y), "out": Vector3(0, 0, -1), "side": "N", "room": parts[0]}
			"S":
				return {"pos": Vector3(cc.x + off, y, rc.end.y), "out": Vector3(0, 0, 1), "side": "S", "room": parts[0]}
	return {}


## The centre line of an edge's passage, with y rising evenly along its length from one socket's floor to the other's.
func edge_path(edge_id: String) -> PackedVector3Array:
	var e: Dictionary = edges[edge_id]
	var sa := socket_world(str(e["a"]))
	var sb := socket_world(str(e["b"]))
	var out := PackedVector3Array()
	if sa.is_empty() or sb.is_empty():
		return out
	var pa: Vector3 = sa["pos"]
	var pb: Vector3 = sb["pos"]
	var pts: Array[Vector3] = []
	if e.has("path"):
		for p: Array in e["path"]:
			pts.append(Vector3(float(p[0]), 0.0, float(p[1])))
		pts[0] = Vector3(pa.x, 0.0, pa.z) if pts[0].distance_to(Vector3(pa.x, 0, pa.z)) < 0.01 else pts[0]
	else:
		var out_a: Vector3 = sa["out"]
		var on_x := absf(out_a.x) > 0.5
		var aligned := absf(pa.z - pb.z) < 0.01 if on_x else absf(pa.x - pb.x) < 0.01
		pts.append(Vector3(pa.x, 0.0, pa.z))
		if not aligned:
			if on_x:
				var mx := (pa.x + pb.x) * 0.5
				pts.append(Vector3(mx, 0.0, pa.z))
				pts.append(Vector3(mx, 0.0, pb.z))
			else:
				var mz := (pa.z + pb.z) * 0.5
				pts.append(Vector3(pa.x, 0.0, mz))
				pts.append(Vector3(pb.x, 0.0, mz))
		pts.append(Vector3(pb.x, 0.0, pb.z))
	var total := 0.0
	for i: int in range(1, pts.size()):
		total += pts[i].distance_to(pts[i - 1])
	var run := 0.0
	for i: int in pts.size():
		if i > 0:
			run += pts[i].distance_to(pts[i - 1])
		var f := run / maxf(total, 0.001)
		out.append(Vector3(pts[i].x, lerpf(pa.y, pb.y, f), pts[i].z))
	return out


## Problems in the data, as readable lines. Empty = fine.
func validate() -> PackedStringArray:
	var bad := PackedStringArray()
	if rooms.is_empty():
		bad.append("no rooms")
		return bad
	if not rooms.has(str(data.get("start_room", ""))):
		bad.append("start_room missing")
	if not rooms.has(str(data.get("boss_room", ""))):
		bad.append("boss_room missing")
	for id: String in edges:
		var e: Dictionary = edges[id]
		for k: String in ["a", "b"]:
			if socket_world(str(e[k])).is_empty():
				bad.append("edge %s: socket %s not found" % [id, str(e[k])])
		if str(e.get("kind", "")) == "locked" and not (data.get("keys", {}) as Dictionary).has(str(e.get("key", ""))):
			bad.append("edge %s: unknown key" % id)
		var p := edge_path(id)
		if p.size() < 2:
			bad.append("edge %s: no path" % id)
		else:
			for i: int in range(1, p.size()):
				var d := p[i] - p[i - 1]
				if absf(d.x) > 0.01 and absf(d.z) > 0.01:
					bad.append("edge %s: segment %d is not axis-aligned" % [id, i])
	var cr: Dictionary = data.get("creatures", {})
	for id: String in rooms:
		for s: Dictionary in rooms[id].get("slots", []):
			if str(s.get("type", "")) == "creature" and not cr.has(str(s.get("kind", ""))):
				bad.append("slot %s: unknown creature %s" % [str(s["id"]), str(s.get("kind", ""))])
			if str(s.get("type", "")) == "boss" and not (data.get("boss", {}) as Dictionary).has(str(s.get("boss", ""))):
				bad.append("slot %s: unknown boss" % str(s["id"]))
	return bad


## Which room (id) a local position is in, "" when in a passage or outside. y is checked loosely.
func room_at(p: Vector3) -> String:
	for id: String in rooms:
		var rc := room_rect(id)
		var r: Dictionary = rooms[id]
		var y0 := float(r.get("y", 0.0))
		if rc.has_point(Vector2(p.x, p.z)) and p.y > y0 - 12.0 and p.y < y0 + float(r.get("h", 5.0)) + 1.0:
			return id
	return ""


func _rng_for(key: String) -> RandomNumberGenerator:
	var g := RandomNumberGenerator.new()
	g.seed = hash("%d:%s" % [run_seed, key])
	return g


func slot_world(room_id: String, slot: Dictionary) -> Vector3:
	var o := room_origin(room_id)
	var at: Array = slot.get("at", [0, 0])
	return Vector3(o.x + float(at[0]), o.y + float(slot.get("y", 0.0)), o.z + float(at[1]))


# --- statics ---------------------------------------------------------------------------------------------------------

static func band_origin(id: String) -> Vector3:
	return BAND_ORIGIN + BAND_STEP * float(maxi(IDS.find(id), 0))


static func data_file(id: String) -> String:
	return DATA_DIR + id + ".json"


## Adds the dungeon hub module (entrance doors and the running instance) to `host` once; returns it.
static func mount(host: Node) -> Node3D:
	var have := host.get_node_or_null(NodePath(HUB_NAME)) as Node3D
	if have:
		return have
	var h := Hub.new()
	h.name = HUB_NAME
	host.add_child(h)
	return h


## The dungeon id whose instanced space holds `world_pos` ("" for none).
static func band_of(world_pos: Vector3) -> String:
	for id: String in IDS:
		if BAND_BOX.has_point(world_pos - band_origin(id)):
			return id
	return ""


# --- build -----------------------------------------------------------------------------------------------------------

## Reads the dungeon file and builds the interior (geometry, collision, doors, slots, lamps). Idempotent.
func build() -> bool:
	if built:
		return true
	data_path = data_file(dungeon_id)
	if not load_data():
		last_error = "no dungeon data for " + dungeon_id
		return false
	var bad := validate()
	if not bad.is_empty():
		last_error = "%s: %s" % [dungeon_id, ", ".join(bad)]
		push_warning("DungeonInstance: " + last_error)
	name = "Dungeon_" + dungeon_id
	_room_list.clear()
	for rid: String in rooms:
		_room_list.append(rid)
	_edge_list.clear()
	_edge_pts.clear()
	for eid: String in edges:
		_edge_list.append(eid)
		_edge_pts[eid] = edge_path(eid)
	_hab = DungeonHab.new()
	_hab.inst = self
	_make_materials()
	_rasterize()
	_smooth_passages()
	_build_geometry()
	_build_doors()
	_build_slots()
	_build_lamps()
	built = true
	return true


func _theme() -> Dictionary:
	return THEMES.get(str(DUNGEON_THEME.get(dungeon_id, "grotto")), THEMES["grotto"])


func _make_materials() -> void:
	var th := _theme()
	for part: String in ["floor", "wall", "ceil", "trim"]:
		var m := StandardMaterial3D.new()
		m.albedo_color = th[part]
		m.roughness = float(th["rough"]) if part != "trim" else 0.7
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if part != "trim":
			var nt := NoiseTexture2D.new()
			var fn := FastNoiseLite.new()
			fn.noise_type = FastNoiseLite.TYPE_CELLULAR if part == "wall" else FastNoiseLite.TYPE_SIMPLEX_SMOOTH
			fn.frequency = 0.03
			nt.noise = fn
			nt.seamless = true
			nt.width = 256
			nt.height = 256
			var g := Gradient.new()
			var lo := 1.0 - float(th["noise"]) * 2.0
			g.set_color(0, Color(lo, lo, lo))
			g.set_color(1, Color(1, 1, 1))
			nt.color_ramp = g
			m.albedo_texture = nt
			m.uv1_triplanar = true
			m.uv1_world_triplanar = true
			m.uv1_scale = Vector3(0.12, 0.12, 0.12)
		_mats[part] = m


## The 0.5 m grid: 0 = void, room index + 1, EDGE_BASE + edge index; and the floor height at each cell centre.
func _rasterize() -> void:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for rid: String in _room_list:
		var r := room_rect(rid)
		lo = lo.min(r.position)
		hi = hi.max(r.end)
	for eid: String in _edge_list:
		for p: Vector3 in (_edge_pts[eid] as PackedVector3Array):
			lo = lo.min(Vector2(p.x, p.z) - Vector2(OPEN_W, OPEN_W))
			hi = hi.max(Vector2(p.x, p.z) + Vector2(OPEN_W, OPEN_W))
	_gx0 = floorf(lo.x) - 2.0
	_gz0 = floorf(lo.y) - 2.0
	_nx = int(ceilf((hi.x + 2.0 - _gx0) / CELL))
	_nz = int(ceilf((hi.y + 2.0 - _gz0) / CELL))
	_kind = PackedInt32Array()
	_kind.resize(_nx * _nz)
	_kind.fill(0)
	_cy = PackedFloat32Array()
	_cy.resize(_nx * _nz)
	_cy.fill(0.0)
	for ri: int in _room_list.size():
		var r := room_rect(_room_list[ri])
		var y := float((rooms[_room_list[ri]] as Dictionary).get("y", 0.0))
		_fill(r, ri + 1, y, -1)
	for ei: int in _edge_list.size():
		var pts: PackedVector3Array = _edge_pts[_edge_list[ei]]
		var hw := float((edges[_edge_list[ei]] as Dictionary).get("width_m", OPEN_W)) * 0.5
		for k: int in range(1, pts.size()):
			var a := pts[k - 1]
			var b := pts[k]
			var r := Rect2(minf(a.x, b.x) - hw, minf(a.z, b.z) - hw, absf(a.x - b.x) + hw * 2.0, absf(a.z - b.z) + hw * 2.0)
			_fill(r, EDGE_BASE + ei, 0.0, ei)
	# each socket is a 6 m window in its room's wall; elsewhere a passage beside a room stays walled off from it
	_windows.clear()
	for eid: String in _edge_list:
		var e: Dictionary = edges[eid]
		var w := float(e.get("width_m", OPEN_W))
		for k: String in ["a", "b"]:
			var sw := socket_world(str(e[k]))
			if sw.is_empty():
				continue
			var code := _room_list.find(str(sw["room"])) + 1
			var pos: Vector3 = sw["pos"]
			var x_line := str(sw["side"]) == "E" or str(sw["side"]) == "W"
			var along := pos.z if x_line else pos.x
			var list: Array = _windows.get(code, [])
			list.append({"x_line": x_line, "line": pos.x if x_line else pos.z, "lo": along - w * 0.5, "hi": along + w * 0.5})
			_windows[code] = list


func _fill(r: Rect2, code: int, y: float, edge_index: int) -> void:
	var i0 := maxi(int(floorf((r.position.x - _gx0) / CELL)), 0)
	var i1 := mini(int(ceilf((r.end.x - _gx0) / CELL)), _nx - 1)
	var j0 := maxi(int(floorf((r.position.y - _gz0) / CELL)), 0)
	var j1 := mini(int(ceilf((r.end.y - _gz0) / CELL)), _nz - 1)
	for j: int in range(j0, j1 + 1):
		var cz := _gz0 + (float(j) + 0.5) * CELL
		if cz <= r.position.y or cz >= r.end.y:
			continue
		for i: int in range(i0, i1 + 1):
			var cx := _gx0 + (float(i) + 0.5) * CELL
			if cx <= r.position.x or cx >= r.end.x:
				continue
			var idx := j * _nx + i
			if _kind[idx] != 0:
				continue
			_kind[idx] = code
			_cy[idx] = y if edge_index < 0 else _path_y(_edge_pts[_edge_list[edge_index]], cx, cz)


## Floor height of a passage at (x, z): the height of the nearest point of its centre line.
func _path_y(pts: PackedVector3Array, x: float, z: float) -> float:
	var best := INF
	var y := pts[0].y if not pts.is_empty() else 0.0
	var q := Vector2(x, z)
	for k: int in range(1, pts.size()):
		var a := Vector2(pts[k - 1].x, pts[k - 1].z)
		var b := Vector2(pts[k].x, pts[k].z)
		var ab := b - a
		var t := 0.0 if ab.length_squared() < 0.0001 else clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var d := q.distance_squared_to(a + ab * t)
		if d < best - 0.0001:
			best = d
			y = lerpf(pts[k - 1].y, pts[k].y, t)
	return y


## Passage floors: the centre-line height of each cell's nearest point leaves ridges across a wide passage where it
## jogs (two legs of different heights side by side), so the heights are relaxed: each passage cell moves to the mean
## of its walkable neighbours, room cells stay fixed (the floors the passage must meet). PASSAGE_SMOOTH passes.
func _smooth_passages() -> void:
	var cells: Array[Vector2i] = []
	for j: int in _nz:
		for i: int in _nx:
			if _kind[j * _nx + i] >= EDGE_BASE:
				cells.append(Vector2i(i, j))
	for _pass: int in PASSAGE_SMOOTH:
		var nxt := _cy.duplicate()
		for cell: Vector2i in cells:
			var i := cell.x
			var j := cell.y
			var idx := j * _nx + i
			var sum := 0.0
			var n := 0
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				if _linked(i, j, d):
					sum += _cy[(j + d.y) * _nx + i + d.x]
					n += 1
			if n > 0:
				nxt[idx] = sum / float(n)
		_cy = nxt


## Height of the grid corner (vi, vj): a touching room's floor, else the mean of the touching passage cells.
func _vertex_y(vi: int, vj: int) -> float:
	var sum := 0.0
	var n := 0
	for c: Vector2i in [Vector2i(vi - 1, vj - 1), Vector2i(vi, vj - 1), Vector2i(vi - 1, vj), Vector2i(vi, vj)]:
		var code := _code(c.x, c.y)
		if code == 0:
			continue
		if code < EDGE_BASE:
			if _in_window(code, _gx0 + float(vi) * CELL, _gz0 + float(vj) * CELL):
				return _cy[c.y * _nx + c.x]
			continue
		sum += _cy[c.y * _nx + c.x]
		n += 1
	return sum / float(n) if n > 0 else 0.0


## True when (px, pz) lies on one of room `code`'s socket windows.
func _in_window(code: int, px: float, pz: float) -> bool:
	for wv: Variant in _windows.get(code, []):
		var w: Dictionary = wv
		var on := px if bool(w["x_line"]) else pz
		var along := pz if bool(w["x_line"]) else px
		if absf(on - float(w["line"])) < 0.01 and along >= float(w["lo"]) - 0.01 and along <= float(w["hi"]) + 0.01:
			return true
	return false


## Can one walk from cell (i, j) to its neighbour in direction d? Passage to passage, inside one room, or room to
## passage through one of the room's socket windows.
func _linked(i: int, j: int, d: Vector2i) -> bool:
	var c := _code(i, j)
	var nb := _code(i + d.x, j + d.y)
	if c == 0 or nb == 0:
		return false
	if c >= EDGE_BASE and nb >= EDGE_BASE:
		return true
	if c < EDGE_BASE and nb < EDGE_BASE:
		return c == nb
	var bx := _gx0 + (float(i + (1 if d.x > 0 else 0)) if d.x != 0 else float(i) + 0.5) * CELL
	var bz := _gz0 + (float(j + (1 if d.y > 0 else 0)) if d.y != 0 else float(j) + 0.5) * CELL
	return _in_window(c if c < EDGE_BASE else nb, bx, bz)


func _code(i: int, j: int) -> int:
	if i < 0 or j < 0 or i >= _nx or j >= _nz:
		return 0
	return _kind[j * _nx + i]


## Local floor height and walkability (the creature habitat, the tests).
func floor_y_local(x: float, z: float) -> float:
	var fx := (x - _gx0) / CELL
	var fz := (z - _gz0) / CELL
	var i := int(floorf(fx))
	var j := int(floorf(fz))
	var code := _code(i, j)
	if code == 0:
		var rid := room_at(Vector3(x, _lowest_y, z))
		return float((rooms[rid] as Dictionary).get("y", 0.0)) if rid != "" else _lowest_y
	if code < EDGE_BASE:
		return _cy[j * _nx + i]
	# a passage: the floor mesh's own corner heights, blended across the cell
	var u := fx - float(i)
	var v := fz - float(j)
	var top := lerpf(_vertex_y(i, j), _vertex_y(i + 1, j), u)
	var bottom := lerpf(_vertex_y(i, j + 1), _vertex_y(i + 1, j + 1), u)
	return lerpf(top, bottom, v)


## The passage (edge id) at a local position; "" in a room or outside.
func passage_at_local(x: float, z: float) -> String:
	var code := _code(int(floorf((x - _gx0) / CELL)), int(floorf((z - _gz0) / CELL)))
	return _edge_list[code - EDGE_BASE] if code >= EDGE_BASE else ""


func walkable_local(x: float, z: float) -> bool:
	return _code(int(floorf((x - _gx0) / CELL)), int(floorf((z - _gz0) / CELL))) != 0


func floor_y_world(x: float, z: float) -> float:
	var o := global_position
	return o.y + floor_y_local(x - o.x, z - o.z)


func walkable_world(x: float, z: float) -> bool:
	var o := global_position
	return walkable_local(x - o.x, z - o.z)


func _build_geometry() -> void:
	var sts: Dictionary = {}
	for part: String in ["floor", "wall", "ceil", "trim"]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		sts[part] = st
	_faces = PackedVector3Array()
	# rooms: floor slab and ceiling slab
	for rid: String in _room_list:
		var r := room_rect(rid)
		var rd: Dictionary = rooms[rid]
		var y := float(rd.get("y", 0.0))
		var h := float(rd.get("h", 9.0))
		var c := r.get_center()
		_box(sts["floor"], Vector3(c.x, y - FLOOR_T * 0.5, c.y), Vector3(r.size.x, FLOOR_T, r.size.y), true)
		_box(sts["ceil"], Vector3(c.x, y + h + 0.5, c.y), Vector3(r.size.x + WALL_T * 2.0, 1.0, r.size.y + WALL_T * 2.0), false)
	# passages: a smooth floor and a ceiling OPEN_H above it, cell by cell
	for j: int in _nz:
		for i: int in _nx:
			var code := _kind[j * _nx + i]
			if code < EDGE_BASE:
				continue
			var x0 := _gx0 + float(i) * CELL
			var z0 := _gz0 + float(j) * CELL
			var c00 := Vector3(x0, _vertex_y(i, j), z0)
			var c10 := Vector3(x0 + CELL, _vertex_y(i + 1, j), z0)
			var c11 := Vector3(x0 + CELL, _vertex_y(i + 1, j + 1), z0 + CELL)
			var c01 := Vector3(x0, _vertex_y(i, j + 1), z0 + CELL)
			_quad(sts["floor"], c00, c10, c11, c01, Vector3.UP, true)
			var up := Vector3(0.0, OPEN_H, 0.0)
			_quad(sts["ceil"], c00 + up, c10 + up, c11 + up, c01 + up, Vector3.DOWN, false)
	# walls and lintels on every boundary
	walls_built = 0
	for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
		_walls_for(d, sts["wall"])
	var mesh := ArrayMesh.new()
	for part: String in ["floor", "wall", "ceil"]:
		var st: SurfaceTool = sts[part]
		st.set_material(_mats[part])
		st.commit(mesh)
	var mi := MeshInstance3D.new()
	mi.name = "Interior"
	mi.mesh = mesh
	add_child(mi)
	var body := StaticBody3D.new()
	body.name = "Collision"
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(_faces)
	var cs := CollisionShape3D.new()
	cs.shape = shape
	body.add_child(cs)
	add_child(body)


## One sweep of boundaries facing direction d: merged runs of wall (walkable/void) or lintel (room/passage) boxes.
func _walls_for(d: Vector2i, st: SurfaceTool) -> void:
	var along_z := d.x != 0
	var outer_n := _nx if along_z else _nz
	var inner_n := _nz if along_z else _nx
	for o: int in outer_n:
		var run: Dictionary = {}
		for n: int in inner_n + 1:
			var piece: Dictionary = {} if n == inner_n else _piece(o if along_z else n, n if along_z else o, d)
			if not run.is_empty():
				var same := not piece.is_empty() and str(piece["key"]) == str(run["key"])
				if same and str(run["key"]) == "C" and n - int(run["start"]) >= CORRIDOR_RUN_CELLS:
					same = false
				if not same:
					_flush_run(run, n, o, d, st)
					run = {}
				else:
					run["y0"] = minf(float(run["y0"]), float(piece["y0"]))
					run["y1"] = maxf(float(run["y1"]), float(piece["y1"]))
					continue
			if not piece.is_empty():
				run = piece.duplicate()
				run["start"] = n


## What stands on the boundary of cell (i, j) facing d: {} nothing, a wall (key R<room> or C) or a lintel (L<room>).
func _piece(i: int, j: int, d: Vector2i) -> Dictionary:
	var c := _code(i, j)
	if c == 0:
		return {}
	var nb := _code(i + d.x, j + d.y)
	var y := _cy[j * _nx + i]
	var linked := _linked(i, j, d)
	if nb == 0 or (not linked and c < EDGE_BASE):
		if c < EDGE_BASE:
			var rd: Dictionary = rooms[_room_list[c - 1]]
			return {"key": "R%d" % c, "y0": y - FLOOR_T, "y1": y + float(rd.get("h", 9.0)), "lintel": false}
		return {"key": "C", "y0": y - FLOOR_T, "y1": y + OPEN_H + 0.3, "lintel": false}
	if not linked:
		return {}   # a passage beside a room: the room's own wall stands there
	if c < EDGE_BASE and nb >= EDGE_BASE:
		var rd2: Dictionary = rooms[_room_list[c - 1]]
		return {"key": "L%d" % c, "y0": y + OPEN_H, "y1": y + float(rd2.get("h", 9.0)), "lintel": true}
	return {}


func _flush_run(run: Dictionary, end_n: int, o: int, d: Vector2i, st: SurfaceTool) -> void:
	var along_z := d.x != 0
	var s0 := int(run["start"])
	var a0 := float(s0) * CELL
	var a1 := float(end_n) * CELL
	var lintel := bool(run["lintel"])
	if not lintel:
		# close a convex corner: the cell past each end on this side is void
		var before := _code(o, s0 - 1) if along_z else _code(s0 - 1, o)
		var after := _code(o, end_n) if along_z else _code(end_n, o)
		if before == 0:
			a0 -= WALL_T
		if after == 0:
			a1 += WALL_T
	var y0 := float(run["y0"])
	var y1 := float(run["y1"])
	var centre := Vector3.ZERO
	var size := Vector3.ZERO
	if along_z:
		var line := _gx0 + float(o + (1 if d.x > 0 else 0)) * CELL
		centre = Vector3(line + float(d.x) * WALL_T * 0.5, (y0 + y1) * 0.5, _gz0 + (a0 + a1) * 0.5)
		size = Vector3(WALL_T, y1 - y0, a1 - a0)
	else:
		var line2 := _gz0 + float(o + (1 if d.y > 0 else 0)) * CELL
		centre = Vector3(_gx0 + (a0 + a1) * 0.5, (y0 + y1) * 0.5, line2 + float(d.y) * WALL_T * 0.5)
		size = Vector3(a1 - a0, y1 - y0, WALL_T)
	_box(st, centre, size, true)
	walls_built += 1


func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, collide: bool) -> void:
	var p1 := b
	var p2 := c
	if (b - a).cross(c - a).dot(n) > 0.0:   # Godot draws clockwise faces as the front
		p1 = c
		p2 = b
	for v: Vector3 in [a, p1, p2]:
		st.set_normal(n)
		st.add_vertex(v)
		if collide:
			_faces.append(v)


func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, side: Vector3, collide: bool) -> void:
	var n := (b - a).cross(c - a).normalized()
	if n.dot(side) < 0.0:
		n = -n
	_tri(st, a, b, c, n, collide)
	_tri(st, a, c, d, n, collide)


func _box(st: SurfaceTool, centre: Vector3, size: Vector3, collide: bool) -> void:
	var h := size * 0.5
	var p: Array[Vector3] = [centre + Vector3(-h.x, -h.y, -h.z), centre + Vector3(h.x, -h.y, -h.z), centre + Vector3(h.x, h.y, -h.z),
		centre + Vector3(-h.x, h.y, -h.z), centre + Vector3(-h.x, -h.y, h.z), centre + Vector3(h.x, -h.y, h.z),
		centre + Vector3(h.x, h.y, h.z), centre + Vector3(-h.x, h.y, h.z)]
	_quad(st, p[0], p[1], p[2], p[3], Vector3.FORWARD, collide)
	_quad(st, p[5], p[4], p[7], p[6], Vector3.BACK, collide)
	_quad(st, p[4], p[0], p[3], p[7], Vector3.LEFT, collide)
	_quad(st, p[1], p[5], p[6], p[2], Vector3.RIGHT, collide)
	_quad(st, p[3], p[2], p[6], p[7], Vector3.UP, collide)
	_quad(st, p[4], p[5], p[1], p[0], Vector3.DOWN, collide)


## A small solid box with its own mesh (markers, door slabs).
func _block(parent: Node3D, at: Vector3, size: Vector3, mat: Material, solid: bool) -> Node3D:
	var holder: Node3D = null
	if solid:
		holder = StaticBody3D.new()
	else:
		holder = Node3D.new()
	holder.position = at
	parent.add_child(holder)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = mat
	mi.mesh = bm
	holder.add_child(mi)
	if solid:
		var sb := holder as StaticBody3D
		sb.collision_layer = 1
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = size
		cs.shape = bs
		sb.add_child(cs)
	return holder


func _label(parent: Node3D, at: Vector3, text: String, colour: Color = Color(1.0, 0.92, 0.7)) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.position = at
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 40
	l.pixel_size = 0.005
	l.outline_size = 8
	l.modulate = colour
	l.visibility_range_end = 30.0
	l.width = 900.0
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


## Blockers at both ends of every clear-gated (one-way) passage; a pulled lever turns them off.
func _build_doors() -> void:
	_doors.clear()
	for eid: String in _edge_list:
		var e: Dictionary = edges[eid]
		if not bool(e.get("requires_clear", false)):
			if bool(e.get("boss_door", false)):
				var sb := socket_world(str(e["b"]))
				if not sb.is_empty():
					var pb: Vector3 = sb["pos"]
					_label(self, pb + Vector3(0.0, OPEN_H + 0.6, 0.0) + (sb["out"] as Vector3) * 0.8,
						"Boss chamber ahead: the way back stays open; last checkpoint is the pre-boss rest.", Color(1.0, 0.75, 0.55))
			continue
		var list: Array = []
		for k: String in ["a", "b"]:
			var s := socket_world(str(e[k]))
			if s.is_empty():
				continue
			var p: Vector3 = s["pos"]
			var out: Vector3 = s["out"]
			var w := float(e.get("width_m", OPEN_W))
			var size := Vector3(WALL_T, OPEN_H, w) if absf(out.x) > 0.5 else Vector3(w, OPEN_H, WALL_T)
			var door := _block(self, p + out * (WALL_T * 0.5 + 0.05) + Vector3(0.0, OPEN_H * 0.5, 0.0), size, _mats["trim"], true)
			door.name = "Door_%s_%s" % [eid, k]
			if str(e.get("hint_near", "")) != "":
				_label(door, Vector3(0.0, 0.5, 0.0) - out * 0.6, str(e["hint_near"]), Color(0.9, 0.85, 0.7))
			list.append(door)
		_doors[eid] = list


func _build_slots() -> void:
	_uses.clear()
	for rid: String in _room_list:
		for sv: Variant in (rooms[rid] as Dictionary).get("slots", []):
			var s: Dictionary = sv
			var typ := str(s.get("type", ""))
			if not ["entrance", "exit", "rest", "objective", "lever"].has(typ):
				continue
			var at := slot_world(rid, s)
			var at_floor := Vector3(at.x, floor_y_local(at.x, at.z), at.z)
			var marker := _block(self, at_floor + Vector3(0.0, 0.7, 0.0), Vector3(0.5, 1.4, 0.5), _mats["trim"], false)
			marker.name = "Slot_" + str(s["id"])
			var text := ""
			var shown := ""
			match typ:
				"entrance":
					shown = "Way out"
					text = "Way out to the surface"
				"exit":
					shown = "Exit"
					text = "Exit: " + str(s.get("text", ""))
				"rest":
					shown = "Rest (%s)" % str(s.get("checkpoint", ""))
					text = "Checkpoint: " + str(s.get("checkpoint", ""))
				"objective":
					shown = "Objective"
					text = str(s.get("landmark", s.get("text", "")))
				"lever":
					shown = "Shortcut lever"
					text = str(s.get("text", "Lever"))
			_label(marker, Vector3(0.0, 1.4, 0.0), text)
			var use := Interaction.Interactable.new(str(s["id"]), "interact", shown)
			use.position = at_floor + Vector3(0.0, USE_Y, 0.0)
			use.on_use = _on_slot_used.bind(str(s["id"]), typ, rid)
			add_child(use)
			_uses[str(s["id"])] = use


func _build_lamps() -> void:
	_lamps.clear()
	var lamp: Dictionary = data.get("lamp", {})
	var col: Array = lamp.get("color", [1.0, 0.72, 0.35])
	var energy := float(lamp.get("energy", 1.1))
	var rng := maxf(float(lamp.get("range", 7.5)) * 1.6, 11.0)   # PROVISIONAL: rooms are 20-70 m, canon lamps 7.5 m
	var spots: Array[Vector3] = []
	for rid: String in _room_list:
		var r := room_rect(rid)
		var rd: Dictionary = rooms[rid]
		var nx := maxi(int(ceilf(r.size.x / 16.0)), 1)
		var nz := maxi(int(ceilf(r.size.y / 16.0)), 1)
		var ly := float(rd.get("y", 0.0)) + minf(float(rd.get("h", 9.0)) - 1.0, 6.0)
		for a: int in nx:
			for b: int in nz:
				spots.append(Vector3(r.position.x + r.size.x * (float(a) + 0.5) / float(nx), ly, r.position.y + r.size.y * (float(b) + 0.5) / float(nz)))
	for eid: String in _edge_list:
		var pts: PackedVector3Array = _edge_pts[eid]
		var walked := 0.0
		for k: int in range(1, pts.size()):
			var seg := pts[k].distance_to(pts[k - 1])
			walked += seg
			if walked >= 12.0 or k == 1:
				walked = 0.0
				var m := (pts[k] + pts[k - 1]) * 0.5
				spots.append(m + Vector3(0.0, OPEN_H - 1.0, 0.0))
	for p: Vector3 in spots:
		var l := OmniLight3D.new()
		l.position = p
		l.light_color = Color(float(col[0]), float(col[1]), float(col[2]))
		l.light_energy = energy
		l.omni_range = rng
		l.shadow_enabled = false
		l.visible = false
		add_child(l)
		_lamps.append(l)


# --- running ---------------------------------------------------------------------------------------------------------

func _camp() -> Node:
	return get_node_or_null(^"/root/Campaign") if is_inside_tree() else null


func _director() -> Node:
	var dr := get_node_or_null(^"/root/Drops") if is_inside_tree() else null
	return dr.call("encounters") as Node if dr and dr.has_method("encounters") else null


func _player() -> Node3D:
	if player_override != null and is_instance_valid(player_override):
		return player_override
	return LifeUtil.player(get_tree()) if is_inside_tree() else null


## Enters the dungeon: loading screen up, build, progress loaded, the player at the canon spawn (unless resume), screen
## away. Emits started.
func start(resume: bool = false) -> void:
	if active or busy:
		return
	busy = true
	var ld := get_node_or_null(^"/root/Loader") if use_loader else null
	if ld:
		ld.call("show_screen", {"title": str(data.get("name", dungeon_id)) if not data.is_empty() else dungeon_id, "caption": "Entering",
			"lore": "Rough greybox interior (provisional)."})
		await get_tree().create_timer(0.3).timeout
	build()
	_connect_campaign()
	_load_progress()
	_apply_progress()
	_spawned.clear()
	current_room = ""
	if not resume:
		var sp: Dictionary = data.get("spawn", {})
		var at: Array = sp.get("at", [0, 0])
		var rid := str(sp.get("room", data.get("start_room", "")))
		var local := room_origin(rid) + Vector3(float(at[0]), 0.0, float(at[1]))
		_put_player(to_global(local), deg_to_rad(float(sp.get("yaw_deg", 0.0))))
	active = true
	busy = false
	_grave_enter()
	_poll(0.0)
	started.emit(dungeon_id)
	if ld:
		await get_tree().create_timer(0.2).timeout
		ld.call("hide_screen")


## Back to the surface beside the entrance door: loading screen, this dungeon's individuals leave (unresolved
## ones come back next time, corpses go with the interior), the player stands outside. Emits exited (the hub then frees the instance).
func leave_to_surface() -> void:
	if not active or busy:
		return
	busy = true
	var ld := get_node_or_null(^"/root/Loader") if use_loader else null
	if ld:
		ld.call("show_screen", {"title": str(data.get("name", dungeon_id)), "caption": "Leaving", "lore": ""})
		await get_tree().create_timer(0.3).timeout
	_despawn_ours()
	active = false
	_grave_leave()
	_put_player(surface_exit(), 0.0)
	_write("leave", [], true)   # leaving is a save point: visits since the last checkpoint are kept
	if ld:
		await get_tree().create_timer(0.2).timeout
		ld.call("hide_screen")
	busy = false
	exited.emit(dungeon_id)


## World position just outside the entrance door (toward the canon grave site, open ground).
func surface_exit() -> Vector3:
	var wa: Dictionary = data.get("world_anchor", {})
	var e: Array = wa.get("entrance_survey_xyz", [0, 0, 0])
	var g: Array = wa.get("grave_survey_xyz", e)
	var ent := Vector3(float(e[0]), float(e[1]), float(e[2]))
	var dir := Vector3(float(g[0]) - ent.x, 0.0, float(g[2]) - ent.z)
	dir = dir.normalized() if dir.length() > 0.1 else Vector3.BACK
	return ent + dir * 5.0 + Vector3(0.0, 0.3, 0.0)


func _put_player(at: Vector3, yaw: float) -> void:
	var p := _player()
	if p == null:
		return
	if p is CharacterBody3D:
		(p as CharacterBody3D).velocity = Vector3.ZERO
		var scene := get_tree().current_scene
		TravelArrival.place(p as CharacterBody3D, Transform3D(Basis(Vector3.UP, yaw), at), scene if scene else get_parent())
	else:
		p.global_position = at
		p.rotation.y = yaw


# --- grave glue (build-1-40 C0) ----------------------------------------------------------------------------------------

## The grave service (B7), made on first use; null outside the tree.
func _graves() -> Node:
	return GraveServiceScript.service(self) if is_inside_tree() else null


## The GraveService now treats defeats inside this interior: its memorials are this dungeon's checkpoint rest slots.
func _grave_enter() -> void:
	var gs := _graves()
	if gs == null:
		return
	gs.call("enter_instance", dungeon_id, global_transform, "%s#%s" % [dungeon_id, str(run_seed)])
	if not gs.is_connected("room_reset", _on_room_reset):
		gs.connect("room_reset", _on_room_reset)
	var cp := str(progress.get("checkpoint", ""))
	if cp != "":
		_grave_secure(cp)   # a resumed run keeps the inner memorial it already reached


## Never makes a grave service: only the one this instance entered is told.
func _grave_leave() -> void:
	var gs: Node = get_tree().root.get_node_or_null(^"GraveService") if is_inside_tree() else null
	if gs == null or not is_instance_valid(gs):
		return
	if str((gs.get("instance") as Dictionary).get("dungeon_id", "")) == dungeon_id:
		gs.call("leave_instance")
	if gs.is_connected("room_reset", _on_room_reset):
		gs.disconnect("room_reset", _on_room_reset)


## An inner checkpoint (not the entrance, which is always open) becomes a secured memorial (saved by GraveService).
func _grave_secure(cp: String) -> void:
	if cp == "" or cp == "entrance":
		return
	var gs := _graves()
	if gs:
		gs.call("secure_memorial", dungeon_id, cp)


## A defeat reset this room (GraveService.room_reset): its unresolved individuals that are gone come back now.
func _on_room_reset(did: String, room_id: String) -> void:
	if did != dungeon_id or not active or not rooms.has(room_id):
		return
	_spawned.erase(room_id)
	_spawn_room(room_id)


func _exit_tree() -> void:
	if active:
		_grave_leave()


func _process(delta: float) -> void:
	if active and not busy:
		_poll(delta)


func _poll(delta: float) -> void:
	var p := _player()
	if p == null:
		return
	var local := to_local(p.global_position)
	var rid := room_at(local)
	if rid != "" and rid != current_room:
		_enter_room(rid)
	for r: String in _room_list:
		if not _spawned.has(r) and room_rect(r).grow(SPAWN_NEAR_M).has_point(Vector2(local.x, local.z)) \
				and absf(local.y - float((rooms[r] as Dictionary).get("y", 0.0))) < 15.0:
			_spawn_room(r)
	_check_rest(local)
	_release_waves()
	var fall: Dictionary = data.get("fall", {})
	if local.y < minf(float(fall.get("hard_floor_y", -40.0)), _lowest_y - 12.0):
		recover_from_fall()
	_lamp_t -= delta
	if _lamp_t <= 0.0:
		_lamp_t = float((data.get("lights", {}) as Dictionary).get("refresh_s", 0.25))
		_refresh_lamps(local)


func _refresh_lamps(local: Vector3) -> void:
	var max_live := int((data.get("lights", {}) as Dictionary).get("max_live", 12))
	var order: Array[OmniLight3D] = _lamps.duplicate()
	order.sort_custom(func(a: OmniLight3D, b: OmniLight3D) -> bool: return a.position.distance_squared_to(local) < b.position.distance_squared_to(local))
	for i: int in order.size():
		order[i].visible = i < max_live


func _enter_room(rid: String) -> void:
	current_room = rid
	room_entered.emit(rid)
	var gs := _graves()
	if gs:
		gs.call("set_active_room", rid)
	var visited: Array = progress.get("visited", [])
	if visited.has(rid):
		return
	visited.append(rid)
	progress["visited"] = visited
	_write("visit:" + rid, [], false)
	_notify("dungeon", {"dungeon": dungeon_id, "room": rid, "site": dungeon_id, "event_id": "dungeon:%s:enter:%s" % [dungeon_id, rid]})


## Within REST_M of a rest slot further along than the current checkpoint: it becomes the current one (critical save).
func _check_rest(local: Vector3) -> void:
	for rid: String in _room_list:
		for sv: Variant in (rooms[rid] as Dictionary).get("slots", []):
			var s: Dictionary = sv
			if str(s.get("type", "")) != "rest" or checkpoint_index(str(s.get("checkpoint", ""))) <= checkpoint_index(str(progress.get("checkpoint", ""))):
				continue
			var at := slot_world(rid, s)
			if Vector2(at.x - local.x, at.z - local.z).length() <= REST_M and absf(local.y - at.y) < 3.0:
				rest_at(str(s["id"]))


## Order of a canon checkpoint in data.checkpoints (entrance, secured mid-route, pre-boss); -1 for none.
func checkpoint_index(cp: String) -> int:
	var cps: Array = data.get("checkpoints", [])
	for i: int in cps.size():
		if str((cps[i] as Dictionary).get("id", "")) == cp:
			return i
	return -1


## Rests at a checkpoint slot. PROVISIONAL: the checkpoint only moves forward (the furthest one reached is where a
## defeated player returns), so walking back past the entrance keeps the pre-boss checkpoint.
func rest_at(slot_id: String) -> bool:
	var s := _slot(slot_id)
	if s.is_empty() or str(s.get("type", "")) != "rest":
		return false
	var cp := str(s.get("checkpoint", ""))
	if checkpoint_index(cp) <= checkpoint_index(str(progress.get("checkpoint", ""))):
		return true
	progress["checkpoint"] = cp
	progress["checkpoint_slot"] = slot_id
	_write("cp:" + cp, [], true)
	_grave_secure(cp)
	_toast("Checkpoint: " + cp)
	checkpoint_reached.emit(cp)
	_notify("rest", {"target": slot_id, "dungeon": dungeon_id, "room": str(s.get("_room", "")), "event_id": "dungeon:%s:rest:%s" % [dungeon_id, slot_id]})
	return true


## Where a defeated or fallen player comes back: the current checkpoint's rest slot, else the canon spawn (world).
func checkpoint_world() -> Vector3:
	var sid := str(progress.get("checkpoint_slot", ""))
	var s := _slot(sid)
	if not s.is_empty():
		var at := slot_world(str(s["_room"]), s)
		return to_global(Vector3(at.x, floor_y_local(at.x, at.z) + 0.2, at.z))
	var sp: Dictionary = data.get("spawn", {})
	var a: Array = sp.get("at", [0, 0])
	var rid := str(sp.get("room", data.get("start_room", "")))
	return to_global(room_origin(rid) + Vector3(float(a[0]), 0.2, float(a[1])))


## Fell out of the interior (canon "fall": back to the last checkpoint). PROVISIONAL: no health cost yet.
func recover_from_fall() -> void:
	_put_player(checkpoint_world(), 0.0)
	_toast("You climb back to the last checkpoint.")


func _on_slot_used(_player_node: Node3D, slot_id: String, typ: String, rid: String) -> void:
	match typ:
		"entrance":
			leave_to_surface()
		"exit":
			use_exit()
		"rest":
			rest_at(slot_id)
		"objective":
			use_objective(slot_id, rid)
		"lever":
			pull_lever(slot_id)


## The exit slot: open once the boss is resolved (canon requires "boss_clear"); leads back to the surface.
func use_exit() -> bool:
	var ex: Dictionary = data.get("exit", {})
	if str(ex.get("requires", "")) == "boss_clear" and not bool(progress.get("cleared", false)):
		_toast("The exit is not secure yet.")
		return false
	leave_to_surface()
	return true


func use_objective(slot_id: String, rid: String = "") -> bool:
	var s := _slot(slot_id)
	if s.is_empty():
		return false
	var room := rid if rid != "" else str(s.get("_room", ""))
	var done: Array = progress.get("objectives", [])
	if not done.has(slot_id):
		done.append(slot_id)
		progress["objectives"] = done
		_write("obj:" + slot_id, [], false)
		_toast(str(s.get("text", "Objective")))
	var ev := {"target": slot_id, "object": slot_id, "dungeon": dungeon_id, "room": room, "event_id": "dungeon:%s:obj:%s" % [dungeon_id, slot_id]}
	_notify("dungeon", ev)
	var ev2 := ev.duplicate()
	ev2["event_id"] = str(ev["event_id"]) + ":interact"
	_notify("interact", ev2)
	return true


## A lever: opens its passage once its room is clear (canon requires_clear). Saved; a reload keeps it open.
func pull_lever(slot_id: String) -> bool:
	var s := _slot(slot_id)
	if s.is_empty() or str(s.get("type", "")) != "lever":
		return false
	var levers: Array = progress.get("levers", [])
	if levers.has(slot_id):
		return true
	if bool(s.get("requires_clear", false)) and not is_room_clear(str(s["_room"])):
		_toast("It will not move while the chamber is held.")
		return false
	levers.append(slot_id)
	progress["levers"] = levers
	_write("lever:" + slot_id, [], true)
	_apply_doors()
	_toast("The shortcut opens.")
	lever_pulled.emit(slot_id)
	return true


func is_door_open(edge_id: String) -> bool:
	for d: Variant in _doors.get(edge_id, []):
		var n := d as Node3D
		if n and n.visible:
			return false
	return true


func _slot(slot_id: String) -> Dictionary:
	for rid: String in _room_list:
		for sv: Variant in (rooms[rid] as Dictionary).get("slots", []):
			var s: Dictionary = sv
			if str(s.get("id", "")) == slot_id:
				var out := s.duplicate()
				out["_room"] = rid
				return out
	return {}


# --- encounters --------------------------------------------------------------------------------------------------------

## Individual ids of a room's ordinary creatures (as the director numbers them) -> {slot, optional, wave}.
func room_individuals(rid: String) -> Dictionary:
	var out: Dictionary = {}
	var slots: Array = []
	for sv: Variant in (rooms[rid] as Dictionary).get("slots", []):
		if str((sv as Dictionary).get("type", "")) == "creature":
			slots.append(sv)
	var enc: Dictionary = _room_encounters(rid)
	var n := 0
	var used: Dictionary = {}
	for e: Variant in enc.get("encounters", []):
		var ed: Dictionary = e
		var kind := str(ed.get("creature", ed.get("actor", "")))
		for _i: int in int(ed.get("count", 1)):
			n += 1
			var slot: Dictionary = {}
			for sv: Variant in slots:
				var sd: Dictionary = sv
				if not used.has(str(sd["id"])) and str(sd.get("kind", "")) == kind:
					slot = sd
					used[str(sd["id"])] = true
					break
			out["%s#%d" % [rid, n]] = {"room": rid, "slot": slot, "optional": bool(slot.get("optional", ed.get("optional", false))),
				"wave": int(slot.get("wave", 1))}
	return out


func _room_encounters(rid: String) -> Dictionary:
	if _enc_rooms.is_empty():
		var path := str(data.get("encounters_file", "res://data/campaign/dungeon_encounters.json"))
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		if v is Dictionary:
			_enc_rooms = (((v as Dictionary).get("dungeons", {}) as Dictionary).get(dungeon_id, {}) as Dictionary).get("rooms", {}) as Dictionary
	return _enc_rooms.get(rid, {}) as Dictionary


func boss_individual() -> String:
	return str(data.get("boss_room", "")) + "#BOSS"


func _resolved(individual_id: String) -> bool:
	var ed := _director()
	return ed != null and bool(ed.call("is_resolved", individual_id))


## True when every required individual of the room is resolved (its boss too, in the boss room).
func is_room_clear(rid: String) -> bool:
	var inds := room_individuals(rid)
	for iid: String in inds:
		if not bool((inds[iid] as Dictionary)["optional"]) and not _resolved(iid):
			return false
	if rid == str(data.get("boss_room", "")) and not _resolved(boss_individual()):
		return false
	return true


func _spawn_room(rid: String) -> void:
	_spawned[rid] = true
	var ed := _director()
	if ed == null:
		return
	var inds := room_individuals(rid)
	var first_wave := 1000
	for iid: String in inds:
		if not _resolved(iid):
			first_wave = mini(first_wave, int((inds[iid] as Dictionary)["wave"]))
	var nodes: Array = ed.call("spawn_room", dungeon_id, rid, to_global(room_origin(rid)))
	for nv: Variant in nodes:
		var m := nv as Node3D
		if m == null:
			continue
		var iid := str(m.get_meta(&"campaign_individual", ""))
		if iid.ends_with("#BOSS"):
			var bs := _boss_slot()
			_adopt(m, slot_world(rid, bs) if not bs.is_empty() else room_origin(rid))
			_attach_boss(m, iid, rid)
			continue
		var info: Dictionary = inds.get(iid, {})
		_slot_of[iid] = info
		var slot: Dictionary = info.get("slot", {})
		_adopt(m, slot_world(rid, slot) if not slot.is_empty() else room_origin(rid))
		if int(info.get("wave", 1)) > first_wave:
			_hold(m, iid, int(info["wave"]))
	if not nodes.is_empty() or not inds.is_empty() or rid == str(data.get("boss_room", "")):
		_check_room_clear(rid)
	if rid == str(data.get("boss_room", "")) and _resolved(boss_individual()) and not bool(progress.get("cleared", false)):
		mark_cleared(str(ed.call("outcome", boss_individual())))   # resolved before the clear was written (a quit in between)


func _boss_slot() -> Dictionary:
	var br := str(data.get("boss_room", ""))
	if not rooms.has(br):
		return {}
	for sv: Variant in (rooms[br] as Dictionary).get("slots", []):
		if str((sv as Dictionary).get("type", "")) == "boss":
			return sv
	return {}


## Moves a director-spawned creature onto its slot and gives it this interior's ground.
func _adopt(m: Node3D, local: Vector3) -> void:
	var w := to_global(Vector3(local.x, floor_y_local(local.x, local.z), local.z))
	m.set("hab", _hab)
	m.set("zone_centre", w)
	m.global_position = w
	for k: String in ["_goal", "_leash_to", "_engage_at"]:
		m.set(k, w)
	m.set("garage_keep_m", 0.0)


func _hold(m: Node3D, iid: String, wave: int) -> void:
	_held[iid] = wave
	m.visible = false
	m.set_process(false)
	m.remove_from_group(&"combat_target")


func _release_waves() -> void:
	if _held.is_empty():
		return
	var ed := _director()
	for iid: String in _held.keys():
		var info: Dictionary = _slot_of.get(iid, {})
		var rid := str(info.get("room", ""))
		var wave := int(_held[iid])
		var earlier_open := false
		var inds := room_individuals(rid)
		for other: String in inds:
			if int((inds[other] as Dictionary)["wave"]) < wave and not _resolved(other):
				earlier_open = true
		if earlier_open:
			continue
		_held.erase(iid)
		var m: Node3D = ed.call("live_node", iid) as Node3D if ed else null
		if m:
			m.visible = true
			m.set_process(true)
			m.add_to_group(&"combat_target")


func _attach_boss(m: Node3D, iid: String, rid: String) -> void:
	boss_node = m
	var bdefs: Dictionary = data.get("boss", {})
	var bd: Dictionary = bdefs.get(str(data.get("boss_id", "")), {})
	var drv := BossPhases.new()
	drv.name = "BossPhases"
	drv.inst = self
	drv.boss = m
	drv.individual_id = iid
	drv.room_id = rid
	drv.phases = (bd.get("phases", []) as Array).duplicate(true)
	drv.ends_at = float(bd.get("ends_at", 0.0)) if str(bd.get("end", "")) == "surrender" else 0.0
	drv.dmg_scale = float((m.get("cfg") as Dictionary).get("damage_scale", 1.0))
	drv.phase_changed.connect(_on_boss_phase)
	# PROVISIONAL: the boss guards its whole chamber (the catalog's 20 m territorial leash would send it home after a rush)
	var rr := room_rect(rid)
	var cfg: Dictionary = m.get("cfg")
	cfg["chase_leash_m"] = maxf(rr.size.x, rr.size.y)
	m.set("_leash_m", rr.size.length())
	m.add_child(drv)
	boss_driver = drv


func _on_boss_phase(phase: int) -> void:
	boss_phase_changed.emit(phase)
	var phs: Array = boss_driver.get("phases") if boss_driver != null else []
	var ph: Dictionary = phs[phase] if phase >= 0 and phase < phs.size() else {}
	var press: Variant = ph.get("pressure")
	if press is Dictionary:
		_toast(str((press as Dictionary).get("text", "")))
	elif ph.get("adds") is Dictionary:
		_toast("The %s calls its young." % str(((data.get("boss", {}) as Dictionary).get(str(data.get("boss_id", "")), {}) as Dictionary).get("label", "boss")))


## A boss add (juvenile or reinforcement) through the director, on this interior's ground near `near` (world).
func spawn_add(creature: String, near: Vector3) -> String:
	var ed := _director()
	if ed == null:
		return ""
	_add_serial += 1
	var iid := "%s#ADD%d-%d" % [str(data.get("boss_room", "")), Time.get_ticks_msec(), _add_serial]
	var cdef: Dictionary = (data.get("creatures", {}) as Dictionary).get(creature, {})
	var lv := int(cdef.get("level", -1))
	var opts := {"enc": "", "scripted": false}
	if cdef.get("hp") != null:
		opts["hp"] = float(cdef["hp"])
	var local := to_local(near)
	var a := float(_add_serial) * 2.1
	var at := local + Vector3(cos(a) * 4.0, 0.0, sin(a) * 4.0)
	if not walkable_local(at.x, at.z):
		at = local
	var m: Node3D = ed.call("spawn_individual", iid, creature, to_global(at), lv, opts) as Node3D
	if m == null:
		return ""
	_adopt(m, at)
	_adds.append(iid)
	return iid


func live_adds() -> Array[String]:
	var out: Array[String] = []
	var ed := _director()
	for iid: String in _adds:
		if ed and ed.call("live_node", iid) != null and not _resolved(iid):
			out.append(iid)
	return out


func _connect_campaign() -> void:
	if _connected:
		return
	_connected = true
	var ed := _director()
	if ed and not ed.is_connected("individual_resolved", _on_resolved):
		ed.connect("individual_resolved", _on_resolved)
	var camp := _camp()
	if camp and not camp.is_connected("state_changed", _on_state_changed):
		camp.connect("state_changed", _on_state_changed)


func _on_resolved(individual_id: String, outcome: String, _result: Dictionary) -> void:
	if not active:
		return
	if individual_id == boss_individual():
		_on_boss_resolved(outcome)
		return
	var info: Dictionary = _slot_of.get(individual_id, {})
	if not info.is_empty():
		_check_room_clear(str(info["room"]))


func _check_room_clear(rid: String) -> void:
	var cleared: Array = progress.get("cleared_rooms", [])
	if cleared.has(rid) or not is_room_clear(rid):
		return
	if room_individuals(rid).is_empty() and rid != str(data.get("boss_room", "")):
		return   # nothing to clear here
	cleared.append(rid)
	progress["cleared_rooms"] = cleared
	_write("roomclear:" + rid, [], false)
	room_cleared.emit(rid)


func _on_boss_resolved(outcome: String) -> void:
	if boss_driver and is_instance_valid(boss_driver):
		boss_driver.call("stop")
	var ed := _director()
	for iid: String in live_adds():
		if ed:
			ed.call("resolve", iid, "retreated")   # the young and the reinforcements leave with their leader
		var n: Node3D = ed.call("live_node", iid) as Node3D if ed else null
		if n:
			_dismiss(n)
	_check_room_clear(str(data.get("boss_room", "")))
	mark_cleared(outcome)


func _dismiss(n: Node3D) -> void:
	n.remove_from_group(&"combat_target")
	n.set_process(false)
	var tw := n.create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(n, "scale", Vector3.ONE * 0.01, 0.5)
	tw.tween_callback(n.queue_free)


## The clear: progress cleared (once), the first-clear receipt character:run:dungeon_clear:<ID> (paid once), the
## critical save, the exit opens, QuestRunner hears <ID>_CLEAR. A repeat does nothing and returns {}.
func mark_cleared(outcome: String = "killed") -> Dictionary:
	if bool(progress.get("cleared", false)):
		return {}
	var camp := _camp()
	var first := camp != null and not bool(camp.call("has_receipt", str(camp.call("receipt_key", "dungeon_clear:" + dungeon_id))))
	progress["cleared"] = true
	progress["clears"] = int(progress.get("clears", 0)) + 1
	progress["first_clear_id"] = "dungeon_clear:" + dungeon_id
	progress["boss_outcome"] = outcome
	var res := {}
	if camp and bool(camp.call("is_active")):
		var cmds: Array = [{"type": "set", "section": SECTION, "key": dungeon_id, "value": progress.duplicate(true)},
			{"type": "grant", "receipt": str(camp.call("receipt_key", "dungeon_clear:" + dungeon_id))}]
		res = camp.call("submit", "dng:%s:clear" % dungeon_id, -1, {"type": "batch", "commands": cmds, "save": true})
		if not bool(res.get("ok", false)):
			last_error = "clear %s: %s" % [dungeon_id, str(res.get("reason", ""))]
			push_warning("DungeonInstance: " + last_error)
	_toast("%s cleared%s" % [str(data.get("name", dungeon_id)), " (first clear)" if first else ""])
	_notify("dungeon", {"dungeon": dungeon_id, "target": dungeon_id + "_CLEAR", "site": dungeon_id, "event_id": "dungeon:%s:clear" % dungeon_id})
	boss_defeated.emit(first, outcome)
	return res


func _despawn_ours() -> void:
	var ed := _director()
	if ed == null:
		return
	var ids: Array[String] = []
	for iid: String in _slot_of.keys():
		ids.append(iid)
	ids.append(boss_individual())
	ids.append_array(_adds)
	for iid: String in ids:
		var n: Node3D = ed.call("live_node", iid) as Node3D
		if n:
			n.queue_free()   # unresolved ones come back next visit; corpses leave with the interior
	_held.clear()
	boss_node = null
	boss_driver = null


# --- progress --------------------------------------------------------------------------------------------------------

func _load_progress() -> void:
	var camp := _camp()
	var sec: Dictionary = camp.call("section", SECTION) if camp and bool(camp.call("is_active")) else {}
	var p: Variant = sec.get(dungeon_id)
	progress = (p as Dictionary).duplicate(true) if p is Dictionary else {}
	for k: String in PROGRESS_KEYS:
		if not (progress.get(k) is Array):
			progress[k] = []
	if not progress.has("checkpoint"):
		progress["checkpoint"] = ""
	progress["cleared"] = bool(progress.get("cleared", false))
	progress["clears"] = int(progress.get("clears", 0))


func _apply_progress() -> void:
	_apply_doors()


func _apply_doors() -> void:
	var levers: Array = progress.get("levers", [])
	for eid: String in _doors:
		var open := false
		for rid: String in _room_list:
			for sv: Variant in (rooms[rid] as Dictionary).get("slots", []):
				var s: Dictionary = sv
				if str(s.get("type", "")) == "lever" and str(s.get("opens", "")) == eid and levers.has(str(s["id"])):
					open = true
		for d: Variant in _doors[eid]:
			var n := d as Node3D
			if n == null:
				continue
			n.visible = not open
			for c: Node in n.get_children():
				if c is CollisionShape3D:
					(c as CollisionShape3D).set_deferred(&"disabled", open)


## A checkpoint load (or any revision change): the progress follows the campaign state.
func _on_state_changed(_rev: int) -> void:
	if not built:
		return
	var before := JSON.stringify(progress)
	_load_progress()
	if JSON.stringify(progress) != before:
		_apply_progress()


## Writes this dungeon's progress (plus extra commands) through one Campaign.submit; save = the critical save.
func _write(tag: String, extra: Array, save: bool) -> Dictionary:
	var camp := _camp()
	if camp == null or not bool(camp.call("is_active")):
		return {}
	var cmds: Array = [{"type": "set", "section": SECTION, "key": dungeon_id, "value": progress.duplicate(true)}]
	cmds.append_array(extra)
	var cmd: Dictionary = {"type": "batch", "commands": cmds, "save": save} if cmds.size() > 1 else (cmds[0] as Dictionary).merged({"save": save})
	var res: Dictionary = camp.call("submit", "dng:%s:%s:r%d" % [dungeon_id, tag, int(camp.call("revision"))], -1, cmd)
	if not bool(res.get("ok", false)):
		last_error = "%s %s: %s" % [dungeon_id, tag, str(res.get("reason", ""))]
		push_warning("DungeonInstance: " + last_error)
	return res


func _notify(event_type: String, payload: Dictionary) -> void:
	notified.append([event_type, payload.duplicate()])
	var qr := get_node_or_null(^"/root/QuestRunner") if is_inside_tree() else null
	if qr and qr.has_method("notify"):
		qr.call("notify", event_type, payload)


func _toast(text: String) -> void:
	var nt := get_node_or_null(^"/root/Notify") if is_inside_tree() else null
	if nt and nt.has_method("post") and text != "":
		nt.call("post", "toast", text, {"priority": 1, "seconds": 3.0})


# --- the creature habitat inside an instance ----------------------------------------------------------------------

## What the creature runtime asks (ground height, walkable ground) for an individual inside this interior.
class DungeonHab extends RefCounted:
	var inst: Node3D = null

	func v3(a: Variant) -> Vector3:
		if a is Vector3:
			return a
		if a is Array and (a as Array).size() >= 3:
			return Vector3(float((a as Array)[0]), float((a as Array)[1]), float((a as Array)[2]))
		return Vector3.ZERO

	func ground_y(x: float, z: float) -> float:
		if inst == null or not is_instance_valid(inst):
			return 0.0
		return float(inst.call("floor_y_world", x, z))

	func is_dry(x: float, z: float) -> bool:
		return inst != null and is_instance_valid(inst) and bool(inst.call("walkable_world", x, z))

	func habitat(x: float, z: float) -> String:
		return "dungeon" if is_dry(x, z) else ""

	func has_flag(_x: float, _z: float, _bit: int) -> bool:
		return false


# --- the generic phased boss --------------------------------------------------------------------------------------

## Drives a director-spawned boss (an AmbientMonster) from data.boss[id].phases: the phase from its health share (a
## phase lasts while health > its "to"), its attack move before every wind-up (heavy moves never twice in a row), rush
## lunges, adds and reinforcements, and the authored surrender (ends_at).
class BossPhases extends Node:
	signal phase_changed(index: int)

	const ST_WINDUP := 3   ## AmbientMonster.State.WINDUP
	const ST_RECOVER := 4
	const ST_DEAD := 7
	const RUSH_MIN_REACH := 6.0
	## PROVISIONAL: canon gives no interval for the lieutenant's Loading Signal reinforcements.
	const REINFORCE_EVERY_S := 20.0

	var boss: Node3D = null
	var inst: Node3D = null
	var individual_id: String = ""
	var room_id: String = ""
	var phases: Array = []
	var dmg_scale: float = 1.0
	var ends_at: float = 0.0
	var phase: int = -1
	var moves_used: Array[String] = []     ## move ids in wind-up order (tests)
	var strikes: Array = []                ## [{move, phase, damage}] (tests)
	var adds_spawned: Array[String] = []
	var stopped: bool = false
	var _cur: Dictionary = {}
	var _last_heavy: bool = false
	var _heavy_i: int = 0
	var _last_state: int = -1
	var _add_t: float = 0.0
	var _rechoose: bool = false

	func _ready() -> void:
		if boss and not boss.is_connected("hit_taken", _on_hit):
			boss.connect("hit_taken", _on_hit)
		_update_phase()
		_choose()

	func frac() -> float:
		return float(boss.get("hp")) / maxf(float(boss.get("max_hp")), 1.0)

	func phase_of(f: float) -> int:
		for i: int in phases.size():
			if f > float((phases[i] as Dictionary).get("to", 0.0)):
				return i
		return maxi(phases.size() - 1, 0)

	func _update_phase() -> void:
		if phases.is_empty():
			return
		var p := phase_of(frac())
		if p > phase:
			phase = p
			_add_t = 0.0   # the first add of a phase comes at once
			_rechoose = true   # the next wind-up uses this phase's moves (a wind-up under way keeps its move)
			phase_changed.emit(phase)

	func attack_moves(ph: int) -> Array:
		var out: Array = []
		if ph < 0 or ph >= phases.size():
			return out
		for mv: Variant in (phases[ph] as Dictionary).get("moves", []):
			var md: Dictionary = mv
			if float(md.get("reach_m", 0.0)) > 0.0 and float(md.get("damage", 0.0)) > 0.0:
				out.append(md)
		return out

	## {creature, every_s, cap} of the phase's adds or its moves' reinforcements; {} for none.
	func add_rule(ph: int) -> Dictionary:
		if ph < 0 or ph >= phases.size():
			return {}
		var pd: Dictionary = phases[ph]
		if pd.get("adds") is Dictionary:
			var a: Dictionary = pd["adds"]
			return {"creature": str(a.get("creature", "")), "every_s": float(a.get("every_s", 25.0)), "cap": int(a.get("cap", 1))}
		for mv: Variant in pd.get("moves", []):
			var re: Variant = (mv as Dictionary).get("reinforcements")
			if re is Dictionary:
				return {"creature": str((re as Dictionary).get("creature", "")), "every_s": REINFORCE_EVERY_S, "cap": int((re as Dictionary).get("count", 1))}
		return {}

	func _choose() -> void:
		var moves := attack_moves(phase)
		if moves.is_empty() or boss == null:
			return
		var light: Dictionary = moves[0]
		for mv: Variant in moves:
			if float((mv as Dictionary).get("tell_s", 9.0)) < float(light.get("tell_s", 9.0)):
				light = mv
		var heavies: Array = moves.filter(func(x: Variant) -> bool: return str((x as Dictionary).get("id", "")) != str(light.get("id", "")))
		var pick: Dictionary = light
		if not _last_heavy and not heavies.is_empty() and not moves_used.is_empty():
			pick = heavies[_heavy_i % heavies.size()]
			_heavy_i += 1
		_cur = pick
		var cfg: Dictionary = boss.get("cfg")
		cfg["windup_s"] = float(pick.get("tell_s", 0.8))
		var rec := float(pick.get("recover_s", 1.0))
		var gap: Variant = (phases[phase] as Dictionary).get("gap_s")
		if gap is Array and (gap as Array).size() >= 2:
			rec = clampf(rec, float((gap as Array)[0]), float((gap as Array)[1]))
		cfg["recover_s"] = rec
		cfg["reach_m"] = float(pick.get("reach_m", 4.0))
		cfg["damage"] = snappedf(float(pick.get("damage", 10.0)) * dmg_scale, 0.1)

	func _process(delta: float) -> void:
		if stopped or boss == null or not is_instance_valid(boss) or not bool(boss.call("is_alive")):
			return
		_update_phase()
		var st := int(boss.get("state"))
		if st != _last_state:
			if st == ST_WINDUP and not _cur.is_empty():
				moves_used.append(str(_cur.get("id", "")))
				_last_heavy = str(_cur.get("id", "")) != _light_id()
			elif st == ST_RECOVER and _last_state == ST_WINDUP:
				strikes.append({"move": str(_cur.get("id", "")), "phase": phase, "damage": float((boss.get("cfg") as Dictionary).get("damage", 0.0))})
				if float(_cur.get("reach_m", 0.0)) > RUSH_MIN_REACH:
					_lunge(float(_cur.get("reach_m", 0.0)), float(_cur.get("active_s", 0.4)))
				_choose()
			_last_state = st
		if st != ST_WINDUP and (_cur.is_empty() or _rechoose):
			_rechoose = false
			_choose()
		var rule := add_rule(phase)
		if not rule.is_empty() and inst and is_instance_valid(inst):
			_add_t -= delta
			if _add_t <= 0.0:
				_add_t = float(rule["every_s"])
				var alive := (inst.call("live_adds") as Array).size()
				if alive < int(rule["cap"]):
					var iid := str(inst.call("spawn_add", str(rule["creature"]), boss.global_position))
					if iid != "":
						adds_spawned.append(iid)

	func _light_id() -> String:
		var moves := attack_moves(phase)
		if moves.is_empty():
			return ""
		var light: Dictionary = moves[0]
		for mv: Variant in moves:
			if float((mv as Dictionary).get("tell_s", 9.0)) < float(light.get("tell_s", 9.0)):
				light = mv
		return str(light.get("id", ""))

	## A rush: the boss dashes along its facing, as far as the interior's floor allows (at most `reach`).
	func _lunge(reach: float, seconds: float) -> void:
		var fwd := Vector3(sin(boss.rotation.y), 0.0, cos(boss.rotation.y))
		var to := boss.global_position
		var step := 0.5
		var d := 0.0
		while d + step <= reach:
			var nxt := boss.global_position + fwd * (d + step)
			if not bool(inst.call("walkable_world", nxt.x, nxt.z)):
				break
			d += step
			to = nxt
		if d <= 0.0:
			return
		to.y = float(inst.call("floor_y_world", to.x, to.z))
		var tw := boss.create_tween()
		tw.tween_property(boss, "global_position", to, maxf(seconds, 0.15))
		tw.tween_callback(func() -> void:   # build-1-40 audio pass 1: the landing thud, dust and shake
			var ca: Node = get_tree().get_first_node_in_group(&"campaign_audio") if is_inside_tree() else null
			if ca != null and is_instance_valid(boss):
				ca.call("boss_landed", boss.global_position))

	## The authored end: at ends_at of its health the boss surrenders (never dies) and the director resolves it so.
	func _on_hit(_hit: Dictionary) -> void:
		if stopped or ends_at <= 0.0 or boss == null:
			return
		if frac() > ends_at:
			return
		stopped = true
		if float(boss.get("hp")) <= 0.0:
			boss.set("hp", 1.0)
		boss.set_meta(&"encounter_outcome", "surrendered")
		boss.remove_from_group(&"combat_target")
		boss.set_process(false)
		var ed: Node = inst.call("_director") as Node if inst and is_instance_valid(inst) else null
		if ed:
			ed.call("resolve", individual_id, "surrendered")
		var tw := boss.create_tween()
		tw.tween_interval(3.0)
		tw.tween_property(boss, "scale", Vector3.ONE * 0.01, 0.5)
		tw.tween_callback(boss.queue_free)

	func stop() -> void:
		stopped = true


# --- the hub module: entrance doors at the canon sites, one running instance -----------------------------------------

class Hub extends Node3D:
	var portals: Dictionary = {}   ## dungeon id -> door Node3D
	var current: Node3D = null
	var current_id: String = ""
	var use_loader: bool = true
	var player_override: Node3D = null
	var _poll_t: float = 0.0
	var _snapped: bool = false
	var _snap_retry: float = 0.0

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_PAUSABLE
		var camp := get_node_or_null(^"/root/Campaign")
		if camp:
			camp.call("register_state_section", SECTION, {})
		for id: String in IDS:
			_make_portal(id)
		_update_visible()

	func _data(id: String) -> Dictionary:
		var p := DATA_DIR + id + ".json"
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else null
		return v if v is Dictionary else {}

	func _make_portal(id: String) -> void:
		var d := _data(id)
		var wa: Dictionary = d.get("world_anchor", {})
		var e: Variant = wa.get("entrance_survey_xyz")
		if not (e is Array) or (e as Array).size() < 3:
			return
		var ent := Vector3(float((e as Array)[0]), float((e as Array)[1]), float((e as Array)[2]))
		var g: Array = wa.get("grave_survey_xyz", e)
		var face := Vector3(float(g[0]) - ent.x, 0.0, float(g[2]) - ent.z)
		var door := Node3D.new()
		door.name = "Entrance_" + id
		door.position = ent
		if face.length() > 0.1:
			door.rotation.y = atan2(face.x, face.z)
		add_child(door)
		var th: Dictionary = THEMES.get(str(DUNGEON_THEME.get(id, "grotto")), THEMES["grotto"])
		var stone := StandardMaterial3D.new()
		stone.albedo_color = th["wall"]
		stone.roughness = 0.9
		var dark := StandardMaterial3D.new()
		dark.albedo_color = Color(0.03, 0.03, 0.04)
		dark.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for x: float in [-3.6, 3.6]:
			_part(door, Vector3(x, 3.2, 0.0), Vector3(1.2, 6.4, 1.2), stone)
		_part(door, Vector3(0.0, 6.9, 0.0), Vector3(8.4, 1.0, 1.4), stone)
		_part(door, Vector3(0.0, 3.2, -0.3), Vector3(6.0, 6.4, 0.2), dark)
		var l := Label3D.new()
		l.text = "%s\nDungeon entrance (levels %s)" % [str(d.get("name", id)), "-".join(PackedStringArray(((d.get("canon", {}) as Dictionary).get("levels", []) as Array).map(func(x: Variant) -> String: return str(int(x)))))]
		l.position = Vector3(0.0, 8.0, 0.4)
		l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		l.font_size = 48
		l.pixel_size = 0.006
		l.outline_size = 10
		l.visibility_range_end = 80.0
		door.add_child(l)
		var use := Interaction.Interactable.new("DUNGEON_" + id, "interact", "Enter " + str(d.get("name", id)))
		use.position = Vector3(0.0, 1.0, 0.6)
		use.on_use = func(_p: Node3D) -> void: enter(id)
		door.add_child(use)
		portals[id] = door

	func _part(parent: Node3D, at: Vector3, size: Vector3, mat: Material) -> void:
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = size
		bm.material = mat
		mi.mesh = bm
		mi.position = at
		parent.add_child(mi)

	func _player() -> Node3D:
		if player_override != null and is_instance_valid(player_override):
			return player_override
		return LifeUtil.player(get_tree())

	func _active() -> bool:
		var camp := get_node_or_null(^"/root/Campaign")
		return camp != null and bool(camp.call("is_active"))

	func _update_visible() -> void:
		var on := _active()
		for id: String in portals:
			(portals[id] as Node3D).visible = on

	func _process(delta: float) -> void:
		_poll_t -= delta
		if _poll_t > 0.0:
			return
		_poll_t = 0.5
		_update_visible()
		if not _snapped:
			_snap_retry -= 0.5
			if _snap_retry <= 0.0:
				_snap_retry = 10.0
				_snap_to_terrain()
		if not _active():
			if current != null and is_instance_valid(current):
				current.queue_free()
				current = null
				current_id = ""
			return
		if current == null:
			var p := _player()
			if p:
				var id := band_of_pos(p.global_position)
				if id != "":
					enter(id, true)   # a save made inside a dungeon was loaded: build it around the player

	func band_of_pos(world_pos: Vector3) -> String:
		for id: String in IDS:
			if BAND_BOX.has_point(world_pos - (BAND_ORIGIN + BAND_STEP * float(IDS.find(id)))):
				return id
		return ""

	## Puts each door on the terrain (the survey height when no Terrain3D is found).
	func _snap_to_terrain() -> void:
		var scene := get_tree().current_scene
		if scene == null:
			return
		var td: Object = null
		for t: Node in scene.find_children("*", "Terrain3D", true, false):
			var dd: Object = t.get("data")
			if dd and dd.has_method("get_height"):
				td = dd
				break
		if td == null:
			return
		_snapped = true
		for id: String in portals:
			var door := portals[id] as Node3D
			var h: Variant = td.call("get_height", door.global_position)
			if (h is float or h is int) and not is_nan(float(h)) and float(h) > -1000.0:
				door.global_position.y = float(h)

	## Enters dungeon `id` (resume: the player already stands inside its space). Returns the instance, or null.
	func enter(id: String, resume: bool = false) -> Node3D:
		if not _active() or not IDS.has(id):
			return null
		if current != null and is_instance_valid(current):
			return current if current_id == id else null
		var inst: Node3D = (load(SELF_PATH) as GDScript).new() as Node3D
		inst.set("dungeon_id", id)
		inst.set("use_loader", use_loader)
		inst.set("player_override", player_override)
		add_child(inst)
		inst.global_position = BAND_ORIGIN + BAND_STEP * float(IDS.find(id))
		current = inst
		current_id = id
		inst.connect("exited", _on_exited)
		inst.call("start", resume)
		return inst

	func leave() -> void:
		if current != null and is_instance_valid(current):
			current.call("leave_to_surface")

	func _on_exited(_id: String) -> void:
		var c := current
		current = null
		current_id = ""
		if c != null and is_instance_valid(c):
			c.queue_free.call_deferred()
