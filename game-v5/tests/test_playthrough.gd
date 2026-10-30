extends SceneTree
## First-playable S4 job "playthrough" (tier all): ONE headless run of the whole opening from a fresh profile,
## OPEN01 through OPEN17, in the real pilot scene, with three save-and-reload checkpoints (the whole scene is freed and a
## new one loads the same profile from disk):
##   CP1 right after packing (OPEN03)   - kit, receipt and beats survive; using the pack again grants nothing
##   CP2 at the start of MQ02 (OPEN10)  - MQ01 complete, 774 XP, 12,000 c, MQ02 offered
##   CP3 after the inn night (OPEN_DONE) - town morning, toast does not loop, MQ03 offered and not accepted
## The HUD (S4 widgets) is checked along the way. At the end: level >= 8, XP >= 2,818 + kill XP, copper 28,000 + loot
## (scavengers drop none, PROVISIONAL), MQ03 offered. It then prints one line per acceptance case (24 opening cases from
## opening_build_acceptance, 18 closure cases from opening_closure_acceptance) with pass / fail / not_run /
## not_applicable and the evidence. A case is "pass" only when this run exercised what its setup asks; partly covered
## cases stay not_run with the evidence that was gathered. OPEN_TEST24 (co-op) is not_applicable (solo build).
## Prints PLAYTHROUGH RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")
const OPEN_CASES := 24
const CLOSURE_CASES := 18

var cases: Dictionary = {}    ## id -> [status, evidence]


func _initialize() -> void:
	_run.call_deferred()


func _case(id: String, ok: bool, evidence: String) -> void:
	cases[id] = ["pass" if ok else "fail", evidence]


func _not_run(id: String, evidence: String) -> void:
	cases[id] = ["not_run", evidence]


func _hud(L: RefCounted) -> Dictionary:
	var h: Node = L.scene.get_node_or_null("FirstPlayableHUD")
	return h.call("widgets") if h != null and bool(h.get("active")) else {}


func _reload(L: RefCounted, tag: String) -> bool:
	var c: Node = L.campaign()
	L.check(not bool(c.get("save_pending")) and int(c.get("checkpoints_written")) > 0, "%s: checkpoint written before reload" % tag)
	await L.unload_scene()
	var ok: bool = await L.load_scene()
	L.check(ok and str(L.campaign().get("last_load_from")) == "main", "%s: new scene loaded from the main checkpoint" % tag)
	L.check(not _hud(L).is_empty(), "%s: HUD rebuilt after reload" % tag)
	return ok


