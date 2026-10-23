extends SceneTree
## Quest runner test (build-1-40 B1, 2026-10-20). Suite job "quest_runner", prefix QUESTRUN, tier smoke.
##   python -I tests/run_suite.py --job quest_runner
## Headless, no world scene: everything is driven from the stage-script data by injected QuestRunner.notify events.
## 1) both stage-script files load; the matcher accepts and refuses an event for each of the 13 objective types
## 2) a new adventure starts at OPEN01 / revision 0 (the runner writes nothing on its own) and the HUD tracker shows MQ01
## 3) MQ01 OPEN01-OPEN04 from data: wrong events do nothing; each beat completes once with its flags, its receipt
##    character:run:<record>, the opening loadout (OPEN02), the keepsake with the chosen option (OPEN03) and the stage XP
##    (OPEN04); a repeated event, a repeated completion and a replayed grant grant nothing
## 4) save/reload mid-quest (OPEN05 at 1/2): the checkpoint holds the progress; finishing in memory and reloading the
##    checkpoint returns to 1/2; finishing again pays no class XP twice
## 5) OPEN06-OPEN09 (choose, rest, survive, interact): MQ01 sums to the canon budget (774 class XP, 12000 copper), the
##    pending equipment choice is claimed once, MQ02 becomes active (active_beat OPEN10)
## 6) Campaign API: stage-write-publish order, register_command / register_state_section, general skills, class XP,
##    the AnimaTravel gate
## Autoloads are reached through root.get_node (this file compiles before they exist).

const OURS: Array[String] = ["scripts/campaign/campaign.gd", "scripts/campaign/quest_runner.gd", "scripts/travel/anima_travel.gd",
	"tests/campaign/test_quest_runner.gd"]
const TYPES: Array[String] = ["talk", "goto", "kill", "collect", "gather", "craft", "deliver", "interact", "escort",
	"survive", "dungeon", "rest", "choose"]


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


