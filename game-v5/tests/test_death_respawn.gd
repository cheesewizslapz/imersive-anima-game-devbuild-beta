extends SceneTree
## First-playable S3 job "death_respawn": player defeat in the real pilot scene (canon 43, 44:99, 55:37, 55:72).
## Road: at OPEN11 with one scavenger already resolved, a lethal hit respawns the player at the NEAREST grave
## (OPEN_GRAVE_ROAD) with 25 % health, the bag unchanged, active guards cleared, cooldown deadlines still running
## (not reset, not extended); unresolved scavengers reset to their spawn, the resolved one stays resolved and pays
## nothing again. Rest at the grave: 8 s heals to full, and damage interrupts it.
## Clash: a lethal debris sequence at OPEN08 respawns at OPEN_GRAVE_CAMP and resets only the clash attempt; it starts
## again at its warning after an explicit use of the camp fire.
## Prints DEATH RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var L := Lib.new(self, "DEATH")
	if not await L.load_scene():
		_finish(L)
		return
	await L.choose_origin_first()
	await L.skip_to_mq02()
	var c: Node = L.campaign()
	var op2: Node = L.op2()
	L.check(op2 != null and bool(op2.get("active")), "OpeningMQ02 built and active")
	var g: Node = op2.get("graves")
	var m: Node = L.melee()
	L.check((g.get("graves") as Dictionary).size() == 3, "three graves built (%d)" % (g.get("graves") as Dictionary).size())
	L.check(L.scene.find_children("STANDIN_GRAVE_*", "", true, false).size() == 3, "three STANDIN_GRAVE_* stand-ins in the scene")
	# OPEN10 accept -> OPEN11.
	await L.use_at("NPC001")
	await L.advance_all()
	await L.choose("accept")
	await L.advance_all()
	L.check(L.beat() == "OPEN11", "Bartle accepted, OPEN11 active (at %s)" % L.beat())
	var cr: Dictionary = op2.get("creatures")
	var sc: Node3D = cr["OPEN_SCAVENGER_C"]
	sc.call("wake")
	sc.call("take_hit", 999, L.player())
	await L.frames(2)
	L.check(str(c.state.encounter.get("OPEN_SCAVENGER_C", "")) == "defeated", "C resolved and saved before the defeat")
	var xp_after_c := L.xp()
	# Wake A by walking up to it, then die.
	await L.teleport(L.pos("OPEN_SCAVENGER_A") + Vector3(4, 0, 0))
	await L.frames(4)
	var a: Node3D = cr["OPEN_SCAVENGER_A"]
	L.check(str(a.get("state")) != "dormant", "A woke when the player came close (%s)" % str(a.get("state")))
	a.call("take_hit", 20, L.player())
	var bag_before: Dictionary = (c.inventory.items() as Dictionary).duplicate(true)
	m.get("cooldowns")["CL01_A02"] = float(m.get("clock")) + 12.0
	var deadline: float = m.get("cooldowns")["CL01_A02"]
	m.set("guard_until", float(m.get("clock")) + 3.0)
	m.set("auto_attack", true)
	var maxhp := int(L.op.get("max_hp"))
	g.call("hurt", maxhp * 3, null)
	await L.frames(2)
	var grave_road: Vector3 = (g.get("graves") as Dictionary)["OPEN_GRAVE_ROAD"]
	var p := L.player()
	L.check(str(g.get("last_grave")) == "OPEN_GRAVE_ROAD", "nearest grave chosen: OPEN_GRAVE_ROAD (%s)" % str(g.get("last_grave")))
	L.check(Vector2(p.global_position.x - grave_road.x, p.global_position.z - grave_road.z).length() < 3.0, "player respawned at the road grave")
	L.check(int(L.op.get("hp")) == int(round(maxhp * 0.25)), "25 %% health (%d of %d)" % [int(L.op.get("hp")), maxhp])
	L.check(int((c.state.recovery as Dictionary).get("hp", -1)) == int(L.op.get("hp")), "recovery.hp saved")
	L.check(JSON.stringify(c.inventory.items()) == JSON.stringify(bag_before), "bag unchanged")
	L.check(float(m.get("guard_until")) < float(m.get("clock")) and not bool(m.get("auto_attack")) and m.get("target") == null, "active guard, auto-attack and target cleared")
	L.check(is_equal_approx(float(m.get("cooldowns")["CL01_A02"]), deadline) and float(m.call("cooldown_left", "CL01_A02")) > 0.0, "cooldown deadline kept, still running")
	L.check(str(a.get("state")) == "dormant" and int(a.get("hp")) == int(a.get("max_hp")) and a.global_position.distance_to(a.get("home")) < 0.01, "unresolved A reset to its spawn, full health")
	L.check(str(sc.get("outcome")) == "defeated" and str(c.state.encounter.get("OPEN_SCAVENGER_C", "")) == "defeated", "resolved C stays resolved")
	L.check(L.xp() == xp_after_c, "no XP paid again after the reset")
	L.check(L.beat() == "OPEN11", "the beat is unchanged")
	# Grave rest: interrupted by damage, then 8 s heals to full.
	g.call("start_rest")
	await L.frames(30)
	g.call("hurt", 1, null)
	L.check(float(g.get("resting_left")) < 0.0, "damage interrupts the grave rest")
	g.call("start_rest")
	var t0 := Time.get_ticks_msec()
	while float(g.get("resting_left")) >= 0.0 and Time.get_ticks_msec() - t0 < 12000:
		await L.frames(1)
	L.check(int(L.op.get("hp")) == int(L.op.get("max_hp")), "8 s grave rest heals to full (%d)" % int(L.op.get("hp")))
	L.check(Time.get_ticks_msec() - t0 >= 7500, "the rest took about 8 s (%d ms)" % (Time.get_ticks_msec() - t0))
	# --- the clash: defeat resets only the clash attempt ---
	c.submit_now("test:to_open08", {"type": "batch", "commands": [{"type": "beat", "beat": "OPEN08"}, {"type": "site", "site": "SITE_OPEN_CAMP"}]})
	await L.teleport(L.pos("OPEN_CAMP_FIRE") + Vector3(0, 0, 1.5))
	L.op.call("_start_clash")
	L.check(L.op.get("clash") != null, "clash running")
	g.call("hurt", int(L.op.get("max_hp")) * 3, null)
	await L.frames(2)
	L.check(str(g.get("last_grave")) == "OPEN_GRAVE_CAMP", "nearest grave at the camp (%s)" % str(g.get("last_grave")))
	L.check(L.op.get("clash") == null and (L.op.get("log_lines") as Array).has("clash:reset"), "clash attempt reset")
	L.check(L.beat() == "OPEN08", "still OPEN08")
	await L.use_at("OPEN_CAMP_FIRE")
	await L.choose("again")
	L.check(L.op.get("clash") != null and float(L.op.get("clash").get("t")) < 0.5, "explicit fire use restarts the clash at its warning")
	_finish(L)


func _finish(L: RefCounted) -> void:
	var fails: PackedStringArray = L.get("fails")
	print("DEATH failed=", fails.size(), " ", fails)
	print("DEATH RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
