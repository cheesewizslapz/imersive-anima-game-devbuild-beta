extends SceneTree
## Canon dungeons test (build-1-40 task D4, 2026-10-19). Prefix CDUNGEON, tier core.
## For D13, D01, D02 and D03 (res://data/dungeons/canon/<ID>.json, written by tools/canon_dungeon_to_runner.py):
##   - the file loads into the DungeonRunner layout code headless and its own validate() finds no problem;
##   - rooms do not overlap, openings fit their walls, passages stay out of rooms they do not join;
##   - every room connects; the boss room is reachable without the clear-triggered shortcut;
##   - there is an entrance (with the spawn), the three canon checkpoints and an exit;
##   - every slot stands inside its room; every encounter creature and boss exists (canon ids, or a listed stand-in);
##   - res://data/campaign/dungeon_encounters.json matches the slots, and each boss has a 3-phase attack timeline.
## Layout code: the retired runner (_to_delete/scripts/dungeon/dungeon_runner.gd, incomplete) is no longer read. Since B8
## (2026-10-20) the layout helpers live in res://scripts/campaign/dungeon_instance.gd (copied from the runner). The test
## compiles that script's pure layout section ("# --- data and layout", from func load_data to the next "# ---" marker)
## into a RefCounted helper, so it needs no scene or autoload. Writes nothing. Last line: CDUNGEON RESULT PASS|FAIL.
##   python -I tests/run_suite.py --job canon_dungeons

## B8 (2026-10-20): the dungeon instance holds the layout helpers; nothing is read from _to_delete any more.
const RUNNER_PATH := "res://scripts/campaign/dungeon_instance.gd"
const ENC_PATH := "res://data/campaign/dungeon_encounters.json"
const CANON_CREATURES := "res://data/canon/creatures.json"
const CANON_SPECIALS := "res://data/canon/special_encounter_actors.json"
const IDS := ["D13", "D01", "D02", "D03"]
const CANON_CHECKPOINTS := ["entrance", "secured mid-route", "pre-boss"]
const OPEN_HALF := 3.0      ## half of the canon 6 m entry width
const PASSAGE_PAD := 2.0    ## passages keep at least this far from rooms they do not join
const SLOT_MARGIN := 1.0
const TEST_DIR := "user://test_canon_dungeons"

var fails := 0
var _runner_kind := ""
var _runner_file := ""


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("CDUNGEON %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


## Keep player data out of reach (nothing here saves, but autoloads may).
func _isolate() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(TEST_DIR + "/saves"))
	var roster := root.get_node_or_null("CharacterRoster")
	if roster != null:
		roster.set("path", TEST_DIR + "/roster.json")
	var saves := root.get_node_or_null("SaveManager")
	if saves != null:
		saves.set("save_dir", TEST_DIR + "/saves/")
		saves.set("autosave_enabled", false)


## A fresh object with the runner's layout API (load_data, validate, room_rect, socket_world, edge_path, room_at, slot_world).
func _runner_source() -> String:
	for p: String in [RUNNER_PATH]:
		if FileAccess.file_exists(p):
			var t := FileAccess.get_file_as_string(p)
			if not t.is_empty():
				_runner_file = p
				return t
	return ""


func _layout() -> Object:
	var src := _runner_source()
	if _runner_file == RUNNER_PATH and src.contains("\nfunc build(") and src.contains("class DBoss"):
		var real: Script = load(RUNNER_PATH)
		if real != null and real.can_instantiate():
			_runner_kind = "real DungeonRunner"
			return real.new()
	var i := src.find("\nfunc load_data(")
	if i < 0:
		return null
	var j := src.find("\n# ---", i)
	var body := src.substr(i) if j < 0 else src.substr(i, j - i)
	var gs := GDScript.new()
	gs.source_code = ("extends RefCounted\nvar data_path: String = \"\"\nvar data: Dictionary = {}\nvar rooms: Dictionary = {}\n"
			+ "var edges: Dictionary = {}\nvar _lowest_y: float = 0.0\nvar run_seed: int = 1\n" + body)
	if gs.reload() != OK:
		return null
	_runner_kind = "layout section of " + _runner_file
	return gs.new()


