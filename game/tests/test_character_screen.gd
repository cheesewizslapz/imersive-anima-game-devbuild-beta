extends SceneTree
## Character screen test (charscreen, Oct 12, 2026): the roster (create, rename, switch, delete, name rules, the cap
## of 6, the .bak fallback), saves v2 (a v1 save upgrades and loads; a save made as A loads back as A), gear and
## outfits persisting, the real weapon swap on an old and a new rig (attached to the hand bone, the light combo still
## hits, the trail follows), the aura colour saved and used by the R special, the Record numbers against a save,
## I opens / Esc closes, the body chooser, and the four new card-painted bodies (load, walk, run, attack).
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_character_screen.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://charscreen_test"
const NEW_BODIES: Array[String] = ["korvax_card", "gorran_card", "s09_drak", "s19_valka", "s21_szyra"]   # merge v3.4: + s21_szyra
var fails := 0
var hub: Node3D
var player: CharacterBody3D
var ctl: Node
var roster: Node
var saves: Node
var stack: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("CHARSCREEN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _key(k: Key, shift: bool = false) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.shift_pressed = shift
		ev.pressed = down
		root.push_input(ev)
		await process_frame


func _is_card(c: Node) -> bool:   # Oct 15: the row also holds a "+ New" ghost card when a slot is free
	return str(c.name).begins_with("card_")


func _frames(n: int) -> void:
	for _i in n * maxi(roundi(Engine.physics_ticks_per_second / 60.0), 1):
		await physics_frame


func _read(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


func _write(path: String, data: Variant) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, " "))
	f.close()


func _avatar() -> Node3D:
	return ctl.get("avatar") as Node3D


func _settle(slot: String) -> bool:
	var done := [false]
	var cb := func(s: String, good: bool, _info: String) -> void:
		if s == slot and good:
			done[0] = true
	saves.connect("loaded", cb)
	var ok := bool(saves.call("load_slot", slot))
	for _i in 600:
		if done[0]:
			break
		await process_frame
	saves.disconnect("loaded", cb)
	await _frames(5)
	return ok and done[0]