func _run() -> void:
	var L := Lib.new(self, "PLAYTHROUGH")
	if not await L.load_scene():
		_finish(L)
		return
	var c: Node = L.campaign()
	var fresh: bool = int(c.class_progress.level()) == 1 and L.xp() == 0 and int(c.wallet.copper) == 0
	L.check(fresh, "fresh profile: L1, 0 XP, 0 copper")
	var o := await L.choose_origin_first()
	L.check(o != "", "origin chosen (%s)" % o)
	# OPEN01 + OPEN02 (two commits a few seconds apart).
	var t_commit0 := Time.get_ticks_msec()
	await L.use_at("ROLE_PARENT_A")
	await L.advance_all()
	L.check(L.beat() == "OPEN02", "OPEN01 done")
	await L.use_at("OPEN_PACK")
	await L.advance_all()
	var commit_gap_s := (Time.get_ticks_msec() - t_commit0) / 1000.0
	L.check(L.beat() == "OPEN03", "OPEN02 done at the pack")
	var kit: Array = L.op.call("kit_items")
	var counts := {}
	for it: Variant in kit:
		counts[str(it.id)] = L.bag(str(it.id))
	var kit_rc := str(L.op.call("kit_receipt"))
	var kit_in_bag: bool = not counts.is_empty() and counts.values().all(func(n: Variant) -> bool: return int(n) >= 1)
	L.check(kit_in_bag and bool(c.has_receipt(kit_rc)), "kit in the bag with its receipt")
	# --- CP1 ---
	if not await _reload(L, "CP1"):
		_finish(L)
		return
	c = L.campaign()
	var cp1_beat: bool = L.beat() == "OPEN03"
	var cp1_bag: bool = true
	for id: String in counts:
		cp1_bag = cp1_bag and L.bag(id) == int(counts[id])
	L.check(L.beat() == "OPEN03", "CP1: beat OPEN03 after reload (%s)" % L.beat())
	L.check(cp1_bag, "CP1: bag holds the same kit after reload (%s vs %s)" % [str(_counts(L, counts)), str(counts)])
	L.check(bool(c.has_receipt(kit_rc)), "CP1: kit receipt survived")
	await L.use_at("OPEN_PACK")
	await L.advance_all()
	var again_ok: bool = true
	for id: String in counts:
		again_ok = again_ok and L.bag(id) == int(counts[id])
	L.check(again_ok, "CP1: using the pack again after reload grants nothing")
	_case("OPEN_TEST04", cp1_beat and cp1_bag and again_ok and bool(c.has_receipt(kit_rc)) and kit_in_bag,
		"reloaded right after packing (new scene from disk), used the pack again: one kit, receipt and bag agree")
	_case("OPEN_EXTRA_01", L.beat() == "OPEN03" and commit_gap_s < 60.0,
		"OPEN01 and OPEN02 committed %.1f s apart; scene freed and reloaded from disk: both kept (scene reload, not an OS process kill)" % commit_gap_s)
	# OPEN03 keepsake, OPEN04 the gate.
	await L.use_at("OPEN_KEEPSAKE_SHELF")
	await L.choose("token")
	await L.advance_all()
	L.check(L.beat() == "OPEN04", "OPEN03 keepsake token")
	await L.teleport(Vector3(0, float(L.op.get("sites").call("ground", 0.0, 2.5)), 2.5))
	await L.walk([Vector3(0, 0, 6), Vector3(0, 0, 12)])
	await L.wait_beat("OPEN05", 5.0)
	var w := _hud(L)
	L.check(str((w.xp_bar as Node).get("shown_text")).begins_with("Level 1") and str((w.xp_bar as Node).get("shown_text")).contains("120 / 219"), "HUD XP bar after the gate: %s" % str((w.xp_bar as Node).get("shown_text")))
	L.check(((w.notify as Node).get("history").xp as Array).has("+120 XP"), "HUD XP lane showed +120 XP")
	# OPEN05, OPEN06 (supplied food), OPEN07.
	await L.use_at("OPEN_CAMP_WATER")
	await L.use_at("OPEN_CAMP_SHELTER")
	L.check(L.beat() == "OPEN06", "OPEN05 done")
	var gxp: Dictionary = L.scene.get("starter_resources").get("xp")
	var no_gather: bool = true
	for k: Variant in gxp:
		no_gather = no_gather and int(gxp[k]) == 0
	await L.use_at("OPEN_CAMP_SUPPLIES")
	await L.choose("supplied")
	_case("OPEN_TEST05", no_gather and L.beat() == "OPEN07", "fresh profile with 0 gathering XP (%s); supplied food completed OPEN06; no hunt needed" % str(gxp))
	await L.use_at("OPEN_CAMP_FIRE")
	await L.choose("rest")
	await L.advance_all()
	L.check(L.beat() == "OPEN08", "OPEN07 rest chosen")
	# OPEN08: walk to the shelter, no ability.
	await L.teleport(L.pos("OPEN_CAMP_FIRE") + Vector3(0, 0, 1.5))
	var hp0 := int(L.op.get("hp"))
	var t0 := Time.get_ticks_msec()
	while L.op.get("clash") == null and Time.get_ticks_msec() - t0 < 15000:
		await L.frames(1)
	await L.walk([L.pos("OPEN_CLASH_SAFE")], 15.0)
	var reached: bool = await L.wait_beat("OPEN09", 40.0)
	var lg: Array = L.op.get("log_lines")
	var no_hit: bool = int(L.op.get("hp")) == hp0 and not lg.any(func(x: String) -> bool: return x.begins_with("clash:damage"))
	var warned: bool = lg.any(func(x: String) -> bool: return x.begins_with("clash:warn_A@"))
	_case("OPEN_TEST06", reached and no_hit and warned, "walked from the hearth to the shelter with the player's own movement, no ability: warnings shown, 0 hits, dawn reached (one body size, the only one built)")
	# OPEN09 and the MQ01_06 reward.
	await L.use_at("OPEN_CAMP_SUPPLIES")
	await L.advance_all()
	await L.choose("road")
	L.check(L.beat() == "OPEN10" and L.xp() == 774 and int(c.wallet.copper) == 12000, "MQ01 done: 774 XP, 12,000 c (xp %d, c %d)" % [L.xp(), int(c.wallet.copper)])
	var pool1: Array = c.choice_pool("MQ01_06")
	if not pool1.is_empty() and L.prompt_ids() == pool1:
		await L.choose(str(pool1[0]))
	L.check((c.pending_choice(str(c.receipt_key("MQ01_06"))) as Dictionary).is_empty(), "MQ01_06 C item claimed")
	w = _hud(L)
	L.check(((w.quest_tracker as Node).get("lines").offered as Array).has("MQ02"), "HUD tracker shows MQ02 offered")
	L.check(str((w.xp_bar as Node).get("shown_text")).begins_with("Level 3"), "HUD XP bar at level 3 (%s)" % str((w.xp_bar as Node).get("shown_text")))
	# --- CP2 ---
	if not await _reload(L, "CP2"):
		_finish(L)
		return
	c = L.campaign()
	L.check(L.beat() == "OPEN10" and L.xp() == 774 and int(c.wallet.copper) == 12000, "CP2: OPEN10, 774 XP, 12,000 c after reload")
	L.check(str(L.quest().call("quest_state", "MQ01")) == "complete" and str(L.quest().call("quest_state", "MQ02")) == "offered", "CP2: MQ01 complete, MQ02 offered")
	# OPEN10.
	await L.use_at("NPC001")
	await L.advance_all()
	await L.choose("accept")
	await L.advance_all()
	L.check(L.beat() == "OPEN11", "OPEN10 accepted (at %s)" % L.beat())
	# OPEN11: the fight.
	var op2: Node = L.op2()
	var m: Node = L.melee()
	var cr: Dictionary = op2.get("creatures")
	var A: Node3D = cr["OPEN_SCAVENGER_A"]
	var B: Node3D = cr["OPEN_SCAVENGER_B"]
	var C: Node3D = cr["OPEN_SCAVENGER_C"]
	var xp0 := L.xp()
	await L.teleport(L.pos("OPEN_SCAVENGER_A") + Vector3(-3, 0, 0))
	var t1 := Time.get_ticks_msec()
	while not bool(A.call("targetable")) and Time.get_ticks_msec() - t1 < 8000:
		await L.frames(1)
	# Tab selects; a Measured Blow from far away is a clear range failure and the selection stays.
	m.call("cycle_target")
	var tab_ok: bool = m.get("target") == A
	var keep := L.player().global_position
	_put(L, A.global_position + Vector3(-9, 0, 0))
	await L.frames(1)
	var far: Dictionary = m.call("try_use", "CL01_A01")
	var range_ok: bool = not bool(far.get("ok", false)) and str(far.get("reason", "")) == "no_target_in_range" and m.get("target") == A and int(A.get("hp")) == int(A.get("max_hp"))
	_not_run("OPEN_TEST09", "partly: Tab selected A (%s), a Measured Blow at 9 m refused as %s with the target kept and no damage (%s); the mouse click and camera turn were not exercised headless" % [str(tab_ok), str(far.get("reason", "")), str(range_ok)])
	_put(L, keep)
	# Main slots 11 and 12 hold Measured Blow; both go through the same authority path (try_use).
	var saved_slots: Array = (m.get("slots") as Array).duplicate()
	m.get("slots")[10] = "CL01_A01"
	m.get("slots")[11] = "CL01_A01"
	var used11: bool = false
	var used12: bool = false
	var t2 := Time.get_ticks_msec()
	while (not used11 or not used12) and str(A.get("outcome")) == "" and Time.get_ticks_msec() - t2 < 15000:
		if m.get("target") != A:
			m.call("select", A)
		var p := L.player()
		if p.global_position.distance_to(A.global_position) > 2.0:
			_put(L, A.global_position + (p.global_position - A.global_position).normalized() * 1.8)
		var r: Dictionary = m.call("use_slot", 10 if not used11 else 11)
		if bool(r.get("ok", false)):
			if not used11:
				used11 = true
			else:
				used12 = true
		await L.frames(1)
	await L.frames(20)
	var a_hits := (m.get("log_lines") as Array).filter(func(x: String) -> bool: return x.begins_with("hit:CL01_A01:OPEN_SCAVENGER_A:")).size()
	_case("OPEN_TEST10", used11 and used12 and a_hits >= 2, "Measured Blow placed in main slots 11 and 12; each use_slot went through try_use (authority) and landed (%d hits on A)" % a_hits)
	m.set("slots", saved_slots)
	await _fight(L, m, A, "defeated", 25.0)
	var w2 := -1.0
	var t3 := Time.get_ticks_msec()
	while w2 < 0.0 and Time.get_ticks_msec() - t3 < 8000:
		await L.frames(1)
		w2 = _t(op2.get("log_lines"), "wave:2@")
	# Spam Measured Blow every frame while auto-attack runs on B.
	var hits_b0 := (m.get("log_lines") as Array).size()
	await _fight(L, m, B, "defeated", 25.0, true)
	var b_times: Array[float] = []
	for x: Variant in (m.get("log_lines") as Array).slice(hits_b0):
		if str(x).begins_with("hit:CL01_A01:OPEN_SCAVENGER_B:"):
			b_times.append(float(str(x).split("@")[1]))
	var min_gap := 99.0
	for i: int in range(1, b_times.size()):
		min_gap = minf(min_gap, b_times[i] - b_times[i - 1])
	_case("OPEN_EXTRA_06", b_times.size() >= 2 and min_gap >= 1.49, "Measured Blow pressed every frame with auto-attack on: %d hits on B, smallest gap %.2f s (GCD 1.5 s), one hit per swing" % [b_times.size(), min_gap])
	await _fight(L, m, C, "retreated", 30.0)
	var tells: bool = (A.get("events") as Array).any(func(x: String) -> bool: return x.begins_with("tell@")) and (B.get("events") as Array).any(func(x: String) -> bool: return x.begins_with("tell@"))
	var one_then_two: bool = _t(op2.get("log_lines"), "wave:1@") >= 0.0 and w2 > 0.0
	_case("OPEN_TEST11", L.beat() == "OPEN12" and str(A.get("outcome")) == "defeated" and one_then_two and tells,
		"solo in the starting kit: A alone, then B and C (wave 2); tells seen on A and B; A, B defeated, C retreated; no companion or long cooldown used")
	L.check(L.xp() == xp0 + 70 + 360, "kill XP 35 x2 (none for the retreat) + MQ02_02 360 (xp %d)" % L.xp())
	w = _hud(L)
	L.check(int((w.combat_text as Node).get("popped")) >= 4, "HUD combat numbers shown for the hits (%d)" % int((w.combat_text as Node).get("popped")))
	# OPEN12: cargo, A twice.
	await L.advance_all()
	await L.use_at("OPEN_CARGO_A")
	await L.advance_all()
	var after_one := (c.state.cargo as Dictionary).size()
	var keys_one := str((c.state.cargo as Dictionary).keys())
	# The same cargo event a second time (straight to its handler: standing at A, Use would focus the nearer cargo B).
	op2.call("_use_cargo", "OPEN_CARGO_A")
	await L.advance_all()
	var after_two := (c.state.cargo as Dictionary).size()
	_case("OPEN_TEST14", after_one == 1 and after_two == 1 and str((c.state.cargo as Dictionary).keys()) == keys_one, "cargo A event fired twice: counter %d then %d %s (stays within 0..3)" % [after_one, after_two, keys_one])
	await L.use_at("OPEN_CARGO_B")
	await L.advance_all()
	await L.use_at("OPEN_CARGO_C")
	await L.advance_all()
	L.check(L.beat() == "OPEN13" and (c.state.cargo as Dictionary).size() == 3, "three cargo pieces in escrow")
	# OPEN13: lamps first.
	await L.use_at("NPC001")
	await L.choose("lamps")
	await L.advance_all()
	L.check(L.beat() == "OPEN14", "OPEN13 lamps first")
	# OPEN14: the escort, player staying beside the wagon (4x game time).
	Engine.time_scale = 4.0
	var car: Node3D = op2.get("caravan")
	var t4 := Time.get_ticks_msec()
	while L.beat() == "OPEN14" and Time.get_ticks_msec() - t4 < 120000:
		_put(L, car.global_position + Vector3(3.5, 0, 0))
		await L.frames(1)
	Engine.time_scale = 1.0
	L.check(L.beat() == "OPEN15", "escort done (at %s)" % L.beat())
	# OPEN15 arrival, OPEN16 town.
	await L.advance_all()
	await L.teleport(L.pos("SITE_OPEN_TOWN") + Vector3(0, 0, 12))
	await L.frames(3)
	L.check(L.beat() == "OPEN16", "arrived in the yard")
	await L.advance_all()
	await L.use_at("OPEN_KETTA")
	await L.advance_all()
	await L.use_at("OPEN_ELDA")
	await L.advance_all()
	await L.choose("brief")
	await L.advance_all()
	L.check(L.beat() == "OPEN17", "OPEN16 done (at %s)" % L.beat())
	# OPEN17: the brief toast path, then rest. No fee.
	await L.advance_all()
	var copper_before_rest := int(c.wallet.copper)
	await L.use_at("OPEN_INN_BED")
	await L.choose("brief")
	await L.advance_all()
	await L.choose("rest")
	var rested: bool = L.beat() == "OPEN_DONE"
	L.check(rested, "OPEN17 rest done (at %s)" % L.beat())
	await L.advance_all()
	var pool2: Array = c.choice_pool("MQ02_06")
	if not pool2.is_empty() and L.prompt_ids() == pool2:
		await L.choose(str(pool2[0]))
	var stage_copper := int((c.reward_rows() as Dictionary).get("MQ02_06", {}).get("currency_copper", -1))
	var no_fee: bool = int(c.wallet.copper) == copper_before_rest + stage_copper   # only the MQ02_06 stage reward, no fee
	var copper_end := int(c.wallet.copper)
	# --- CP3 ---
	if not await _reload(L, "CP3"):
		_finish(L)
		return
	c = L.campaign()
	var morning: bool = str(c.state.get("time_segment", "")) == "town_morning" and c.flag("opening_slice_complete") and c.flag("toast_seen")
	var mq03: bool = str(L.quest().call("quest_state", "MQ03")) == "offered"
	await L.use_at("OPEN_DENA")
	var dena_prompt: Array = L.prompt_ids()
	var no_loop: bool = not dena_prompt.has("toast") and not dena_prompt.has("brief")
	await L.advance_all()
	L.check(morning and mq03 and no_loop, "CP3: town morning, toast seen once, MQ03 offered, Dena does not loop the toast")
	_case("OPEN_TEST21", morning and mq03 and no_loop, "slept, scene freed and reloaded: town morning, Dena gives her repeat line (no toast prompt), MQ03 offered not complete")
	_case("OPEN_EXTRA_14", rested and morning and mq03 and no_fee and str(c.state.choices.get("toast", "")) == "brief",
		"brief nod path at the bed, then sleep (the bench and Dena skipped); morning and MQ03 hook kept after reload; no fee: copper %d before, %d after = + the MQ02_06 reward %d only" % [copper_before_rest, copper_end, stage_copper])
	# Final numbers.
	var lv := int(c.class_progress.level())
	L.check(lv >= 8, "level >= 8 (L%d)" % lv)
	L.check(L.xp() >= 2818 + 70, "XP >= 2,818 + 70 kill XP (%d)" % L.xp())
	L.check(int(c.wallet.copper) == 28000, "copper 28,000 + 0 loot (%d)" % int(c.wallet.copper))
	L.check(mq03 and not c.flag("MQ03_accepted"), "MQ03 offered, not accepted")
	var sum1 := 0
	var sum2 := 0
	for st: String in ["MQ01_01", "MQ01_02", "MQ01_03", "MQ01_04", "MQ01_05", "MQ01_06"]:
		sum1 += int(c.class_progress.receipts.get(str(c.receipt_key(st)), 0))
	for st: String in ["MQ02_01", "MQ02_02", "MQ02_03", "MQ02_04", "MQ02_05", "MQ02_06"]:
		sum2 += int(c.class_progress.receipts.get(str(c.receipt_key(st)), 0))
	_case("OPEN_TEST18", sum1 == 774 and sum2 == 2044 and L.xp() == sum1 + sum2 + 70, "stage receipts MQ01 %d, MQ02 %d; total XP %d = stages + 70 kill XP (combat XP separate, no whole-quest bonus)" % [sum1, sum2, L.xp()])
	w = _hud(L)
	L.check(str((w.xp_bar as Node).get("shown_text")).begins_with("Level %d" % lv), "HUD XP bar shows level %d after reload (%s)" % [lv, str((w.xp_bar as Node).get("shown_text"))])
	L.check(((w.quest_tracker as Node).get("lines").offered as Array).has("MQ03"), "HUD tracker shows MQ03 offered")
	# Cases this run does not exercise.
	_not_run("OPEN_TEST01", "fresh profile started at the homestead at L1; no appearance system or separate original-save roster exists yet to check")
	_not_run("OPEN_TEST02", "one origin (%s) only; its four family members were cast from data; the other six origins not run" % o)
	_not_run("OPEN_TEST03", "one keepsake branch (token) only; mq01_flow covers 'none'")
	_not_run("OPEN_TEST07", "no death in this run (death_respawn job covers grave respawn separately)")
	_not_run("OPEN_TEST08", "visual camera check; needs a person or a capture run")
	_not_run("OPEN_TEST12", "no retry after a defeat in this run")
	_not_run("OPEN_TEST13", "the bag has no slot limit yet (PROVISIONAL), so 'full bag' cannot be set up in the game")
	_not_run("OPEN_TEST15", "one load order (lamps) only; mq02_flow ran food")
	_not_run("OPEN_TEST16", "no reload during a wagon leg")
	_not_run("OPEN_TEST17", "no in-game full bag (see OPEN_TEST13); campaign_save covers a pending reward with a test capacity")
	_not_run("OPEN_TEST19", "Teral assembly at the public bench is not built")
	_not_run("OPEN_TEST20", "personal workbench preview is not built")
	_not_run("OPEN_TEST22", "no game menu exists to interrupt dialogue with")
	_not_run("OPEN_TEST23", "not in this run; campaign_save covers unreadable/corrupt saves and backup fall-back; disk failure untested")
	cases["OPEN_TEST24"] = ["not_applicable", "solo-only candidate: co-op is not implemented"]
	_not_run("OPEN_EXTRA_02", "no modal game menu exists")
	_not_run("OPEN_EXTRA_03", "the player went straight to the shelter")
	_not_run("OPEN_EXTRA_04", "no reload during the clash")
	_not_run("OPEN_EXTRA_05", "food was not spent or discarded before camp")
	_not_run("OPEN_EXTRA_07", "Shield Turn not learned in this run")
	_not_run("OPEN_EXTRA_08", "Iron Guard facing not exercised")
	_not_run("OPEN_EXTRA_09", "rank investment not exercised")
	_not_run("OPEN_EXTRA_10", "C retreated but no reload after its escape in this run")
	_not_run("OPEN_EXTRA_11", "one equipment option per stage, bag not full")
	_not_run("OPEN_EXTRA_12", "wagon never blocked in this run (mq02_flow covers wait and regroup)")
	_not_run("OPEN_EXTRA_13", "grave Rest not used")
	_not_run("OPEN_EXTRA_15", "no existing high-level character or roster to start from")
	_not_run("OPEN_EXTRA_16", "creatures are STANDIN boxes; study creatures not built")
	_not_run("OPEN_EXTRA_17", "partly: hud_smoke shows unbuilt slots report unavailable with no XP/copper/items; the game has no HUD tabs yet")
	_not_run("OPEN_EXTRA_18", "disk failure during a reward write not exercised")
	_report_cases(L)
	print("PLAYTHROUGH level=", lv, " xp=", L.xp(), " copper=", c.wallet.copper, " beat=", L.beat(), " origin=", o)
	_finish(L)


