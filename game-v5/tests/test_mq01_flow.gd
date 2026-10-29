extends SceneTree
## First-playable S2 job "mq01_flow": a scripted headless run of MQ01 (OPEN01-OPEN09) in the real pilot scene.
## Checks: the stage receipts (120/100/120/100/200/134), the single kit grant (and that recovering the pack at OPEN09
## does not re-grant it), that closing the keepsake / rest prompts commits nothing, the gate commit only on the real
## crossing, the camp-cache food option, that the player survives the clash only by walking to the shelter (no hits
## taken, 4 s hold after the passes), that a stand at debris A takes exactly one 10 % hit (director unit check),
## 12,000 copper plus the C choice at MQ01_06 (claimed from the canon pool), and that MQ02 ends OFFERED, not accepted.
## Prints MQ01FLOW RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")
const Mq01 := preload("res://scripts/world/opening_mq01.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var L := Lib.new(self, "MQ01FLOW")
	_director_unit(L)
	if not await L.load_scene():
		_finish(L)
		return
	var c: Node = L.campaign()
	L.check(int(c.class_progress.level()) == 1 and L.xp() == 0 and int(c.wallet.copper) == 0, "fresh profile: L1, 0 XP, 0 copper")
	var o := await L.choose_origin_first()
	var fam: Dictionary = L.op.get("npcs")
	L.check(fam.size() == 4, "four STANDIN family members built (%d)" % fam.size())
	for role: String in fam:
		var want := ""
		for r: Variant in L.dialogue().get("cast"):
			if str(r.origin) == o and str(r.role) == role:
				want = str(r.name)
		L.check(str((fam[role] as Node).get("display_name")) == want and want != "", "%s cast from origin %s (%s)" % [role, o, want])
		L.check(str((fam[role] as Node).get_child(0).name).begins_with("STANDIN_"), role + " body is named STANDIN_")
	# OPEN01: the breakfast exchange (5 lines) completes the beat; no XP yet (OPEN01 completes no stage).
	await L.use_at("ROLE_PARENT_A")
	L.check(L.busy(), "breakfast conversation opened")
	await L.advance_all()
	L.check(L.beat() == "OPEN02", "OPEN01 done after the exchange (at %s)" % L.beat())
	L.check(L.xp() == 0, "no XP for OPEN01")
	# OPEN02: the kit, once.
	await L.use_at("OPEN_PACK")
	await L.advance_all()
	L.check(L.beat() == "OPEN03", "OPEN02 done at the pack")
	var kit: Array = L.op.call("kit_items")
	var counts := {}
	for it: Variant in kit:
		counts[str(it.id)] = L.bag(str(it.id))
		L.check(L.bag(str(it.id)) >= int(it.count), "kit item %s in the bag" % str(it.id))
	L.check(bool(c.has_receipt(str(L.op.call("kit_receipt")))), "kit receipt recorded")
	await L.use_at("OPEN_PACK")
	await L.advance_all()
	for id: String in counts:
		L.check(L.bag(id) == int(counts[id]), "second pack use grants nothing (%s)" % id)
	# OPEN03: closing the prompt is not "none"; then choose.
	await L.use_at("OPEN_KEEPSAKE_SHELF")
	L.check(L.prompt_ids() == ["letter", "tool", "token", "none"], "keepsake prompt offers letter/tool/token/none")
	L.dialogue().call("close")
	await L.frames(2)
	L.check(L.beat() == "OPEN03" and not (c.state.choices as Dictionary).has("keepsake"), "closing the keepsake prompt commits nothing")
	await L.use_at("OPEN_KEEPSAKE_SHELF")
	await L.choose("none")
	await L.advance_all()
	L.check(L.beat() == "OPEN04" and str(c.state.choices.get("keepsake", "")) == "none", "keepsake 'none' committed explicitly")
	# OPEN04: standing outside does not commit; a real walk out across the gate line does.
	await L.teleport(Vector3(0, float(L.op.get("sites").call("ground", 0.0, 12.0)), 12))
	await L.frames(10)
	L.check(L.beat() == "OPEN04", "being outside without crossing does not commit MQ01_01")
	await L.teleport(Vector3(0, float(L.op.get("sites").call("ground", 0.0, 2.5)), 2.5))
	await L.walk([Vector3(0, 0, 6), Vector3(0, 0, 12)])
	await L.wait_beat("OPEN05", 5.0)
	L.check(L.xp() == 120, "MQ01_01 paid 120 XP at the gate (xp %d)" % L.xp())
	# OPEN05: both trail markers.
	await L.use_at("OPEN_CAMP_WATER")
	L.check(L.beat() == "OPEN05", "one marker is not enough")
	await L.use_at("OPEN_CAMP_SHELTER")
	L.check(L.beat() == "OPEN06" and L.xp() == 220, "MQ01_02 paid 100 (xp %d)" % L.xp())
	# OPEN06: the camp cache is always offered next to supplied food.
	await L.use_at("OPEN_CAMP_SUPPLIES")
	L.check(L.prompt_ids().has("cache") and L.prompt_ids().has("supplied"), "food prompt offers supplied food and the camp cache")
	await L.choose("cache")
	L.check(L.beat() == "OPEN07" and L.xp() == 340, "MQ01_03 paid 120 (xp %d)" % L.xp())
	# OPEN07: explicit rest choice.
	await L.use_at("OPEN_CAMP_FIRE")
	L.dialogue().call("close")
	await L.frames(2)
	await L.use_at("OPEN_CAMP_FIRE")
	await L.choose("wait")
	L.check(L.beat() == "OPEN07", "closing or 'Not yet' does not start the evening")
	await L.use_at("OPEN_CAMP_FIRE")
	await L.choose("rest")
	await L.advance_all()
	L.check(L.beat() == "OPEN08" and L.xp() == 440, "MQ01_04 paid 100 (xp %d)" % L.xp())
	# OPEN08: the player walks (its own movement) from the hearth into the shelter and waits there.
	await L.teleport(L.pos("OPEN_CAMP_FIRE") + Vector3(0, 0, 1.5))
	var hp0 := int(L.op.get("hp"))
	var t0 := Time.get_ticks_msec()
	while L.op.get("clash") == null and Time.get_ticks_msec() - t0 < 15000:
		await L.frames(1)
	L.check(L.op.get("clash") != null, "clash started after the quiet moment")
	for id: String in ["STANDIN_DRAGON", "STANDIN_DEMON"]:
		var n: Node3D = (L.op.get("props") as Dictionary)[id]
		L.check(n.get_groups().is_empty() and n.find_children("*", "CollisionObject3D", true, false).is_empty(), id + " has no group and no collision (never a target)")
	await L.walk([L.pos("OPEN_CLASH_SAFE")], 15.0)
	await L.wait_beat("OPEN09", 40.0)
	var lg: Array = L.op.get("log_lines")
	for e: String in ["warn_A", "hit_A", "warn_B", "hit_B", "warn_C", "hit_C", "await_shelter", "final_hold", "dawn"]:
		L.check(lg.any(func(x: String) -> bool: return x.begins_with("clash:" + e + "@")), "clash event " + e)
	var dawn_t := -1.0
	for x: String in lg:
		if x.begins_with("clash:dawn@"):
			dawn_t = float(x.split("@")[1])
	L.check(dawn_t >= 22.0, "dawn only after the 18 s passes plus a 4 s hold (t=%.2f)" % dawn_t)
	L.check(int(L.op.get("hp")) == hp0 and not lg.any(func(x: String) -> bool: return x.begins_with("clash:damage")), "no debris hit while moving to the shelter")
	L.check(L.xp() == 640 and c.flag("clash_shelter_reached"), "MQ01_05 paid 200 (xp %d)" % L.xp())
	# OPEN09: pack recovery (no re-grant), the road, MQ01_06 rewards, the C choice.
	await L.use_at("OPEN_CAMP_SUPPLIES")
	await L.advance_all()
	await L.choose("road")
	L.check(L.beat() == "OPEN10", "OPEN09 done, next beat OPEN10 (at %s)" % L.beat())
	L.check(L.xp() == 774 and int(c.wallet.copper) == 12000, "MQ01_06: 774 XP total and 12,000 copper (xp %d, c %d)" % [L.xp(), int(c.wallet.copper)])
	for id: String in counts:
		L.check(L.bag(id) == int(counts[id]), "recovering the pack did not re-grant %s" % id)
	var pool: Array = c.choice_pool("MQ01_06")
	L.check(L.prompt_ids() == pool and pool.has("EQ_01_LONGSWORD"), "reward prompt offers the canon CL01 pool %s" % str(pool))
	var sword0 := L.bag("EQ_01_LONGSWORD")
	await L.choose("EQ_01_LONGSWORD")
	L.check(L.bag("EQ_01_LONGSWORD") == sword0 + 1 and str(c.state.choices.get("reward:MQ01_06", {}).get("rarity", "")) == "C", "C longsword claimed into the bag")
	L.check((c.pending_choice(str(c.receipt_key("MQ01_06"))) as Dictionary).is_empty(), "the choice is no longer pending")
	var again: Dictionary = c.submit_now("claim:again", {"type": "claim", "receipt": str(c.receipt_key("MQ01_06")), "item": "EQ_01_SHIELD"})
	L.check(not bool(again.get("ok", false)), "a second claim is refused (%s)" % str(again.get("reason", "")))
	var want := {"MQ01_01": 120, "MQ01_02": 100, "MQ01_03": 120, "MQ01_04": 100, "MQ01_05": 200, "MQ01_06": 134}
	for st: String in want:
		L.check(int(c.class_progress.receipts.get(str(c.receipt_key(st)), -1)) == int(want[st]), "%s receipt paid %d" % [st, want[st]])
	L.check(str(L.quest().call("quest_state", "MQ01")) == "complete", "MQ01 complete")
	L.check(str(L.quest().call("quest_state", "MQ02")) == "offered", "MQ02 offered, not accepted")
	print("MQ01FLOW level=", c.class_progress.level(), " xp=", L.xp(), " copper=", c.wallet.copper, " beat=", L.beat(), " origin=", o)
	_finish(L)


## The clash timeline as a pure function: standing on debris A takes exactly one 10 % hit; B/C miss; no hold before 18 s.
func _director_unit(L: RefCounted) -> void:
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign/opening_clash_timeline.json"))
	var a := Vector3(-9, 0, -3)
	var d: RefCounted = Mq01.ClashDirector.new(rows, {"A": a, "B": Vector3(4, 0, 10), "C": Vector3(-4, 0, 13)})
	var hits := 0
	var early_hold := false
	var dawn := -1.0
	var t := 0.0
	while t < 30.0 and dawn < 0.0:
		t += 1.0 / 60.0
		var safe := t > 10.0
		for ev: Dictionary in d.call("step", 1.0 / 60.0, a if t < 9.0 else Vector3(100, 0, 100), safe):
			if str(ev.event) == "damage":
				hits += 1
			if str(ev.event) == "final_hold" and t < 18.0:
				early_hold = true
			if str(ev.event) == "dawn":
				dawn = t
	L.call("check", hits == 1, "director: standing on A through its hit takes exactly one hit (%d)" % hits)
	L.call("check", not early_hold, "director: no final hold before 18 s even when already safe")
	L.call("check", dawn >= 22.0 and dawn < 22.2, "director: dawn after 18 s + 4 s hold (%.2f)" % dawn)
	L.call("check", is_equal_approx(Mq01.ClashDirector.DAMAGE_FRACTION, 0.10), "director: 10 % max HP per hit")


func _finish(L: RefCounted) -> void:
	var fails: PackedStringArray = L.get("fails")
	print("MQ01FLOW failed=", fails.size(), " ", fails)
	print("MQ01FLOW RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