func _run() -> void:
	await process_frame
	root.get_node("Settings").call("set_v", "show_test_bodies", true)   # v4.0 (bugs40): these checks use the test bodies
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	var gd := ProjectSettings.globalize_path(DIR)
	OS.execute("rm", ["-rf", gd])
	DirAccess.make_dir_recursive_absolute(gd + "/saves")
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("GamePhotos").set("folder_override", ProjectSettings.globalize_path(DIR + "/photos/"))
	hub = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	player = hub.find_child("Player", true, false) as CharacterBody3D
	if player == null:
		player = get_first_node_in_group(&"player") as CharacterBody3D
	ctl = player.get_node("avatar_controller")
	stack = hub.find_child("MenuStack", true, false)
	await _frames(90)
	# --- first run: one entry from the current character ---
	var chars: Array = roster.get("characters")
	var a_uid := str(roster.get("active_uid"))
	_check(chars.size() == 1 and str((chars[0] as Dictionary)["body"]) == str(ctl.get("current_id")) and a_uid != "" and a_uid != str(ctl.get("current_id")),
		"first run makes one roster entry from the current character (own uid, not the body id)", "%d, %s" % [chars.size(), a_uid])
	_check(FileAccess.file_exists(DIR + "/roster.json"), "the roster is written to its file")
	# --- name rules ---
	var probs: Array = [roster.call("name_problem", ""), roster.call("name_problem", "   "), roster.call("name_problem", "x".repeat(21)),
		roster.call("name_problem", "a\tb"), roster.call("name_problem", str((chars[0] as Dictionary)["name"]).to_upper())]
	_check(probs.all(func(p: Variant) -> bool: return str(p) != ""), "names: empty, blank, 21 long, control character, same name in other case are refused", str(probs))
	var r: Dictionary = roster.call("create", "  Kira Vale  ", "korvax_card")
	var b_uid := str(r["uid"])
	_check(bool(r["ok"]) and str((roster.call("get_character", b_uid) as Dictionary)["name"]) == "Kira Vale", "create trims the name", str(r))
	var r2: Dictionary = roster.call("create", "Twin", "korvax_card")
	_check(bool(r2["ok"]) and str(r2["uid"]) != b_uid, "two characters can share a body (own uids)")
	for n: String in ["Three", "Four", "Five"]:
		roster.call("create", n, "korvax")
	var r7: Dictionary = roster.call("create", "Seventh", "korvax")
	_check(int(roster.call("count")) == 6 and not bool(r7["ok"]) and str(r7["error"]).contains("full"), "the roster stops at 6", str(r7["error"]))
	_check(str(roster.call("rename", b_uid, "kira vale")) == "" and str(roster.call("rename", b_uid, "five")) != "", "rename: own name in other case ok, another's name refused")
	_check(str(roster.call("delete", a_uid)) != "", "the active character can't be deleted")
	_check(str(roster.call("delete", str(r2["uid"]))) == "" and int(roster.call("count")) == 5, "delete another one")
	# --- the .bak fallback ---
	roster.call("save_roster")
	roster.call("save_roster")
	var f := FileAccess.open(DIR + "/roster.json", FileAccess.WRITE)
	f.store_string("{ damaged")
	f.close()
	roster.call("load_roster")
	_check(str(roster.get("loaded_from")) == "bak" and int(roster.call("count")) == 5 and str(roster.get("active_uid")) == a_uid, "a damaged roster file loads from its .bak", str(roster.get("loaded_from")))
	roster.call("save_roster")
	# --- switching keeps the place ---
	var at := player.global_position
	roster.call("switch_to", b_uid)
	await _frames(5)
	_check(str(roster.get("active_uid")) == b_uid and str(ctl.get("current_id")) == "korvax_card" and player.global_position.distance_to(at) < 1.0,
		"switching swaps the body and keeps the place", str(ctl.get("current_id")))
	# --- Shift+C opens the screen (I went to the HUD windows with the Oct 14 WoW keys), tabs, Esc closes ---
	OS.delay_msec(50)
	var hud: Node = stack.get("hud")
	var parts: Array = []
	for k: String in ["hint", "corner", "version_label", "status"]:
		parts.append(hud.get(k))
	var shown_before: Array = parts.map(func(c: Variant) -> bool: return (c as CanvasItem).visible)
	await _key(KEY_C, true)
	await _frames(3)
	var screen: Control = stack.call("top") if stack else null
	_check(screen != null and str(stack.call("top_name")) == "character" and paused, "Shift+C opens the Character screen and pauses", str(stack.call("top_name")))
	if screen == null:
		_finish()
		return
	_check(bool(screen.call("hud_hidden")) and parts.all(func(c: Variant) -> bool: return not (c as CanvasItem).visible), "the HUD's hint, key help, version and FPS lines are hidden while the screen is open")
	hud.call("set_health", 100.0, 100.0, "test")   # something tries to show the health line meanwhile
	await _frames(2)
	_check(not (hud.get("health_bar") as CanvasItem).visible and not (hud.get("health_label") as CanvasItem).visible, "the health line stays hidden meanwhile")
	for t: String in ["gear", "look", "record", "bag", "roster"]:
		screen.call("set_tab", t)
		await process_frame
	var slot_btns: Dictionary = screen.get("slot_buttons")
	# skills helper (Oct 12, fit): shoulder, waist and wrist slots were added (Tyler): one gear slot per data/gear/slots.json entry
	var n_slots: int = (load("res://scripts/character/gear.gd").call("slots") as Array).size()
	_check(slot_btns.size() == n_slots and n_slots == 14 and (screen.find_child("RosterList", true, false) as Node).get_children().filter(_is_card).size() == 5, "the screen builds 14 gear slots and 5 roster rows", "%d slots" % slot_btns.size())
	await _key(KEY_ESCAPE)
	await _frames(3)
	_check(not bool(stack.call("is_open")) and not paused, "Esc closes it and the game runs again")
	var shown_after: Array = parts.map(func(c: Variant) -> bool: return (c as CanvasItem).visible)
	_check(shown_after == shown_before and (hud.get("health_bar") as CanvasItem).visible, "the HUD is back after it closes (and the health line that was asked for meanwhile shows)", "%s -> %s" % [str(shown_before), str(shown_after)])
	# --- create through the screen: name box + body chooser ---
	screen = roster.call("open_screen")
	await _frames(2)
	screen.call("begin_new")
	var ch: Node = screen.call("open_chooser", "new")
	await _frames(2)
	_check(ch != null and root.get_node_or_null("character_picker") != null, "Choose body opens the picker grid as the body chooser")
	ch.call("choose", "s19_valka")
	await _frames(2)
	(screen.find_child("NameEdit", true, false) as LineEdit).text = "Valka One"
	var why := str(screen.call("submit_name"))
	var made := ""
	for c: Dictionary in roster.get("characters"):
		if str(c["name"]) == "Valka One":
			made = str(c["uid"])
			_check(why == "" and str(c["body"]) == "s19_valka" and str(ctl.get("current_id")) == "korvax_card", "the name box saves the name with the chosen body (the player keeps theirs)", why)
	_check(made != "", "the new character is in the roster")
	stack.call("resume")
	await _frames(2)
	# --- no panel stretches its ornaments: the wide frames are 3-piece (plain frame + native-size ornaments) ---
	var th: Theme = load("res://scripts/character/character_screen_style.gd").call("theme")
	var frames_ok := true
	var why_frames := ""
	var void_look: bool = load("res://scripts/character/character_screen_style.gd").get("VOID_LOOK")
	# Oct 15: in the void glass look there is no parchment art left to stretch; the boards are the HUD's glass frame
	var frame_types: Array[String] = []
	if not void_look:
		frame_types.append_array(["CharBoard", "CharCard", "CharBar"])
	for v: String in frame_types:
		var fr: StyleBox = th.get_stylebox("panel", v)
		var base: Variant = fr.get("base")
		var orn: Variant = fr.get("ornaments")
		var good: bool = base is StyleBoxTexture and (base as StyleBoxTexture).texture.resource_path.ends_with("_flat_ui.png") and orn is Array and (orn as Array).size() >= 2
		if good:
			for o: Array in orn:   # each ornament is drawn at its own pixel size: no stretch can reach it
				good = good and (o[0] as Texture2D).get_width() < 140 and (o[0] as Texture2D).get_height() < 60
		if not good:
			frames_ok = false
			why_frames += v + " "
	for ty: String in th.get_stylebox_type_list():
		for nm: String in th.get_stylebox_list(ty):
			var sb := th.get_stylebox(nm, ty)
			if sb is StyleBoxTexture:
				var tp := (sb as StyleBoxTexture).texture.resource_path
				if tp.ends_with("/panel_ui.png") or tp.ends_with("/long_bar_ui.png"):
					frames_ok = false
					why_frames += "%s/%s uses %s " % [ty, nm, tp]
				if tp.contains("portrait_card"):   # tall cards: the top and bottom caps are kept whole, only the plain middle stretches
					var tx := (sb as StyleBoxTexture)
					# v4.0: or the whole card scaled evenly (no margins), on a card size with the frame's own shape
					var even := tx.texture_margin_left + tx.texture_margin_top + tx.texture_margin_right + tx.texture_margin_bottom == 0.0
					var pick_card: Vector2 = load("res://scripts/character/character_screen_style.gd").get("PICK_CARD")
					if even and absf(pick_card.aspect() - tx.texture.get_size().aspect()) < 0.02:
						continue
					if tx.texture_margin_top + tx.texture_margin_bottom < tx.texture.get_height() * 0.85:
						frames_ok = false
						why_frames += "%s/%s margins " % [ty, nm]
	if void_look:
		for v: String in ["CharBoard", "CharCard", "CharBar", "CharPortrait", "CharSlot", "PickCard"]:
			var vs: StyleBox = th.get_stylebox("panel" if v.begins_with("CharB") or v == "CharCard" else "normal", v)
			if vs == null or vs is StyleBoxTexture:
				frames_ok = false
				why_frames += "%s is not void glass " % v
	_check(frames_ok, "no panel stretches its ornaments (wide frames are 3-piece, tall cards keep whole caps)", why_frames)
	# --- gear: a real weapon swap on an old rig and a new rig ---
	for body: String in ["s09_drak", "korvax_card"]:   # merge v3.4: the old korvax body is retired
		roster.call("set_body", b_uid, body)
		await _frames(3)
		roster.call("equip", b_uid, "main_hand", "w_gorran_maul")
		await _frames(2)
		var av := _avatar()
		var sk := av.get("skeleton") as Skeleton3D
		var found := false
		var bone := ""
		for g: Node3D in av.get("weapons"):
			var att := g.get_parent() as BoneAttachment3D
			if att and str(att.get_meta(&"hand", "")) == "right" and g.find_child("gorran_maul*", true, false) != null:
				found = sk.find_bone(att.bone_name) >= 0
				bone = att.bone_name
		_check(found, "%s: the swapped weapon hangs on the right hand bone" % body, bone)
		# the light combo still hits a target in front, and the trail point follows the weapon
		var target := _target(player.global_position - player.global_transform.basis.z * 1.6)
		var combat := player.get_node("combat")
		var tip0: Vector3 = av.call("weapon_tip", 0)
		combat.call("light")
		var moved := 0.0
		for _i in 40:
			await physics_frame
			moved = maxf(moved, (av.call("weapon_tip", 0) as Vector3).distance_to(tip0))
		_check(int(target.get_meta(&"hits", 0)) > 0, "%s: the light combo still hits with it" % body, "%d hits" % int(target.get_meta(&"hits", 0)))
		_check(moved > 0.05, "%s: the trail point moves with the swing" % body, "%.2f m" % moved)
		target.queue_free()
		await _frames(30)
	var weapons_before := (_avatar().get("weapons") as Array).size()
	roster.call("equip", b_uid, "chest", "g07_clamphide")
	await _frames(2)
	_check((_avatar().get("weapons") as Array).size() == weapons_before and not bool(roster.call("equip", b_uid, "chest", "g04_rift_treads")), "armour without a 3D file changes nothing on the body; a piece can't go in the wrong slot")
	roster.call("equip", b_uid, "main_hand", "")
	await _frames(2)
	var own := false
	for g: Node3D in _avatar().get("weapons"):
		own = own or g.find_child("korvax_axe_large*", true, false) != null
	_check(own, "emptying the hand gives the body its own weapon back")
	# --- outfits ---
	roster.call("set_outfit", b_uid, 1)
	roster.call("equip", b_uid, "off_hand", "w_korvax_axe_large")
	roster.call("equip", b_uid, "feet", "g04_rift_treads")
	roster.call("rename_outfit", b_uid, 1, "Arena")
	roster.call("set_outfit", b_uid, 0)
	await _frames(2)
	var left_axe_0 := _hand_has("left", "korvax_axe_medium")
	roster.call("set_outfit", b_uid, 1)
	await _frames(2)
	_check(left_axe_0 and _hand_has("left", "korvax_axe_large"), "switching outfit re-equips at once")
	roster.call("load_roster")
	var c1: Dictionary = roster.call("get_character", b_uid)
	var o1: Dictionary = (c1["outfits"] as Array)[1]
	_check(int(c1["outfit"]) == 1 and str(o1["name"]) == "Arena" and str((o1["gear"] as Dictionary).get("feet", "")) == "g04_rift_treads"
		and str(((c1["outfits"] as Array)[0] as Dictionary)["gear"].get("chest", "")) == "g07_clamphide", "equipment and outfits persist after a reload")
	# --- aura colour ---
	var red := Color(1.0, 0.1, 0.1)
	roster.call("set_aura", b_uid, red)
	roster.call("load_roster")
	var col: Color = roster.call("aura_colour")
	_check(col.a > 0.0 and absf(col.r - 1.0) < 0.01 and absf(col.g - 0.1) < 0.01, "the aura colour is saved", str(col))
	var cmb := player.get_node("combat")
	await _frames(60)
	cmb.call("special")
	await _frames(4)
	var aura: Variant = _avatar().get("_aura")
	var tinted := false
	if aura is Node3D:
		for gi: Node in (aura as Node).find_children("*", "GeometryInstance3D", true, false):
			var m: Variant = (gi as GeometryInstance3D).material_override
			if m is BaseMaterial3D and not (m as BaseMaterial3D).vertex_color_use_as_albedo:
				var ac := (m as BaseMaterial3D).albedo_color
				tinted = tinted or (ac.r > 0.5 and ac.g < ac.r * 0.3)
	_check(tinted, "the R special's aura uses the saved colour")
	await _frames(200)
	# --- saves v2: made as A while B is active loads back as A ---
	roster.call("switch_to", a_uid)
	await _frames(3)
	_check(bool(saves.call("save_slot", "slot_1")), "save as A")
	var s1 := _read(DIR + "/saves/slot_1.json")
	_check(int((s1["meta"] as Dictionary)["version"]) >= 2 and str((s1["player"] as Dictionary).get("roster_uid", "")) == a_uid and str((s1["meta"] as Dictionary)["character_name"]) == str((roster.call("active") as Dictionary)["name"]),
		"a v2 save holds the roster uid and the character's name", str(s1["meta"]))
	roster.call("switch_to", b_uid)
	await _frames(3)
	var back_ok: bool = await _settle("slot_1")
	_check(back_ok and str(roster.get("active_uid")) == a_uid and str(ctl.get("current_id")) == str((roster.call("active") as Dictionary)["body"]), "a save made as A while B is active loads back as A")
	# --- a v1 save upgrades and loads ---
	var v1 := s1.duplicate(true)
	(v1["meta"] as Dictionary)["version"] = 1
	(v1["meta"] as Dictionary).erase("roster_uid")
	for k: String in ["roster_uid", "character_name", "character_playtime_s"]:
		(v1["player"] as Dictionary).erase(k)
	(v1["player"] as Dictionary)["character"] = "gorran"
	_write(DIR + "/saves/slot_5.json", v1)
	var up: Dictionary = saves.call("read_save", "slot_5")
	_check(not up.is_empty() and int(((up["data"] as Dictionary)["meta"] as Dictionary)["version"]) >= 2 and (((up["data"] as Dictionary)["player"] as Dictionary).has("roster_uid")), "a v1 save upgrades to v2")
	roster.call("delete", made)   # room for the entry the v1 save makes
	var n_before := int(roster.call("count"))
	var v1_ok: bool = await _settle("slot_5")
	_check(v1_ok and str((roster.call("active") as Dictionary)["body"]) == "gorran_card" and int(roster.call("count")) == n_before + 1 and str(ctl.get("current_id")) == "gorran_card",
		"loading a v1 save makes (or finds) the roster entry for its body and plays as it (an old body id wears its card body: merge v3.4)", "%d -> %d" % [n_before, int(roster.call("count"))])
	# --- record numbers against the save ---
	screen = roster.call("open_screen")
	await _frames(2)
	saves.call("save_slot", "slot_2")
	screen.call("set_tab", "record")
	var lines: Array = screen.call("record_lines")
	var s2 := _read(DIR + "/saves/slot_2.json")
	var rec_map: Dictionary = {}
	for l: Array in lines:
		rec_map[l[0]] = l[1]
	var Kit := load("res://scripts/ui/ui_kit.gd")
	var made_as := 0
	for id: String in saves.call("all_ids"):
		if str((saves.call("slot_info", id) as Dictionary).get("roster_uid", "")) == str(roster.get("active_uid")):
			made_as += 1
	var reg_ok := true
	for rv: Variant in (roster.call("active") as Dictionary)["regions"]:
		reg_ok = reg_ok and ((s2["discoveries"] as Dictionary)["regions_visited"] as Array).has(rv)
	_check(str(rec_map.get("Time played")) == Kit.call("playtime_text", float((s2["player"] as Dictionary)["character_playtime_s"]))
		and str(rec_map.get("Saved locations unlocked")) == str(((s2["discoveries"] as Dictionary).get("waypoints", []) as Array).size())
		and str(rec_map.get("Saves made as them")) == str(made_as) and reg_ok,
		"the Record numbers match the save data", str(rec_map))
	stack.call("resume")
	await _frames(2)
	# --- keys: Shift+C is the default (Oct 14 WoW keys), no conflict ---
	var kb := root.get_node("Keybinds")
	var rec_i: Dictionary = kb.call("record_from_event", InputMap.action_get_events("character_screen")[0])
	_check(int(rec_i.get("code", 0)) == KEY_C and bool(rec_i.get("s", false)) and (kb.call("find_conflict", "character_screen", 0, rec_i) as Array).is_empty(), "the action character_screen defaults to Shift+C with no conflict", str(rec_i))
	# --- the card station's chooser has the Character screen button ---
	var use := _card_station(hub, ctl)   # A1: the garage's card station is gone (see _card_station)
	if use:
		use.call("use")
	await _frames(3)
	var pk := root.get_node_or_null("character_picker")
	var btn := pk.find_child("open_character_screen", true, false) as Button if pk else null
	var had_btn := btn != null
	if btn:
		btn.emit_signal("pressed")
	await _frames(4)
	_check(had_btn and str(stack.call("top_name")) == "character" and root.get_node_or_null("character_picker") == null, "E at a card station use (mounted by the test): the body chooser's button opens the Character screen", "top %s" % stack.call("top_name"))
	if bool(stack.call("is_open")):
		stack.call("resume")
	await _frames(3)
	# --- the stage: pose, kept facing, sitting after 20 s, group view ---
	screen = roster.call("open_screen")
	await _frames(3)
	var view: Node = screen.get("view")
	var me := str(roster.get("active_uid"))
	view.emit_signal("facing_changed", 1.234)   # what a drag release sends
	roster.call("set_stage", me, "pose", "Idle_FoldArms")
	roster.call("load_roster")
	stack.call("resume")
	await _frames(2)
	screen = roster.call("open_screen")
	await _frames(3)
	view = screen.get("view")
	_check(absf(float(view.call("pivot_yaw")) - 1.234) < 0.01 and str(view.get("clip_now")) == "Idle_FoldArms", "the stage keeps the facing and the pose after a reload",
		"%.3f, %s" % [float(view.call("pivot_yaw")), view.get("clip_now")])
	roster.call("set_companion", me, "echo")
	roster.call("load_roster")
	await _frames(3)
	var comp: Variant = view.get("companion")
	_check(str((roster.call("active") as Dictionary).get("companion")) == "echo" and comp is Node3D and is_instance_valid(comp) and str((comp as Node).name) == "companion_echo",
		"the companion choice is saved and Echo stands beside the character (an orb until its model exists)")
	var ex := int(roster.call("explored_pct", me))
	var wpn := root.get_node("Waypoints")
	var tot := 0
	var fnd := 0
	for rg: String in wpn.get("places"):
		for w: Dictionary in (wpn.get("places") as Dictionary)[rg]:
			tot += 1
			fnd += 1 if bool(wpn.call("is_unlocked", str(w["id"]))) else 0
	var expect := roundi(50.0 * minf(float(((roster.call("active") as Dictionary)["regions"] as Array).size()) / float(AnimaTravelPoints.list_regions().size()), 1.0) + 50.0 * float(fnd) / maxf(tot, 1))
	_check(ex == expect and str(screen.find_child("row_" + me, true, false).find_child("explored", true, false).get("text")).contains("%"), "explored percent matches the formula and shows on the roster cards", "%d %% (%d of %d places)" % [ex, fnd, tot])
	var mk: Node = load("res://scripts/character/card_maker.gd").new()
	root.add_child(mk)
	var card_img := Image.create(360, 560, false, Image.FORMAT_RGBA8)
	card_img.fill(Color(0.9, 0.8, 0.6))
	var card_path := str(mk.call("save_card", roster, me, card_img))
	await _frames(2)
	var first_card := screen.find_child("row_" + me, true, false)
	var card_pic: TextureRect = null
	for n: Node in first_card.find_children("*", "TextureRect", true, false):
		card_pic = n as TextureRect
	_check(card_path != "" and FileAccess.file_exists(card_path) and str((roster.call("active") as Dictionary)["portrait"]) == card_path and card_pic != null and card_pic.texture is ImageTexture
		and (card_pic.texture as ImageTexture).get_width() == 360, "the card maker writes a PNG and the roster card uses it", card_path)
	mk.queue_free()
	DirAccess.remove_absolute(card_path)
	screen.call("set_tab", "look")
	var pm: Control = screen.call("open_photo_mode")
	await _frames(2)
	pm.call("set_filter", 3)
	pm.call("set_frame", 4)
	pm.call("set_blur", true)
	pm.call("set_frozen", true)
	var shot_path: String = await pm.call("capture")
	var shot_meta := _read(shot_path.get_basename() + ".json")
	_check(shot_path != "" and FileAccess.file_exists(shot_path) and bool(pm.get("ui_hidden_at_capture")) and (shot_meta.get("tags", []) as Array).has("source:photo-mode"),
		"photo mode saves a PNG with the UI hidden (headless: a stand-in picture)", shot_path.get_file())
	pm.call("leave")
	await _frames(2)
	_check(bool(screen.call("panels_visible")), "leaving photo mode brings the panels back")
	# backdrops: each mode works and the choice is saved per character
	var bd: Node = screen.get("backdrop")
	var modes_ok := true
	var detail := ""
	for m: String in ["home", "photo", "random", "world"]:
		screen.call("set_backdrop", m)
		await _frames(2)
		var shown := str(bd.get("mode"))
		var pic := screen.find_child("BackdropPic", true, false) as TextureRect
		var ok := str((roster.call("stage_of", str(screen.call("shown_uid"))) as Dictionary).get("backdrop")) == m
		if shown == "world":
			ok = ok and bd.get("cam") != null and (bd.get("cam") as Camera3D).is_current() and not pic.visible
		else:
			ok = ok and pic.visible and pic.texture != null
		ok = ok and (m == "random" or shown == m)
		modes_ok = modes_ok and ok
		detail += "%s->%s " % [m, shown]
	_check(modes_ok, "each backdrop mode shows and its choice is saved per character", detail)
	screen.call("set_tab", "roster")
	view.set("idle_t", 19.8)
	await _frames(20)
	var sat := bool(view.get("sitting")) and str(view.get("clip_now")) == "Sitting_Idle"
	view.call("poke")
	_check(sat and not bool(view.get("sitting")), "after 20 s with no input it sits; any input stands it up")
	var other := ""
	for c: Dictionary in roster.get("characters"):
		if str(c["uid"]) != me:
			other = str(c["uid"])
	view.set("idle_t", 15.0)
	screen.call("select", other)
	await _frames(2)
	_check(float(view.get("idle_t")) < 1.0, "switching characters starts the idle timer again")
	(screen.find_child("GroupButton", true, false) as CheckButton).button_pressed = true
	await _frames(3)
	var grp: Array = view.get("group")
	var pick_ok := grp.size() == int(roster.call("count"))
	if pick_ok:
		var k := grp.size() - 1
		var cam: Camera3D = view.get("_cam")
		var a3 := grp[k][1] as Node3D
		var sp := cam.unproject_position(a3.global_position + Vector3.UP * float(view.get("_h")) * 0.4)
		var sc: Vector2 = Vector2((view.get("_viewport") as SubViewport).size) / (view as Control).size.max(Vector2.ONE)
		view.call("_pick_in_group", sp / sc)
		await _frames(2)
		pick_ok = str(screen.get("selected")) == str(grp[k][0])
	_check(pick_ok, "group view stands everyone on the stage; a click selects that character", "%d on stage" % grp.size())
	(screen.find_child("GroupButton", true, false) as CheckButton).button_pressed = false
	stack.call("resume")
	await _frames(3)
	# --- the four new bodies ---
	for id: String in NEW_BODIES:
		ctl.call("switch_to", id, false)
		await _frames(5)
		var av := _avatar()
		var sk := av.get("skeleton") as Skeleton3D
		_check(not bool(av.get("using_standin")) and sk != null and sk.get_bone_count() == 65 and bool(av.call("has_clip", "Walk")), "%s loads (its own model, 65 bones)" % id)
		player.global_position = ctl.call("ground_at", Vector3(0.0, 0.0, 30.0))
		player.rotation.y = PI   # away from the garage, over the clearing
		player.velocity = Vector3.ZERO
		await _frames(10)
		var start := player.global_position
		player.set("controls_enabled", true)
		Input.action_press("move_forward")
		await _frames(50)
		Input.action_press("run")
		await _frames(70)
		Input.action_release("run")
		Input.action_release("move_forward")
		var seen: Dictionary = av.get("states_seen")
		var dist := player.global_position.distance_to(start)
		await _frames(30)
		cmb.call("light")
		await _frames(3)
		var acting := str(av.get("state")) == "action" and str(av.get("action_clip")).begins_with("Sword_Regular")
		_check(seen.has("walk") and (seen.has("jog") or seen.has("sprint")) and dist > 2.0 and acting, "%s walks, runs and attacks with the game's animations" % id,
			"%.1f m, states %s, action %s" % [dist, str(seen.keys()), av.get("action_clip")])
		await _frames(60)
		# the weapon's handle lies in the fist: within 6 cm of the hand bone (the giant's hand is 4x as big: scaled by height)
		var tol := 0.06 * float((av.get("record") as Dictionary).get("height_m", 2.05)) / 2.05
		await _frames(2)
		var own_gap := _grip_gap(av)
		roster.call("equip", str(roster.get("active_uid")), "main_hand", "w_gorran_maul")
		await _frames(3)
		var maul_gap := _grip_gap(_avatar())
		roster.call("equip", str(roster.get("active_uid")), "main_hand", "w_korvax_axe_large")
		await _frames(3)
		var axe_gap := _grip_gap(_avatar())
		roster.call("equip", str(roster.get("active_uid")), "main_hand", "")
		await _frames(3)
		_check(own_gap < tol and maul_gap < tol and axe_gap < tol, "%s: the weapon's handle lies within %.0f cm of the hand bone" % [id, tol * 100.0],
			"own %.1f, maul %.1f, axe %.1f cm" % [own_gap * 100.0, maul_gap * 100.0, axe_gap * 100.0])
	roster.call("switch_to", a_uid)
	await _frames(3)
	_finish()


