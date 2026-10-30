extends SceneTree
## 2026-10-30 opening side quests end to end (checklist: docs/research/2026-10-30-side-quest-flow.md). Real scene and
## campaign; positions and presses are scripted (use_at / act), the S25 climb is a real walk, combat is take_hit.
## Prints SQFLOW lines and SQFLOW RESULT PASS|FAIL. Run only through tests/run_suite.py.
const Lib := preload("res://tests/opening_test_lib.gd")
var L
var c: Node
var d: Node

func _initialize() -> void:
	_run.call_deferred()


func side(id: String) -> Node:
	for q: Node in d.get("sides"):
		if str(q.get("qid")) == id:
			return q
	return null


func use(id: String) -> void:
	var it: Node = L.scene.find_child("Use_" + id, true, false)
	if L.check(it != null, "interactable %s exists" % id):
		L.check(bool(it.call("is_available")), "%s is available" % id)
		it.call("act", L.player())
	await L.frames(2)


func expected_xp() -> int:
	var lv: int = c.class_progress.level()
	return roundi((180 + 35 * lv + 4 * lv * lv) * 0.18)


## Talks to the giver, checks the canon offer line and choices, declines once, then accepts.
func offer_and_accept(q: Node, giver: String) -> void:
	L.check(str(q.call("state")) == "available", "%s available (state %s)" % [q.qid, q.call("state")])
	await L.use_at(giver)
	var s: Dictionary = L.dialogue().get("session")
	L.check(str(s.get("title", "")) == str(q.offer_line), "%s canon offer line" % q.qid)
	L.check(L.prompt_ids() == ["accept", "later"], "%s canon choices" % q.qid)
	var labels: Array = []
	for o: Variant in s.get("options", []):
		labels.append(str(o.text))
	L.check(labels == ["I can help.", "I will come back."], "%s choice text %s" % [q.qid, str(labels)])
	await L.choose("later")
	L.check(not q.call("accepted") and str(q.call("state")) == "available", "%s 'I will come back.' keeps it open" % q.qid)
	L.check((q.call("tracker_entry") as Dictionary).has("offered"), "%s tracker shows the open offer" % q.qid)
	await L.use_at(giver)
	await L.choose("accept")
	L.check(bool(q.call("accepted")), "%s accepted" % q.qid)


## Turn-in at the giver: pays once with the formula, plays the return line; a second talk pays nothing.
func turn_in(q: Node, giver: String, items: Dictionary) -> void:
	L.check(str(q.call("state")) == "ready", "%s ready (state %s)" % [q.qid, q.call("state")])
	L.check(not (q.call("marker_points") as Array).is_empty(), "%s arrow points back to the giver" % q.qid)
	var xp0: int = c.class_progress.xp
	var cu0: int = c.wallet.copper
	var want := expected_xp()
	var lv: int = c.class_progress.level()
	var bag0: Dictionary = {}
	for id: String in items:
		bag0[id] = L.bag(id)
	await L.use_at(giver)
	L.check(bool(q.call("complete")) and c.has_receipt(c.receipt_key(q.qid)), "%s complete with receipt" % q.qid)
	L.check(c.class_progress.xp == xp0 + want, "%s class XP %d (got %d)" % [q.qid, want, c.class_progress.xp - xp0])
	L.check(c.wallet.copper == cu0 + (15 + 2 * lv) * 100, "%s silver 15 + 2L" % q.qid)
	for id: String in items:
		L.check(L.bag(id) == int(bag0[id]) + int(items[id]), "%s bag %s %+d (got %+d)" % [q.qid, id, items[id], L.bag(id) - int(bag0[id])])
	var s: Dictionary = L.dialogue().get("session")
	L.check(str(s.get("text", "")) == str(q.return_line), "%s canon return line" % q.qid)
	await L.advance_all()
	var xp1: int = c.class_progress.xp
	await L.use_at(giver)
	await L.advance_all()
	L.check(c.class_progress.xp == xp1, "%s second talk pays nothing" % q.qid)
	if L.busy():
		L.dialogue().call("close")   # the giver's next offer may be open; this test takes it explicitly
		await L.frames(1)
	print("SQFLOW %s done: level %d xp %d" % [q.qid, c.class_progress.level(), c.class_progress.xp])


