extends SceneTree
## Dialogue, interaction and pins test (build-1-40 B2, 2026-10-20). Suite job "dialogue", prefix DIALOGUE, tier smoke.
##   python -I tests/run_suite.py --job dialogue
## Headless, no world scene: a stand-in player node and campaign interactables placed by the test.
## 1) the dialogue runner is made on first use, reads the four canon dialogue files; the conversation widget instances
##    headless (from its scene and inside the runner) and the game is never paused
## 2) E routing: the nearest campaign interactable within 3 m takes E before a lower-priority claimer; out of range the
##    other claimer gets it; the hint and the Label3D name tag use the canon family names
## 3) the family conversation (OPEN01): lines in canon order, an interrupted exchange keeps its cursor and resumes with
##    the canon "resume" line at the next undelivered line, and the end of the exchange completes the talk objective
##    through QuestRunner.notify('talk') (flag, receipt, active beat OPEN02); a subtitle alone completes nothing
## 4) the pack (interact) and the keepsake choice prompt (OPEN03): the choice and its line; persistence across a
##    checkpoint reload (a fresh runner shows the decided line, never the choice again, and grants nothing twice)
## 5) objective pins: QuestRunner's tracked stage (OPEN04, the gate) from terrain_fit, a live interactable wins; the
##    minimap places it inside the circle or on the rim; the game bridge feeds UiState.minimap.pins
## 6) canon main (DIA_MQ03) and side (DIA_S01) conversations and the opening prompt table match the stage scripts
## Autoloads are reached through root.get_node (this file compiles before they exist).

const Interaction := preload("res://scripts/campaign/interaction.gd")
const OURS: Array[String] = ["scripts/campaign/dialogue_runner.gd", "scripts/campaign/interaction.gd", "scripts/hud/widgets/dialogue_panel.gd",
	"scripts/hud/widgets/minimap.gd", "scripts/hud/game_bridge.gd", "scripts/world_map_ui.gd", "tests/campaign/test_dialogue.gd"]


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


## A low-priority claimer (like the homestead gathering): counts the presses it gets.
class LowClaimer extends Node:
	var got: int = 0

	func claims_use() -> bool:
		got += 1
		return true


