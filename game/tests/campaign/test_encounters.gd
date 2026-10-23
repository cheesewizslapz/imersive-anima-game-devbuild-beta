extends SceneTree
## Encounter director test (build-1-40 B4, 2026-10-20). Suite job "encounters", prefix ENCOUNTER, tier core.
##   python -I tests/run_suite.py --job encounters
## Headless, no hub scene: a scratch world node and a stub player stand in for the hub.
## 1) the creature adapter: canon Ruvashi damage (46.1 at level 10) against the canon player health model, the damage
##    scale derived from the canon opening fight, the opening variant unscaled, humanoid rows and aliases, kill XP
## 2) ambient cells: no species above its region's canon level band, nothing inside the homestead keep-out, packs spawn
##    near the player and leave when the player is far
## 3) a spawned Ruvashi (scripted individual) fights the player, dies once, grants its loot roll and kill XP once
##    through Campaign (legacy Drops pays nothing), reports QuestRunner kill, and survives a reload as resolved
## 4) ENC_MQ03_01_OUTER_EDGE through the quest: an overkill hit makes it retreat (never die), the retreat grants no loot,
##    copper or XP, and still resolves the quest record MQ03_01_A
## 5) a dungeon room spawns from dungeon_encounters.json
## Autoloads are reached through root.get_node (this file compiles before they exist).

const OURS: Array[String] = ["scripts/campaign/encounter_director.gd", "scripts/campaign/canon_creature_adapter.gd",
	"scripts/economy/drops.gd", "tests/campaign/test_encounters.gd"]
const Adapter := preload("res://scripts/campaign/canon_creature_adapter.gd")


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


class StubPlayer extends Node3D:
	var hits: Array = []

	func take_hit(hit: Dictionary) -> void:
		hits.append(hit)

	func is_alive() -> bool:
		return true