## How far the right-hand weapon's handle line runs from the hand bone (m); 99 when there is no such weapon.
func _grip_gap(av: Node3D, side: String = "right") -> float:
	var sk := av.get("skeleton") as Skeleton3D
	for g: Node3D in av.get("weapons"):
		var att := g.get_parent() as BoneAttachment3D
		if att == null or str(att.get_meta(&"hand", "")) != side:
			continue
		var bi := sk.find_bone(att.bone_name)
		var bone := (sk.global_transform * sk.get_bone_global_pose(bi)).origin
		var axis := g.global_transform.basis.y.normalized()
		var d := g.global_position - bone
		return (d - axis * d.dot(axis)).length()
	return 99.0


func _hand_has(side: String, weapon: String) -> bool:
	for g: Node3D in _avatar().get("weapons"):
		var att := g.get_parent()
		if att and str(att.get_meta(&"hand", "")) == side and g.find_child(weapon + "*", true, false) != null:
			return true
	return false


## A simple combat target (the combat contract: group combat_target, take_hit, is_alive, hit_radius).
func _target(at: Vector3) -> Node3D:
	var t := Node3D.new()
	t.set_script(load("res://tests/charscreen_target.gd"))
	hub.add_child(t)
	t.global_position = at
	return t


func _finish() -> void:
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	print("CHARSCREEN failures: %d" % fails)
	print("CHARSCREEN RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)


## build-1-40 A1 (2026-10-19): the garage and its card station are gone. The station's use script (card_station.gd)
## still opens the body chooser, so the test mounts one on its own in the hub.
func _card_station(where: Node, controller: Node) -> Node3D:
	var u: Node3D = load("res://scripts/avatar/card_station.gd").new()
	u.name = "character_picker_use"
	u.set("controller", controller)
	where.add_child(u)
	return u
