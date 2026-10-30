extends SceneTree
## First-playable S3 job "mq02_flow": a scripted headless run of MQ02 (OPEN10-OPEN17) in the real pilot scene, from
## a fresh profile moved straight to the end of MQ01 (Lib.skip_to_mq02 pays the six MQ01 receipts the normal way).
## Checks: Bartle's decline then explicit accept; the scavenger fight with the real melee code (auto-attack Measured
## Blow): A, then B and C 3 s later; each defeated scavenger pays its kill XP once (receipt), the retreat (C) pays
## none; cargo can be inspected but not taken before OPEN12, then goes to quest escrow and never into the bag; the load
## prompt closes without choosing; the wagon waits while the player is more than 18 m away, offers Regroup after 8 s
## blocked and regroups to the last safe bay off camera; both legs; the yard arrival (3 s canopy, then 4 s market
## fade); Ketta and Elda; the toast and the bed: rest restores health and Resolve but not cooldown deadlines; the
## stage receipts 160/360/240/200/400/684 and 16,000 copper; MQ02 complete and MQ03 OFFERED, not accepted.
## Prints MQ02FLOW RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var L := Lib.new(self, "MQ02FLOW")
	if not await L.load_scene():
		_finish(L)
		return
	await L.choose_origin_first()
	var sk: Dictionary = await L.skip_to_mq02()
	var c: Node = L.campaign()
	var op2: Node = L.op2()
	L.check(bool(sk.get("ok", false)) and L.beat() == "OPEN10" and L.xp() == 774 and int(c.wallet.copper) == 12000, "start of MQ02: OPEN10, 774 XP, 12,000 c")
	L.check(str(L.quest().call("quest_state", "MQ02")) == "offered", "MQ02 offered before Bartle")
	L.check(L.scene.find_child("STANDIN_RoadStrip", true, false) != null, "STANDIN road strip built")
	var strip: RefCounted = L.op.get("sites").get("strip")
	L.check(strip != null and not bool(strip.get("flat_fallback")), "road strip uses the canon height cut (not the flat fallback)")
	var road: Vector3 = L.pos("SITE_OPEN_ROAD")
	L.check(absf(road.y - float(strip.call("height_at", road.x, road.z))) < 0.01 and road.y < -1.0, "ROAD root sits on the strip ground (y %.2f)" % road.y)
	var bag0: Dictionary = (c.inventory.items() as Dictionary).duplicate(true)
	# OPEN10: Bartle's exchange, decline, then accept.
	await L.use_at("NPC001")
	await L.advance_all()
	await L.choose("decline")
	await L.advance_all()
	L.check(L.beat() == "OPEN10" and str(L.quest().call("quest_state", "MQ02")) == "offered", "declining keeps OPEN10 and MQ02 only offered")
	await L.use_at("NPC001")
	await L.choose("accept")
	await L.advance_all()
	L.check(L.beat() == "OPEN11" and L.xp() == 934, "MQ02_01 paid 160 (xp %d)" % L.xp())
	# Cargo is inspect-only before OPEN12.
	await L.use_at("OPEN_CARGO_A")
	await L.advance_all()
	L.check((c.state.cargo as Dictionary).is_empty() and (op2.get("cargo_props")["OPEN_CARGO_A"] as Node3D).visible, "cargo cannot be taken before OPEN12")
	# OPEN11: the fight, with the real melee code.
	var cr: Dictionary = op2.get("creatures")
	var m: Node = L.melee()
	var xp0 := L.xp()
	await L.teleport(L.pos("OPEN_SCAVENGER_A") + Vector3(-3, 0, 0))
	await _fight(L, m, cr["OPEN_SCAVENGER_A"], "defeated", 25.0)
	L.check(L.xp() == xp0 + 35, "A defeated: kill XP 35 once (xp %d)" % L.xp())
	var lg: Array = op2.get("log_lines")
	var w1 := _t(lg, "wave:1@")
	var w2 := -1.0
	var t0 := Time.get_ticks_msec()
	while w2 < 0.0 and Time.get_ticks_msec() - t0 < 8000:
		await L.frames(1)
		w2 = _t(op2.get("log_lines"), "wave:2@")
	L.check(w2 > 0.0 and w1 >= 0.0, "second wave came (%.2f / %.2f)" % [w1, w2])
	await _fight(L, m, cr["OPEN_SCAVENGER_B"], "defeated", 25.0)
	L.check(L.xp() == xp0 + 70, "B defeated: kill XP 35 once (xp %d)" % L.xp())
	await _fight(L, m, cr["OPEN_SCAVENGER_C"], "retreated", 30.0)
	L.check(L.beat() == "OPEN12", "all three resolved -> OPEN12 (at %s)" % L.beat())
	L.check(L.xp() == xp0 + 70 + 360, "C retreated: no kill XP; MQ02_02 paid 360 (xp %d)" % L.xp())
	for id: String in ["OPEN_SCAVENGER_A", "OPEN_SCAVENGER_B"]:
		L.check(c.has_receipt(str(c.receipt_key("KILL_" + id))), id + " kill receipt recorded")
	L.check(not c.has_receipt(str(c.receipt_key("KILL_OPEN_SCAVENGER_C"))), "no kill receipt for the retreated C")
	var again: Dictionary = c.submit_now("kill:again", {"type": "grant", "receipt": str(c.receipt_key("KILL_OPEN_SCAVENGER_A")), "class_xp": 35})
	L.check(not bool(again.get("ok", false)) and L.xp() == xp0 + 430, "a second kill XP for A is refused")
	L.check(str(c.state.encounter.get("OPEN_SCAVENGER_C", "")) == "retreated", "C saved as retreated")
	# OPEN12: cargo into escrow, never the bag.
	await L.advance_all()
	for id: String in ["OPEN_CARGO_A", "OPEN_CARGO_B", "OPEN_CARGO_C"]:
		await L.use_at(id)
		await L.advance_all()
	L.check(L.beat() == "OPEN13" and (c.state.cargo as Dictionary).size() == 3, "three cargo pieces in escrow, OPEN13")
	L.check(JSON.stringify(c.inventory.items()) == JSON.stringify(bag0), "cargo never entered the bag")
	L.check(L.xp() == xp0 + 430 + 240, "MQ02_03 paid 240 (xp %d)" % L.xp())
	# OPEN13: close chooses nothing, then food.
	await L.use_at("NPC001")
	L.check(L.prompt_ids() == ["lamps", "food", "fittings"], "load prompt lamps/food/fittings")
	L.dialogue().call("close")
	await L.frames(2)
	L.check(L.beat() == "OPEN13" and not (c.state.choices as Dictionary).has("load_order"), "closing the load prompt chooses nothing")
	await L.use_at("NPC001")
	await L.choose("food")
	await L.advance_all()
	var all_loaded := true
	for v: Variant in (c.state.cargo as Dictionary).values():
		all_loaded = all_loaded and str((v as Dictionary).get("state", "")) == "loaded"
	L.check(L.beat() == "OPEN14" and str(c.state.choices.get("load_order", "")) == "food" and all_loaded, "food first, all three loaded")
	L.check(L.xp() == xp0 + 430 + 440, "MQ02_04 paid 200 (xp %d)" % L.xp())
	# OPEN14: the escort, sped up 4x (game time; every rule runs on physics delta).
	Engine.time_scale = 4.0
	var car: Node3D = op2.get("caravan")
	var start := car.global_position
	var waited := false
	var wait_ok := true
	var regroup_ok := false
	var t1 := Time.get_ticks_msec()
	while L.beat() == "OPEN14" and Time.get_ticks_msec() - t1 < 120000:
		var leg := int((c.state.wagon as Dictionary).get("leg", 0))
		if not waited and leg == 0 and car.global_position.distance_to(start) > 15.0:
			waited = true
			# Walk away 30 m (behind the wagon), face away from it, and stay there.
			var away := car.global_position + (start - car.global_position).normalized() * 30.0
			_put(L, away)
			await L.frames(2)
			var held := car.global_position
			var clock0: float = op2.get("clock")
			while float(op2.get("clock")) - clock0 < 9.0:
				_put(L, away)
				var p := L.player()
				var f := (p.global_position - car.global_position)
				p.set("yaw", atan2(-f.x, -f.z))
				await L.frames(1)
				if car.global_position.distance_to(held) > 0.01:
					wait_ok = false
			L.check(wait_ok, "the wagon waits while the player is 30 m away")
			L.check(bool(op2.get("regroup_available")), "Regroup wagon offered after 8 s blocked")
			var rg: Dictionary = op2.call("regroup")
			regroup_ok = bool(rg.get("ok", false))
			L.check(regroup_ok and car.global_position.distance_to(L.op.get("sites").call("pos", "OPEN_WAGON")) < 0.5, "regrouped to the last safe bay off camera (%s)" % str(rg))
			continue
		_put(L, car.global_position + Vector3(3.5, 0, 0))
		await L.frames(1)
	Engine.time_scale = 1.0
	L.check(waited and regroup_ok, "the wait-and-regroup check actually ran during leg A")
	L.check(L.beat() == "OPEN15", "both legs done, OPEN15 (at %s)" % L.beat())
	L.check(int(c.state.wagon.get("leg", 0)) == 2 and str(c.state.wagon.get("safe_bay_id", "")) == "OPEN_WAGON_BAY_B", "wagon leg 2 at bay B saved")
	L.check(L.xp() == xp0 + 430 + 840, "MQ02_05 paid 400 (xp %d)" % L.xp())
	var lg2: Array = op2.get("log_lines")
	L.check(_t(lg2, "leg_done:0@") > 0.0 and _t(lg2, "leg_done:1@") > _t(lg2, "leg_done:0@"), "leg A then leg B")
	# OPEN15: the arrival.
	await L.advance_all()
	await L.teleport(L.pos("SITE_OPEN_TOWN") + Vector3(0, 0, 12))
	await L.frames(3)
	L.check(L.beat() == "OPEN16" and c.flag("ford_arrived"), "entering the yard -> ford_arrived, OPEN16")
	var t2 := Time.get_ticks_msec()
	while _t(op2.get("log_lines"), "arrival:market_full@") < 0.0 and Time.get_ticks_msec() - t2 < 12000:
		await L.frames(1)
	var lg3: Array = op2.get("log_lines")
	var a0 := _t(lg3, "arrival:canopy@")
	var a1 := _t(lg3, "arrival:market_start@")
	var a2 := _t(lg3, "arrival:market_full@")
	# Both ends are logged on the first frame past each mark of the game clock (opening_mq02.gd clock += delta), so the
	# gap can be off by up to one frame either way; under load a frame is ~0.1 s (it missed at 2.95 on 2026-10-29).
	L.check(a1 - a0 >= 2.88 and a1 - a0 <= 3.2, "3 s canopy before the market layer (%.2f)" % (a1 - a0))
	L.check(a2 - a1 >= 3.88 and a2 - a1 <= 4.2 and is_equal_approx(float(op2.get("market_level")), 1.0), "market fades in over 4 s (%.2f)" % (a2 - a1))
	# OPEN16: bench (optional), Ketta, Elda.
	await L.advance_all()
	await L.use_at("OPEN_PUBLIC_BENCH")
	await L.advance_all()
	L.check(L.beat() == "OPEN16", "the bench is optional")
	await L.use_at("OPEN_KETTA")
	await L.advance_all()
	await L.use_at("OPEN_ELDA")
	await L.advance_all()
	await L.choose("brief")
	await L.advance_all()
	L.check(L.beat() == "OPEN17" and c.flag("ketta_met") and c.flag("inn_invitation_received") and str(c.state.choices.get("road_report", "")) == "brief", "Ketta met, Elda heard a brief report, inn invitation")
	# OPEN17: toast at the bed, then rest.
	await L.advance_all()
	L.op.set("hp", 40)
	c.class_progress.set("resource", 45)
	m.get("cooldowns")["CL01_A02"] = float(m.get("clock")) + 30.0
	var deadline: float = m.get("cooldowns")["CL01_A02"]
	await L.use_at("OPEN_INN_BED")
	L.check(L.prompt_ids() == ["toast", "brief"], "the bed offers the toast acknowledgement first")
	await L.choose("toast")
	await L.advance_all()
	L.check(c.flag("toast_seen"), "toast seen")
	L.check(L.prompt_ids() == ["rest", "wait"], "then the rest prompt")
	await L.choose("rest")
	L.check(L.beat() == "OPEN_DONE", "OPEN17 done (at %s)" % L.beat())
	L.check(int(L.op.get("hp")) == int(L.op.get("max_hp")) and int(c.class_progress.resource) == 0, "rest: full health, Resolve back to its resting value 0")
	L.check(is_equal_approx(float(m.get("cooldowns")["CL01_A02"]), deadline) and float(m.call("cooldown_left", "CL01_A02")) > 20.0, "rest keeps the cooldown deadline")
	L.check(str(c.state.time_segment) == "town_morning" and c.flag("opening_slice_complete"), "town morning saved, opening slice complete")
	await L.advance_all()
	var pool: Array = c.choice_pool("MQ02_06")
	L.check(not pool.is_empty() and L.prompt_ids() == pool, "MQ02_06 C choice from the canon pool %s" % str(pool))
	if not pool.is_empty():
		await L.choose(str(pool[0]))
	var want := {"MQ02_01": 160, "MQ02_02": 360, "MQ02_03": 240, "MQ02_04": 200, "MQ02_05": 400, "MQ02_06": 684}
	for st: String in want:
		L.check(int(c.class_progress.receipts.get(str(c.receipt_key(st)), -1)) == int(want[st]), "%s receipt paid %d" % [st, want[st]])
	L.check(L.xp() == 774 + 2044 + 70 and int(c.class_progress.level()) == 8, "total 2,888 XP (774 + 2,044 + 70 kill XP), level 8 (xp %d, L%d)" % [L.xp(), int(c.class_progress.level())])
	L.check(int(c.wallet.copper) == 28000, "28,000 copper (12,000 + 16,000) (%d)" % int(c.wallet.copper))
	L.check(str(L.quest().call("quest_state", "MQ02")) == "complete", "MQ02 complete")
	L.check(str(L.quest().call("quest_state", "MQ03")) == "offered", "MQ03 offered, not accepted")
	print("MQ02FLOW level=", c.class_progress.level(), " xp=", L.xp(), " copper=", c.wallet.copper, " beat=", L.beat(), " hp=", L.op.get("hp"), "/", L.op.get("max_hp"))
	_finish(L)


