extends SceneTree
## Ambient life test (life_v3, Claude, Oct 11, 2026).
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_life_v3.gd
## Loads the hub, then moves the life spawner's focus (and the player) to the river, a lake, a far monster zone
## and the night valley, and checks: the right kinds appear within the caps; fish stay inside the water; things
## far behind are freed; nothing ambient comes within the clearing's keep-out (build-1-40 B0: the radius the spawner's
## keep-out rules guarantee, about 100 m; the 150 m count is INFO only). Then a monster fights a stub
## player: it notices, roars, winds up, hits through take_hit, is hit, flees, dies and comes back; and it leaves
## a flying stub alone. Counts live things and physics bodies near the clearing with and without the spawner.
## No script errors or warnings from our files. Prints LIFE3 lines; exit 0 = pass.

const SCENE := "res://scenes/hub/hub_main.tscn"
const Hab := preload("res://scripts/ambient/habitat_map.gd")
const Monster := preload("res://scripts/ambient/ambient_monster.gd")
const CLEARING := Vector3(0.0, 0.0, 26.0)


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, _error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		var text := "%s:%d %s %s" % [file, line, code, rationale]
		if text.contains("ambient") or text.contains("test_life_v3") or text.contains("life_v3"):
			ours.append(text)

	func _log_message(_message: String, _error: bool) -> void:
		pass


class StubPlayer extends Node3D:
	var hits: Array = []
	var flying: bool = false

	func _ready() -> void:
		add_to_group(&"player")
		var g := Node.new()
		g.name = "god_mode"
		add_child(g)

	func take_hit(hit: Dictionary) -> void:
		hits.append(hit)

	func is_alive() -> bool:
		return true


var catcher: Catcher = Catcher.new()
var fails: int = 0
var life: Node3D
var budget: Dictionary = {}
var over_cap: PackedStringArray = PackedStringArray()
var fish_out: int = 0
var fish_checks: int = 0
var keep_out_breaks: int = 0


