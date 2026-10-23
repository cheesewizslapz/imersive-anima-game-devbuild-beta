extends Node
## Creature-behaviour checks (creature-behaviour fix, Claude, Oct 14, 2026). Run the scene
## res://tests/creature_behaviour/creature_behaviour_test.tscn (Godot MCP run_project, or headless:
##   godot --headless --path <project> res://tests/creature_behaviour/creature_behaviour_test.tscn ).
## No hub is loaded: flat ground at 0, the baked habitat map, a stub player and a small stand-in model.
## Checks:
##  1. tempers: every aggressive, territorial and ambush kind has flee_below 0 in monsters.json and never enters FLEE at
##     5 % health (after a hit, over the next frames, and when asked straight out); one fights on against a near player;
##     a defensive kind breaks off at 5 %; a passive kind runs when hit.
##  2. drops: a passive ambient critter is a combat target that the Drops autoload hooks; killed, its table is its
##     material table and every roll gives a crafting material; the same for a docile monster kind (dreamdeer).
##     Rolls use persist = false (nothing is written to any save), and Drops payouts are paused while the test kills.
##  3. smooth: a far monster and a far pack member (the spawner's far beat, 0.3 s) move every frame for 60 frames with an
##     even speed (no jumps), the far clip keeps looping (not frozen), and the beats are staggered.
##  4. bosses: the spawner always gives a boss the every-frame rate (even 500 m away), a near monster too, a far one the
##     slow beat; both bosses load their roam loop from data/life/boss_roams.json (ground-snapped), are aggressive with no
##     flee; the demon's loop keeps out of the quest-trail circle; a boss walks off toward its first waypoint.
## Prints CB lines, writes tests/creature_behaviour/creature_behaviour_result.txt, quits with 0 = pass.

const Hab := preload("res://scripts/ambient/habitat_map.gd")
const Monster := preload("res://scripts/ambient/ambient_monster.gd")
const Pack := preload("res://scripts/ambient/ambient_pack.gd")
const Life := preload("res://scripts/ambient/ambient_life.gd")
const STANDIN := "res://tests/creature_behaviour/standin_beast.tscn"
const NEVER := ["aggressive", "territorial", "ambush"]
const MATS := ["mat_leather", "mat_hide", "mat_bone", "mat_chitin", "feather", "feather_dusk", "feather_sky", "scale",
	"scale_glimmer", "crystal", "crystal_shard_teal", "crystal_shard_amber"]
const FLEE := 6


class StubPlayer extends Node3D:
	var hits: Array = []

	func _ready() -> void:
		add_to_group(&"player")
		var g := Node.new()
		g.name = "god_mode"
		add_child(g)

	func take_hit(hit: Dictionary) -> void:
		hits.append(hit)

	func is_alive() -> bool:
		return true


var fails: int = 0
var lines: PackedStringArray = PackedStringArray()
var hab: RefCounted
var world: Node3D
var stub: StubPlayer
var zone: Dictionary = {}
var far: Vector3 = Vector3(3000.0, 0.0, 3000.0)


func _ready() -> void:
	get_tree().create_timer(150.0).timeout.connect(func() -> void:
		_check(false, "the test finished within 150 s")
		_finish())
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	var s := "CB %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail]
	print(s)
	lines.append(s)


func _json(p: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}


func _run() -> void:
	hab = Hab.new()
	hab.call("load_file")
	hab.set("terrain_data", null)   # flat ground at 0 (no hub here)
	zone = hab.call("find_zone", "west_jungle")
	_check(not zone.is_empty(), "the test zone (west_jungle) exists")
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	stub = StubPlayer.new()
	world.add_child(stub)
	stub.global_position = far
	var kinds: Dictionary = _json("res://data/life/monsters.json").get("kinds", {})
	await _flee_tests(kinds)
	await _drop_tests(kinds)
	await _smooth_tests(kinds)
	await _boss_tests(kinds)
	_finish()


func _monster(k: String, c: Dictionary, z: Dictionary) -> Node3D:
	var m: Node3D = Monster.new()
	world.add_child(m)
	m.call("setup", k, c, z, hab, "", 7, 0.05)
	return m


# --- 1. tempers ------------------------------------------------------------------------------------------------------------

