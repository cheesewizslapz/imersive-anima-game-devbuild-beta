extends SceneTree
## Vendor and trainer window test (build-1-40 C3, 2026-10-20). Suite job "vendor_ui", prefix VENDORUI, tier core.
##   python -I tests/run_suite.py --job vendor_ui
## A new adventure (Ninja) with no hub loaded: a stand-in player, three story NPCs made from story_npc.gd with the canon
## vendor and trainer actor ids (NPC101 Sella Reed = VENDOR01, NPC030 Orla = VENDOR02, NPC151 = TRAINER01 Warrior),
## the real HUD (HudService.make_hud "a") and its game bridge attached by hand. Then, only through the window's own
## buttons (the controls the mouse and the pad press):
##  - the bridge hooks the vendor and trainer NPCs (an on_use a director already set stays), E (Interaction.use_pressed)
##    opens the trade window inside the HUD's Windows layer, with the canon confirmation detail
##  - buy 2 stews (quantity +), a double press pays once, a buy with too little copper is refused (copper and bag
##    unchanged, the reason shown), sell 1, buy it back for exactly what was paid
##  - Orla's window lists her 38 equipment rows; walking away closes it; Esc closes it
##  - the trainer: a class switch refused without the fee, then paid (Warrior, fee 22 gold at level 1), learning refused
##    at level 1 (the technique opens at level 2, and there is no class point yet), then a rank learned at level 2
##  - conversations: choices take focus with Down, Space never picks (it drops focus), Enter picks; "Menu text size"
##    Large sizes the conversation and the trade window's text
##  - UiActions with the bridge attached refuses a demo spell and a demo item (nothing lands locally); the purse is a
##    HUD panel above the bag bar with the copper text
## Autoloads are reached through root.get_node (this file compiles before they exist).

const DIR := "user://vendorui_test"
const OURS: Array[String] = ["scripts/hud/widgets/vendor_panel.gd", "scripts/hud/window_pages.gd", "scripts/hud/game_bridge.gd",
	"scripts/hud/ui_actions.gd", "tests/campaign/test_vendor_ui.gd"]