func _put(L: RefCounted, at: Vector3) -> void:
	var p: Node3D = L.player()
	p.global_position = Vector3(at.x, float(L.op.get("sites").call("ground", at.x, at.z)) + 0.15, at.z)
	p.velocity = Vector3.ZERO


## Selects the creature and auto-attacks (Measured Blow through the real melee code) until it resolves as `want`.
func _fight(L: RefCounted, m: Node, cr: Node3D, want: String, timeout_s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while str(cr.get("outcome")) == "" and Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		if str(cr.get("state")) != "dormant" and cr.visible and m.get("target") != cr:
			m.call("select", cr)
			m.set("auto_attack", true)
		if bool(L.call("busy")):
			L.dialogue().call("advance")
		await L.frames(1)
	L.check(str(cr.get("outcome")) == want, "%s resolved as %s (%s, hp %d)" % [str(cr.get("id")), want, str(cr.get("outcome")), int(cr.get("hp"))])
	await L.frames(3)


func _t(lines: Array, prefix: String) -> float:
	for x: Variant in lines:
		if str(x).begins_with(prefix):
			return float(str(x).split("@")[1].split(" ")[0])
	return -1.0


func _finish(L: RefCounted) -> void:
	Engine.time_scale = 1.0
	var fails: PackedStringArray = L.get("fails")
	print("MQ02FLOW failed=", fails.size(), " ", fails)
	print("MQ02FLOW RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