func _flee_tests(kinds: Dictionary) -> void:
	var data_bad: Array = []
	var fled: Array = []
	var asked: Array = []
	var n := 0
	for k: String in kinds:
		var c: Dictionary = kinds[k]
		if not str(c.get("temper", "")) in NEVER:
			continue
		n += 1
		if float(c.get("flee_below", 1.0)) != 0.0:
			data_bad.append(k)
		var m := _monster(k, c, zone)
		m.call("take_hit", {"amount": float(m.get("max_hp")) * 0.95, "kind": "heavy", "source": stub, "dir": Vector3(0, 0, 1), "stagger": 0.3})
		var f := int(m.get("state")) == FLEE
		for _i in 20:
			await get_tree().process_frame
			f = f or int(m.get("state")) == FLEE
		if f:
			fled.append(k)
		m.call("_enter", FLEE, 5.0)
		if int(m.get("state")) == FLEE:
			asked.append(k)
		m.queue_free()
	_check(data_bad.is_empty(), "every aggressive / territorial / ambush kind has flee_below 0 in monsters.json", "%d kinds; bad %s" % [n, str(data_bad)])
	_check(n > 0 and fled.is_empty(), "none of them flees at 5 % health after a hit", "%d kinds; fled %s" % [n, str(fled)])
	_check(asked.is_empty(), "asked straight out to flee, a never-flee kind refuses (the FLEE guard)", str(asked))
	# one aggressive kind fights on at 5 % against a player standing next to it
	var rk := "razor_raptor" if kinds.has("razor_raptor") else "shardfang"
	var m2 := _monster(rk, kinds[rk], zone)
	stub.global_position = m2.global_position + Vector3(0.0, 0.0, 4.0)
	m2.call("take_hit", {"amount": float(m2.get("max_hp")) * 0.95, "kind": "heavy", "source": stub, "dir": Vector3(0, 0, 1), "stagger": 0.3})
	var a0 := int(m2.get("attacks_made"))
	var ever_fled := false
	for _i in 240:
		await get_tree().process_frame
		stub.global_position = m2.global_position + Vector3(sin(m2.rotation.y), 0.0, cos(m2.rotation.y)) * 1.6
		ever_fled = ever_fled or int(m2.get("state")) == FLEE
	_check(not ever_fled and int(m2.get("attacks_made")) > a0, "an aggressive %s at 5 %% health keeps attacking a near player (never FLEE)" % rk,
		"attacks %d -> %d, hp %.0f / %.0f" % [a0, int(m2.get("attacks_made")), float(m2.get("hp")), float(m2.get("max_hp"))])
	m2.queue_free()
	stub.global_position = far
	# a defensive kind may break off below 10 %; a passive kind runs when hit
	var dk := ""
	var pk := ""
	for k: String in kinds:
		var t := str((kinds[k] as Dictionary).get("temper", ""))
		if dk == "" and t == "defensive":
			dk = k
		if pk == "" and t == "passive":
			pk = k
	if dk != "":
		var d := _monster(dk, kinds[dk], zone)
		d.call("take_hit", {"amount": float(d.get("max_hp")) * 0.5, "kind": "heavy", "source": stub, "dir": Vector3(0, 0, 1), "stagger": 0.3})
		var half := int(d.get("state")) != FLEE
		d.call("take_hit", {"amount": float(d.get("max_hp")) * 0.45, "kind": "heavy", "source": stub, "dir": Vector3(0, 0, 1), "stagger": 0.3})
		_check(half and int(d.get("state")) == FLEE, "a defensive kind (%s) fights at 50 %% and breaks off at 5 %%" % dk, "state %d" % int(d.get("state")))
		d.queue_free()
	if pk != "":
		var p := _monster(pk, kinds[pk], zone)
		p.call("take_hit", {"amount": 1.0, "kind": "light", "source": stub, "dir": Vector3(0, 0, 1), "stagger": 0.0})
		_check(int(p.get("state")) == FLEE, "a passive kind (%s) runs when hit" % pk, "state %d" % int(p.get("state")))
		p.queue_free()
	await get_tree().process_frame


# --- 2. drops --------------------------------------------------------------------------------------------------------------

func _all_mats(drops: Node, key: String, rolls: int) -> Array:
	var empty := 0
	var other: Array = []
	var seen: Dictionary = {}
	for _i in rolls:
		var res: Dictionary = drops.call("roll_table", key, -1, 0.0, {"persist": false, "pity": false})
		var items: Array = res.get("items", [])
		if items.is_empty():
			empty += 1
		for it: Dictionary in items:
			var id := str(it.get("id", ""))
			seen[id] = int(seen.get(id, 0)) + int(it.get("count", 1))
			if not id in MATS:
				other.append(id)
	return [empty, other, seen]