func _initialize() -> void:
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("LIFE3 %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _run() -> void:
	await process_frame
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	for _i in 60:
		await physics_frame
	life = hub.get_node_or_null(^"AmbientLife") as Node3D
	_check(life != null, "the ambient spawner is in the hub")
	if life == null:
		_finish()
		return
	budget = life.get("budget")
	var hab: RefCounted = life.get("hab")
	_check(hab != null and bool(hab.get("ok")), "habitat map loaded", "terrain data %s" % (hab.get("terrain_data") != null))
	var player: Node3D = hub.get_node("Player")
	# 1) at the clearing: nothing ambient comes near; count live things and bodies with and without it
	for _i in 240:
		await process_frame
		_watch()
	var st: Dictionary = life.call("stats")
	var near := _near_clearing(hub, life)
	print("LIFE3 INFO clearing (150 m): animation players %d active %d, physics bodies %d; ambient within 150 m: %d animated, %d bodies; ambient overall %s" % [near[0], near[1], near[2], near[3], near[4], str(st)])
	# build-1-40 B0 (Oct 20, 2026): the old check counted ambient life within 150 m of the clearing, but monsters may
	# legally roam from monster_min_from_garage_m (130 m) of the old garage pad, which is only ~104 m from the clearing,
	# so it failed whenever a near-home monster wandered past (2 of 5 core runs on Oct 20). Now: the keep-out rules
	# themselves, and no ambient life inside the radius those rules guarantee (see _safe_radius).
	var keep := float(budget["monster_min_from_garage_m"])
	var inside: Array[String] = []
	for zid: String in (life.get("monsters") as Dictionary).keys():
		var mv: Variant = (life.get("monsters") as Dictionary)[zid]
		if not is_instance_valid(mv):
			continue
		var mp := (mv as Node3D).global_position
		if LifeUtil.flat_distance(mp, Vector3.ZERO) < keep - 1.0:
			inside.append("%s %.0f m" % [zid, LifeUtil.flat_distance(mp, Vector3.ZERO)])
	_check(inside.is_empty(), "every ambient monster stays outside the home keep-out (%.0f m from the old garage pad)" % keep, str(inside))
	var safe := _safe_radius()
	var near_safe := _near_clearing(hub, life, safe)
	_check(near_safe[3] == 0 and near_safe[4] == 0, "no ambient life or bodies within %.0f m of the clearing (the radius the keep-outs guarantee)" % safe, "animated %d bodies %d" % [near_safe[3], near_safe[4]])
	# 2) the river
	var river := _find_water(hab, "river", 350.0, 900.0)
	_check(river != Vector3.INF, "found a river spot", str(river))
	life.set("night_override", 0.0)   # by day
	await _go(player, river, 420)
	st = life.call("stats")
	_check(int(st["schools"]) >= 2 and int(st["fish"]) >= 4, "fish schools at the river", str(st["by_kind"]))
	var river_fish := 0
	for s: Node3D in life.get("schools"):
		if LifeUtil.flat_distance(s.global_position, river) < float(budget["fish_radius_m"]) * float(budget["free_beyond_factor"]) + 5.0:
			river_fish += 1
	_check(river_fish == int(st["schools"]), "every school is near the river spot", "%d of %d" % [river_fish, int(st["schools"])])
	_check(int((st["by_kind"] as Dictionary).get("wader", 0)) >= 1, "waders on the river bank", str(st["by_kind"]))
	var wet_monsters := 0
	for mm: Node3D in (life.get("monsters") as Dictionary).values():
		if not hab.is_dry(mm.global_position.x, mm.global_position.z):
			wet_monsters += 1
	_check(wet_monsters == 0, "no monster stands in the river (monsters roam the land everywhere now)", str(st["monsters"]))
	# 3) a lake (the fisher's camp): fish, the fisher, reeds and lilies
	var camp: Dictionary = hab.call("find_camp", "fisher_camp")
	var lake := Hab.v3(camp["pos"])
	await _go(player, lake + Vector3(0.0, 0.0, 6.0), 480)
	st = life.call("stats")
	_check(int(st["schools"]) >= 1, "fish in the lake", str(st["by_kind"]))
	var npcs: Dictionary = life.get("npcs")
	_check(npcs.has("fisher"), "the fisher sits at the lake camp", str(npcs.keys()))
	_check(int(st["flora_plants"]) > 0, "extra reeds and lilies on the far shore", "%d plants in %d chunks" % [int(st["flora_plants"]), int(st["flora_chunks"])])
	var far_left := 0
	for s: Node3D in life.get("schools"):
		if LifeUtil.flat_distance(s.global_position, river) < 60.0:
			far_left += 1
	_check(far_left == 0, "the river's fish were freed when far behind", "freed so far %d" % int(st["freed"]))
	if npcs.has("fisher"):
		var f: Node3D = npcs["fisher"]
		player.global_position = f.global_position + Vector3(2.5, 1.0, 0.0)
		for _i in 30:
			await process_frame
		_check(int(f.get("lines_said")) >= 1, "the fisher talks when the player comes close", "lines %d" % int(f.get("lines_said")))
	# 4) a far zone: a monster, no monster near home
	var zone: Dictionary = hab.call("find_zone", "west_jungle")
	var zc := Hab.v3(zone["centre"])
	await _go(player, zc + Vector3(60.0, 0.0, 0.0), 420)
	st = life.call("stats")
	_check(int(st["monsters"]) >= 1, "a monster lives in the far jungle zone", str((life.get("monsters") as Dictionary).keys()))
	var ok_far := true
	for m: Node3D in (life.get("monsters") as Dictionary).values():
		if m.global_position.length() < float(budget["monster_min_from_garage_m"]):
			ok_far = false
	_check(ok_far, "monsters stay outside the home keep-out (budget monster_min_from_garage_m)")
	# 5) the night valley: crawlers come out at night
	life.set("night_override", 1.0)
	var v: Dictionary = hab.get("valley")
	await _go(player, Hab.v3(v["pos"]), 480)
	st = life.call("stats")
	_check(int((st["by_kind"] as Dictionary).get("crawler", 0)) >= 1, "night crawlers in the night valley", str(st["by_kind"]))
	life.set("night_override", -1.0)
	_check(over_cap.is_empty(), "every count stayed within its cap", ", ".join(over_cap.slice(0, 5)))
	_check(fish_checks > 100 and fish_out == 0, "fish stayed inside the water", "%d out of %d school checks" % [fish_out, fish_checks])
	_check(keep_out_breaks == 0, "nothing ambient spawned in the clearing's keep-out", str(keep_out_breaks))
	# 6) back home: the far life is freed
	await _go(player, CLEARING + Vector3(0.0, 1.0, 0.0), 240)
	st = life.call("stats")
	# Oct 11 change: the near-home ring (near_*) zones keep monsters around the home perimeter on purpose; only far monsters must be freed.
	var far_monsters_left := 0
	for zid: String in (life.get("monsters") as Dictionary).keys():
		if not (zid.begins_with("near_") or zid.begins_with("roam_")):
			far_monsters_left += 1
	_check(int(st["packs"]) == 0 and int(st["schools"]) == 0 and int(st["npcs"]) == 0 and far_monsters_left == 0, "everything far behind is freed back at the clearing (near-home monsters stay)", str(st))
	var near2 := _near_clearing(hub, life)
	print("LIFE3 INFO clearing after the tour: animation players %d active %d, physics bodies %d" % [near2[0], near2[1], near2[2]])
	hub.queue_free()
	await process_frame
	await process_frame
	await _monster_test(hab)
	_finish()


## Moves the spawner's focus and the player to p, then runs n frames, watching caps and fish.
func _go(player: Node3D, p: Vector3, n: int) -> void:
	var hab: RefCounted = life.get("hab")
	var y: float = hab.call("ground_y", p.x, p.z)
	life.set("use_focus", true)
	life.set("focus", Vector3(p.x, y, p.z))
	player.global_position = Vector3(p.x, y + 1.0, p.z)
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
	for _i in n:
		await process_frame
		player.global_position = Vector3(p.x, y + 1.0, p.z)
		_watch()


func _watch() -> void:
	var st: Dictionary = life.call("stats")
	for k: Array in [["creatures", "max_creatures"], ["packs", "max_creature_groups"], ["schools", "max_fish_schools"], ["fish", "max_fish"],
			["monsters", "max_monsters"], ["npcs", "max_npcs"], ["animated", "max_animated"]]:
		if int(st[k[0]]) > int(budget[k[1]]):
			over_cap.append("%s %d > %d" % [k[0], int(st[k[0]]), int(budget[k[1]])])
	for s: Node in life.get("schools"):
		if not s.is_inside_tree():
			continue
		fish_checks += 1
		if not bool(s.call("all_in_water")):
			fish_out += 1
	for p: Node3D in life.get("packs"):
		if LifeUtil.flat_distance(p.get("home"), CLEARING) < float(budget["clearing_keep_out_m"]) - 1.0:
			keep_out_breaks += 1


## The distance from the clearing that no ambient thing may come inside, from the spawner's own rules: monsters keep
## monster_min_from_garage_m from the garage pad (origin) and pack homes keep clearing_keep_out_m from the clearing,
## their members roaming at most the largest roam_m in ambient_kinds.json; 4 m of margin.
func _safe_radius() -> float:
	var roam := 0.0
	var kinds: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/life/ambient_kinds.json"))
	var todo: Array = [kinds]
	while not todo.is_empty():
		var v: Variant = todo.pop_back()
		if v is Dictionary:
			var dv: Dictionary = v
			if dv.has("roam_m"):
				roam = maxf(roam, float(dv["roam_m"]))
			todo.append_array(dv.values())
		elif v is Array:
			todo.append_array(v as Array)
	var monsters := float(budget["monster_min_from_garage_m"]) - Vector2(CLEARING.x, CLEARING.z).length()
	var packs := float(budget["clearing_keep_out_m"]) - roam
	return minf(monsters, packs) - 4.0


func _near_clearing(hub: Node, amb: Node, radius: float = 150.0) -> Array:
	var aps := 0
	var active := 0
	var bodies := 0
	var amb_anim := 0
	var amb_bodies := 0
	for n: Node in hub.find_children("*", "AnimationPlayer", true, false):
		var p := _pos_of(n)
		if LifeUtil.flat_distance(p, CLEARING) > radius:
			continue
		if amb.is_ancestor_of(n):
			amb_anim += 1 if (n as AnimationPlayer).active else 0
			continue
		aps += 1
		active += 1 if (n as AnimationPlayer).active and (n as AnimationPlayer).is_playing() else 0
	for n: Node in hub.find_children("*", "CollisionObject3D", true, false):
		if LifeUtil.flat_distance((n as Node3D).global_position, CLEARING) > radius:
			continue
		if amb.is_ancestor_of(n):
			amb_bodies += 1
		else:
			bodies += 1
	return [aps, active, bodies, amb_anim, amb_bodies]


func _pos_of(n: Node) -> Vector3:
	var c: Node = n
	while c and not (c is Node3D):
		c = c.get_parent()
	return (c as Node3D).global_position if c else Vector3.ZERO


func _find_water(hab: RefCounted, want: String, dmin: float, dmax: float) -> Vector3:
	var best := Vector3.INF
	var x := -1600.0
	while x <= 1600.0:
		var z := -1600.0
		while z <= 1600.0:
			var d := Vector2(x - CLEARING.x, z - CLEARING.z).length()
			if d > dmin and d < dmax and bool(hab.call("fishable", x, z)) and str(hab.call("water_name", x, z)) == want:
				if best == Vector3.INF or d < Vector2(best.x - CLEARING.x, best.z - CLEARING.z).length():
					best = Vector3(x, 0.0, z)
			z += 16.0
		x += 16.0
	return best


## A monster against a stub player, without the hub: notice, roar, wind-up, hit, get hit, flee, die, come back.
func _monster_test(hab: RefCounted) -> void:
	hab.set("terrain_data", null)   # flat ground at 0 (the hub is gone)
	var cfgs: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/life/monsters.json"))["kinds"]
	var cfg: Dictionary = cfgs["shardfang"]
	var zone: Dictionary = hab.call("find_zone", "west_jungle")
	var world := Node3D.new()
	root.add_child(world)
	var stub := StubPlayer.new()
	world.add_child(stub)
	var m: Node3D = Monster.new()
	world.add_child(m)
	m.call("setup", "shardfang", cfg, zone, hab, "res://assets/creatures_v3/monster_shardfang.glb", 7, 0.2)
	m.set("respawn_scale", 0.02)
	_check(m.is_in_group(&"combat_target") and m.has_method("take_hit") and m.has_method("is_alive") and m.get("hit_radius") != null, "monster follows the combat contract")
	var died_n := [0]
	var hits_n := [0]
	m.connect("died", func(_t: Node) -> void: died_n[0] += 1)
	m.connect("hit_taken", func(_h: Dictionary) -> void: hits_n[0] += 1)
	# flying player: left alone
	var god := stub.get_node("god_mode")
	stub.global_position = m.global_position + Vector3(0.0, 0.0, 6.0)
	var flying_script := GDScript.new()
	flying_script.source_code = "extends Node\nvar flying: bool = true\n"
	flying_script.reload()
	god.set_script(flying_script)
	for _i in 120:
		await process_frame
	_check(int(m.get("state")) == 0 and stub.hits.is_empty(), "a flying player is left alone", "state %d" % int(m.get("state")))
	god.set("flying", false)
	var saw_roar := false
	var saw_windup := false
	for _i in 600:
		await process_frame
		stub.global_position = m.global_position + Vector3(sin(m.rotation.y), 0.0, cos(m.rotation.y)) * 1.6
		var s := int(m.get("state"))
		saw_roar = saw_roar or s == 1
		saw_windup = saw_windup or s == 3
		if not stub.hits.is_empty():
			break
	_check(saw_roar, "it warns with a roar first")
	_check(saw_windup and not stub.hits.is_empty(), "it winds up and hits the player through take_hit", "hits %d" % stub.hits.size())
	if not stub.hits.is_empty():
		var h: Dictionary = stub.hits[0]
		_check(h.has("amount") and h.has("kind") and h.get("source") == m and h.has("dir") and h.has("knockback") and h.has("stagger"), "the hit has the contract's fields")
	var hp0 := float(m.get("hp"))
	m.call("take_hit", {"amount": 20.0, "kind": "light", "element": "", "source": stub, "point": m.global_position, "dir": Vector3(0, 0, 1), "knockback": 2.0, "stagger": 0.3})
	await process_frame
	_check(float(m.get("hp")) < hp0 and int(m.get("state")) == 5, "it can be hit and staggers", "hp %.0f state %d" % [float(m.get("hp")), int(m.get("state"))])
	_check(bool((m.get_node("health_bar") as Node3D).visible), "a health bar shows over the hurt monster")
	# v4.0 (bugs40): a light hit during the wind-up lets it strike; a staggering hit interrupts it cleanly
	var ws := float(cfg.get("windup_s", 0.8))
	m.call("_enter", 3, ws)
	var done0 := int(m.get("windups_completed"))
	m.call("take_hit", {"amount": 1.0, "kind": "light", "source": stub, "dir": Vector3(0, 0, 1), "stagger": 0.0})
	var still := int(m.get("state")) == 3
	var t0 := Time.get_ticks_msec()
	while int(m.get("state")) == 3 and Time.get_ticks_msec() - t0 < int(ws * 1000.0) + 4000:
		await process_frame
	_check(still and int(m.get("windups_completed")) == done0 + 1, "a light hit during the wind-up doesn't cancel it: the wind-up completes", "completed %d" % int(m.get("windups_completed")))
	# a long wind-up, so a slow frame under load can't let it strike before the hit (it rears back within a few frames)
	m.call("_enter", 3, 10.0)
	for _i in 6:
		await process_frame
	m.call("take_hit", {"amount": 1.0, "kind": "light", "source": stub, "dir": Vector3(0, 0, 1), "stagger": 0.3})
	var bob := m.get("_bob") as Node3D
	_check(int(m.get("state")) == 5 and int(m.get("windups_interrupted")) == 1 and absf(bob.rotation.x) < 0.001 and absf(bob.position.z) < 0.001,
		"a staggering hit interrupts the wind-up cleanly (its own count, the pose reset, then the stagger)", "state %d interrupted %d bob %.3f" % [int(m.get("state")), int(m.get("windups_interrupted")), bob.rotation.x])
	m.call("take_hit", {"amount": float(m.get("max_hp")) * 0.6, "kind": "heavy", "source": stub, "dir": Vector3(0, 0, 1)})
	await process_frame
	_check(int(m.get("state")) != 6, "an aggressive monster fights on at low health, no flee (creature-behaviour fix, Oct 14)", "hp %.0f state %d" % [float(m.get("hp")), int(m.get("state"))])
	m.call("take_hit", {"amount": 999.0, "kind": "heavy", "source": stub, "dir": Vector3(0, 0, 1)})
	await process_frame
	_check(not bool(m.call("is_alive")) and died_n[0] == 1 and not m.is_in_group(&"combat_target"), "it dies", "died %d" % died_n[0])
	var where := m.global_position
	for _i in 400:
		await process_frame
		if int(m.get("respawns")) > 0:
			break
	_check(int(m.get("respawns")) == 1 and bool(m.call("is_alive")) and float(m.get("hp")) == float(m.get("max_hp")) and m.is_in_group(&"combat_target"), "it comes back after a while", "respawns %d" % int(m.get("respawns")))
	_check(LifeUtil.flat_distance(where, m.global_position) > 10.0 and LifeUtil.flat_distance(m.global_position, Hab.v3(zone["centre"])) <= float(zone["radius"]) + 1.0, "somewhere else in its zone", "%.0f m from where it fell" % LifeUtil.flat_distance(where, m.global_position))
	world.queue_free()
	await process_frame


func _finish() -> void:
	_check(catcher.ours.is_empty(), "no script errors or warnings from our files", "\n".join(catcher.ours.slice(0, 6)))
	print("LIFE3 RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
