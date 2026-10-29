extends SceneTree
## First-playable S3 job "scavenger_fight": the opening scavenger (creature.gd + canon_creature_adapter.gd) driven
## step by step with a fixed 1/120 s step and a stand-in player point, no pilot scene.
## Checks the canon numbers (89 HP at level 3, 10 damage, 2.8 s interval, 0.95 s tell, 2 m lunge, 1.2 s recovery),
## the tell -> lunge -> recovery timings, one hit per lunge, the 20 m leash (full health back home), the retreat
## rule (only an authored retreat, at <= 20 % health, resolves as "retreated" once it reaches its escape point; a
## non-retreating one fights to "defeated"), and that it never enters the safe wagon bay.
## Prints SCAVENGER RESULT PASS|FAIL. Run only through tests/run_suite.py.

const CreatureScript := preload("res://scripts/combat/creature.gd")
const Adapter := preload("res://scripts/combat/canon_creature_adapter.gd")
const DT := 1.0 / 120.0

var fails: PackedStringArray = PackedStringArray()
var holder: Node3D


func check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)
		print("SCAVENGER FAIL ", what)


func _initialize() -> void:
	_run.call_deferred()


func _make(id: String, at: Vector3, target: Node3D) -> Node3D:
	var c: Node3D = CreatureScript.new()
	c.call("configure", Adapter.scavenger(id), at, "test " + id)
	holder.add_child(c)
	c.set_physics_process(false)
	c.set("player", target)
	c.set("ground", func(_x: float, _z: float) -> float: return 0.0)
	return c


func _times(c: Node3D, st: String) -> Array[float]:
	var out: Array[float] = []
	for e: String in c.get("events"):
		if e.begins_with(st + "@"):
			out.append(float(e.split("@")[1]))
	return out