func _drop_tests(kinds: Dictionary) -> void:
	var drops := get_node_or_null(^"/root/Drops")
	_check(drops != null, "the Drops autoload is running")
	if drops == null:
		return
	var ak := _json("res://data/life/ambient_kinds.json")
	var c: Dictionary = ((ak.get("creatures", {}) as Dictionary).get("grazer", {}) as Dictionary).duplicate(true)
	c["habitat"] = "any_dry"
	var pack: Node3D = Pack.new()
	world.add_child(pack)
	pack.call("setup", "grazer", c, Hab.v3(zone.get("centre", [0, 0, 0])), hab, STANDIN, 1, 11, 0.05)
	var mem: Array = pack.get("members")
	_check(mem.size() == 1, "a grazer pack with one member (the stand-in model)")
	if mem.is_empty():
		return
	var cr: Node3D = mem[0]["node"]
	await get_tree().process_frame
	await get_tree().process_frame
	var hooked: Dictionary = drops.get("_hooked")
	_check(cr.is_in_group(&"combat_target") and cr.has_method("take_hit") and cr.has_signal("died"), "a passive ambient critter is a combat target", cr.name)
	_check(hooked.has(cr.get_instance_id()), "the Drops autoload listens for its death")
	var key := str(drops.call("table_for", cr))
	_check(key == str(c.get("drop_table", "?")) and bool(drops.call("has_table", key)), "its drop table is its material table", key)
	# hit once: it runs; kill it (Drops payouts paused, so nothing goes into a real character's bag)
	cr.call("take_hit", {"amount": 1.0, "kind": "light", "source": stub, "dir": Vector3(0, 0, 1)})
	_check(float(cr.get("flee_t")) > 0.0, "hit, it runs off", "flee %.1f s" % float(cr.get("flee_t")))
	var was := bool(drops.get("enabled"))
	drops.set("enabled", false)
	var died := [0]
	cr.connect("died", func(_t: Node) -> void: died[0] += 1)
	cr.call("take_hit", {"amount": 9999.0, "kind": "heavy", "source": stub, "dir": Vector3(0, 0, 1)})
	drops.set("enabled", was)
	_check(died[0] == 1 and not bool(cr.call("is_alive")), "it can be killed (died sent)")
	var r: Array = _all_mats(drops, key, 40)
	_check(int(r[0]) == 0 and (r[1] as Array).is_empty(), "killed, a passive critter drops a crafting material (40 rolls of %s)" % key, JSON.stringify(r[2]))
	var total := 0
	for v: Variant in (r[2] as Dictionary).values():
		total += int(v)
	_check(total <= 40 * 3, "the amounts stay modest", "%d items in 40 kills" % total)
	# a docile monster kind
	if kinds.has("dreamdeer"):
		var dm := _monster("dreamdeer", kinds["dreamdeer"], zone)
		var dkey := str(drops.call("table_for", dm))
		var r2: Array = _all_mats(drops, dkey, 30)
		_check(dkey == "dreamdeer" and int(r2[0]) == 0 and (r2[1] as Array).is_empty(), "a docile monster (dreamdeer) drops crafting materials", "%s %s" % [dkey, JSON.stringify(r2[2])])
		dm.queue_free()
	# every material item exists
	var inv := get_node_or_null(^"/root/Inventory")
	if inv and inv.has_method("item"):
		var missing: Array = []
		for id: String in MATS:
			if (inv.call("item", id) as Dictionary).is_empty():
				missing.append(id)
		_check(missing.is_empty(), "every material item has a record (name, picture)", str(missing))
	pack.queue_free()
	await get_tree().process_frame


# --- 3. smooth far movement ------------------------------------------------------------------------------------------------

## A point `dist` m away that the straight walk to stays on walkable ground.
func _walk_goal(from: Vector3, dist: float, want: String) -> Vector3:
	for k in 16:
		var a := float(k) * TAU / 16.0
		var ok := true
		for s in 20:
			var q := from + Vector3(cos(a), 0.0, sin(a)) * dist * float(s + 1) / 20.0
			if (want == "" and hab.call("habitat", q.x, q.z) == "") or (want != "" and not bool(hab.call("matches", q.x, q.z, want))):
				ok = false
				break
		if ok:
			return from + Vector3(cos(a), 0.0, sin(a)) * dist
	return from