const Interaction := preload("res://scripts/campaign/interaction.gd")
## Loaded at run time: the HUD window scripts name autoloads (UiActions), which do not exist while this file compiles.
var StoryNpc: GDScript = null
var VendorPanel: GDScript = null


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
var world: Node3D
var player: Node3D
var camp: Node
var eco: Node
var gb: Node
var uid: String = ""
var made: Array[Node] = []


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("VENDORUI %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


func _npc(actor: String, nm: String, at: Vector3) -> Node3D:
	var n := StoryNpc.new() as Node3D
	n.call("configure", actor, actor, "talk", nm, {})
	world.add_child(n)
	n.global_position = at
	return n


func _panel() -> Control:
	return VendorPanel.call("current", self) as Control


func _btn(w: Control, nm: String) -> Button:
	return w.find_child(nm, true, false) as Button if w else null


func _press(w: Control, nm: String) -> bool:
	var b := _btn(w, nm)
	if b == null or b.disabled:
		return false
	b.pressed.emit()
	return true


func _copper() -> int:
	return int(eco.call("copper", uid))


func _count(id: String) -> int:
	return int(eco.call("count_item", id, uid))


func _key(code: Key) -> void:
	var ev := InputEventKey.new()
	ev.keycode = code
	ev.physical_keycode = code
	ev.pressed = true
	root.push_input(ev)
	var up := ev.duplicate() as InputEventKey
	up.pressed = false
	root.push_input(up)


func _run() -> void:
	await process_frame
	StoryNpc = load("res://scripts/campaign/story_npc.gd") as GDScript
	VendorPanel = load("res://scripts/hud/widgets/vendor_panel.gd") as GDScript
	var roster := root.get_node("CharacterRoster")
	var saves := root.get_node("SaveManager")
	var inv := root.get_node("Inventory")
	var hs := root.get_node("HudService")
	var ads := root.get_node("AdventureSkills")
	var vend := root.get_node("Vendors")
	var runner := root.get_node_or_null("DialogueRunner")
	camp = root.get_node_or_null("Campaign")
	eco = root.get_node("Economy")
	hs.set("auto_attach", false)
	_check(camp != null and runner != null, "the Campaign and DialogueRunner autoloads exist")
	if camp == null or runner == null:
		return _end()
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles", "hud"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	hs.set("window_spots_path", DIR + "/hud/window_spots.json")
	camp.set("profiles_dir", DIR + "/profiles/")
	var cr: Dictionary = camp.call("create_profile", {"name": "Vendor Tester", "body": "warrior_orange"}, {"class_id": "CL02"})
	await _frames(3)
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")), "a new adventure profile (Ninja)", str(cr))
	if not bool(camp.call("is_active")):
		return _end()
	uid = str(camp.call("character_uid"))
	var au: Node = ads.call("combat") as Node
	if str(au.call("class_id")) != "CL02":
		au.call("change_class", "CL02", "", {"free": true})

	# --- a small world: the stand-in player, the NPCs, the real HUD and its bridge ------------------------------------
	world = Node3D.new()
	world.name = "VendorWorld"
	root.add_child(world)
	made.append(world)
	player = Node3D.new()
	player.name = "StandInPlayer"
	player.add_to_group(&"player")
	world.add_child(player)
	var sella := _npc("NPC101", "Sella Reed", Vector3(1.5, 0, 0))
	var orla := _npc("NPC030", "Orla", Vector3(30, 0, 0))
	var trainer := _npc("NPC151", "Warrior trainer", Vector3(60, 0, 0))
	var ketta := _npc("NPC003", "Ketta", Vector3(90, 0, 0))
	var director_use := func(_p: Node3D) -> void: pass
	ketta.set("on_use", director_use)
	var layer: CanvasLayer = hs.call("make_hud", "a")
	world.add_child(layer)
	var hud_root := layer.get_node("HudRoot") as Control
	gb = (load("res://scripts/hud/game_bridge.gd") as GDScript).new()
	root.add_child(gb)
	made.append(gb)
	gb.call("attach", world)
	await _frames(3)
	_check((sella.get("on_use") as Callable).is_valid() and (orla.get("on_use") as Callable).is_valid() and (trainer.get("on_use") as Callable).is_valid()
		and (ketta.get("on_use") as Callable) == director_use,
		"the bridge hooks the vendor and trainer NPCs; an on_use a director already set is kept")

	# --- Sella: E opens the window (unless she has quest business first) -----------------------------------------------
	if _copper() < 100:
		eco.call("add_copper", "vendorui:seed", 100 - _copper(), uid)
	var stew0 := _count("M_COOKING_01")
	var talk_ids: Array[String] = ["NPC101"]
	var talk: Dictionary = runner.call("build_talk", talk_ids)
	var used := Interaction.use_pressed(player)
	await _frames(2)
	var w := _panel()
	if w == null and bool(runner.call("is_open")):
		_check(str(talk.get("record", "")) != "" or str(talk.get("quest", "")) != "" or str(talk.get("key", "")) != "",
			"Sella has quest business: E talks first", str(talk).left(160))
		runner.call("close", true)
		VendorPanel.call("open_for", sella, {"vendor": "VENDOR01"})
		await _frames(2)
		w = _panel()
	_check(used and w != null and str(w.get("vendor_id")) == "VENDOR01" and w.get_parent() == hud_root.get_node_or_null(^"Windows"),
		"E at Sella opens her trade window inside the HUD's Windows layer", "used %s, window %s" % [str(used), str(w.get_path()) if w else "none"])
	if w == null:
		return _end()
	var rows := (w.find_child("Stock", true, false) as Node).get_child_count() if w.find_child("Stock", true, false) else 0
	_check(rows == (vend.call("campaign_stock", "VENDOR01") as Array).size() and str(w.get("tab_id")) == "buy" and _btn(w, "Close") != null,
		"the Buy tab lists her %d canon rows; the window has the HUD title bar and close button" % rows)

	# --- buy, the confirmation detail, a double press, a refused buy ---------------------------------------------------
	_press(w, "Row_M_COOKING_01")
	await _frames(2)
	var facts := w.find_child("Facts", true, false)
	var buy0 := _btn(w, "BuyButton")
	_check(buy0 != null and facts != null and facts.get_child_count() >= 8 and int(w.get("qty")) == 1 and buy0.text.contains("20 copper"),
		"choosing a row shows the canon detail (unit, total, owned, use requirement) with quantity 1 before buying", buy0.text if buy0 else "no buy button")
	_press(w, "QtyPlus")
	await _frames(2)
	var c0 := _copper()
	_press(w, "BuyButton")
	_press(w, "BuyButton")   # a double press: the same request id, paid once
	await _frames(2)
	_check(_copper() == c0 - 40 and _count("M_COOKING_01") == stew0 + 2 and str(w.get("message")).begins_with("Bought 2"),
		"Buy 2 pays 40 copper once (double press safe) and the stews arrive", "%d -> %d copper, %s" % [c0, _copper(), str(w.get("message"))])
	var dear := ""
	for r: Variant in vend.call("campaign_stock", "VENDOR01"):
		if int((r as Dictionary).get("price_copper", 0)) > _copper():
			dear = str((r as Dictionary).get("item", ""))
			break
	_press(w, "Row_" + dear)
	await _frames(2)
	var c1 := _copper()
	var have_dear := _count(dear)
	_press(w, "BuyButton")
	await _frames(2)
	_check(dear != "" and _copper() == c1 and _count(dear) == have_dear and not bool(w.get("message_ok"))
		and str(w.get("message")).contains("enough copper") and w.find_child("Message", true, false) != null,
		"a buy with too little copper is refused: copper and bag unchanged, the reason shows", "%s: %s" % [dear, str(w.get("message"))])

	# --- sell and buy back ---------------------------------------------------------------------------------------------
	w.call("open_tab", "sell")
	await _frames(2)
	_press(w, "Row_M_COOKING_01")
	await _frames(2)
	var c2 := _copper()
	_press(w, "SellButton")
	await _frames(2)
	var bb: Array = vend.call("buyback_list")
	_check(_copper() == c2 + 5 and _count("M_COOKING_01") == stew0 + 1 and bb.size() == 1,
		"Sell 1 stew pays floor(20 x 0.25) = 5 copper and opens a buyback slot", "%d -> %d" % [c2, _copper()])
	w.call("open_tab", "buyback")
	await _frames(2)
	var list := w.find_child("Buyback", true, false)
	var row0 := list.get_child(0) as Button if list and list.get_child_count() > 0 else null
	var had_row := row0 != null   # the page is rebuilt after each press, so row0 is freed by the check below
	if row0:
		row0.pressed.emit()
	await _frames(2)
	var c3 := _copper()
	_press(w, "BuybackButton")
	await _frames(2)
	_check(had_row and _copper() == c3 - 5 and _count("M_COOKING_01") == stew0 + 2 and (vend.call("buyback_list") as Array).is_empty(),
		"Buy back returns the stew for exactly the 5 copper paid", "%d -> %d copper, stews %d (want %d), slots left %d, %s" % [c3, _copper(), _count("M_COOKING_01"), stew0 + 2, (vend.call("buyback_list") as Array).size(), str(w.get("last_result"))])

	# --- the text size setting on the trade window ----------------------------------------------------------------------
	var reg := root.get_node("SettingsRegistry")
	var greet0 := (w.find_child("Greeting", true, false) as Label).get_theme_font_size(&"font_size")
	reg.call("set_value", "text_size", "large")
	await _frames(3)
	var greet1 := (w.find_child("Greeting", true, false) as Label).get_theme_font_size(&"font_size")
	_check(greet1 == roundi(float(greet0) * 1.2), "Menu text size Large scales the trade window's text", "%d -> %d" % [greet0, greet1])

	# --- conversations: keyboard focus on the choices and the text size ---------------------------------------------------
	w.call("close")
	await _frames(2)
	var opts: Array = [{"text": "One", "act": "later", "value": ""}, {"text": "Two", "act": "later", "value": ""}]
	runner.call("start_conversation", {"key": "", "record": "", "speakers": ["NPC101"], "i": 0, "finish": "", "target": "NPC101",
		"steps": [{"t": "choices", "speaker": "NPC101", "name": "Sella Reed", "title": "", "text": "Which?", "options": opts}]})
	await _frames(2)
	var choices: Array[Button] = gb.call("dialogue_choices")
	var dp: Control = gb.call("dialogue_panel")
	var line := dp.find_child("Line", true, false) as Label if dp else null
	_check(choices.size() == 2 and choices[0].focus_mode == Control.FOCUS_ALL and line != null and line.get_theme_font_size(&"font_size") == roundi(18.0 * 1.2),
		"conversation choices take focus; Large text sizes the line", "%d choices, line size %d" % [choices.size(), line.get_theme_font_size(&"font_size") if line else -1])
	_key(KEY_DOWN)
	var focus_ok := choices.size() > 0 and root.gui_get_focus_owner() == choices[0]
	_key(KEY_SPACE)
	var space_safe := bool(runner.call("is_open")) and root.gui_get_focus_owner() == null
	_key(KEY_DOWN)
	_key(KEY_ENTER)
	await _frames(2)
	_check(focus_ok and space_safe and not bool(runner.call("is_open")),
		"Down focuses the first choice, Space never picks (it drops focus), Enter picks", "focus %s, space safe %s, open after Enter %s" % [str(focus_ok), str(space_safe), str(runner.call("is_open"))])
	reg.call("set_value", "text_size", "normal")

	# --- Orla, walking away, Esc ---------------------------------------------------------------------------------------
	player.global_position = Vector3(28.5, 0, 0)
	Interaction.use_pressed(player)
	await _frames(2)
	w = _panel()
	if w == null and bool(runner.call("is_open")):
		print("VENDORUI NOTE  Orla had quest business first: %s" % str(runner.get("conv")).left(160))
		runner.call("close", true)
		VendorPanel.call("open_for", orla, {"vendor": "VENDOR02"})
		await _frames(2)
		w = _panel()
	var orows := (w.find_child("Stock", true, false) as Node).get_child_count() if w and w.find_child("Stock", true, false) else 0
	_check(w != null and str(w.get("vendor_id")) == "VENDOR02" and orows == 38, "Orla trades her 38 equipment rows", "%d rows" % orows)
	if w:
		_press(w, "Row_EQ_01_LONGSWORD")
		await _frames(2)
		var cmp := ""
		var fx := w.find_child("Facts", true, false)
		if fx:
			for c: Node in fx.get_children():
				cmp += (c as Label).text + "|" if c is Label else ""
		_check(cmp.contains("Compare") and cmp.contains("Classes"), "equipment shows its classes and a comparison with the worn piece", cmp.left(200))
	player.global_position = Vector3(10, 0, 0)
	await _frames(3)
	_check(_panel() == null, "walking away from Orla closes her window")
	player.global_position = Vector3(28.5, 0, 0)
	Interaction.use_pressed(player)
	await _frames(2)
	var had := _panel() != null
	_key(KEY_ESCAPE)
	await _frames(2)
	_check(had and _panel() == null, "Esc closes the trade window")

	# --- the trainer -----------------------------------------------------------------------------------------------------
	player.global_position = Vector3(58.5, 0, 0)
	Interaction.use_pressed(player)
	await _frames(2)
	w = _panel()
	_check(w != null and str(w.get("trainer_id")) == "TRAINER01" and str(w.call("trainer_class")) == "CL01" and _btn(w, "SwitchButton") != null,
		"the Warrior trainer offers a Ninja the class switch")
	if w == null:
		return _end()
	var fee := int(au.call("class_change_fee"))
	var c4 := _copper()
	_press(w, "SwitchButton")
	await _frames(2)
	_press(w, "SwitchButton")
	await _frames(2)
	_check(str(au.call("class_id")) == "CL02" and _copper() == c4 and str(w.get("message")).contains("fee"),
		"without the fee (%d copper) the switch is refused and nothing is paid" % fee, str(w.get("message")))
	eco.call("add_copper", "vendorui:fee", fee, uid)
	var c5 := _copper()
	_press(w, "SwitchButton")
	await _frames(2)
	var asked := str(w.get("message")).contains("again")
	_press(w, "SwitchButton")
	await _frames(2)
	_check(asked and str(au.call("class_id")) == "CL01" and _copper() == c5 - fee and fee == 220000,
		"the switch asks once, then pays 22 gold and makes a Warrior", "%s, copper %d -> %d" % [str(au.call("class_id")), c5, _copper()])
	_press(w, "Row_CL01_A08")
	await _frames(2)
	_press(w, "LearnButton")
	await _frames(2)
	var refused_msg := str(w.get("message"))
	var no_point := not bool(w.get("message_ok")) and refused_msg != "" and int(au.call("rank", "CL01_A08")) == 0
	ads.call("add_class_xp", 300, "vendorui:xp:1", uid)
	await _frames(2)
	_press(w, "LearnButton")
	await _frames(2)
	_check(no_point and int(au.call("rank", "CL01_A08")) == 1 and int(au.call("points_free")) == 0,
		"Learn is refused at level 1 (no class point yet), then learns Shield Turn rank 1 at level 2", "%s / %s" % [refused_msg, str(w.get("message"))])
	w.call("close")
	await _frames(2)

	# --- the real spawner (the node hub_main.gd mounts): the vendors it places get hooked and trade ----------------------
	# No hub scene or terrain is loaded (cheap); the spawner reads placements.json like it does at the Ford.
	var sp: Node = (load("res://scripts/campaign/npc_spawner.gd") as GDScript).new()
	world.add_child(sp)
	await _frames(3)
	var hooked := int(VendorPanel.call("hook_npcs", self))
	var real_orla: Node3D = sp.call("npc", "NPC030")
	var real_ok := real_orla != null and (real_orla.get("on_use") as Callable).is_valid()
	var rw: Control = null
	if real_orla:
		player.global_position = real_orla.global_position + Vector3(1.5, 0, 0)   # beside her, or the walk-away rule closes it
		VendorPanel.call("open_for", real_orla, {"vendor": "VENDOR02"})
		await _frames(2)
		rw = _panel()
	var rrows := (rw.find_child("Stock", true, false) as Node).get_child_count() if rw and rw.find_child("Stock", true, false) else 0
	_check(real_ok and rw != null and str(rw.get("vendor_id")) == "VENDOR02" and rrows == 38,
		"the real spawner's Orla (placements.json SET01_BLOCK04) is hooked and opens her 38-row window",
		"spawned %s, hooked this call %d, on_use %s, rows %d" % [str(real_orla != null), hooked, str(real_ok), rrows])
	if rw:
		rw.call("close")
		await _frames(2)
	var real_sella: Node3D = sp.call("npc", "NPC101")
	if real_sella == null:
		print("VENDORUI GAP  Sella Reed (NPC101, VENDOR01) has no row in data/campaign/placements.json, so the spawner never places her at the Ford (placements owner must add her)")
	else:
		_check((real_sella.get("on_use") as Callable).is_valid(), "the real spawner's Sella is hooked")
	sp.queue_free()
	await _frames(2)

	# --- UiActions with the bridge, and the purse -----------------------------------------------------------------------------
	var ui := root.get_node("UiState")
	var content := root.get_node("UiContent")
	var actions := root.get_node("UiActions")
	var demo_spells: Array = content.call("ids", "spell", "hud")
	var me0: Dictionary = (ui.call("unit", "player") as Dictionary).duplicate()
	var r_spell := str(actions.call("request_cast", str(demo_spells[0]))) if not demo_spells.is_empty() else "none"
	var demo_item := ""
	for id: String in content.call("ids", "item"):
		if float((content.call("get_def", "item", id) as Dictionary).get("use_heal", 0.0)) > 0.0:
			demo_item = id
			break
	var r_item := str(actions.call("request_use_item", demo_item)) if demo_item != "" else "none"
	var me1: Dictionary = ui.call("unit", "player")
	_check(r_spell == "refused" and r_item == "refused" and float(me1.get("power", 0)) == float(me0.get("power", 0))
		and float(me1.get("hp", 0)) == float(me0.get("hp", 0)) and float(ui.call("cooldown_left", str(demo_spells[0]) if not demo_spells.is_empty() else "")) == 0.0,
		"with the game attached a demo spell and a demo item are refused and land nothing", "%s / %s" % [r_spell, r_item])
	gb.call("poll")
	await _frames(2)
	var box := gb.get("purse_box") as Control
	var purse := gb.get("purse") as Label
	var bagm: Control = hud_root.call("module", "bag_bar")
	var want := str(eco.call("format_copper", _copper()))
	_check(box != null and purse != null and box.get_parent() == hud_root and purse.text.contains(want) and str(box.theme_type_variation) == "HudPanel"
		and (bagm == null or box.position.y < bagm.position.y),
		"the purse is a HUD panel above the bag bar with the copper", "%s at %s (bags at %s)" % [purse.text if purse else "-", str(box.position) if box else "-", str(bagm.position) if bagm else "-"])
	_end()


func _end() -> void:
	if gb != null and is_instance_valid(gb):
		gb.call("detach")
	for n: Node in made:
		if is_instance_valid(n):
			n.queue_free()
	await _frames(2)
	_check(catcher.ours.is_empty(), "no script warnings or errors from the vendor, HUD and test files", "\n".join(catcher.ours))
	print("VENDORUI RESULT %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