var catcher: Catcher = Catcher.new()
var fails := 0
var dir := ""
var camp: Node
var qr: Node
var inv: Node
var saves: Node
var player: Node3D


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("DIALOGUE %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _count(id: String) -> int:
	var n := 0
	for e: Dictionary in inv.call("bag"):
		if str(e.get("id", "")) == id:
			n += int(e.get("count", 0))
	return n


func _e() -> bool:
	return Interaction.use_pressed(player)


func _panel(dr: Node) -> Control:
	return dr.get("panel") as Control


func _canon(path: String, id: String, field: String) -> String:
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	for r: Variant in (rows as Array):
		if str((r as Dictionary).get("id", "")) == id or str((r as Dictionary).get("quest", "")) == id:
			return str((r as Dictionary).get(field, ""))
	return ""


func _spawn(id: String, kind: String, at: Vector3, npc: String = "") -> Node3D:
	var n: Node3D = Interaction.Interactable.new(id, kind, "", npc)
	n.position = at
	root.add_child(n)
	return n


func _run() -> void:
	await process_frame
	camp = root.get_node_or_null("Campaign")
	qr = root.get_node_or_null("QuestRunner")
	inv = root.get_node("Inventory")
	saves = root.get_node("SaveManager")
	_check(camp != null and qr != null, "the Campaign and QuestRunner autoloads exist")
	if camp == null or qr == null:
		return _end()
	# isolation (tests/test_start_screen.gd:115-120 pattern, plus inventory, mirror, photos and the profiles folder)
	dir = "user://dialogue_test_%d" % Time.get_ticks_usec()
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
	var cr: Dictionary = camp.call("create_profile", {"name": "Dialogue Tester", "body": "warrior_orange"})
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")) and str(qr.call("active_beat")) == "OPEN01", "an adventure profile is entered at OPEN01", str(cr))
	if not bool(camp.call("is_active")):
		return _end()
	var prof := str(cr.get("profile", ""))

	# --- 1) the runner and the widget ---
	var dr: Node = Interaction.runner(self)
	await process_frame
	_check(dr != null and root.get_node_or_null("DialogueRunner") == dr and dr.is_inside_tree() and Interaction.runner(self) == dr,
		"the dialogue runner is made once, on first use, at /root/DialogueRunner")
	var lb: Dictionary = dr.get("lines_by_beat")
	var st: Dictionary = dr.get("states")
	var n_lines := 0
	for b: String in lb.keys():
		n_lines += (lb[b] as Array).size()
	_check(n_lines == 43 and st.size() == 17 and (dr.get("main_convs") as Dictionary).size() == 20 and (dr.get("side_convs") as Dictionary).size() == 93 and str(dr.get("last_error")) == "",
		"the four canon dialogue files load (43 opening lines, 17 beats of states, 20 main, 93 side conversations)",
		"%d / %d / %d / %d %s" % [n_lines, st.size(), (dr.get("main_convs") as Dictionary).size(), (dr.get("side_convs") as Dictionary).size(), str(dr.get("last_error"))])
	var panel := _panel(dr)
	_check(panel != null and panel.is_inside_tree() and not panel.visible and panel.find_child("Speaker", true, false) != null and panel.find_child("Line", true, false) != null
		and panel.find_child("Choices", true, false) != null and panel.find_child("Continue", true, false) != null, "the conversation widget is instanced headless inside the runner (hidden until a conversation)")
	var ps := load("res://scenes/hud/dialogue_panel.tscn") as PackedScene
	var solo: Control = ps.instantiate() as Control if ps else null
	if solo:
		root.add_child(solo)
		var labels: Array[String] = ["One", "Two", "Three"]
		solo.call("show_choices", "Anel Varn", "Parent", "Pick one.", "ROLE_PARENT_A", labels)
		var picked: Array[int] = []
		solo.connect("choice_pressed", func(i: int) -> void: picked.append(i))
		var k := InputEventKey.new()
		k.keycode = KEY_2
		k.pressed = true
		solo.call("_input", k)
		_check(solo.visible and int(solo.call("choice_count")) == 3 and str(solo.call("choice_text", 1)).contains("Two") and picked.size() == 1 and picked[0] == 1,
			"the widget scene instances on its own: three numbered choices, key 2 picks the second", str(picked))
		solo.call("show_line", "Journal", "", "A line.", "JOURNAL", "Close")
		_check(int(solo.call("choice_count")) == 0 and str(solo.call("shown_name")).contains("Journal") and str(solo.call("continue_text")) == "Close",
			"a line replaces the choices and shows its button")
		solo.queue_free()
	else:
		_check(false, "the widget scene loads", "res://scenes/hud/dialogue_panel.tscn")

	# --- 2) E routing, hint, name tag ---
	player = Node3D.new()
	player.name = "DialogueTestPlayer"
	player.add_to_group(&"player")
	root.add_child(player)
	var low := LowClaimer.new()
	low.add_to_group(Interaction.GROUP)
	root.add_child(low)
	var mum := _spawn("ROLE_PARENT_A", "talk", Vector3(0, 0, 2), "NPC251")
	var sis := _spawn("ROLE_SISTER", "talk", Vector3(8, 0, 0))
	await process_frame
	var tag: Label3D = mum.call("add_name_tag")
	_check(str(mum.get("display_name")) == "Anel Varn" and str(sis.get("display_name")) != "" and tag != null and tag.text == "Anel Varn\n<Parent preparing breakfast>"
		and tag.billboard == BaseMaterial3D.BILLBOARD_ENABLED and mum.is_in_group(Interaction.GROUP) and mum.is_in_group(Interaction.CAMPAIGN_GROUP),
		"story NPCs join use_priority with canon family names and a Label3D name tag", tag.text if tag else "no tag")
	_check(Interaction.focus(player) == mum and float(mum.get("range_m")) == 3.0, "the focus is the nearest campaign interactable within the canon 3 m (the sister at 8 m is out of range)")
	dr.call("update_hint", player)
	_check(str(dr.call("current_hint")).ends_with("Talk to Anel Varn"), "the HUD hint names the action and the person", str(dr.call("current_hint")))

	# --- 3) the family conversation ---
	var rev0 := int(camp.call("revision"))
	_check(_e() and low.got == 0 and bool(dr.call("is_open")) and panel.visible and not paused, "E opens the conversation first (the lower claimer is not asked); the game is not paused")
	var l1 := _canon("res://data/canon/opening_build_dialogue.json", "OPEN_LINE_001", "line")
	_check(str(panel.call("shown_name")).contains("Tovin Varn") and str(panel.call("shown_text")) == l1, "the canon OPEN01 exchange starts with the brother's line", "%s: %s" % [panel.call("shown_name"), panel.call("shown_text")])
	_e()
	_check(str(panel.call("shown_name")).begins_with("(you)"), "the player's own line is marked '(you)'", str(panel.call("shown_name")))
	_e()
	_check(not bool(camp.call("flag", "home_morning_seen")), "subtitles alone complete nothing")
	dr.call("close", true)
	var cur: Dictionary = dr.call("cursor", "OPEN01")
	_check(not bool(dr.call("is_open")) and not panel.visible and int(cur["line"]) == 2 and not bool(cur["done"]), "walking off pauses the exchange with its cursor (2 lines delivered)", str(cur))
	_e()
	var resume := _canon("res://data/canon/opening_dialogue_states.json", "OPEN01_STATE_RESUME", "line")
	_check(str(panel.call("shown_text")) == resume, "talking again opens with the canon resume line", str(panel.call("shown_text")))
	_e()
	_check(str(panel.call("shown_text")) == _canon("res://data/canon/opening_build_dialogue.json", "OPEN_LINE_003", "line"), "then continues at the next undelivered line (the sister's)", str(panel.call("shown_text")))
	var guard := 0
	while bool(dr.call("is_open")) and guard < 12:
		_e()
		guard += 1
	var key1 := str(camp.call("receipt_key", "OPEN01"))
	_check(bool(camp.call("flag", "home_morning_seen")) and bool(camp.call("has_receipt", key1)) and str(qr.call("active_beat")) == "OPEN02"
		and bool((dr.call("cursor", "OPEN01") as Dictionary)["done"]) and int(camp.call("revision")) > rev0,
		"the end of the exchange completes the talk objective through QuestRunner (flag, receipt, beat OPEN02)", "beat %s after %d presses" % [qr.call("active_beat"), guard])
	_e()
	var l6 := _canon("res://data/canon/opening_build_dialogue.json", "OPEN_LINE_006", "line")
	_check(str(panel.call("shown_text")) == l6 and not bool(camp.call("flag", "home_packed")), "talking to her again plays OPEN02's own line and completes nothing", str(panel.call("shown_text")))
	_e()
	player.position = Vector3(50, 0, 0)
	_check(_e() and low.got == 1 and not bool(dr.call("is_open")), "with nothing in range, E goes to the next claimer")

	# --- 4) the pack and the keepsake prompt ---
	_spawn("OPEN_PACK", "interact", Vector3(11, 0, 0))
	_spawn("OPEN_KEEPSAKE_SHELF", "choose", Vector3(21, 0, 0))
	await process_frame
	player.position = Vector3(10, 0, 0)
	_e()
	_check(bool(camp.call("flag", "home_packed")) and str(qr.call("active_beat")) == "OPEN03", "E on the pack completes OPEN02 (interact)", str(qr.call("active_beat")))
	if bool(dr.call("is_open")):
		dr.call("close", false)
	player.position = Vector3(20, 0, 0)
	_e()
	_check(bool(dr.call("is_open")) and int(panel.call("choice_count")) == 4 and str(panel.call("choice_text", 0)).contains("letter"), "E on the shelf opens the keepsake prompt (4 canon options)",
		"%d: %s" % [int(panel.call("choice_count")), panel.call("choice_text", 0)])
	_e()
	_check(int(panel.call("choice_count")) == 4, "E does not pick a choice for you")
	panel.emit_signal("choice_pressed", 0)
	var l8 := _canon("res://data/canon/opening_build_dialogue.json", "OPEN_LINE_008", "line")
	var choices: Dictionary = (camp.get("state") as Dictionary)["choices"]
	_check(str(choices.get("OPEN03", "")) == "letter" and _count("ITEM_HOME_KEEPSAKE") == 1 and str(panel.call("shown_text")) == l8
		and str((dr.call("cursor", "OPEN03") as Dictionary)["branch"]) == "letter", "choosing the letter stores it (Campaign choices) and the sister answers with its canon line",
		"%s / %s" % [str(choices.get("OPEN03", "")), panel.call("shown_text")])
	while bool(dr.call("is_open")):
		_e()

	# persistence across a checkpoint reload, with a fresh runner
	var saved_ok := bool(camp.call("critical_save", "dialogue test"))
	var file: Dictionary = saves.call("read_save", "checkpoint")
	var saved_state: Dictionary = ((file.get("data", {}) as Dictionary).get("quests", {}) as Dictionary).get("campaign", {})
	dr.queue_free()
	await process_frame
	camp.call("leave_profile")
	var back := bool(camp.call("enter_profile", prof))
	var loaded := bool(camp.call("load_state", saved_state))
	dr = Interaction.runner(self)
	await process_frame
	panel = _panel(dr)
	var keep0 := _count("ITEM_HOME_KEEPSAKE")
	var cur3: Dictionary = dr.call("cursor", "OPEN03")
	choices = (camp.get("state") as Dictionary)["choices"]
	_check(saved_ok and back and loaded and str(choices.get("OPEN03", "")) == "letter" and str(cur3["branch"]) == "letter" and bool((dr.call("cursor", "OPEN01") as Dictionary)["done"]),
		"after the checkpoint reload the choice and the conversation cursors are back", "%s %s" % [str(choices.get("OPEN03", "")), str(cur3)])
	_e()
	_check(bool(dr.call("is_open")) and int(panel.call("choice_count")) == 0 and str(panel.call("shown_text")) == l8 and _count("ITEM_HOME_KEEPSAKE") == keep0,
		"the shelf now shows the decided line, never the choice again, and grants nothing twice", str(panel.call("shown_text")))
	dr.call("close", false)

	# --- 5) objective pins ---
	var pins: Array[Dictionary] = Interaction.objective_pins(self)
	var gate := {}
	for p: Dictionary in pins:
		if str(p["id"]) == "OPEN_HOME_GATE":
			gate = p
	_check(not gate.is_empty() and str(gate["record"]) == "OPEN04" and is_equal_approx(float(gate["x"]), -1496.0) and is_equal_approx(float(gate["z"]), 912.0),
		"the tracked stage OPEN04 pins the home gate at its terrain_fit position", str(gate))
	var live_gate := _spawn("OPEN_HOME_GATE", "interact", Vector3(-30, 0, 4))
	await process_frame
	var live_x := 0.0
	for p: Dictionary in Interaction.objective_pins(self):
		if str(p["id"]) == "OPEN_HOME_GATE":
			live_x = float(p["x"])
	_check(is_equal_approx(live_x, -30.0), "a live interactable for the target wins over the canon position", str(live_x))
	live_gate.queue_free()
	await process_frame
	var ui := root.get_node("UiState")
	var mm_script := load("res://scripts/hud/widgets/minimap.gd") as GDScript
	var mm: Control = mm_script.new() as Control
	root.add_child(mm)
	ui.call("set_minimap", {"origin": [-2048.0, -2048.0], "map_size_m": 4096.0, "player": [-1496.0, 905.0],
		"pins": [{"x": -1496.0, "z": 912.0, "kind": "objective", "title": "Mq"}, {"x": 0.0, "z": 0.0, "kind": "turn_in", "title": "Far"}]})
	var pts: Array = mm.call("pin_points")
	var ok_pts := pts.size() == 2 and not bool((pts[0] as Dictionary)["edge"]) and bool((pts[1] as Dictionary)["edge"])
	if ok_pts:
		var c := Vector2(100, 100)
		ok_pts = ((pts[0] as Dictionary)["p"] as Vector2).y > c.y and ((pts[0] as Dictionary)["p"] as Vector2).distance_to(c) < 20.0 and ((pts[1] as Dictionary)["p"] as Vector2).distance_to(c) > 85.0
	_check(ok_pts, "the minimap puts a near pin inside the circle (south of the arrow) and a far one on the rim", str(pts))
	mm.queue_free()
	var gb_script := load("res://scripts/hud/game_bridge.gd") as GDScript
	var gb: Node = gb_script.new()
	root.add_child(gb)
	gb.call("poll")
	var fed: Variant = (ui.get("minimap") as Dictionary).get("pins")
	var fed_gate := false
	if fed is Array:
		for p: Variant in fed:
			fed_gate = fed_gate or (is_equal_approx(float((p as Dictionary)["x"]), -1496.0) and is_equal_approx(float((p as Dictionary)["z"]), 912.0))
	_check(fed_gate, "the game bridge feeds the campaign pins into UiState.minimap.pins", str(fed).left(160))
	gb.call("detach")
	gb.queue_free()
	_check(load("res://scripts/world_map_ui.gd") != null, "the world map script (objective pins) loads")

	# --- 6) canon conversations and the prompt table ---
	var ids_main: Array[String] = ["NPC004"]
	var mc: Dictionary = dr.call("_record_talk", "MQ03_01_C", ids_main)
	var msteps: Array = mc.get("steps", [])
	var mopts: Array = (msteps[1] as Dictionary).get("options", []) if msteps.size() > 1 else []
	_check(msteps.size() == 2 and str((msteps[0] as Dictionary)["text"]) == _canon("res://data/canon/main_conversations.json", "DIA_MQ03", "offer") and mopts.size() == 3
		and str((mopts[0] as Dictionary)["act"]) == "continue", "a DIA_MQ talk record shows the canon offer and the three canon choices", str(msteps).left(200))
	var ids_side: Array[String] = ["NPC005"]
	var sc: Dictionary = dr.call("offer_conv", "S01", ids_side)
	var ssteps: Array = sc.get("steps", [])
	var sopts: Array = (ssteps[1] as Dictionary).get("options", []) if ssteps.size() > 1 else []
	_check(ssteps.size() == 2 and str((ssteps[0] as Dictionary)["text"]) == _canon("res://data/canon/side_conversations.json", "DIA_S01", "offer") and sopts.size() == 2
		and str((sopts[0] as Dictionary)["act"]) == "accept" and str((sopts[1] as Dictionary)["act"]) == "later", "a side offer uses side_conversations (accept / come back)", str(sopts))
	var bad: Array[String] = []
	var prompts: Dictionary = (dr.get_script() as GDScript).get_script_constant_map().get("PROMPTS", {})
	var recs: Dictionary = qr.get("records")
	for k: String in prompts.keys():
		var p: Dictionary = prompts[k]
		var ob: Dictionary = (recs.get(k, {}) as Dictionary).get("objective", {})
		var keys: Array[String] = []
		for o: Variant in p["options"]:
			keys.append(str((o as Array)[0]))
		var typ := str(ob.get("type", ""))
		if typ == "choose":
			var want: Array = ob.get("options", [])
			if want.size() != keys.size() or not keys.all(func(x: String) -> bool: return want.has(x)):
				bad.append("%s options %s vs %s" % [k, str(keys), str(want)])
		elif typ == "rest":
			if not keys.has("rest"):
				bad.append(k + " rest")
		elif not p.has("choice_key"):
			bad.append("%s is a %s record" % [k, typ])
		if k in ["OPEN03", "OPEN13", "OPEN16"]:
			for x: String in keys:
				if (dr.call("_beat_lines", str(p["beat"]), str(p["prefix"]) + x) as Array).is_empty():
					bad.append("%s has no canon line for %s" % [k, x])
	_check(bad.is_empty() and prompts.size() == 6, "the keepsake, meal, rest, load-order, clash and bed prompts match the stage scripts and canon lines", str(bad))

	camp.call("leave_profile")
	_check(catcher.ours.is_empty(), "no script errors or warnings from the dialogue, interaction, HUD pin scripts or this test", " / ".join(catcher.ours).left(900))
	_end()


func _end() -> void:
	print("DIALOGUE RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