var catcher: Catcher = Catcher.new()
var fails := 0
var dir := ""
var camp: Node
var qr: Node
var inv: Node
var ads: Node
var eco: Node
var saves: Node
var published_rev := -1
var written_rev_at_publish := -2


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("QUESTRUN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _count(id: String) -> int:
	var n := 0
	for e: Dictionary in inv.call("bag"):
		if str(e.get("id", "")) == id:
			n += int(e.get("count", 0))
	return n


func _checkpoint_rev() -> int:
	var got: Dictionary = saves.call("read_save", "checkpoint")
	if got.is_empty():
		return -1
	var q: Dictionary = ((got["data"] as Dictionary).get("quests", {}) as Dictionary).get("campaign", {})
	return int(q.get("revision", -1))


func _class_xp() -> int:
	return int(camp.call("class_xp_total"))


func _rec(typ: String, targets: Array, extra: Dictionary = {}) -> Dictionary:
	var ob := {"type": typ, "targets": targets, "count": 1, "site_id": str(extra.get("site", "SITE_X")), "radius_m": 3.0,
		"options": extra.get("options", [])}
	return {"id": "T_" + typ, "quest": "T", "objective": ob, "turn_in": extra.get("turn_in"), "encounter_ref": extra.get("enc")}


func _j(a: Array) -> String:
	return ",".join(PackedStringArray(a))


func _m(r: Dictionary, data: Dictionary) -> bool:
	return bool((qr.call("_match", r, qr.call("_ids", data), data) as Dictionary).get("ok", false))


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	inv = root.get_node("Inventory")
	ads = root.get_node("AdventureSkills")
	eco = root.get_node("Economy")
	saves = root.get_node("SaveManager")
	_check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist")
	if camp == null or qr == null:
		return _end()
	var names: Array[String] = []
	for n: Node in root.get_children():
		names.append(str(n.name))
	_check(names.find("QuestRunner") == names.find("Campaign") + 1, "QuestRunner is registered right after Campaign", str(names.find("Campaign")))
	# isolation (tests/test_start_screen.gd:115-120 pattern, plus inventory, mirror, photos and the profiles folder)
	dir = "user://questrun_test_%d" % Time.get_ticks_usec()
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

	# --- 1) data and the matcher ---
	var recs: Dictionary = qr.get("records")
	var errs: Array = qr.get("load_errors")
	var seen := {}
	for rid: String in recs.keys():
		seen[str(((recs[rid] as Dictionary)["objective"] as Dictionary)["type"])] = true
	_check(recs.size() >= 170 and errs.is_empty() and recs.has("OPEN01") and recs.has("S77_3"), "both stage-script files load",
		"%d records, errors %s, types %s" % [recs.size(), str(errs), str(seen.keys())])
	var cases := {
		"talk": [_rec("talk", ["ROLE_SISTER"]), {"npc": "NPC251", "role": "ROLE_SISTER"}, {"npc": "NPC002"}],
		"goto": [_rec("goto", [], {"site": "SITE_A"}), {"site": "SITE_A"}, {"site": "SITE_B"}],
		"kill": [_rec("kill", ["CR001"]), {"creature": "CR001", "actor_id": "a1"}, {"creature": "CR002", "actor_id": "a2"}],
		"collect": [_rec("collect", ["OBJ_A"]), {"object": "OBJ_A"}, {"object": "OBJ_B"}],
		"gather": [_rec("gather", ["M_WOODCUTTING_01"]), {"item": "M_WOODCUTTING_01", "count": 2}, {"item": "M_MINING_01"}],
		"craft": [_rec("craft", ["RCP_01"]), {"recipe": "RCP_01"}, {"recipe": "RCP_02"}],
		"deliver": [_rec("deliver", ["OBJ_A"], {"turn_in": "NPC003"}), {"object": "OBJ_A", "npc": "NPC003"}, {"object": "OBJ_A", "npc": "NPC004"}],
		"interact": [_rec("interact", ["OBJ_A"]), {"target": "OBJ_A"}, {"target": "OBJ_C"}],
		"escort": [_rec("escort", ["OPEN_WAGON"], {"site": "BAY"}), {"actor": "OPEN_WAGON", "site": "BAY"}, {"actor": "OPEN_WAGON", "site": "ROAD"}],
		"survive": [_rec("survive", ["SAFE"], {"enc": "ENC_X"}), {"encounter": "ENC_X"}, {"encounter": "ENC_Y"}],
		"dungeon": [_rec("dungeon", ["D02_ROOM01"]), {"room": "D02_ROOM01"}, {"room": "D02_ROOM02"}],
		"rest": [_rec("rest", ["BED"]), {"marker": "BED"}, {"marker": "CHAIR"}],
		"choose": [_rec("choose", ["SHELF"], {"options": ["letter", "none"]}), {"option": "none", "target": "SHELF"}, {"option": "sword", "target": "SHELF"}]}
	var bad: Array[String] = []
	for t: String in TYPES:
		var c: Array = cases[t]
		if not _m(c[0] as Dictionary, c[1] as Dictionary) or _m(c[0] as Dictionary, c[2] as Dictionary):
			bad.append(t)
	_check(bad.is_empty(), "the matcher accepts the right event and refuses the wrong one for all 13 objective types", str(bad))

	# --- 2) a new adventure ---
	var cr: Dictionary = camp.call("create_profile", {"name": "Quest Tester", "body": "warrior_orange"})
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")), "an adventure profile is entered", str(cr))
	if not bool(camp.call("is_active")):
		return _end()
	var st: Dictionary = camp.get("state")
	_check(int(camp.call("revision")) == 0 and str(st.get("active_beat", "")) == "OPEN01" and str(qr.call("active_beat")) == "OPEN01"
		and st.get("quests") is Dictionary and st.get("equipment_choices") is Dictionary and st.get("general_skills") is Dictionary,
		"the run starts at OPEN01, revision 0, with the quests, equipment_choices and general_skills sections", "rev %d" % int(camp.call("revision")))
	_check(str(qr.call("quest_status", "MQ01")) == "active" and str(qr.call("quest_status", "MQ02")) == "locked" and str(qr.call("quest_status", "S77")) == "locked",
		"MQ01 is active, MQ02 and S77 are locked", "%s %s %s" % [qr.call("quest_status", "MQ01"), qr.call("quest_status", "MQ02"), qr.call("quest_status", "S77")])
	qr.call("_push_feed", true)
	var feed: Array = root.get_node("UiState").get("quests")
	_check(feed.size() == 1 and str((feed[0] as Dictionary).get("id", "")) == "MQ01" and str((((feed[0] as Dictionary)["objectives"] as Array)[0] as Dictionary).get("text", "")) == "Family morning",
		"the HUD quest tracker shows MQ01 'Family morning' (UiState.set_quests)", str(feed).left(200))

	# --- 3) OPEN01 - OPEN04 ---
	var uid := str(camp.call("character_uid"))
	var rid0 := int(camp.call("revision"))
	var moved: Array = qr.call("notify", "talk", {"npc": "NPC999"})
	_check(moved.is_empty() and int(camp.call("revision")) == rid0, "talking to a stranger does nothing")
	moved = qr.call("notify", "interact", {"target": "OPEN_PACK"})
	_check(moved.is_empty() and not bool(camp.call("flag", "home_packed")), "OPEN02's pack does nothing before OPEN01 is done")
	moved = qr.call("notify", "talk", {"npc": "NPC251", "role": "ROLE_SISTER"})
	var key1 := str(camp.call("receipt_key", "OPEN01"))
	_check(_j(moved) == "OPEN01" and bool(camp.call("flag", "home_morning_seen")) and bool(camp.call("has_receipt", key1)) and key1 == "%s:%s:OPEN01" % [uid, str(camp.call("run_id"))],
		"OPEN01 completes from a talk event: flag home_morning_seen, receipt character:run:OPEN01", key1)
	_check(str(qr.call("active_beat")) == "OPEN02" and _checkpoint_rev() == int(camp.call("revision")), "active_beat moves to OPEN02 and the checkpoint save holds the new revision",
		"beat %s, file rev %d, rev %d" % [qr.call("active_beat"), _checkpoint_rev(), int(camp.call("revision"))])
	var rev1 := int(camp.call("revision"))
	moved = qr.call("notify", "talk", {"role": "ROLE_SISTER"})
	_check(moved.is_empty() and int(camp.call("revision")) == rev1 and not bool(qr.call("complete_record", "OPEN01")), "a repeated talk or completion of OPEN01 changes nothing")

	var sword0 := _count("EQ_01_LONGSWORD")
	moved = qr.call("notify", "interact", {"target": "OPEN_PACK"})
	var kit := _count("EQ_01_LONGSWORD") + _count("EQ_01_SHIELD") + _count("EQ_01_COAT") + _count("EQ_01_BOOTS")
	_check(_j(moved) == "OPEN02" and sword0 == 0 and kit == 4 and _count("TOOL_01_AXE") == 1 and _count("M_COOKING_01") == 2 and bool(camp.call("flag", "home_packed")),
		"OPEN02 grants the CL01 starter loadout once (4 gear pieces, the axe, the supplies)", "kit %d, axe %d, skipped %s" % [kit, _count("TOOL_01_AXE"), str(qr.get("skipped_items"))])
	var key2 := str(camp.call("receipt_key", "OPEN02"))
	var replay: Dictionary = camp.call("submit_now", "replay-" + key2, {"type": "grant", "receipt": key2, "items": [{"id": "EQ_01_LONGSWORD", "count": 1}]})
	_check(bool(replay.get("duplicate", false)) and _count("EQ_01_LONGSWORD") == 1, "replaying OPEN02's receipt grants nothing", str(replay).left(120))

	moved = qr.call("notify", "choose", {"option": "sword", "target": "OPEN_KEEPSAKE_SHELF"})
	_check(moved.is_empty() and _count("ITEM_HOME_KEEPSAKE") == 0, "an option OPEN03 does not offer is refused")
	moved = qr.call("notify", "choose", {"option": "letter", "target": "OPEN_KEEPSAKE_SHELF"})
	var keep: Dictionary = {}
	for e: Dictionary in inv.call("bag"):
		if str(e.get("id", "")) == "ITEM_HOME_KEEPSAKE":
			keep = e
	_check(_j(moved) == "OPEN03" and _count("ITEM_HOME_KEEPSAKE") == 1 and str(((camp.get("state") as Dictionary)["choices"] as Dictionary).get("OPEN03", "")) == "letter",
		"OPEN03 stores the choice 'letter' and grants one keepsake", str(keep).left(160))
	var xp0 := _class_xp()
	moved = qr.call("notify", "goto", {"site": "OPEN_HOME_GATE"})
	_check(_j(moved) == "OPEN04" and _class_xp() - xp0 == 120 and bool(camp.call("flag", "MQ01_01_complete")) and bool(camp.call("flag", "home_departed")),
		"OPEN04 (goto the gate) completes MQ01_01: 120 class XP and the stage flags", "+%d" % (_class_xp() - xp0))

	# --- 4) save / reload mid-quest ---
	moved = qr.call("notify", "interact", {"target": "OPEN_CAMP_WATER"})
	var e5: Dictionary = qr.call("entry", "MQ01")
	_check(_j(moved) == "OPEN05" and int(e5["count"]) == 1 and str(qr.call("current_record", "MQ01")) == "OPEN05", "OPEN05 progresses to 1 / 2", str(e5))
	var saved_ok := bool(camp.call("critical_save", "questrun mid-quest"))
	var file: Dictionary = saves.call("read_save", "checkpoint")
	var saved_state: Dictionary = ((file.get("data", {}) as Dictionary).get("quests", {}) as Dictionary).get("campaign", {})
	var saved_entry: Dictionary = (saved_state.get("quests", {}) as Dictionary).get("MQ01", {})
	_check(saved_ok and int(saved_entry.get("count", -1)) == 1 and int(saved_entry.get("step", -1)) == 4, "the checkpoint holds MQ01 at OPEN05 1 / 2", str(saved_entry))
	var xp_before := _class_xp()
	moved = qr.call("notify", "interact", {"target": "OPEN_CAMP_SHELTER"})
	var xp_paid := _class_xp() - xp_before
	_check(_j(moved) == "OPEN05" and xp_paid == 100 and bool(camp.call("flag", "camp_water_known")), "OPEN05 completes in memory (+100 class XP)", "+%d" % xp_paid)
	var loaded := bool(camp.call("load_state", saved_state))
	e5 = qr.call("entry", "MQ01")
	_check(loaded and int(e5["count"]) == 1 and str(qr.call("current_record", "MQ01")) == "OPEN05" and not bool(camp.call("flag", "camp_water_known")),
		"reloading the checkpoint returns to OPEN05 1 / 2 (flags rolled back)", str(e5))
	moved = qr.call("notify", "interact", {"target": "OPEN_CAMP_WATER"})
	_check(moved.is_empty() and int((qr.call("entry", "MQ01") as Dictionary)["count"]) == 1, "the same camp target does not count twice after the reload")
	xp_before = _class_xp()
	moved = qr.call("notify", "interact", {"target": "OPEN_CAMP_SHELTER"})
	_check(_j(moved) == "OPEN05" and _class_xp() == xp_before and bool(camp.call("flag", "MQ01_02_complete")),
		"finishing OPEN05 again after the reload pays no class XP twice (receipt held by AdventureSkills)", "+%d" % (_class_xp() - xp_before))

	# --- 5) OPEN06 - OPEN09: the rest of MQ01 ---
	var cu0 := int(eco.call("copper", uid))
	moved = qr.call("notify", "choose", {"option": "cooked", "target": "OPEN_CAMP_FIRE"})
	moved.append_array(qr.call("notify", "rest", {"marker": "OPEN_CAMP_FIRE"}))
	moved.append_array(qr.call("notify", "survive", {"encounter": "OPEN_ENCOUNTER_CLASH"}))
	moved.append_array(qr.call("notify", "interact", {"target": "OPEN_CAMP_SUPPLIES"}))
	_check(_j(moved) == "OPEN06,OPEN07,OPEN08,OPEN09" and str(qr.call("quest_status", "MQ01")) == "complete" and bool(camp.call("flag", "MQ01_complete")),
		"OPEN06-OPEN09 (choose, rest, survive, interact) complete MQ01", str(moved))
	_check(_class_xp() == 774 and int(eco.call("copper", uid)) - cu0 == 12000, "MQ01 pays exactly the canon budget: 774 class XP, 12000 copper",
		"class xp %d, copper +%d" % [_class_xp(), int(eco.call("copper", uid)) - cu0])
	var pend: Dictionary = qr.call("pending_equipment")
	var key9 := str(camp.call("receipt_key", "OPEN09"))
	var choice: Dictionary = pend.get(key9, {})
	_check((choice.get("items", []) as Array).size() == 4 and (choice.get("items", []) as Array).has("EQ_01_SHIELD") and str(choice.get("rarity", "")) == "C",
		"OPEN09 leaves a pending C equipment choice from OPEN_GEAR_MQ01_CL01", str(choice).left(200))
	var shields := _count("EQ_01_SHIELD")
	var claim: Dictionary = qr.call("claim_equipment", key9, "EQ_01_SHIELD")
	var again: Dictionary = qr.call("claim_equipment", key9, "EQ_01_COAT")
	_check(bool(claim.get("ok", false)) and _count("EQ_01_SHIELD") == shields + 1 and not bool(again.get("ok", false)) and (qr.call("pending_equipment") as Dictionary).is_empty(),
		"the equipment choice is claimed once", "%s / %s" % [str(claim.get("reason", "ok")), str(again.get("reason", ""))])
	_check(str(qr.call("quest_status", "MQ02")) == "active" and str(qr.call("active_beat")) == "OPEN10" and str(qr.call("current_record", "MQ02")) == "OPEN10",
		"MQ02 is active and active_beat is OPEN10", str(qr.call("active_beat")))
	qr.call("_push_feed", true)
	feed = root.get_node("UiState").get("quests")
	_check(feed.size() == 1 and str((feed[0] as Dictionary).get("id", "")) == "MQ02", "the tracker moved on to MQ02", str(feed).left(160))

	# --- 6) the Campaign API ---
	var cb := func(rev: int) -> void:
		published_rev = rev
		written_rev_at_publish = _checkpoint_rev()
	camp.connect("state_changed", cb)
	var fr: Dictionary = camp.call("submit_now", "questrun-flag", {"type": "flag", "flag": "questrun_test"})
	camp.disconnect("state_changed", cb)
	_check(bool(fr.get("ok", false)) and published_rev == int(camp.call("revision")) and written_rev_at_publish == published_rev,
		"a critical command is written before it is published (stage, write, publish)", "published %d, file had %d" % [published_rev, written_rev_at_publish])
	var rev_b := int(camp.call("revision"))
	var refused: Dictionary = camp.call("submit_now", "questrun-bad-batch", {"type": "batch", "commands": [{"type": "flag", "flag": "questrun_never"}, {"type": "set", "section": "flags", "key": "x", "value": 1}]})
	_check(not bool(refused.get("ok", true)) and int(camp.call("revision")) == rev_b and not bool(camp.call("flag", "questrun_never")), "a batch with one bad command changes nothing", str(refused))
	_check(bool(camp.call("register_state_section", "questrun_section", {"a": 1})) and int(((camp.get("state") as Dictionary).get("questrun_section", {}) as Dictionary).get("a", 0)) == 1
		and not bool(camp.call("register_state_section", "flags", {})), "register_state_section adds a section with its default (and refuses a reserved key)")
	var handler := func(staged: Dictionary, c: Dictionary) -> Dictionary:
		if int(c.get("n", 0)) < 0:
			return {"ok": false, "reason": "negative"}
		(staged["questrun_section"] as Dictionary)["a"] = int(c.get("n", 0))
		return {"ok": true, "n": int(c.get("n", 0))}
	var reg := bool(camp.call("register_command", &"questrun_cmd", handler))
	var reg_bad := bool(camp.call("register_command", &"flag", handler))
	var r_ok: Dictionary = camp.call("submit_now", "questrun-cmd-1", {"type": "questrun_cmd", "n": 7, "save": false})
	var rev_c := int(camp.call("revision"))
	var r_no: Dictionary = camp.call("submit_now", "questrun-cmd-2", {"type": "questrun_cmd", "n": -1, "save": false})
	_check(reg and not reg_bad and bool(r_ok.get("ok", false)) and int(r_ok.get("n", 0)) == 7 and int((camp.call("section", "questrun_section") as Dictionary).get("a", 0)) == 7
		and not bool(r_no.get("ok", true)) and int(camp.call("revision")) == rev_c, "register_command: a registered type edits the staged state; its refusal changes nothing",
		"%s / %s" % [str(r_ok).left(80), str(r_no.get("reason", ""))])
	var ids: Array = camp.call("general_skill_ids")
	var g1 := int(camp.call("add_general_skill_xp", "SK08", 104, "questrun:gx:1"))
	var g2 := int(camp.call("add_general_skill_xp", "SK08", 104, "questrun:gx:1"))
	var g3 := int(camp.call("add_general_skill_xp", "SK99", 10, "questrun:gx:2"))
	var sk: Dictionary = camp.call("general_skill", "SK08")
	_check(ids.size() == 17 and g1 == 104 and g2 == 0 and g3 == 0 and int(sk.get("xp", 0)) == 104 and int(sk.get("level", 0)) == 2,
		"general skills: 17 skills, XP once per receipt, level 2 at 104 XP (canon curve), unknown skill refused", str(sk))
	var lv0 := int(camp.call("level_of_class"))
	var c1 := int(camp.call("add_class_xp", 50, "questrun:cx:1"))
	var c2 := int(camp.call("add_class_xp", 50, "questrun:cx:1"))
	_check(c1 == 50 and c2 == 0 and int(camp.call("level_of_class")) >= lv0 and int(camp.call("class_xp_for_level", 40)) == 116480,
		"add_class_xp pays once per receipt; class_xp_for_level(40) = 116480", "lv %d" % int(camp.call("level_of_class")))
	var tree_busy := AnimaTravel.is_busy()
	var went := AnimaTravel.go(self, "nile")
	var blocked := not bool(camp.call("travel_allowed", "nile", "", "hub"))
	camp.call("approve_travel", "nile")
	var approved := bool(camp.call("travel_allowed", "nile", "", "hub"))
	var once := not bool(camp.call("travel_allowed", "nile", "", "hub"))
	var home := bool(camp.call("travel_allowed", "hub", "", "nile"))
	_check(not tree_busy and not went and not AnimaTravel.is_busy() and blocked and approved and once and home,
		"AnimaTravel.go is gated in the adventure: refused unless approved (once), the way back into the hub allowed",
		"went %s blocked %s approved %s once %s home %s" % [went, blocked, approved, once, home])

	camp.call("leave_profile")
	_check(not bool(camp.call("is_active")) and AnimaTravel.is_busy() == false and bool(camp.call("travel_allowed", "nile", "", "hub")), "outside the adventure the travel gate is open")
	await process_frame
	qr.call("_push_feed", false)
	_check((root.get_node("UiState").get("quests") as Array).is_empty(), "leaving the adventure clears the campaign tracker feed")
	_check(catcher.ours.is_empty(), "no script errors or warnings from the campaign, quest runner, travel gate or this test", " / ".join(catcher.ours).left(800))
	_end()


func _end() -> void:
	print("QUESTRUN RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
