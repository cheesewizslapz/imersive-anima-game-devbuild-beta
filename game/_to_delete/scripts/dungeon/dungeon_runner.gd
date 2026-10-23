extends Node3D
## Dungeon runner (dungeon helper 2, Oct 13, 2026): reads data/dungeons/void_glass_dungeon.json and builds and plays it.
## Rooms, passages and doors are made from the void-glass pieces (VoidRoomGeometry quads, the shared void_room_*.tres
## materials, VoidDoor for the way out); creatures follow the monster combat contract (group "combat_target", take_hit(hit),
## is_alive(), hit_radius, hit_taken / died signals, exactly like scripts/ambient/ambient_monster.gd); loot goes through the Drops
## autoload (scripts/economy/drops.gd). Notes on what is real, stubbed or untested: NOTES_dungeon.md in the project root.
##
## Use:  var r := preload("res://scripts/dungeon/dungeon_runner.gd").new(); host.add_child(r); r.build(); r.start(player)
##   build()                 makes everything from the data (idempotent: a second call rebuilds)
##   start(player)           puts the player at the spawn and turns the dungeon on (rooms light up, traps and creatures run)
##   get_state() / set_state(d)   the progress as a plain Dictionary (keys, doors, chests, kills, puzzle, boss, checkpoint)
##   tick(delta)             one simulation step (the node calls it from _process unless auto_tick is off: tests drive it)
##   handle_player_down() / respawn_player()   death and respawn at the last camp (or the threshold)
## Nothing here writes a save by itself. autosave_progress (default OFF) writes get_state() to PROGRESS_FILE at camp, after the boss and at the exit.
## Debug keys (F7 keys, F8 camp, X split) only work with debug_keys_enabled (default OFF).

signal state_changed
signal door_opened(edge_id: String)
signal puzzle_solved(puzzle_id: String)
signal boss_phase(phase: int)
signal boss_defeated(first_clear: bool)
signal player_down
signal player_respawned(room_id: String)
signal room_entered(room_id: String)
signal said(text: String)

const DATA_PATH := "res://data/dungeons/void_glass_dungeon.json"
const PROGRESS_FILE := "user://void_glass_dungeon_progress.json"
const SAVE_VERSION := 1
const MAT_PATHS := {
	"room": "res://materials/void_room.tres", "indigo": "res://materials/void_room_indigo.tres",
	"violet": "res://materials/void_room_violet.tres", "teal": "res://materials/void_room_teal.tres",
}
const WALL_T := 0.5
const OPEN_W := 4.0
const OPEN_H := 4.0
const PASSAGE_THICK := 0.4
const GLASS_FIRST_CLEAR_ITEM := "lantern"
const FIRST_CLEAR_ID := "void_glass_dungeon:shatterwarden"
## The JSON does not say what a pressure plate does. Design used here: plate i advances pillar i and the LAST pillar by one
## colour (mod 3). With 2 plates and 3 pillars and target [1,2,0] the answer is plate A once, plate B twice.
const PILLAR_COLOURS := {"teal": Color(0.25, 0.9, 0.82), "violet": Color(0.75, 0.55, 1.0), "amber": Color(1.0, 0.72, 0.35)}

@export var data_path: String = DATA_PATH
@export var auto_tick: bool = true
@export var autosave_progress: bool = false
@export var debug_keys_enabled: bool = false
@export var apply_mood: bool = true
@export var use_drops: bool = true
@export var visuals: bool = true

var data: Dictionary = {}
var rooms: Dictionary = {}            ## id -> room Dictionary (from the data)
var edges: Dictionary = {}            ## id -> edge Dictionary
var player: Node3D
var active: bool = false
var built: bool = false
var current_room: String = ""
var run_seed: int = 1
var keys: Dictionary = {}             ## key id -> count
var visited: Dictionary = {}
var stories_read: Dictionary = {}
var checkpoint_room: String = ""
var checkpoint_pos: Vector3 = Vector3.ZERO
var deaths: int = 0
var falls: int = 0
var boss_done: bool = false
var boss_first_clear: bool = false
var split_mode: String = "A"
var secret_found: bool = false
var puzzle_done: bool = false
var pillar_values: Array[int] = []

var doors: Dictionary = {}            ## edge id -> DDoor
var foes: Dictionary = {}             ## slot id -> DFoe (creatures; the boss is under boss_node)
var chests: Dictionary = {}           ## slot id -> DChest
var key_pickups: Dictionary = {}      ## slot id -> DInteract
var gathers: Dictionary = {}          ## slot id -> DGather
var levers: Dictionary = {}           ## slot id -> bool pulled
var pillars: Array = []               ## DPillar
var plates: Array = []                ## DPlate
var bridges: Array = []               ## DBridge
var traps: Array = []                 ## DTrap
var split_tiles: Array = []           ## {layer, rect, nodes}
var boss_node: DBoss
var exit_doors: Array = []
var killed: Dictionary = {}           ## slot id -> true (creatures slain)
var chests_done: Dictionary = {}      ## slot id -> true
var keys_taken: Dictionary = {}       ## slot id -> true
var _pending_state: Dictionary = {}
var _tickers: Array = []
var _mats: Dictionary = {}
var _lights: Array = []               ## {node: Light3D, energy: float}
var _light_t: float = 0.0
var _safe_pos: Vector3 = Vector3.ZERO
var _safe_t: float = 0.0
var _lowest_y: float = 0.0
var _env: Environment
var _env_orig: Dictionary = {}
var _mood_goal: Dictionary = {}
var _combat: Node
var _split_cd: float = 0.0
var _clock: float = 0.0
var _boss_door_sealed: bool = false


# --- data and layout (pure, no scene needed) -------------------------------------------------------------------------------

func load_data() -> bool:
	if not FileAccess.file_exists(data_path):
		push_warning("DungeonRunner: no data file " + data_path)
		return false
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(data_path))
	if not (v is Dictionary):
		push_warning("DungeonRunner: data file is not a JSON object")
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


## World position and outward direction of a socket ("room.SOCKET").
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
	for i in range(1, pts.size()):
		total += pts[i].distance_to(pts[i - 1])
	var run := 0.0
	for i in pts.size():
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
		if bad.is_empty() or true:
			var p := edge_path(id)
			if p.size() < 2:
				bad.append("edge %s: no path" % id)
			else:
				for i in range(1, p.size()):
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


## Which room (id) a world position is in, "" when in a passage or outside. y is checked loosely.
func room_at(p: Vector3) -> String:
	for id: String in rooms:
		var rc := room_rect(id)
		var r: Dictionary = rooms[id]
		var y0 := float(r.get("y", 0.0))
		if rc.has_point(Vector2(p.x, p.z)) and p.y > y0 - 12.0 and p.y < y0 + float(r.get("h", 5.0)) + 1.0:
			if id == "hub" and p.y > 3.0 and p.y < 5.0 and false:
				continue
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