func _report_cases(L: RefCounted) -> void:
	var tally := {"pass": 0, "fail": 0, "not_run": 0, "not_applicable": 0}
	var ids: Array[String] = []
	for i: int in range(1, OPEN_CASES + 1):
		ids.append("OPEN_TEST%02d" % i)
	for i: int in range(1, CLOSURE_CASES + 1):
		ids.append("OPEN_EXTRA_%02d" % i)
	for id: String in ids:
		var r: Array = cases.get(id, ["not_run", "not reported"])
		tally[r[0]] = int(tally[r[0]]) + 1
		print("PLAYTHROUGH CASE %s %s | %s" % [id, r[0], r[1]])
		L.check(str(r[0]) != "fail", "acceptance case %s did not fail" % id)
	print("PLAYTHROUGH CASES pass=%d fail=%d not_run=%d not_applicable=%d" % [tally.pass, tally.fail, tally.not_run, tally.not_applicable])
	not_run_cases = int(tally.not_run)
	all_cases = ids.size()


func _counts(L: RefCounted, counts: Dictionary) -> Dictionary:
	var out := {}
	for id: String in counts:
		out[id] = L.bag(id)
	return out


func _put(L: RefCounted, at: Vector3) -> void:
	var p: Node3D = L.player()
	p.global_position = Vector3(at.x, float(L.op.get("sites").call("ground", at.x, at.z)) + 0.15, at.z)
	p.velocity = Vector3.ZERO