## Steps per frame -> [moving frames, max speed / median speed, total metres].
func _smooth(samples: Array, deltas: Array) -> Array:
	var speeds: Array = []
	var moving := 0
	var total := 0.0
	for i in range(1, samples.size()):
		var st := LifeUtil.flat_distance(samples[i], samples[i - 1])
		total += st
		if st > 0.0001:
			moving += 1
		speeds.append(st / maxf(float(deltas[i]), 0.0001))
	var sorted := speeds.duplicate()
	sorted.sort()
	var med := float(sorted[int(sorted.size() / 2.0)]) if not sorted.is_empty() else 0.0
	var mx := float(sorted[-1]) if not sorted.is_empty() else 0.0
	return [moving, mx / maxf(med, 0.0001), total]


func _smooth_tests(kinds: Dictionary) -> void:
	stub.global_position = far
	# a far monster on the 0.3 s beat, walking to a goal 40 m off
	var mk := "rift_hound" if kinds.has("rift_hound") else str(kinds.keys()[0])
	var m := _monster(mk, kinds[mk], zone)
	m.call("set_lod", false, 0.3, true)
	m.set("_goal", _walk_goal(m.global_position, 40.0, ""))
	m.set("_t", 0.0)
	for _i in 30:
		await get_tree().process_frame   # past its first beat
	var pos: Array = []
	var dts: Array = []
	for _i in 61:
		await get_tree().process_frame
		pos.append(m.global_position)
		dts.append(get_process_delta_time())
	var r := _smooth(pos, dts)
	_check(int(r[0]) >= 57 and float(r[1]) < 2.5 and float(r[2]) > 0.3, "a far monster (0.3 s beat) moves every frame with an even speed over 60 frames",
		"moving frames %d / 60, max/median speed %.2f, %.2f m" % [int(r[0]), float(r[1]), float(r[2])])
	_check(not bool(m.get("lod_full")) and int(m.call("animated_count")) == 0 and int(m.call("cheap_count")) == 1, "it counts as a cheap far animation, not a full one")
	# a far pack member
	var ak := _json("res://data/life/ambient_kinds.json")
	var c: Dictionary = ((ak.get("creatures", {}) as Dictionary).get("grazer", {}) as Dictionary).duplicate(true)
	c["habitat"] = "any_dry"
	c["speed"] = 1.2
	var pack: Node3D = Pack.new()
	world.add_child(pack)
	pack.call("setup", "grazer", c, Hab.v3(zone.get("centre", [0, 0, 0])), hab, STANDIN, 3, 21, 0.05)
	pack.call("set_lod", false, 0.3, true)
	var mem: Array = pack.get("members")
	var accs: Dictionary = {}
	for e: Dictionary in mem:
		accs[snappedf(float(e["acc"]), 0.001)] = true
	_check(mem.size() == 3 and accs.size() == 3, "pack members think on staggered beats (no group lurch)", str(accs.keys()))
	var e0: Dictionary = mem[0]
	var cr: Node3D = e0["node"]
	e0["goal"] = _walk_goal(cr.global_position, 40.0, "any_dry")
	e0["wait"] = 0.0
	for _i in 30:
		await get_tree().process_frame
	var body := (e0["model"] as Node3D).get_node_or_null(^"Body") as Node3D
	var pos2: Array = []
	var dts2: Array = []
	var ys: Dictionary = {}
	for _i in 61:
		await get_tree().process_frame
		pos2.append(cr.global_position)
		dts2.append(get_process_delta_time())
		if body:
			ys[snappedf(body.position.y, 0.001)] = true
	var r2 := _smooth(pos2, dts2)
	_check(int(r2[0]) >= 57 and float(r2[1]) < 2.5 and float(r2[2]) > 0.3, "a far pack member (0.3 s beat) moves every frame with an even speed over 60 frames",
		"moving frames %d / 60, max/median speed %.2f, %.2f m" % [int(r2[0]), float(r2[1]), float(r2[2])])
	_check(ys.size() >= 3, "its walk clip keeps looping far away (cheap advance, not frozen)", "%d distinct poses" % ys.size())
	m.queue_free()
	pack.queue_free()
	await get_tree().process_frame


# --- 4. bosses -------------------------------------------------------------------------------------------------------------

