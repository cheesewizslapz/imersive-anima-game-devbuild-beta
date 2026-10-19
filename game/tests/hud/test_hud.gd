extends Node
## The HUD first-slice test (hud-build, Oct 14, 2026). Run this scene (tests/hud/test_hud.tscn); it checks the
## content list, the Theme, both layouts, saving and loading a moved layout, Edit Mode, the cast flow, error
## messages, drag-and-drop, the chat cap, and the PROOF TEST (a brand-new spell written as a data file only shows
## on the bar, in the tooltip and on cooldown with no code change). Then it takes 1920x1080 screenshots of Layout
## B, Layout A, Edit Mode and the gallery (drawn off-screen, so the window size doesn't matter) into
## res://captures/hud/, writes res://tests/hud/hud_test_results.txt and quits (exit code 0 = all passed).
## It uses its own user folder (user://hud_test/run_<time>/), so a player's real layouts are never touched.

const Demo := preload("res://scenes/hud/hud_demo.gd")
const Gallery := preload("res://scenes/hud/ui_gallery.gd")
const HudRootScript := preload("res://scripts/hud/hud_root.gd")
const OUT := "res://tests/hud/hud_test_results.txt"
const SHOTS := "res://captures/hud"
var TEST_USER: String = "user://hud_test"   ## a new folder per run: user://hud_test/run_<time> (nothing is deleted)

var lines: Array[String] = []
var fails: int = 0
var passes: int = 0


func check(ok: bool, what: String, detail: String = "") -> bool:
	if ok:
		passes += 1
	else:
		fails += 1
	var line := "%s  %s%s" % ["PASS" if ok else "FAIL", what, ("  (" + detail + ")") if detail != "" else ""]
	lines.append(line)
	print("TEST ", line)
	return ok