## Selects the creature and auto-attacks until it resolves as `want`. spam: also presses Measured Blow every frame.
func _fight(L: RefCounted, m: Node, cr: Node3D, want: String, timeout_s: float, spam: bool = false) -> void:
	var t0 := Time.get_ticks_msec()
	while str(cr.get("outcome")) == "" and Time.get_ticks_msec() - t0 < int(timeout_s * 1000.0):
		if str(cr.get("state")) != "dormant" and cr.visible:
			if m.get("target") != cr:
				m.call("select", cr)
			if not bool(m.get("auto_attack")):
				m.set("auto_attack", true)
		if spam and m.get("target") == cr:
			m.call("try_use", "CL01_A01")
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


var not_run_cases := 0
var all_cases := 0


func _finish(L: RefCounted) -> void:
	Engine.time_scale = 1.0
	var fails: PackedStringArray = L.get("fails")
	print("PLAYTHROUGH failed=", fails.size(), " ", fails)
	# Codex #36 finding 6: a PASS with cases not run says so on the result line (the suite matches the PASS prefix).
	var partial := " (PARTIAL: %d of %d acceptance cases not run; teleports, not a human route)" % [not_run_cases, all_cases] if not_run_cases > 0 else ""
	print("PLAYTHROUGH RESULT ", ("PASS" + partial) if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
