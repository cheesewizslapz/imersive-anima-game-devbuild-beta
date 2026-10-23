extends SceneTree
## Side quest fast-forward test (build-1-40 B1, 2026-10-20). Suite job "quest_side", prefix QUESTSIDE, tier smoke.
##   python -I tests/run_suite.py --job quest_side
## Headless, no world scene, driven from the stage-script data by injected QuestRunner.notify events:
## 1) S77 "Ketta's stolen load" is locked until its canon window opens (first_inn_rest); talking to the giver offers it,
##    accept tracks it, abandon drops it from the tracker but keeps the step reached, accept resumes it
## 2) S77_1 interact, S77_2 kill three individual thieves (one individual never counts twice, a wrong creature never
##    counts), S77_3 deliver two pieces to the turn-in NPC only: the side formula at the completion level
##    (round((180+35L+4L^2)*0.18) class XP, (15+2L)*100 copper) plus three local common materials, once
## 3) MQ07 fast-forward (escort, talk, goto): the A-rank equipment choice from EQUIP_BAND:EQ_05, the
##    completion_level_floor_40 top-up to exactly the level-40 class XP (never down), MQ08 and QRIDE01 open by level
## Autoloads are reached through root.get_node (this file compiles before they exist).

const OURS: Array[String] = ["scripts/campaign/campaign.gd", "scripts/campaign/quest_runner.gd", "tests/campaign/test_quest_side.gd"]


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
var camp: Node
var qr: Node
var inv: Node
var eco: Node
var offered: Array[String] = []


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("QUESTSIDE %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _count(id: String) -> int:
	var n := 0
	for e: Dictionary in inv.call("bag"):
		if str(e.get("id", "")) == id:
			n += int(e.get("count", 0))
	return n


func _j(a: Array) -> String:
	return ",".join(PackedStringArray(a))


func _tracked() -> Array[String]:
	var out: Array[String] = []
	for q: Variant in qr.call("tracker"):
		out.append(str((q as Dictionary).get("id", "")))
	return out


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	inv = root.get_node("Inventory")
	eco = root.get_node("Economy")
	_check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist")
	if camp == null or qr == null:
		return _end()
	var dir := "user://questside_test_%d" % Time.get_ticks_usec()
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", dir + "/characters/roster.json")
	roster.set("saves_dir_override", dir + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", dir + "/characters/inventory.json")
	var saves := root.get_node("SaveManager")
	saves.set("save_dir", dir + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", dir + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", dir + "/photos/")
	camp.set("profiles_dir", dir + "/profiles/")
	var cr: Dictionary = camp.call("create_profile", {"name": "Side Tester", "body": "warrior_orange"})
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")), "an adventure profile is entered", str(cr))
	if not bool(camp.call("is_active")):
		return _end()
	var uid := str(camp.call("character_uid"))
	qr.connect("quest_offered", func(q: String) -> void: offered.append(q))

	# --- 1) offer, accept, abandon ---
	var moved: Array = qr.call("notify", "talk", {"npc": "NPC003"})
	_check(str(qr.call("quest_status", "S77")) == "locked" and offered.is_empty() and not bool(qr.call("accept", "S77")), "S77 is locked before first_inn_rest")
	camp.call("submit_now", "questside-window", {"type": "flag", "flag": "first_inn_rest", "save": false})
	_check(str(qr.call("quest_status", "S77")) == "available" and (qr.call("available_quests") as Array).has("S77"), "first_inn_rest opens S77", str(qr.call("quest_status", "S77")))
	moved = qr.call("notify", "talk", {"npc": "NPC003"})
	_check(offered.has("S77") and str(qr.call("quest_status", "S77")) == "offered" and moved.is_empty(), "talking to Ketta's giver (NPC003) offers S77", _j(offered))
	_check(bool(qr.call("accept", "S77")) and str(qr.call("quest_status", "S77")) == "active" and _tracked().has("S77") and str(qr.call("current_record", "S77")) == "S77_1",
		"accept: S77 is active, tracked, on S77_1", _j(_tracked()))
	moved = qr.call("notify", "interact", {"target": "OBJ_S77_ABANDONED_CART"})
	_check(_j(moved) == "S77_1" and bool(camp.call("flag", "S77_1_done")) and bool(camp.call("has_receipt", str(camp.call("receipt_key", "S77_1")))), "S77_1: the cart is found (receipt written)")
	moved = qr.call("notify", "kill", {"humanoid": "HUM_CARGO_THIEF", "actor_id": "thief-1"})
	_check(_j(moved) == "S77_2" and bool(qr.call("abandon", "S77")) and str(qr.call("quest_status", "S77")) == "abandoned" and not _tracked().has("S77"),
		"abandon drops S77 from the tracker", str(qr.call("quest_status", "S77")))
	moved = qr.call("notify", "kill", {"humanoid": "HUM_CARGO_THIEF", "actor_id": "thief-2"})
	_check(moved.is_empty() and bool(qr.call("accept", "S77")) and str(qr.call("current_record", "S77")) == "S77_2" and int((qr.call("entry", "S77") as Dictionary)["count"]) == 0,
		"an abandoned quest takes no progress; accepting again resumes at S77_2 (step kept, open count reset)", str(qr.call("entry", "S77")))
	var main_mq := str(qr.call("quest_status", "MQ01"))
	_check(not bool(qr.call("abandon", "MQ01")) and main_mq == "active", "a main quest cannot be abandoned")

	# --- 2) kill three, deliver two ---
	var kills: Array[String] = []
	for d: Dictionary in [{"humanoid": "HUM_CARGO_THIEF", "actor_id": "thief-1"}, {"humanoid": "HUM_CARGO_THIEF", "actor_id": "thief-1"},
			{"creature": "CR001", "actor_id": "wolf-1"}, {"humanoid": "HUM_CARGO_THIEF", "actor_id": "thief-2"}]:
		kills.append(str(((qr.call("notify", "kill", d) as Array) + ["-"])[0]))
	_check(_j(kills) == "S77_2,-,-,S77_2" and int((qr.call("entry", "S77") as Dictionary)["count"]) == 2, "one thief counts once and a wolf never counts (2 / 3)", _j(kills))
	moved = qr.call("notify", "kill", {"humanoid": "HUM_CARGO_THIEF", "actor_id": "thief-3", "event_id": "ev-kill-3"})
	_check(_j(moved) == "S77_2" and str(qr.call("current_record", "S77")) == "S77_3", "the third thief completes S77_2")
	var level := int(camp.call("level_of_class"))
	var mat := str(qr.call("local_common_material", "S77", level))
	var mat0 := _count(mat)
	var xp0 := int(camp.call("class_xp_total"))
	var cu0 := int(eco.call("copper", uid))
	moved = qr.call("notify", "deliver", {"object": "OP_OBJ06", "npc": "NPC999"})
	var wrong := moved.is_empty()
	moved = qr.call("notify", "deliver", {"object": "OP_OBJ06", "npc": "NPC003"})
	var one := _j(moved) == "S77_3" and int((qr.call("entry", "S77") as Dictionary)["count"]) == 1
	moved = qr.call("notify", "deliver", {"object": "OP_OBJ06", "npc": "NPC003"})
	var same := moved.is_empty()
	_check(wrong and one and same, "S77_3 counts a piece only when handed to NPC003, and the same piece once", "%s %s %s" % [wrong, one, same])
	moved = qr.call("notify", "deliver", {"object": "OP_OBJ07", "npc": "NPC003"})
	var want_xp := roundi(float(180 + 35 * level + 4 * level * level) * 0.18)
	var want_cu := (15 + 2 * level) * 100
	var got_xp := int(camp.call("class_xp_total")) - xp0
	var got_cu := int(eco.call("copper", uid)) - cu0
	_check(_j(moved) == "S77_3" and str(qr.call("quest_status", "S77")) == "complete" and bool(camp.call("flag", "S77_complete")) and bool(camp.call("flag", "forge_load_returned")),
		"S77 completes with its canon flags")
	_check(got_xp == want_xp and got_xp == int(qr.call("side_class_xp", level)) and got_cu == want_cu and got_cu == int(qr.call("side_copper", level)),
		"the side formula pays at completion level %d: %d class XP, %d copper" % [level, want_xp, want_cu], "got %d XP, %d copper" % [got_xp, got_cu])
	_check(mat.begins_with("M_") and _count(mat) - mat0 == 3, "three units of the local common material (%s, region %s)" % [mat, str(((qr.get("quests") as Dictionary)["S77"] as Dictionary).get("region", ""))],
		"+%d" % (_count(mat) - mat0))
	var key3 := str(camp.call("receipt_key", "S77_3"))
	var replay: Dictionary = camp.call("submit_now", "questside-replay", {"type": "grant", "receipt": key3, "copper": 5000, "save": false})
	_check(bool(replay.get("duplicate", false)) and int(eco.call("copper", uid)) - cu0 == want_cu and not bool(qr.call("complete_record", "S77_3")) and not _tracked().has("S77"),
		"replaying the S77_3 receipt or completing it again pays nothing; the finished quest leaves the tracker")

	# --- 3) MQ07 fast-forward: equipment choice, level floor, level gates ---
	camp.call("submit_now", "questside-mq06", {"type": "flag", "flag": "MQ06_06_complete", "save": false})
	_check(str(qr.call("quest_status", "MQ07")) == "active" and str(qr.call("quest_status", "MQ08")) == "locked" and str(qr.call("quest_status", "QRIDE01")) == "locked",
		"MQ07 opens; MQ08 (level 40) and QRIDE01 (level 20) stay locked", "%s %s" % [qr.call("quest_status", "MQ08"), qr.call("quest_status", "QRIDE01")])
	var steps: Array[String] = []
	steps.append_array(qr.call("notify", "escort", {"actor": "NPC001", "site": "SET02_BLOCK02"}))
	steps.append_array(qr.call("notify", "talk", {"npc": "NPC205"}))
	steps.append_array(qr.call("notify", "goto", {"site": "SET01_BLOCK01"}))
	steps.append_array(qr.call("notify", "talk", {"npc": "NPC004"}))
	var key4 := str(camp.call("receipt_key", "MQ07_04"))
	var choice: Dictionary = (qr.call("pending_equipment") as Dictionary).get(key4, {})
	var pool: Array = choice.get("items", [])
	_check(_j(steps) == "MQ07_01,MQ07_02,MQ07_03,MQ07_04" and str(choice.get("rarity", "")) == "A" and int(choice.get("equip_level", 0)) == 40 and not pool.is_empty()
		and pool.all(func(x: Variant) -> bool: return str(x).begins_with("EQ_05_")), "MQ07_01-04 run (escort, talk, goto, talk) and leave an A, level-40 choice from EQ_05",
		"%s, %d items" % [_j(steps), pool.size()])
	steps.clear()
	steps.append_array(qr.call("notify", "escort", {"actor": "NPC001", "site": "R03"}))
	var xp_before_floor := int(camp.call("class_xp_total"))
	steps.append_array(qr.call("notify", "goto", {"site": "SET03_BLOCK01"}))
	var cap := int(camp.call("class_xp_for_level", 40))
	_check(_j(steps) == "MQ07_05,MQ07_06" and xp_before_floor < cap and int(camp.call("class_xp_total")) == cap and int(camp.call("level_of_class")) == 40,
		"completion_level_floor_40 tops class XP up to exactly level 40", "%d -> %d (level-40 XP %d)" % [xp_before_floor, int(camp.call("class_xp_total")), cap])
	var floor_again: Dictionary = camp.call("submit_now", "questside-floor", {"type": "grant", "receipt": "questside:floor-test", "floor_level": 10, "save": false})
	_check(bool(floor_again.get("ok", false)) and int(floor_again.get("class_xp_floor", -1)) == 0 and int(camp.call("class_xp_total")) == cap, "a lower floor never lowers class XP")
	_check(str(qr.call("quest_status", "MQ08")) == "active" and str(qr.call("active_beat")) == "MQ08_01" and str(qr.call("quest_status", "QRIDE01")) == "available",
		"MQ08 opens at level 40 (active_beat MQ08_01) and QRIDE01 becomes available", "%s %s" % [qr.call("active_beat"), qr.call("quest_status", "QRIDE01")])

	camp.call("leave_profile")
	_check(catcher.ours.is_empty(), "no script errors or warnings from the campaign, the quest runner or this test", " / ".join(catcher.ours).left(800))
	_end()


func _end() -> void:
	print("QUESTSIDE RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