func _seg_hits(p: Vector3, q: Vector3, r: Rect2) -> bool:
	var x0 := minf(p.x, q.x)
	var x1 := maxf(p.x, q.x)
	var z0 := minf(p.z, q.z)
	var z1 := maxf(p.z, q.z)
	return x0 < r.end.x and x1 > r.position.x and z0 < r.end.y and z1 > r.position.y


func _run() -> void:
	await process_frame
	_isolate()
	var src := _runner_source()
	print("CDUNGEON INFO runner source %s: %d lines, build() %s" % [_runner_file if _runner_file != "" else "NOT FOUND", src.count("\n"),
			"present" if src.contains("\nfunc build(") else "MISSING (file is incomplete; see header)"])
	var enc: Variant = _json(ENC_PATH)
	_check(enc is Dictionary and (enc as Dictionary).has("dungeons"), "dungeon_encounters.json loads")
	if not (enc is Dictionary):
		_finish()
		return
	var e_all: Dictionary = enc
	# canon ids: the imported canon files when present, else the id lists the converter copied from canon
	var canon_ids: Dictionary = {}
	var id_source := "dungeon_encounters.json canon id lists"
	var cr: Variant = _json(CANON_CREATURES)
	var sp: Variant = _json(CANON_SPECIALS)
	if cr is Array and sp is Array:
		id_source = "res://data/canon creatures + special_encounter_actors"
		for row: Dictionary in (cr as Array) + (sp as Array):
			canon_ids[str(row["id"])] = true
	else:
		for cid: Variant in (e_all.get("canon_creature_ids", []) as Array) + (e_all.get("canon_special_actor_ids", []) as Array):
			canon_ids[str(cid)] = true
	var stand_ins: Dictionary = e_all.get("provisional_actors", {})
	print("CDUNGEON INFO creature ids checked against %s (%d ids); %d stand-in actors" % [id_source, canon_ids.size(), stand_ins.size()])
	_check(canon_ids.has("CR001") and canon_ids.has("ENEMY_SMUGGLER_LIEUTENANT"), "canon id list is filled")
	var e_d: Dictionary = e_all.get("dungeons", {})
	_check(e_d.size() == IDS.size() and IDS.all(func(x: String) -> bool: return e_d.has(x)), "encounters cover D13, D01, D02, D03", str(e_d.keys()))

	for did: String in IDS:
		_dungeon(did, e_d.get(did, {}), canon_ids, stand_ins)
	print("CDUNGEON INFO layout code used: " + _runner_kind)
	_finish()