func _run() -> void:
	holder = Node3D.new()
	root.add_child(holder)
	var cfg := Adapter.scavenger("OPEN_SCAVENGER_A")
	check(int(cfg.max_hp) == 89 and int(cfg.level) == 3, "89 HP at level 3 (%d, L%d)" % [int(cfg.max_hp), int(cfg.level)])
	check(int(cfg.damage) == 10 and is_equal_approx(float(cfg.interval_s), 2.8) and is_equal_approx(float(cfg.tell_s), 0.95), "10 damage, 2.8 s interval, 0.95 s tell")
	check(is_equal_approx(float(cfg.lunge_m), 2.0) and is_equal_approx(float(cfg.recover_s), 1.2) and is_equal_approx(float(cfg.leash_m), 20.0), "2 m lunge, 1.2 s recovery, 20 m leash")
	check(Adapter.waves() == [["OPEN_SCAVENGER_A"], ["OPEN_SCAVENGER_B", "OPEN_SCAVENGER_C"]], "waves [A] then [B, C]")
	# --- timings: the player stands 1.5 m in front and never moves ---
	var p := Node3D.new()
	holder.add_child(p)
	p.global_position = Vector3(0, 0, 1.5)
	var a := _make("OPEN_SCAVENGER_A", Vector3.ZERO, p)
	var hits: Array[int] = []
	a.set("hurt_player", func(n: int, _s: Node3D) -> void: hits.append(n))
	a.call("wake")
	for i: int in int(10.0 / DT):
		a.call("step", DT)
	var tells := _times(a, "tell")
	var lunges := _times(a, "lunge")
	var recovers := _times(a, "recover")
	var chases := _times(a, "chase")
	check(tells.size() >= 3, "at least three attacks in 10 s (%d)" % tells.size())
	for i: int in mini(tells.size(), lunges.size()):
		check(absf(lunges[i] - tells[i] - 0.95) <= DT * 1.5, "tell %d lasts 0.95 s (%.3f)" % [i, lunges[i] - tells[i]])
	for i: int in mini(lunges.size(), recovers.size()):
		check(absf(recovers[i] - lunges[i] - CreatureScript.LUNGE_TIME) <= DT * 1.5, "lunge %d then recovery" % i)
	for i: int in range(1, tells.size()):
		check(tells[i] - tells[i - 1] >= 2.8 - DT * 0.5 and tells[i] - tells[i - 1] <= 2.8 + 0.05, "attacks 2.8 s apart (%.3f)" % (tells[i] - tells[i - 1]))
	var rec_end: Array[float] = []
	for t: float in chases:
		for r: float in recovers:
			if absf(t - r - 1.2) <= DT * 1.5:
				rec_end.append(t)
	check(rec_end.size() >= 2, "recovery lasts 1.2 s before pursuit resumes (%d matches)" % rec_end.size())
	check(hits.size() == lunges.size() and hits.size() >= 3 and hits.all(func(n: int) -> bool: return n == 10), "one 10-damage hit per lunge (%d hits, %d lunges)" % [hits.size(), lunges.size()])
	# A player standing to the side of the lunge line is not hit.
	var side := Node3D.new()
	holder.add_child(side)
	var b := _make("OPEN_SCAVENGER_B", Vector3(50, 0, 0), side)
	side.global_position = Vector3(51.6, 0, 0.6)
	var side_hits: Array[int] = []
	b.set("hurt_player", func(n: int, _s: Node3D) -> void: side_hits.append(n))
	b.call("wake")
	for i: int in int(1.1 / DT):
		b.call("step", DT)
	side.global_position = Vector3(50, 0, 3.5)   # steps aside during the tell
	for i: int in int(0.6 / DT):
		b.call("step", DT)
	check(_times(b, "lunge").size() == 1 and side_hits.is_empty(), "moving aside during the tell avoids the lunge (%d hits)" % side_hits.size())
	# --- leash: the player runs off; the creature gives up 20 m from its pocket and goes home at full health ---
	var runner := Node3D.new()
	holder.add_child(runner)
	runner.global_position = Vector3(100, 0, 3)
	var l := _make("OPEN_SCAVENGER_A", Vector3(100, 0, 0), runner)
	l.call("wake")
	l.call("take_hit", 30, runner)
	var max_from_home := 0.0
	var leashed := false
	for i: int in int(30.0 / DT):
		runner.global_position.z = minf(runner.global_position.z + 6.0 * DT, 60.0)
		l.call("step", DT)
		max_from_home = maxf(max_from_home, l.global_position.distance_to(Vector3(100, 0, 0)))
		if str(l.get("state")) == "leash":
			leashed = true
		if leashed and str(l.get("state")) == "idle":
			break
	check(leashed, "pursuit stops past 20 m (leash)")
	check(max_from_home <= 20.0 + 3.6 * DT * 2.0 + 0.01, "never more than 20 m from its pocket (%.2f)" % max_from_home)
	check(str(l.get("state")) == "idle" and l.global_position.distance_to(Vector3(100, 0, 0)) <= 0.31 and int(l.get("hp")) == 89, "back home, idle, full health (%s, %d HP)" % [str(l.get("state")), int(l.get("hp"))])
	# --- retreat: only the authored retreat runs at <= 20 %; it resolves once as retreated ---
	var p2 := Node3D.new()
	holder.add_child(p2)
	p2.global_position = Vector3(200, 0, 1.5)
	var r := _make("OPEN_SCAVENGER_C", Vector3(200, 0, 0), p2)
	r.set("retreats", true)
	r.set("escape_point", Vector3(200, 0, -25))
	var outcomes: Array[String] = []
	r.connect("resolved", func(_c: Node3D, o: String) -> void: outcomes.append(o))
	r.call("wake")
	r.call("take_hit", 72, p2)      # 89 -> 17 = 19 %
	check(str(r.get("state")) == "retreat", "at 17/89 HP (<= 20 %%) the authored retreat starts (%s)" % str(r.get("state")))
	for i: int in int(10.0 / DT):
		r.call("step", DT)
	check(outcomes == ["retreated"] and str(r.get("outcome")) == "retreated" and not r.visible, "it reaches its escape point and resolves once as retreated (%s)" % str(outcomes))
	check(int(r.call("take_hit", 50, p2)) == 0 and not bool(r.call("targetable")), "a retreated scavenger cannot be hit or targeted again (no reaggro)")
	var n := _make("OPEN_SCAVENGER_B", Vector3(300, 0, 0), p2)
	var n_out: Array[String] = []
	n.connect("resolved", func(_c: Node3D, o: String) -> void: n_out.append(o))
	n.call("wake")
	n.call("take_hit", 72, p2)
	check(str(n.get("state")) != "retreat", "a non-retreating scavenger at 20 % keeps fighting")
	n.call("take_hit", 40, p2)
	check(n_out == ["defeated"] and int(n.get("hp")) == 0, "0 HP -> defeated once (%s)" % str(n_out))
	# --- the safe wagon bay: a player standing in it is never reached ---
	var bay := Node3D.new()
	holder.add_child(bay)
	bay.global_position = Vector3(400, 0, 0)
	var w := _make("OPEN_SCAVENGER_A", Vector3(410, 0, 0), bay)
	w.set("no_go_centre", Vector3(400, 0, 0))
	w.set("no_go_radius", 6.0)
	var bay_hits: Array[int] = []
	w.set("hurt_player", func(k: int, _s: Node3D) -> void: bay_hits.append(k))
	w.call("wake")
	var closest := 1e9
	for i: int in int(8.0 / DT):
		w.call("step", DT)
		closest = minf(closest, Vector2(w.global_position.x - 400, w.global_position.z).length())
	check(closest >= 6.0 - 0.01 and bay_hits.is_empty(), "never enters the 6 m wagon bay, never hits inside it (closest %.2f m)" % closest)
	print("SCAVENGER failed=", fails.size(), " ", fails)
	print("SCAVENGER RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