func _boss_tests(kinds: Dictionary) -> void:
	var roams := _json("res://data/life/boss_roams.json").get("bosses", {}) as Dictionary
	for k: String in ["world_boss_dragon", "world_boss_demon"]:
		if not kinds.has(k):
			_check(false, "%s is in monsters.json" % k)
			continue
		var c: Dictionary = kinds[k]
		_check(str(c.get("temper")) == "aggressive" and float(c.get("flee_below", 1.0)) == 0.0, "%s is aggressive with no flee" % k)
		var rc: Dictionary = roams.get(k, {})
		var h: Array = rc.get("home", [0, 0])
		var b := _monster(k, c, {"id": "test_" + k, "centre": [float(h[0]), 0.0, float(h[1])], "radius": 100.0})
		var route: Array = b.get("_route")
		var all_snapped := true
		for w: Vector3 in route:
			all_snapped = all_snapped and absf(w.y - float(hab.call("ground_y", w.x, w.z))) < 0.01
		_check(route.size() >= 3 and route.size() == (rc.get("loop", []) as Array).size() and all_snapped, "%s loads its roam loop (%d waypoints, ground-snapped)" % [k, route.size()])
		b.call("set_lod", false, 0.3, true)
		_check(not bool(b.call("_lod_calm")), "%s never drops to the slow beat (thinks every frame)" % k)
		if k == "world_boss_demon":
			var bad: Array = []
			for q: Dictionary in rc.get("quiet_zones", []):
				var qc: Array = q.get("centre", [0, 0])
				var cc := Vector3(float(qc[0]), 0.0, float(qc[1]))
				var pts: Array = [Vector3(float(h[0]), 0.0, float(h[1]))]
				pts.append_array(route)
				pts.append(Vector3(float(h[0]), 0.0, float(h[1])))
				for i in range(1, pts.size()):
					for s in 21:
						var p: Vector3 = (pts[i - 1] as Vector3).lerp(pts[i], float(s) / 20.0)
						if LifeUtil.flat_distance(p, cc) < float(q.get("no_enter_m", 0.0)):
							bad.append([i, s])
			_check(bad.is_empty(), "the demon's loop (home -> waypoints -> home) keeps out of the quest-trail circle", str(bad.slice(0, 4)))
		# walks off toward its first waypoint when the home wander ends
		b.set("_home_t", 0.0)
		var w0: Vector3 = route[0] if not route.is_empty() else b.global_position
		var d0 := LifeUtil.flat_distance(b.global_position, w0)
		for _i in 120:
			await get_tree().process_frame
		var d1 := LifeUtil.flat_distance(b.global_position, w0)
		_check(int(b.get("_route_i")) >= 0 and d1 < d0 - 0.5, "%s walks off toward its first waypoint" % k, "%.1f -> %.1f m" % [d0, d1])
		b.queue_free()
	# the spawner's level of detail: a boss 500 m away and a monster 30 m away run every frame; one 200 m away is on the slow beat
	var al: Node3D = Life.new()
	al.set("budget", _json("res://data/life/ambient_budget.json"))
	var boss := _monster("world_boss_dragon", kinds["world_boss_dragon"], {"id": "b", "centre": [500.0, 0.0, 0.0], "radius": 50.0})
	var near := _monster("rift_hound", kinds["rift_hound"], {"id": "n", "centre": [30.0, 0.0, 0.0], "radius": 5.0})
	var fm := _monster("rift_hound", kinds["rift_hound"], {"id": "f", "centre": [200.0, 0.0, 0.0], "radius": 5.0})
	boss.global_position = Vector3(500.0, 0.0, 0.0)
	near.global_position = Vector3(30.0, 0.0, 0.0)
	fm.global_position = Vector3(200.0, 0.0, 0.0)
	al.set("monsters", {"b": boss, "n": near, "f": fm})
	al.call("_animate_nearest", Vector3.ZERO)
	var bd: Dictionary = al.get("budget")
	_check(bool(boss.get("lod_full")) and bool(near.get("lod_full")) and not bool(fm.get("lod_full")) and bool(fm.get("lod_anim"))
		and is_equal_approx(float(fm.get("lod_interval")), float(bd.get("far_interval_s", 0.3))),
		"the spawner: boss at 500 m and monster at 30 m every frame, monster at 200 m on the slow beat with its clip on",
		"boss %s near %s far %s (%.2f s)" % [str(boss.get("lod_full")), str(near.get("lod_full")), str(fm.get("lod_full")), float(fm.get("lod_interval"))])
	al.set("monsters", {})
	al.free()
	boss.queue_free()
	near.queue_free()
	fm.queue_free()
	await get_tree().process_frame


func _finish() -> void:
	var res := "CB RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails]
	print(res)
	lines.append(res)
	var f := FileAccess.open("res://tests/creature_behaviour/creature_behaviour_result.txt", FileAccess.WRITE)
	if f:
		f.store_string("\n".join(lines) + "\n")
		f.close()
	get_tree().quit(0 if fails == 0 else 1)