func _dungeon(did: String, de: Dictionary, canon_ids: Dictionary, stand_ins: Dictionary) -> void:
	var path := "res://data/dungeons/canon/%s.json" % did
	var g := _layout()
	_check(g != null, did + ": runner layout code compiles")
	if g == null:
		return
	g.set("data_path", path)
	var loaded: bool = g.call("load_data")
	_check(loaded, did + ": loads into the runner", path)
	if not loaded:
		return
	var data: Dictionary = g.get("data")
	var rooms: Dictionary = g.get("rooms")
	var edges: Dictionary = g.get("edges")
	var bad: PackedStringArray = g.call("validate")
	_check(bad.is_empty(), did + ": runner validate() finds no problem", str(bad))
	_check(str(data.get("id", "")) == did and rooms.size() == 4, did + ": 4 canon rooms", "%d rooms" % rooms.size())

	# geometry
	var ids: Array = rooms.keys()
	var overlaps := PackedStringArray()
	for a in ids.size():
		for b in range(a + 1, ids.size()):
			var ra: Rect2 = g.call("room_rect", ids[a])
			if ra.intersects(g.call("room_rect", ids[b])):
				overlaps.append("%s/%s" % [ids[a], ids[b]])
	_check(overlaps.is_empty(), did + ": rooms do not overlap", str(overlaps))
	var bad_sockets := PackedStringArray()
	for rid: String in rooms:
		var r: Dictionary = rooms[rid]
		var s_xz: Array = r["s"]
		for s: Dictionary in r.get("sockets", []):
			var wall := float(s_xz[1]) if str(s["side"]) in ["E", "W"] else float(s_xz[0])
			if absf(float(s.get("off", 0.0))) + OPEN_HALF > wall * 0.5:
				bad_sockets.append("%s.%s" % [rid, s["id"]])
	_check(bad_sockets.is_empty(), did + ": every 6 m opening fits its wall", str(bad_sockets))
	var clash := PackedStringArray()
	for eid: String in edges:
		var e: Dictionary = edges[eid]
		var ends := [str(e["a"]).split(".")[0], str(e["b"]).split(".")[0]]
		var p: PackedVector3Array = g.call("edge_path", eid)
		for i in range(1, p.size()):
			for rid: String in rooms:
				var rr: Rect2 = g.call("room_rect", rid)
				rr = rr.grow(-0.1) if rid in ends else rr.grow(PASSAGE_PAD)
				if _seg_hits(p[i - 1], p[i], rr):
					clash.append("%s seg %d x %s" % [eid, i, rid])
	_check(clash.is_empty(), did + ": passages stay out of rooms they do not join", str(clash))

	# connectivity
	var adj: Dictionary = {}
	var adj_main: Dictionary = {}
	for eid: String in edges:
		var e: Dictionary = edges[eid]
		var a := str(e["a"]).split(".")[0]
		var b := str(e["b"]).split(".")[0]
		for pair: Array in [[a, b], [b, a]]:
			(adj.get_or_add(pair[0], []) as Array).append(pair[1])
			if not bool(e.get("requires_clear", false)):
				(adj_main.get_or_add(pair[0], []) as Array).append(pair[1])
	var start := str(data.get("start_room", ""))
	var all_reach := _reach(adj, start)
	_check(all_reach.size() == rooms.size(), did + ": every room connects", "%d of %d reached from %s" % [all_reach.size(), rooms.size(), start])
	var boss_room := str(data.get("boss_room", ""))
	_check(_reach(adj_main, start).has(boss_room), did + ": boss room reachable without the shortcut")
	for eid: String in edges:
		var e: Dictionary = edges[eid]
		if bool(e.get("requires_clear", false)):
			var from := str(e.get("open_from", ""))
			var lever := _slot(rooms.get(from, {}), func(s: Dictionary) -> bool: return str(s.get("type", "")) == "lever" and str(s.get("opens", "")) == eid)
			_check(str(e.get("kind", "")) == "oneway" and not lever.is_empty(), did + ": shortcut %s opens from %s by a clear-gated lever" % [eid, from])

	# entrance, checkpoints, exit
	var ent: Dictionary = data.get("entrance", {})
	var ent_slot := _slot(rooms.get(str(ent.get("room", "")), {}), func(s: Dictionary) -> bool: return str(s.get("id", "")) == str(ent.get("slot", "")) and str(s.get("type", "")) == "entrance")
	var spawn: Dictionary = data.get("spawn", {})
	var sp_at: Array = spawn.get("at", [0, 0])
	var sp_world := Vector3.ZERO
	if rooms.has(str(spawn.get("room", ""))):
		sp_world = g.call("room_origin", str(spawn["room"])) + Vector3(float(sp_at[0]), 0.0, float(sp_at[1]))
	_check(str(ent.get("room", "")) == start and not ent_slot.is_empty() and str(g.call("room_at", sp_world + Vector3(0, 0.5, 0))) == start,
			did + ": entrance and spawn in the start room", start)
	var cps: Array = data.get("checkpoints", [])
	var canon_cps: Array = (data.get("canon", {}) as Dictionary).get("checkpoints", [])
	_check(canon_cps == CANON_CHECKPOINTS, did + ": canon checkpoint list carried over", str(canon_cps))
	for cp_name: String in CANON_CHECKPOINTS:
		var cp: Dictionary = {}
		for c: Dictionary in cps:
			if str(c.get("id", "")) == cp_name:
				cp = c
		var rest := _slot(rooms.get(str(cp.get("room", "")), {}), func(s: Dictionary) -> bool: return str(s.get("id", "")) == str(cp.get("slot", "")) and str(s.get("type", "")) == "rest" and str(s.get("checkpoint", "")) == cp_name)
		_check(not rest.is_empty(), did + ": checkpoint '%s' is a rest slot" % cp_name, str(cp.get("room", "?")))
	var ex: Dictionary = data.get("exit", {})
	var ex_slot := _slot(rooms.get(str(ex.get("room", "")), {}), func(s: Dictionary) -> bool: return str(s.get("id", "")) == str(ex.get("slot", "")) and str(s.get("type", "")) == "exit")
	_check(not ex_slot.is_empty() and all_reach.has(str(ex.get("room", ""))), did + ": exit exists and is reachable", str(ex.get("room", "?")))

	# slots inside rooms; creatures and boss exist
	var outside := PackedStringArray()
	var unknown := PackedStringArray()
	var creature_slots: Dictionary = {}
	var boss_slots := 0
	var cdefs: Dictionary = data.get("creatures", {})
	var bdefs: Dictionary = data.get("boss", {})
	for rid: String in rooms:
		var rr: Rect2 = g.call("room_rect", rid)
		rr = rr.grow(-SLOT_MARGIN)
		for s: Dictionary in (rooms[rid] as Dictionary).get("slots", []):
			var w: Vector3 = g.call("slot_world", rid, s)
			if not rr.has_point(Vector2(w.x, w.z)):
				outside.append(str(s["id"]))
			match str(s.get("type", "")):
				"creature":
					var k := str(s.get("kind", ""))
					creature_slots[rid] = int(creature_slots.get(rid, 0)) + 1
					if not cdefs.has(k) or not (canon_ids.has(k) or stand_ins.has(k)):
						unknown.append(k)
				"boss":
					var b := str(s.get("boss", ""))
					if rid == boss_room:
						boss_slots += 1
					if not bdefs.has(b) or not canon_ids.has(b):
						unknown.append(b)
	_check(outside.is_empty(), did + ": every slot stands inside its room", str(outside))
	_check(unknown.is_empty(), did + ": every creature and boss exists", str(unknown))
	_check(boss_slots == 1 and bdefs.has(str(data.get("boss_id", ""))), did + ": one boss in the boss room", str(data.get("boss_id", "")))

	# encounters file agrees with the slots
	var er: Dictionary = de.get("rooms", {})
	_check(er.size() == rooms.size() and rooms.keys().all(func(x: String) -> bool: return er.has(x)), did + ": encounters list every room")
	var mismatch := PackedStringArray()
	for rid: String in er:
		var room_e: Dictionary = er[rid]
		var n := 0
		for e: Dictionary in room_e.get("encounters", []):
			n += int(e.get("count", 0))
			if not cdefs.has(str(e.get("creature", ""))) or int(e.get("level", 0)) <= 0:
				mismatch.append("%s %s" % [rid, e.get("creature", "?")])
		if n != int(creature_slots.get(rid, 0)):
			mismatch.append("%s count %d vs %d slots" % [rid, n, int(creature_slots.get(rid, 0))])
	_check(mismatch.is_empty(), did + ": encounter creatures and counts match the slots", str(mismatch))
	var be: Variant = (er.get(boss_room, {}) as Dictionary).get("boss")
	var tl_ok := be is Dictionary and str((be as Dictionary).get("creature", "")) == str(data.get("boss_id", ""))
	var tl_note := ""
	if tl_ok:
		var phases: Array = ((be as Dictionary).get("timeline", {}) as Dictionary).get("phases", [])
		tl_ok = phases.size() == 3 and is_equal_approx(float((phases[0] as Dictionary).get("from", 0.0)), 1.0)
		var last := 1.01
		for ph: Dictionary in phases:
			var to := float(ph.get("to", -1.0))
			tl_ok = tl_ok and to < last and to >= 0.0 and not (ph.get("moves", []) as Array).is_empty()
			last = to
			for m: Dictionary in ph.get("moves", []):
				tl_ok = tl_ok and float(m.get("tell_s", 0.0)) > 0.0 and float(m.get("recover_s", 0.0)) > 0.0
		tl_note = "%s, hp %d (x%s, %s)" % [(be as Dictionary).get("name", "?"), int((be as Dictionary).get("hp", 0)),
				str((be as Dictionary).get("hp_multiplier", "?")), str((be as Dictionary).get("multiplier_source", "?"))]
	_check(tl_ok, did + ": boss has a 3-phase attack timeline with tells and recoveries", tl_note)


func _slot(room: Dictionary, pred: Callable) -> Dictionary:
	for s: Dictionary in room.get("slots", []):
		if pred.call(s):
			return s
	return {}


func _reach(adj: Dictionary, start: String) -> Dictionary:
	var seen: Dictionary = {start: true}
	var queue: Array = [start]
	while not queue.is_empty():
		var cur: String = queue.pop_front()
		for nxt: String in adj.get(cur, []):
			if not seen.has(nxt):
				seen[nxt] = true
				queue.append(nxt)
	return seen


func _finish() -> void:
	print("CDUNGEON RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