func reload() -> void:
	await L.unload_scene()
	await L.load_scene()
	c = L.campaign()
	d = L.op2()


func _run() -> void:
	L = Lib.new(self, "SQFLOW")
	if not await L.load_scene():
		_finish(); return
	await L.choose_origin_first()
	await L.skip_to_mq02()
	c = L.campaign()
	d = L.op2()
	L.check(d.get("sides").size() == 5, "five side quests built")
	# --- S25 -------------------------------------------------------------------------------------------------
	var s25 := side("S25")
	L.check(str(s25.call("state")) == "locked", "S25 locked before meeting Bartle")
	await L.use_at("NPC001")
	await L.advance_all()
	await L.choose("accept")
	await L.advance_all()
	L.check(c.flag("bartle_met"), "Bartle met at OPEN10")
	c.submit_now("fixture:safe", {"type": "beat", "beat": "OPEN12"})
	await L.frames(2)
	# Early discovery: walk up before accepting; it is recorded and acknowledged.
	await L.teleport(s25.call("ground", s25.START))
	await L.frames(3)
	L.check(c.flag("S25_noticed") and not s25.call("accepted"), "S25 detour noticed before the offer (early discovery)")
	await offer_and_accept(s25, "NPC001")
	L.check(int(s25.call("stage_index")) == 1, "S25 resumes at the climb after accepting")
	await L.teleport(s25.call("ground", s25.START))
	await L.walk([s25.call("ground", s25.BEND), s25.call("ground", s25.CAMP)], 40.0)
	L.check(c.flag("S25_reached"), "S25 the camp is reached on ordinary footing (real walk)")
	L.check(L.player().global_position.y > s25.call("ground", s25.START).y + 1.5, "S25 the camp is above the road")
	await use("S25_CAMP")
	L.check(c.flag("S25_inspected"), "S25 camp inspected")
	await reload()
	s25 = side("S25")
	L.check(c.flag("S25_inspected") and int(s25.call("stage_index")) == 3, "S25 mid-quest reload resumes at the cache")
	await use("S25_CACHE")
	await turn_in(s25, "NPC001", {"M_WOODCUTTING_01": 3})
	# --- town: after the first inn night ---------------------------------------------------------------------
	c.submit_now("fixture:town", {"type": "batch", "commands": [{"type": "beat", "beat": "OPEN_DONE"},
		{"type": "flag", "flag": "ford_arrived"}, {"type": "flag", "flag": "toast_seen"}]})
	await reload()
	# --- S26 -------------------------------------------------------------------------------------------------
	var s26 := side("S26")
	await offer_and_accept(s26, "OPEN_DENA")
	await use("S26_CUPBOARD")
	for f: String in ["S26_SIGN_SKIN", "S26_SIGN_CRUMBS"]:
		await use(f)
	await reload()
	s26 = side("S26")
	L.check(int(s26.call("stage_index")) == 1 and str(s26.call("stage_text", 1)).ends_with("(2/3)"), "S26 reload keeps 2/3 signs")
	await use("S26_SIGN_GAP")
	L.check(c.flag("S26_signs"), "S26 signs followed")
	L.check(not L.scene.find_child("STANDIN_S26_TreeLizard", true, false).is_in_group(&"hostile_target"), "S26 the lizard is never a fight")
	await use("S26_LIZARD")
	await use("S26_RELEASE")
	await turn_in(s26, "OPEN_DENA", {"M_WOODCUTTING_01": 3})
	# --- Firewood (Dena) ------------------------------------------------------------------------------------
	var wood := side("SQ_FIREWOOD")
	await offer_and_accept(wood, "OPEN_DENA")
	var have: int = L.bag("M_WOODCUTTING_01")
	L.check(str(wood.call("stage_text", 0)) == "Gather Thaelun wood (%d/6)" % mini(have, 6), "firewood recount of the bag")
	c.inventory.add("M_WOODCUTTING_01", maxi(0, 6 - have))
	await L.frames(2)
	var wood_before: int = L.bag("M_WOODCUTTING_01")
	await turn_in(wood, "OPEN_DENA", {"M_WOODCUTTING_01": -6})
	L.check(L.bag("M_WOODCUTTING_01") == wood_before - 6, "firewood takes six and gives no wood back")
	# --- Ore (Ketta) -----------------------------------------------------------------------------------------
	var ore := side("SQ_ORE")
	await offer_and_accept(ore, "OPEN_KETTA")
	var sr: Node = L.scene.get("starter_resources")
	var ford := 0
	for n: Variant in sr.get("nodes"):
		if str(n.id).begins_with("FORD_"):
			ford += 1
			var root: Node3D = n.root
			var gy := float(d.call("ground_at", root.global_position.x, root.global_position.z))
			L.check(absf(root.global_position.y - gy) < 0.05, "%s stands on the strip ground" % n.id)
			L.check(L.scene.find_child("Use_GATHER_" + str(n.id), true, false) != null, "%s can be gathered" % n.id)
	L.check(ford == 5, "five Ford-side gathering nodes (got %d)" % ford)
	var arrow: Array = ore.call("marker_points")
	L.check(not arrow.is_empty() and Vector2(arrow[0].x, arrow[0].z).distance_to(Vector2(390, 173)) < 8.0, "ore arrow points at the Ford-side seam")
	# Mined ore lands straight in the gathering bag (starter_resources.inventory), as a real swing would put it.
	var inv: Dictionary = c.inventory.items()
	inv["M_MINING_01"] = maxi(4, int(inv.get("M_MINING_01", 0)))
	await L.frames(2)
	await turn_in(ore, "OPEN_KETTA", {"M_MINING_01": -4, "M_WOODCUTTING_01": 3})
	# --- S76 -------------------------------------------------------------------------------------------------
	var s76 := side("S76")
	await offer_and_accept(s76, "OPEN_ELDA")
	for t: Vector2 in s76.TRACKS:
		await L.teleport(s76.call("ground", t))
		await L.frames(3)
	L.check(c.flag("S76_tracks"), "S76 tracks followed")
	var hunters: Dictionary = s76.get("hunters")
	await L.teleport(s76.call("ground", s76.DEN + Vector2(-9, 0)))
	await L.frames(5)
	var woke := 0
	for id: String in hunters:
		if (hunters[id] as Node3D).visible:
			woke += 1
	L.check(woke == 3, "S76 the pack wakes together near the den")
	var first: String = hunters.keys()[0]
	(hunters[first] as Node3D).call("take_hit", 99999, L.player())
	await L.frames(2)
	await reload()
	s76 = side("S76")
	hunters = s76.get("hunters")
	L.check(str((hunters[first] as Node3D).get("outcome")) == "defeated" and str(s76.call("stage_text", 1)).ends_with("(1/3)"), "S76 reload keeps the defeated hunter")
	await L.teleport(s76.call("ground", s76.DEN + Vector2(-9, 0)))
	await L.frames(5)
	var xp0: int = c.class_progress.xp
	for id: String in hunters:
		if str((hunters[id] as Node3D).get("outcome")) == "":
			(hunters[id] as Node3D).call("take_hit", 99999, L.player())
			await L.frames(1)
	L.check(c.flag("S76_pack") and c.class_progress.xp == xp0 + 2 * (20 + 5 * 6), "S76 pack defeated, kill XP once each")
	await use("S76_SACK")
	L.check(c.flag("S76_sack"), "S76 marked sack recovered")
	var t0 := Time.get_ticks_msec()
	while not c.flag("S76_path") and Time.get_ticks_msec() - t0 < 90000:
		await L.frames(5)
	L.check(c.flag("S76_path"), "S76 the herder walks the path to the pasture")
	await turn_in(s76, "OPEN_ELDA", {"M_WOODCUTTING_01": 3})
	print("SQFLOW final level %d xp %d" % [c.class_progress.level(), c.class_progress.xp])
	_finish()


func _finish() -> void:
	print("SQFLOW RESULT ", "PASS" if L and L.fails.is_empty() else "FAIL")
	quit(0 if L and L.fails.is_empty() else 1)
