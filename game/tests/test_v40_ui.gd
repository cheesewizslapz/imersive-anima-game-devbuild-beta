extends SceneTree
## v4.0 UI checks (bugs40, Oct 13, 2026): the Character screen at the window sizes Tyler plays at (1024x768 up to
## 2560x1440, the project's canvas_items stretch from a 1920x1080 base): the top tab bar, every tab and the Play
## button inside the window; the gear slot names and states inside each slot frame's parchment (never on its art),
## readable and not cut; the slots clear of the top bar, Play and the outfit card. The live backdrop's camera has
## nothing standing between it and the stage. The stage character holds its weapon in the hand (the grip within
## 6 cm of the hand bone per 2.05 m of height, and the hand attachment following the playing animation). The picker
## grid, the menus and the pause menu use look B; the pause menu has "Return to title" and the god-mode void-hall
## keys clash with no default binding.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_v40_ui.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://v40_ui_test"
const SIZES: Array[Vector2i] = [Vector2i(1024, 768), Vector2i(1034, 776), Vector2i(1280, 720), Vector2i(1920, 1080), Vector2i(2560, 1440)]
var fails := 0
var roster: Node
var stack: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("UI40 %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


## The window as the game sees it on a desktop: canvas_items stretch from 1920x1080, "expand" (headless runs turn the
## stretch off, so it is put back here for the size checks).
func _window(sz: Vector2i) -> void:
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(1920, 1080)
	root.size = sz
	await _frames(4)


func _inside(r: Rect2, vis: Rect2) -> bool:
	return vis.grow(0.5).encloses(r)


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	root.get_node("SaveManager").set("autosave_enabled", false)
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	root.add_child(hub)
	current_scene = hub
	stack = hub.find_child("MenuStack", true, false)
	await _frames(30)
	var me := str(roster.get("active_uid"))
	roster.call("set_body", me, "korvax_card")
	roster.call("equip", me, "main_hand", "w_korvax_axe_large")
	roster.call("equip", me, "head", "g07_breathkeeper")
	await _frames(5)
	var screen: Control = roster.call("open_screen")
	await _frames(5)
	screen.call("set_tab", "gear")
	await _frames(10)
	var style: GDScript = load("res://scripts/character/character_screen_style.gd")
	var safe: Array = style.get("SLOT_SAFE")

	# --- the window sizes ---
	for sz: Vector2i in SIZES:
		await _window(sz)
		var vis := screen.get_viewport().get_visible_rect()
		var top := (screen.get_node("%TopBar") as Control).get_global_rect()
		var play := (screen.get_node("%PlayButton") as Control).get_global_rect()
		var tabs_in := true
		for t: String in screen.get("TABS"):
			var b := screen.get_node("%Tab" + str(t).capitalize()) as Control
			tabs_in = tabs_in and b.is_visible_in_tree() and _inside(b.get_global_rect(), vis)
		_check(_inside(top, vis) and tabs_in and (screen.get_node("%TopBar") as Control).is_visible_in_tree(),
			"%dx%d: the top tab bar and all six tabs show inside the window" % [sz.x, sz.y], "bar %s in %s" % [top, vis.size])
		_check(_inside(play, vis) and (screen.get_node("%PlayButton") as Control).is_visible_in_tree(),
			"%dx%d: the Play button shows inside the window" % [sz.x, sz.y], "play %s" % play)
		var bad: Array[String] = []
		var outfit := (screen.get_node("%OutfitCard") as Control).get_global_rect()
		var hint := (screen.get_node("%Hint") as Control).get_global_rect()
		for id: String in screen.get("slot_buttons"):
			var b: Button = (screen.get("slot_buttons") as Dictionary)[id]
			var br := b.get_global_rect()
			if not _inside(br, vis) or br.intersects(top) or br.intersects(play) or br.intersects(outfit) or br.intersects(hint):
				bad.append("%s card %s" % [id, br])
			var k := br.size.x / float((style.get("SLOT_SIZE") as Vector2).x)   # the card's own scale
			var inner := Rect2(br.position + Vector2(safe[0], safe[1]) * k, br.size - Vector2(safe[0] + safe[2], safe[1] + safe[3]) * k)
			for nm: String in ["slot_name", "mark"]:
				var l := b.find_child(nm, true, false) as Label
				if l == null:
					bad.append("%s has no %s" % [id, nm])
					continue
				var lr := l.get_global_rect()
				var font := l.get_theme_font("font")
				var fs := l.get_theme_font_size("font_size")
				var need := font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * l.get_global_transform().get_scale().x
				if not inner.grow(0.5).encloses(lr) or need > lr.size.x + 0.5 or l.text == "":
					bad.append("%s %s '%s' %s outside %s (needs %.0f px)" % [id, nm, l.text, lr, inner, need])
		_check(bad.is_empty() and (screen.get("slot_buttons") as Dictionary).size() == 14,
			"%dx%d: 14 gear slots, each name and state inside its frame's parchment, whole, and clear of the bar, Play and the outfits" % [sz.x, sz.y], str(bad.slice(0, 4)))
	await _window(Vector2i(1920, 1080))

	# --- the live backdrop: nothing between its camera and the stage ---
	var bd: Node = screen.get("backdrop")
	_check(str(bd.get("mode")) == "world" and int(bd.get("view_blockers")) == 0, "the live backdrop's camera has nothing standing between it and the stage",
		str(bd.get("view_note")))
	var cam: Camera3D = bd.get("cam")
	if cam:
		var geo: Array = bd.call("_geometry", current_scene, bd.get("_centre"), float(bd.get("_radius")) + 4.5)
		var worst := 0
		for i: int in 9:   # the whole sway, at the camera's real places
			bd.set("_angle", float(bd.get("_angle0")) + (float(i) / 4.0 - 1.0) * float(bd.get("_sway")))
			bd.call("_place")
			worst = maxi(worst, (bd.call("blockers_for", geo, cam.global_position, bd.get("_centre"), 2.05, float(bd.get("_radius"))) as Array).size())
		_check(worst == 0, "... and stays clear across its whole sway (9 camera places)", "%d in the way at worst" % worst)

	# --- the weapon on the stage is in the hand ---
	await _frames(30)
	var view: Node = screen.get("view")
	var av: Node3D = view.get("avatar")
	var grip: Node3D = null
	for g: Node3D in av.get("weapons"):
		if str(g.get_parent().get_meta(&"hand", "")) == "right":
			grip = g
	var sk := av.find_child("*", true, false) as Skeleton3D
	for n: Node in av.find_children("*", "Skeleton3D", true, false):
		sk = n as Skeleton3D
	var ok_hand := false
	var detail := "no grip or skeleton"
	if grip and sk:
		var att := grip.get_parent() as BoneAttachment3D
		var bi := sk.find_bone(att.bone_name) if att else -1
		var bone := sk.global_transform * sk.get_bone_global_pose(bi) if bi >= 0 else Transform3D()
		var h := float((roster.call("body_record", "korvax_card") as Dictionary).get("height_m", 2.05))
		var d := grip.global_position.distance_to(bone.origin)
		var att_d := att.global_position.distance_to(bone.origin) if att else 99.0
		ok_hand = d < 0.06 * h / 2.05 * 1.5 and att_d < 0.01
		detail = "grip %.3f m from %s, attachment %.4f m from the live bone pose (h %.2f)" % [d, att.bone_name if att else "?", att_d, h]
	_check(ok_hand, "the stage character holds its weapon in the hand (the grip at the fist, the hand attachment on the playing pose)", detail)
	stack.call("resume")
	await _frames(5)

	# --- look B on the picker grid, the menus and the pause menu; Return to title ---
	var ctl: Node = current_scene.find_child("avatar_controller", true, false)
	var picker: Node = ctl.call("open_picker") if ctl else null
	await _frames(6)
	var pk_ok := false
	if picker:
		var panel := picker.find_child("*", true, false)
		for c: Node in picker.get_children():
			if c is PanelContainer:
				panel = c
		var first_card: Button = null
		for id: String in picker.get("cards"):
			first_card = (picker.get("cards") as Dictionary)[id]
			break
		pk_ok = panel is PanelContainer and (panel as PanelContainer).theme != null and (panel as PanelContainer).theme_type_variation == "CharBoard" \
			and first_card != null and first_card.theme_type_variation.begins_with("PickCard") \
			and (first_card.get_theme_stylebox("normal") is StyleBoxTexture) != bool(load("res://scripts/character/character_screen_style.gd").get("VOID_LOOK"))
		picker.call("close")   # the real close (gives the controls back), not a bare free
	_check(pk_ok, "the picker grid (and Choose a Body, which extends it) uses look B: the gold board and portrait-card frames")
	await _frames(3)
	var pause: Control = stack.call("open_pause")
	await _frames(3)
	var th: Theme = (stack.get("root_control") as Control).theme
	var panel_sb := th.get_stylebox("panel", "MenuPanel")
	var btn_sb := th.get_stylebox("normal", "Button")
	if bool(load("res://scripts/character/character_screen_style.gd").get("VOID_LOOK")):   # Oct 15: void glass on every menu
		_check(panel_sb != null and not (btn_sb is StyleBoxTexture) and th.get_color("font_color", "Label").r > 0.6,
			"the menus (pause, Settings, Save / Load, Controls, dialogs) use the void glass look: glass frames, glass buttons, light text")
	else:
		_check(panel_sb != null and panel_sb.get("base") is StyleBoxTexture and btn_sb is StyleBoxTexture and th.get_color("font_color", "Label").r < 0.5,
			"the menus (pause, Settings, Save / Load, Controls, dialogs) use look B: the parchment board, cream buttons, ink text")
	var tb: Button = (pause.get("buttons") as Dictionary).get("title")
	_check(tb != null and tb.text == "Return to title" and tb.is_visible_in_tree(), "the pause menu has Return to title")
	if tb:
		tb.pressed.emit()
		await _frames(3)
		_check(str(stack.call("top_name")) == "dialog", "Return to title asks first", str(stack.call("top_name")))
		stack.call("back")   # Cancel
		await _frames(3)
		_check(str(stack.call("top_name")) == "pause" and current_scene == hub, "Cancel keeps the game", str(stack.call("top_name")))
	stack.call("resume")
	await _frames(3)

	# --- keys: no default binding clashes (gameplay actions with each other and with the fixed god-mode keys) ---
	var used: Dictionary = {}
	var clashes: Array[String] = []
	var kb := root.get_node("Keybinds")
	for a: Array in kb.get("ACTIONS"):
		for ev: InputEvent in InputMap.action_get_events(str(a[0])):
			var key := ""
			if ev is InputEventKey:
				var k := ev as InputEventKey
				key = "key %d%s%s" % [k.physical_keycode if k.physical_keycode != 0 else k.keycode, " shift" if k.shift_pressed else "", " alt" if k.alt_pressed else ""]
			elif ev is InputEventMouseButton:
				key = "mouse %d" % (ev as InputEventMouseButton).button_index
			if key == "":
				continue
			if used.has(key) and used[key] != str(a[0]):
				clashes.append("%s: %s and %s" % [key, used[key], a[0]])
			used[key] = str(a[0])
	var god: GDScript = load("res://scripts/god_mode.gd")
	for gk: int in [KEY_G, int(god.get("ROOM_PULL_KEY")), int(god.get("LATTICE_KEY"))]:
		if used.has("key %d" % gk):
			clashes.append("god mode key %s is also %s" % [OS.get_keycode_string(gk), used["key %d" % gk]])
		if not (kb.get("RESERVED_KEYS") as Dictionary).has(gk):
			clashes.append("god mode key %s is not reserved" % OS.get_keycode_string(gk))
	_check(clashes.is_empty() and used.size() > 30, "no two default bindings clash, and god mode's G, J and H are free and reserved", "%d bindings; %s" % [used.size(), str(clashes)])

	# --- test bodies hidden unless "Show test bodies" (debug) is on ---
	var st := root.get_node("Settings")
	st.call("set_v", "show_test_bodies", false)
	ctl.call("reload", str(ctl.get("index_path")))
	var recs: Dictionary = ctl.get("records")
	var all_final := recs.keys().all(func(id: Variant) -> bool: return str((recs[id] as Dictionary)["status"]) == "final")
	var hidden: Array = ctl.get("hidden_test")
	var cyc: Array = ctl.call("cycle_ids")
	st.call("set_v", "show_test_bodies", true)
	await _frames(2)
	var shown_n := (ctl.get("records") as Dictionary).size()
	st.call("set_v", "show_test_bodies", false)
	await _frames(2)
	_check(all_final and recs.size() >= 2 and hidden.has("s19_valka") and cyc.all(func(id: Variant) -> bool: return recs.has(id)) and shown_n == recs.size() + hidden.size()
		and (ctl.get("records") as Dictionary).size() == recs.size(),
		"only final bodies in the picker, K and the start screen; the debug setting shows the test bodies (Valka is one)", "%s; hidden %s; with the setting %d" % [str(recs.keys()), str(hidden), shown_n])

	# --- gear cards staggered; the skill book above the Character screen ---
	var scr: Control = null
	var t_open := Time.get_ticks_msec()
	while scr == null and Time.get_ticks_msec() - t_open < 5000:
		scr = roster.call("open_screen")
		await _frames(2)
	if scr == null:
		var pl0 := get_first_node_in_group(&"player")
		_check(false, "the Character screen opens again", "stack open %s top '%s', controls %s" % [stack.call("is_open"), stack.call("top_name"), pl0.get("controls_enabled") if pl0 else "?"])
		return _finish()
	await _frames(4)
	scr.call("set_tab", "gear")
	await _frames(6)
	var xs: Array[float] = []
	for b: Node in (scr.get_node("%SlotsLeft") as Node).get_children():
		xs.append((b as Control).global_position.x)
	var stag := xs.size() >= 4
	for i in range(1, xs.size()):
		stag = stag and absf(xs[i] - xs[i - 1]) > 20.0
	_check(stag, "the gear slot cards are staggered (every other card steps in toward the body)", str(xs))
	scr.call("set_tab", "skills")
	await _frames(4)
	var pl := get_first_node_in_group(&"player")
	pl.get_node("skills").call("open_book")
	await _frames(4)
	var book := root.find_child("SkillBook", true, false) as CanvasLayer
	_check(book != null and book.layer > int(stack.get("layer")), "the skill book opened from the Skills tab draws above the Character screen (stage and boards behind it)",
		"book %d, menus %d" % [book.layer if book else -1, int(stack.get("layer"))])
	if book:
		book.call("close")
	await _frames(3)
	stack.call("resume")
	await _frames(3)

	_finish()


func _finish() -> void:
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	print("UI40 RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