var catcher: Catcher = Catcher.new()
var fails := 0
var dir := ""
var camp: Node
var qr: Node
var inv: Node
var eco: Node
var saves: Node
var drops: Node
var ed: Node


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("ENCOUNTER %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _count(id: String) -> int:
	var n := 0
	for e: Dictionary in inv.call("bag"):
		if str(e.get("id", "")) == id:
			n += int(e.get("count", 0))
	return n


func _hit(n: Node, amount: float, src: Node3D) -> void:
	n.call("take_hit", {"amount": amount, "kind": "ability", "ability": "CL01_A01", "source": src, "dir": Vector3.FORWARD,
		"point": (n as Node3D).global_position, "knockback": 0.0, "stagger": 0.0})


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	inv = root.get_node("Inventory")
	eco = root.get_node("Economy")
	saves = root.get_node("SaveManager")
	drops = root.get_node("Drops")
	ed = drops.call("encounters") if drops.has_method("encounters") else null
	_check(camp != null and qr != null and ed != null, "Campaign, QuestRunner and Drops.encounters() (the encounter director) exist")
	if camp == null or qr == null or ed == null:
		return _end()
	# isolation (tests/test_start_screen.gd:115-120 pattern, plus inventory, mirror, photos and the profiles folder)
	dir = "user://encounter_test_%d" % Time.get_ticks_usec()
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", dir + "/characters/roster.json")
	roster.set("saves_dir_override", dir + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", dir + "/characters/inventory.json")
	saves.set("save_dir", dir + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", dir + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", dir + "/photos/")
	camp.set("profiles_dir", dir + "/profiles/")

	# --- 1) the adapter: canon damage against the player health model ---
	var raw: Dictionary = Adapter.kinds().get("cr001_ruvashi", {})
	var ruv := Adapter.kind_for("CR001")
	var s := Adapter.damage_scale()
	var cost_raw := Adapter.fight_cost(raw, 10)
	var cost := Adapter.fight_cost(ruv, 10)
	var anchor := Adapter.anchor_cost()
	print("ENCOUNTER INFO  Ruvashi L10: canon hit %.1f every %.1f s, 632 HP vs player 316 HP / attack 48 -> unscaled cost %.0f%% of max health per even 1v1; canon opening anchor %.1f%%; damage scale %.4f -> hit %.1f, cost %.1f%%"
		% [float(raw.get("damage", 0.0)), Adapter.attack_cycle(raw), cost_raw * 100.0, anchor * 100.0, s, float(ruv.get("damage", 0.0)), cost * 100.0])
	_check(is_equal_approx(float(raw.get("damage", 0.0)), 46.1) and Adapter.player_max_health(10) == 316.0 and cost_raw > 1.0,
		"canon check: an unscaled level-10 Ruvashi (46.1 per hit) out-damages a level-10 player's 316 health in an even 1v1", "cost %.2f" % cost_raw)
	_check(s > 0.05 and s < 0.2 and is_equal_approx(float(ruv.get("canon_damage", 0.0)), 46.1) and absf(cost - anchor) < 0.01 and anchor > 0.12 and anchor < 0.2,
		"the adapter scales canon damage so an even ordinary 1v1 costs what the canon opening fight costs (about 16%)",
		"scale %.4f, hit %.1f, cost %.3f vs anchor %.3f" % [s, float(ruv.get("damage", 0.0)), cost, anchor])
	var opening := Adapter.kind_for("cr001_open_scavenger")
	_check(float(opening.get("damage", 0.0)) == 10.0 and float(opening.get("hp", 0.0)) == 89.0 and is_equal_approx(Adapter.attack_cycle(opening), 2.8),
		"the canon opening variant keeps its authored numbers (89 HP, hit 10 every 2.8 s)", str([opening.get("hp"), opening.get("damage"), Adapter.attack_cycle(opening)]))
	var ruv26 := Adapter.kind_for("CR001", 26)
	_check(int(ruv26.get("level", 0)) == 26 and float(ruv26.get("hp", 0.0)) == float(roundi(Adapter.player_max_health(26) * 2.0))
		and is_equal_approx(float(ruv26.get("canon_damage", 0.0)), snappedf(Adapter.attack_rating(26) * 1.2 * 0.8, 0.1)),
		"a spec level re-stats the kind with the canon formulas (CR001 at 26)", str([ruv26.get("hp"), ruv26.get("canon_damage")]))
	var enf := Adapter.kind_for("HUM_IVEN_ENFORCER", 33)
	var thief := Adapter.kind_for("PROV_CARGO_THIEF", 14)
	_check(float(enf.get("hp", 0.0)) == 868.0 and is_equal_approx(float(enf.get("surrender_at", 0.0)), 0.1) and ResourceLoader.exists(str(enf.get("model", "")))
		and str(thief.get("humanoid", "")) == "HUM_CARGO_THIEF" and str(enf.get("label", "")).begins_with("STAND-IN"),
		"humanoid rows: HUM_IVEN_ENFORCER L33 (868 HP, surrenders at 10%, stand-in model and label); PROV_CARGO_THIEF resolves to HUM_CARGO_THIEF",
		str([enf.get("hp"), enf.get("model"), thief.get("humanoid")]))
	# canon ch20: round(class_xp_to_next / 35); elite x2, named boss x5; >10 below x0.25; >10 above capped at 120%
	var b10 := roundi(float(Adapter.class_step(10)) / 35.0)
	var b25 := roundi(float(Adapter.class_step(25)) / 35.0)
	var xps := [Adapter.kill_xp(10, 10), Adapter.kill_xp(10, 10, "elite"), Adapter.kill_xp(10, 10, "boss"), Adapter.kill_xp(5, 10),
		Adapter.kill_xp(10, 25), Adapter.kill_xp(36, 25), Adapter.kill_xp(30, 25)]
	_check(b10 == 27 and xps == [27, 54, 135, 27, roundi(b25 * 0.25), roundi(b25 * 1.2), b25],
		"canon kill XP (ch20): 27 for an even level-10 kill (930 / 35), elite x2, boss x5, flat within 10 levels, a quarter more than 10 below, 120% more than 10 above",
		str(xps))
	_check(Adapter.rank_of(Adapter.kind_for(Adapter.kind_for_loot("W01"))) == "boss" and Adapter.rank_of(Adapter.kind_for("CR001")) == "ordinary",
		"kill XP rank: the wilderness boss W01 pays the named-boss grant, the CR001 species the ordinary one",
		str([Adapter.rank_of(Adapter.kind_for(Adapter.kind_for_loot("W01"))), Adapter.rank_of(Adapter.kind_for("CR001"))]))

	# --- a new adventure at level 10 ---
	var cr: Dictionary = camp.call("create_profile", {"name": "Encounter Tester", "body": "warrior_orange"})
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")), "an adventure profile is entered", str(cr.get("reason", "")))
	if not bool(camp.call("is_active")):
		return _end()
	var uid := str(camp.call("character_uid"))
	camp.call("add_class_xp", int(camp.call("class_xp_for_level", 10)), "enctest:level10")
	_check(int(camp.call("level_of_class")) == 10, "the test character is class level 10", str(camp.call("level_of_class")))
	var world := Node3D.new()
	world.name = "EncounterTestWorld"
	root.add_child(world)
	var pl := StubPlayer.new()
	pl.name = "StubPlayer"
	pl.add_to_group(&"player")
	world.add_child(pl)
	ed.set("world_parent", world)
	ed.set("auto_activate", false)
	ed.set("ambient_enabled", false)
	ed.call("ensure_loaded")

	# --- 2) ambient cells by region level band ---
	var cells: Array = ed.get("cells")
	var skipped: Dictionary = ed.get("cells_skipped")
	var home: Vector3 = ed.call("site_position", "SITE_OPEN_HOME")
	var near_home := 0
	var over_band := 0
	var r01_cr001 := 0
	for c: Variant in cells:
		var cd: Dictionary = c
		var p: Vector3 = cd["pos"]
		if Vector2(p.x - home.x, p.z - home.z).length() < 300.0:
			near_home += 1
		if str(cd["region"]) == "R01" and int(cd["level"]) > 17:
			over_band += 1
		if str(cd["region"]) == "R01" and str(cd["actor"]) == "CR001":
			r01_cr001 += 1
	_check(cells.size() > 0 and near_home == 0 and over_band == 0 and r01_cr001 > 0 and str(skipped.get("CELL_74_CR021", "")).contains("outside R01"),
		"ambient cells: Ruvashi in R01, nothing above R01's canon band [1,17] (the level-30 Tervuun cell 289 m from home is skipped), nothing near home",
		"%d cells, %d skipped, CELL_74_CR021: %s" % [cells.size(), skipped.size(), str(skipped.get("CELL_74_CR021", "kept"))])
	var cell: Dictionary = {}
	for c: Variant in cells:
		if str((c as Dictionary)["actor"]) == "CR001":
			cell = c
			break
	var before_amb := (ed.call("live_ids") as Array).size()
	var cpos: Vector3 = cell.get("pos", Vector3.ZERO)
	ed.call("_poll_ambient", cpos + Vector3(120.0, 0.0, 0.0))
	var amb: Array = []
	var all_amb: Array = []
	for id: Variant in ed.call("live_ids"):
		if str(id).begins_with("AMB:%s:" % str(cell.get("id", ""))):
			amb.append(id)
		if str(id).begins_with("AMB:"):
			all_amb.append(id)
	var pack: Array = cell.get("pack", [3, 5])
	var first_amb := ed.call("live_node", str(amb[0])) as Node3D if not amb.is_empty() else null
	_check(amb.size() >= int(pack[0]) and amb.size() <= int(pack[1]) and first_amb != null and first_amb.has_meta(&"campaign_owned")
		and first_amb.get_node_or_null(^"StandInLabel") != null,
		"an ambient Ruvashi pack (canon pack size) spawns 120 m from the player, campaign-owned and labelled STAND-IN", "%d spawned at %s" % [amb.size(), str(cell.get("id", ""))])
	ed.call("_poll_ambient", cpos + Vector3(20000.0, 0.0, 0.0))   # far from every cell (no new pack spawns there)
	await process_frame
	var left := 0
	for id: Variant in all_amb:
		if ed.call("live_node", str(id)) != null:
			left += 1
	_check(left == 0 and (ed.call("live_ids") as Array).size() == before_amb, "the packs leave when the player is far away (nothing resolved)", "%d left" % left)

	# --- 3) a scripted Ruvashi: fights, dies once, loot and XP once, survives a reload ---
	var seed_v := -1
	var expect: Dictionary = {}
	for sd: int in range(1, 200):
		var r := RandomNumberGenerator.new()
		r.seed = sd
		var e: Dictionary = drops.call("roll_campaign", "CAMP_SPECIES_CR001", {"rng": r})
		if not (e.get("items", []) as Array).is_empty():   # copper is whatever the table pays (canon: beasts pay none)
			seed_v = sd
			expect = e
			break
	(ed.get("loot_rng") as RandomNumberGenerator).seed = seed_v
	var before_state: Dictionary = camp.call("save_state")
	var xp0 := int(camp.call("class_xp_total"))
	var cu0 := int(eco.call("copper", uid))
	var hide0 := _count("M_HUNTING_01")
	var prot0 := _count("MAT_01_PROTEIN")
	var paid0 := int(drops.get("kills_paid"))
	var ruv_node := ed.call("spawn_individual", "ENCTEST_RUV_1", "CR001", Vector3(0.0, 0.0, 4.0), -1, {"scripted": true}) as Node3D
	_check(ruv_node != null and ruv_node.is_in_group(&"combat_target") and ruv_node.is_in_group(&"campaign_actor") and is_equal_approx(float(ruv_node.get("max_hp")), 632.0)
		and is_equal_approx(float((ruv_node.get("cfg") as Dictionary).get("damage", 0.0)), float(ruv.get("damage", -1.0))),
		"a Ruvashi spawns as a campaign individual (632 HP, scaled damage)", str(ruv_node.get("cfg").get("damage") if ruv_node else "none"))
	if ruv_node == null:
		return _end()
	var t0 := Time.get_ticks_msec()
	for _i: int in 900:
		await process_frame
		if not pl.hits.is_empty():
			break
	var got: Dictionary = pl.hits[0] if not pl.hits.is_empty() else {}
	_check(not pl.hits.is_empty() and is_equal_approx(float(got.get("amount", 0.0)), float(ruv.get("damage", -1.0))) and got.get("source") == ruv_node,
		"it notices, closes in and strikes the player with the scaled canon damage", "%s after %d ms" % [str(got.get("amount", "no hit")), Time.get_ticks_msec() - t0])
	for _i: int in 8:
		if not bool(ruv_node.call("is_alive")):
			break
		_hit(ruv_node, 100.0, pl)
	await process_frame
	var key := str(camp.call("receipt_key", "kill:ENCTEST_RUV_1"))
	var kill_xp := Adapter.kill_xp(10, int(camp.call("level_of_class")))
	var exp_hide := 0
	var exp_prot := 0
	for it: Variant in expect.get("items", []):
		if str((it as Dictionary)["id"]) == "M_HUNTING_01":
			exp_hide += int((it as Dictionary)["count"])
		elif str((it as Dictionary)["id"]) == "MAT_01_PROTEIN":
			exp_prot += int((it as Dictionary)["count"])
	_check(int(ruv_node.get("deaths")) == 1 and str(ed.call("outcome", "ENCTEST_RUV_1")) == "killed" and bool(camp.call("has_receipt", key)),
		"it dies once and resolves as killed under receipt character:run:kill:<id>", key)
	_check(int(camp.call("class_xp_total")) - xp0 == kill_xp and int(eco.call("copper", uid)) - cu0 == int(expect.get("copper", 0))
		and _count("M_HUNTING_01") - hide0 == exp_hide and _count("MAT_01_PROTEIN") - prot0 == exp_prot and int(drops.get("kills_paid")) == paid0,
		"the kill grants its campaign loot roll and kill XP through Campaign (legacy Drops pays nothing)",
		"xp +%d (want %d), copper +%d (want %d), hide +%d (want %d), protein +%d (want %d), seed %d" % [int(camp.call("class_xp_total")) - xp0, kill_xp,
		int(eco.call("copper", uid)) - cu0, int(expect.get("copper", 0)), _count("M_HUNTING_01") - hide0, exp_hide, _count("MAT_01_PROTEIN") - prot0, exp_prot, seed_v])
	var xp1 := int(camp.call("class_xp_total"))
	var cu1 := int(eco.call("copper", uid))
	var hide1 := _count("M_HUNTING_01")
	ruv_node.emit_signal("died", ruv_node)
	var again: Dictionary = ed.call("resolve", "ENCTEST_RUV_1", "killed")
	var dup: Dictionary = camp.call("submit", "enc:ENCTEST_RUV_1", -1, {"type": "grant", "receipt": key, "class_xp": kill_xp})
	_check(again.is_empty() and int(camp.call("class_xp_total")) == xp1 and int(eco.call("copper", uid)) == cu1 and _count("M_HUNTING_01") == hide1
		and not (bool(dup.get("ok", false)) and not bool(dup.get("duplicate", false))),
		"a repeated death signal, a repeated resolve and a replayed grant pay nothing", str(dup.get("reason", dup.get("duplicate", ""))))
	var kills: Array = []
	for n: Variant in ed.get("notified"):
		if str((n as Array)[0]) == "kill" and str(((n as Array)[1] as Dictionary).get("actor_id", "")) == "ENCTEST_RUV_1":
			kills.append(n)
	_check(kills.size() == 1 and str(((kills[0] as Array)[1] as Dictionary).get("creature", "")) == "CR001", "QuestRunner.notify('kill', {creature CR001, actor_id}) is sent once", str(kills))
	# reload
	var ck: Dictionary = saves.call("read_save", "checkpoint")
	var ck_state: Dictionary = ((ck.get("data", {}) as Dictionary).get("quests", {}) as Dictionary).get("campaign", {})
	var ck_rec: Dictionary = (ck_state.get("encounters", {}) as Dictionary).get("ENCTEST_RUV_1", {})
	_check(str(ck_rec.get("state", "")) == "killed" and ((ck_state.get("receipts", {}) as Dictionary).has(key)),
		"the kill was written to the checkpoint save (encounters section and receipt)", str(ck_rec))
	camp.call("load_state", before_state)
	var rolled_back := str(ed.call("outcome", "ENCTEST_RUV_1"))
	camp.call("load_state", ck_state)
	var respawn := ed.call("spawn_individual", "ENCTEST_RUV_1", "CR001", Vector3(0.0, 0.0, 4.0), -1, {"scripted": true}) as Node3D
	_check(rolled_back == "" and str(ed.call("outcome", "ENCTEST_RUV_1")) == "killed" and respawn == null,
		"after loading the checkpoint it stays resolved and is never respawned (an older state shows it unresolved)", "older: '%s'" % rolled_back)

	# --- 4) the quest encounter ENC_MQ03_01_OUTER_EDGE: retreat, no loot ---
	camp.call("submit_now", "enctest:mq02", {"type": "flag", "flag": "MQ02_06_complete"})
	_check(str(qr.call("current_record", "MQ03")) == "MQ03_01_A" and (qr.call("active_records") as Array).has("MQ03_01_A"),
		"MQ03_01_A (kill CR001, encounter ENC_MQ03_01_OUTER_EDGE) is active", str(qr.call("quest_status", "MQ03")))
	var spawned: Array = ed.call("activate", "ENC_MQ03_01_OUTER_EDGE", Vector3(0.0, 0.0, -8.0))
	var edge: Node3D = spawned[0] if not spawned.is_empty() else null
	_check(spawned.size() == 1 and edge != null and is_equal_approx(float((edge.get("cfg") as Dictionary).get("retreat_at", 0.0)), 0.2),
		"activate spawns the encounter's one level-10 Ruvashi with its retreat threshold (20%)", str(spawned.size()))
	if edge == null:
		return _end()
	var xp2 := int(camp.call("class_xp_total"))
	var cu2 := int(eco.call("copper", uid))
	var hide2 := _count("M_HUNTING_01")
	var prot2 := _count("MAT_01_PROTEIN")
	_hit(edge, 2000.0, pl)
	await process_frame
	var ekey := str(camp.call("receipt_key", "kill:ENC_MQ03_01_OUTER_EDGE#1"))
	_check(str(ed.call("outcome", "ENC_MQ03_01_OUTER_EDGE#1")) == "retreated" and int(edge.get("deaths")) == 0 and not edge.is_in_group(&"combat_target"),
		"an overkill hit makes it retreat instead of dying (out of the fight)", "deaths %d" % int(edge.get("deaths")))
	_check(int(camp.call("class_xp_total")) == xp2 and int(eco.call("copper", uid)) == cu2 and _count("M_HUNTING_01") == hide2 and _count("MAT_01_PROTEIN") == prot2
		and not bool(camp.call("has_receipt", ekey)), "the retreat gives no loot, no copper and no kill XP")
	_check(bool(camp.call("flag", "MQ03_01_A_done")) and bool(ed.call("is_encounter_resolved", "ENC_MQ03_01_OUTER_EDGE"))
		and str(((camp.call("section", "encounters") as Dictionary).get("ENC_MQ03_01_OUTER_EDGE#1", {}) as Dictionary).get("state", "")) == "retreated",
		"the retreat still resolves the encounter and completes MQ03_01_A (retreat counts as resolved)", str(qr.call("current_record", "MQ03")))
	_check((ed.call("activate", "ENC_MQ03_01_OUTER_EDGE", Vector3(0.0, 0.0, -8.0)) as Array).is_empty(), "a resolved encounter spawns nothing again")

	# --- 4b) a surrender: kill XP, no loot ---
	var xp3 := int(camp.call("class_xp_total"))
	var cu3 := int(eco.call("copper", uid))
	var enf_node := ed.call("spawn_individual", "ENCTEST_ENF_1", "HUM_IVEN_ENFORCER", Vector3(-6.0, 0.0, 0.0), 10, {"scripted": true}) as Node3D
	if enf_node:
		_hit(enf_node, 5000.0, pl)
		await process_frame
	var last: Dictionary = (ed.get("resolutions") as Array).back() if not (ed.get("resolutions") as Array).is_empty() else {}
	_check(enf_node != null and str(ed.call("outcome", "ENCTEST_ENF_1")) == "surrendered" and int(enf_node.get("deaths")) == 0
		and int(camp.call("class_xp_total")) - xp3 == Adapter.kill_xp(10, int(camp.call("level_of_class"))) and int(eco.call("copper", uid)) == cu3
		and str(last.get("id", "")) == "ENCTEST_ENF_1" and (last.get("roll", {}) as Dictionary).is_empty(),
		"a level-10 Iven enforcer surrenders at 10%: kill XP once, no loot and no copper",
		"%s, xp +%d" % [str(ed.call("outcome", "ENCTEST_ENF_1")), int(camp.call("class_xp_total")) - xp3])

	# --- 4c) a stage encounter bound to a dungeon room (ENC_D02_WORK_SPINE -> D02_ROOM02) ---
	var bound: Array = ed.call("activate", "ENC_D02_WORK_SPINE", Vector3(-30.0, 0.0, 30.0))
	var bspec: Dictionary = (ed.get("specs") as Dictionary).get("ENC_D02_WORK_SPINE", {})
	var bids: Array = bspec.get("individuals", [])
	var b0 := bound[0] as Node3D if not bound.is_empty() else null
	_check(bound.size() == 4 and bids == ["D02_ROOM02#1", "D02_ROOM02#2", "D02_ROOM02#3", "D02_ROOM02#4"] and b0 != null
		and str(b0.get_meta(&"campaign_individual", "")) == "D02_ROOM02#1" and is_equal_approx(float((b0.get("cfg") as Dictionary).get("retreat_at", 0.0)), 0.2),
		"activate(ENC_D02_WORK_SPINE) spawns the room's own individuals (D02_ROOM02#1-4) with the stage spec's 20% retreat", str(bids))
	for bid: Variant in bids:
		ed.call("resolve", str(bid), "retreated")
	await process_frame
	var survived := false
	for nt: Variant in ed.get("notified"):
		if str((nt as Array)[0]) == "survive" and str(((nt as Array)[1] as Dictionary).get("encounter", "")) == "ENC_D02_WORK_SPINE":
			survived = true
	_check(survived and bool(ed.call("is_encounter_resolved", "ENC_D02_WORK_SPINE")) and (ed.call("spawn_room", "D02", "D02_ROOM02", Vector3(-30.0, 0.0, 30.0)) as Array).is_empty(),
		"when the room's last individual resolves, 'survive' carries ENC_D02_WORK_SPINE and the room spawns nothing again", str(survived))
	ed.call("despawn_all")
	await process_frame

	# --- 5) a dungeon room ---
	var room: Array = ed.call("spawn_room", "D13", "D13_ROOM02", Vector3(30.0, 0.0, 30.0))
	var r0 := room[0] as Node3D if not room.is_empty() else null
	_check(room.size() == 4 and r0 != null and is_equal_approx(float(r0.get("max_hp")), 680.0) and int(r0.get("level")) == 11,
		"spawn_room(D13, D13_ROOM02) spawns its four level-11 Ruvashi (680 HP) from dungeon_encounters.json", str(room.size()))
	ed.call("despawn_all")
	await process_frame

	camp.call("leave_profile")
	_check(not bool(camp.call("is_active")) and (ed.call("live_ids") as Array).is_empty(), "leaving the adventure removes every campaign individual")
	world.queue_free()
	await process_frame
	_check(catcher.ours.is_empty(), "no script errors or warnings from the director, the adapter, Drops or this test", " / ".join(catcher.ours).left(800))
	_end()


func _end() -> void:
	print("ENCOUNTER RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