func _ready() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	# own folders for everything the HUD writes
	TEST_USER = "user://hud_test/run_%d" % int(Time.get_unix_time_from_system())
	DirAccess.make_dir_recursive_absolute(TEST_USER + "/content/spells")
	HudService.auto_attach = false
	HudService.user_layout_dir = TEST_USER + "/layouts"
	HudService.settings_path = TEST_USER + "/settings.json"
	HudService.window_spots_path = TEST_USER + "/window_spots.json"
	UiContent.roots = ["res://data/hud", TEST_USER + "/content"]
	UiContent.reload()

	# 1. content
	check(UiContent.problems.is_empty(), "every HUD data file reads", ", ".join(UiContent.problems))
	check(UiContent.ids("spell", "hud").size() >= 8, "HUD spells listed", str(UiContent.ids("spell", "hud").size()))
	check(UiContent.ids("spell", "game").size() >= 5, "the game's own abilities read as spells", str(UiContent.ids("spell", "game").size()))
	check(UiContent.ids("item").size() >= 5 and UiContent.ids("aura").size() >= 6, "items and auras listed")
	check(UiContent.icon("spell", "ember_bolt") != null, "spell icons load")
	check(UiContent.fill_text(UiContent.get_def("spell", "frost_lance")).contains("28-34"), "tooltip templates fill from values")

	# 2. the Theme
	var th: Theme = HudService.theme
	check(th != null and th.has_color("health", "HudColors") and th.get_type_variation_base("HudPanel") == &"PanelContainer", "the HUD Theme is built from the tokens")
	check(th.get_color("health_now", "HudColors").is_equal_approx(Color.from_string(str(HudService.tokens["colors"]["health"]), Color.BLACK)), "health bars use the tokens' health colour by default")
	HudService.set_health_style("palette")
	check(HudService.theme.get_color("health_now", "HudColors").is_equal_approx(Color.from_string(str(HudService.tokens["colors"]["health_alt"]), Color.BLACK)), "one setting swaps the health colour (palette)")
	HudService.set_health_style("green")

	# 3. layouts
	var la := HudService.load_layout("a")
	var lb := HudService.load_layout("b")
	var ma: Dictionary = la.get("modules", {})
	var mb: Dictionary = lb.get("modules", {})
	check(mb.size() == 11, "Layout B has its 11 modules", str(mb.size()))
	var shared := true
	for id: String in mb.keys():
		if not ma.has(id) or str((ma[id] as Dictionary)["type"]) != str((mb[id] as Dictionary)["type"]):
			shared = false
	check(shared, "Layout A has every Layout B part (same parts, same widgets)")
	check(ma.size() >= 22, "Layout A adds its extras", str(ma.size()))

	# 4. a real HUD (Layout B) in an off-screen 1920x1080 view
	var vp := _viewport()
	add_child(vp)
	UiState.load_demo()
	var layer := HudService.make_hud("b")
	vp.add_child(layer)
	await _frames(3)
	var root: Control = layer.get_node("HudRoot")
	check((root.get("modules") as Dictionary).size() == 11, "Layout B builds every module")
	var inside := true
	var outside: Array[String] = []
	for id: String in (root.get("modules") as Dictionary).keys():
		var m: Control = root.call("module", id)
		var r := Rect2(m.position, m.size * float(m.get("module_scale")))
		if bool(m.get("shown")) and not bool(m.get("fixed")) and not Rect2(Vector2(-1, -1), Vector2(1922, 1082)).encloses(r):
			inside = false
			outside.append("%s %s" % [id, str(r)])
	check(inside, "every Layout B module sits inside 1920x1080", ", ".join(outside))
	var pf: Control = root.call("module", "player_frame")
	var mm: Control = root.call("module", "minimap")
	var ab: Control = root.call("module", "action_bar_1")
	check(pf.position.x < 100 and pf.position.y < 100, "player frame top-left", str(pf.position))
	check(mm.position.x > 1500 and mm.position.y < 100, "minimap top-right", str(mm.position))
	check(absf(ab.position.x + ab.size.x * 0.5 - 960.0) < 2.0 and ab.position.y > 900, "action bar bottom-centre", str(ab.position))
	var xpm: Control = root.call("module", "xp_bar")
	check(xpm.size.x > 1800, "XP bar runs the full width", str(xpm.size))

	# 5. THE PROOF TEST: a new spell as a data file only
	var spark := {"id": "test_spark", "name": "Test Spark", "icon": "res://assets/ui/icons/abilities/wind_arrow.png", "cast_time": 0.0,
		"cooldown": 5.0, "gcd": true, "cost": {"resource": "mana", "amount": 5}, "range": 0, "tooltip": "A spark made only of data: {damage} damage.", "values": {"damage": "7"}}
	var f := FileAccess.open(TEST_USER + "/content/spells/test_spark.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(spark))
	f.close()
	UiContent.reload()
	check(UiContent.has_def("spell", "test_spark"), "PROOF: the new data file is picked up by the content list")
	var bar: Control = root.call("widget", "action_bar_1")
	check(UiActions.request_bind("main", 11, {"type": "spell", "id": "test_spark"}) == "ok", "PROOF: it binds to the bar (slot 12)")
	var btn: Control = bar.call("button", 11)
	check(str((btn.call("payload") as Dictionary).get("id", "")) == "test_spark", "PROOF: the bar button shows it")
	var tip: PanelContainer = root.get("tooltip")
	root.call("show_tooltip", "spell", "test_spark", btn.get_global_rect(), btn)
	await _frames(1)
	var tip_title := str((tip.get("_title") as Label).text)
	var tip_body := str((tip.get("_body") as RichTextLabel).get_parsed_text())
	check(tip.visible and tip_title == "Test Spark" and tip_body.contains("7 damage") and tip_body.contains("5 s cooldown"), "PROOF: the tooltip shows its name, text and cooldown", tip_title + " | " + tip_body.replace("\n", " / "))
	root.call("hide_tooltip")
	check(UiActions.request_slot("main", 11) == "ok", "PROOF: clicking it casts")
	check(absf(UiState.cooldown_left("test_spark") - 5.0) < 0.2, "PROOF: its 5 s cooldown starts", str(UiState.cooldown_left("test_spark")))
	check(float((btn.call("cooldown_state") as Vector2).y) > 0.9, "PROOF: its button shows the cooldown sweep")
	var other: Control = bar.call("button", 0)
	check(float(other.call("gcd_frac")) > 0.5, "PROOF: the global cooldown shows on the other buttons")
	check(UiActions.request_slot("main", 11) in ["cooldown", "gcd"], "PROOF: it can't be cast again while cooling down")
	UiState.advance_clock(6.0)
	check(UiState.cooldown_left("test_spark") == 0.0 and UiState.gcd_left() == 0.0, "PROOF: the cooldown ends")
	var hud_files_mention := _grep_scripts("test_spark")
	check(hud_files_mention.is_empty(), "PROOF: no script mentions the new spell", ", ".join(hud_files_mention))
	var fl_mention := _grep_scripts("frost_lance")
	check(fl_mention.is_empty(), "frost_lance (a shipped data file) is named by no HUD code either", ", ".join(fl_mention))

	# 6. casting, errors, numbers, chat
	UiState.start_cooldown("ember_bolt", 0.0)
	var thp := float(UiState.unit("target").get("hp", 0.0))
	check(UiActions.request_cast("ember_bolt") == "ok" and not UiState.cast_of("player").is_empty(), "a cast-time spell starts a cast")
	await _frames(2)
	var cb: Control = root.call("widget", "cast_bar")
	check(cb.visible, "the cast bar shows while casting")
	check(UiActions.request_cast("quick_strike") == "busy", "can't cast while casting")
	UiState.advance_clock(2.0)
	UiActions.update()
	check(UiState.cast_of("player").is_empty() and float(UiState.unit("target").get("hp", 0.0)) < thp, "the cast lands and hits the target")
	check(str((UiState.chat.back() as Dictionary).get("channel", "")) == "combat", "the hit is written in the combat chat")
	UiState.advance_clock(2.0)
	check(UiActions.request_cast("no_such_spell") == "unknown", "an unknown spell is refused")
	var err: Label = root.call("widget", "error_text")
	check(err.text == "Unknown ability", "the error line shows why", err.text)
	UiState.set_power("player", 0.0, 340.0)
	check(UiActions.request_cast("frost_lance") == "no_resource", "not enough mana is refused")
	check(str((bar.call("button", 7) as Control).call("usable_state")) == "" and str((bar.call("button", 2) as Control).call("usable_state")) == "no_resource", "the bar tints spells you can't pay for")
	UiState.set_power("player", 340.0, 340.0)
	UiActions.request_use_item("red_potion")
	check(int(UiState.item_counts.get("red_potion", 0)) == 6 and UiState.cooldown_left("red_potion") > 0.0, "using a potion: count down by one, item cooldown")

	# 7. drag and drop (the payload is a small dictionary)
	var b1: Control = bar.call("button", 1)
	var b2: Control = bar.call("button", 2)
	var dd: Variant = b1.call("_get_drag_data", Vector2.ZERO)
	check(dd is Dictionary and (dd as Dictionary).get("from_bar", "") == "main" and str((dd as Dictionary)["id"]) == "ember_bolt", "dragging a button carries {type, id, from_bar, from_slot}")
	check(bool(b2.call("_can_drop_data", Vector2.ZERO, dd)), "a button accepts a spell drop")
	b2.call("_drop_data", Vector2.ZERO, dd)
	check(str(UiState.slot("main", 2).get("id", "")) == "ember_bolt" and str(UiState.slot("main", 1).get("id", "")) == "frost_lance", "dropping swaps the two slots")
	UiActions.request_move("main", 1, "main", 2)

	# 8. chat cap
	for i: int in 600:
		UiState.add_chat("say", "line %d" % i)
	check(UiState.chat.size() == 500, "chat keeps the last 500 lines", str(UiState.chat.size()))

	# 9. Edit Mode: move, save, reload, reset
	HudService.set_preset("b", false)
	HudService.set_edit_mode(true)
	await _frames(2)
	pf = root.call("module", "player_frame")
	var frame: Control = pf.get("_frame")
	check(frame.mouse_filter == Control.MOUSE_FILTER_STOP and root.get_node_or_null("EditOverlay") != null, "Edit Mode outlines modules and shows its panel")
	pf.position += Vector2(200, 80)
	pf.set("anchor", pf.call("_nearest_anchor"))
	pf.set("offset", (pf.call("_offset_from_position") as Vector2).round())
	pf.emit_signal("changed", "player_frame")
	var saved := HudService.load_layout("b")
	var off: Array = ((saved["modules"] as Dictionary)["player_frame"] as Dictionary)["offset"]
	check(absf(float(off[0]) - 224.0) < 1.0 and absf(float(off[1]) - 104.0) < 1.0, "a moved module saves to user://layouts (JSON)", str(off))
	HudService.set_edit_mode(false)
	var layer2 := HudService.make_hud("b")
	vp.add_child(layer2)
	await _frames(2)
	var pf2: Control = layer2.get_node("HudRoot").call("module", "player_frame")
	check(pf2.position.distance_to(Vector2(224, 104)) < 1.5, "a rebuilt HUD comes back where it was moved", str(pf2.position))
	layer2.queue_free()
	# a broken saved file must not break the HUD
	var bad := FileAccess.open(HudService.user_layout_path("a"), FileAccess.WRITE)
	bad.store_string("{\"modules\": {\"player_frame\": {\"anchor\": \"nowhere\", \"offset\": \"x\", \"scale\": 99}, \"made_up\": {\"anchor\": \"top_left\"}}}")
	bad.close()
	var la2 := HudService.load_layout("a")
	var pfa: Dictionary = (la2["modules"] as Dictionary)["player_frame"]
	check(str(pfa["anchor"]) == "top_left" and not (la2["modules"] as Dictionary).has("made_up") and float(pfa["scale"]) <= 2.0, "a broken or unknown saved layout entry is ignored (and a silly size is capped at 200%)")
	HudService.reset_layout("a")
	HudService.reset_layout("b")
	var lbr := HudService.load_layout("b")
	var offr: Array = ((lbr["modules"] as Dictionary)["player_frame"] as Dictionary)["offset"]
	check(absf(float(offr[0]) - 24.0) < 0.5 and FileAccess.file_exists(HudService.user_layout_path("b") + ".before_reset"), "reset goes back to the default (the old file is kept aside)", str(offr))

	# 10. the preset switch rebuilds the same HUD as Layout A
	HudService.set_preset("a", false)
	await _frames(2)
	check((root.get("modules") as Dictionary).size() == ma.size() and str(root.get("preset")) == "a", "switching to Layout A rebuilds with A's modules", str((root.get("modules") as Dictionary).size()))
	var nps: Control = root.call("widget", "nameplates")
	await _frames(2)
	check(bool(nps.call("plate_visible", "target")), "the enemy nameplate shows over its screen spot (Layout A)")
	UiState.push_combat(42.0, "crit", "target")
	var ct: Control = root.call("widget", "combat_text")
	check(int(ct.call("active_count")) >= 1, "floating combat text uses its pool")
	layer.queue_free()
	vp.queue_free()
	await _frames(2)

	# 11. screenshots at 1920x1080
	DirAccess.make_dir_recursive_absolute(SHOTS)
	for p: String in ["b", "a"]:
		check(await _shot_demo(p, false, "%s/layout_%s_1920x1080.png" % [SHOTS, p]), "screenshot Layout %s" % p.to_upper())
	check(await _shot_demo("b", true, SHOTS + "/edit_mode_b_1920x1080.png"), "screenshot Edit Mode (Layout B)")
	check(await _shot_gallery(SHOTS + "/gallery_1920x1080.png"), "screenshot the gallery")
	check(await _shot_demo("b", false, SHOTS + "/layout_b_hurt_1920x1080.png", true), "screenshot Layout B hurt (void pull and cracks)")
	var gm: ShaderMaterial = HudService.glass_material()
	check(float(gm.get_shader_parameter("crack")) > 0.5 and float(gm.get_shader_parameter("pull")) > 0.3, "low health cracks the glass and pulls the void", "crack %.2f pull %.2f" % [float(gm.get_shader_parameter("crack")), float(gm.get_shader_parameter("pull"))])

	lines.append("")
	lines.append("RESULT %s  %d passed, %d failed, %.1f s" % ["PASS" if fails == 0 else "FAIL", passes, fails, float(Time.get_ticks_msec() - t0) / 1000.0])
	print("TEST ", lines.back())
	var out := FileAccess.open(OUT, FileAccess.WRITE)
	out.store_string("HUD first slice test, %s\n\n%s\n" % [Time.get_datetime_string_from_system(), "\n".join(lines)])
	out.close()
	get_tree().quit(0 if fails == 0 else 1)


func _viewport() -> SubViewport:
	var vp := SubViewport.new()
	vp.size = Vector2i(1920, 1080)
	vp.transparent_bg = false
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.gui_disable_input = true
	return vp


func _save(vp: SubViewport, path: String) -> bool:
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	if img == null or img.get_width() != 1920:
		return false
	return img.save_png(path) == OK


func _shot_demo(p: String, edit: bool, path: String, hurt: bool = false) -> bool:
	HudService.set_edit_mode(false)
	HudService.set_preset(p, false)
	UiState.load_demo()
	UiState.start_cast("player", "ember_bolt", 1.8, 0.9)
	UiState.start_cooldown("cyclone_spin", 8.0)
	UiState.start_cooldown("mend", 4.0)
	var vp := _viewport()
	add_child(vp)
	vp.add_child(Demo.backdrop())
	var layer := HudService.make_hud(p)
	vp.add_child(layer)
	await _frames(4)
	var root: Control = layer.get_node("HudRoot")
	if p == "b":
		var bar: Control = root.call("widget", "action_bar_1")
		var btn: Control = bar.call("button", 2)
		root.call("show_tooltip", "spell", "frost_lance", btn.get_global_rect(), btn)
	else:
		var la: Control = root.call("widget", "loot_alert")
		la.call("show_loot", {"item": "cosmic_chest", "count": 1})
		UiState.push_combat(46.0, "damage", "target")
		UiState.push_combat(31.0, "crit", "target")
		var bag: Control = root.call("widget", "action_bar_2")
		var b0: Control = bag.call("button", 0)
		root.call("show_tooltip", "item", "moon_charm", b0.get_global_rect(), b0)
	if edit:
		HudService.set_edit_mode(true)
	if hurt:
		# the void's pull and cracks: a big hit that leaves the player low (HudService turns it into pull and crack)
		UiState.set_health("player", 400.0, 520.0)
		await _frames(2)
		UiState.set_health("player", 70.0, 520.0)
		await _frames(8)
	await _frames(3)
	var ok: bool = await _save(vp, path)
	HudService.set_edit_mode(false)
	vp.queue_free()
	await _frames(1)
	return ok


func _shot_gallery(path: String) -> bool:
	var vp := _viewport()
	add_child(vp)
	var g: Control = Gallery.new()
	g.size = Vector2(1920, 1080)
	vp.add_child(g)
	await _frames(5)
	var ok: bool = await _save(vp, path)
	vp.queue_free()
	return ok


## Which HUD UI code files name an id (the proof test: none may). The demo, gallery and tests are left out:
## they are fake game content, not UI code.
func _grep_scripts(word: String) -> Array[String]:
	var hits: Array[String] = []
	for dir: String in ["res://scripts/hud", "res://scripts/hud/widgets", "res://themes"]:
		var d := DirAccess.open(dir)
		if d == null:
			continue
		for fn: String in d.get_files():
			if fn.get_extension() in ["gd", "tscn"]:
				var p := dir + "/" + fn
				if FileAccess.get_file_as_string(p).contains(word):
					hits.append(p)
	return hits
