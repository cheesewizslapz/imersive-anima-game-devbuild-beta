extends SceneTree
## Picker test (picker_grid, Oct 11, 2026): 40 fake character records load, the card station grid shows them,
## the filter line, keyboard moves and Enter, picking by id swaps the character, a missing model falls back to
## the stand-in (and the card says so), a missing record gets defaults, the 3D turntable builds, K cycles only
## the playable group (all with the F2 toggle), and the importer writes a default record for a new GLB.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_picker.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const FAKE := "user://picker_fake"
const IMP := "user://picker_import"
var fails := 0
var hub: Node3D
var player: CharacterBody3D
var ctl: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("PICKER %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _key(k: Key) -> void:
	for down: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = k
		ev.physical_keycode = k
		ev.pressed = down
		root.push_input(ev)
		await process_frame


func _frames(n: int) -> void:
	for _i in n * maxi(roundi(Engine.physics_ticks_per_second / 60.0), 1):
		await physics_frame


func _write(path: String, data: Variant) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, " "))
	f.close()


func _read(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


## 2 playable (copies of the real records) + 38 assets: f01 uses Korvax's real model, f38 has no record file at
## all, the rest point at model files that do not exist (stand-ins); cards and statuses vary.
func _make_fake() -> String:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(FAKE))
	var assets: Array[String] = []
	for id: String in ["korvax_card", "gorran_card"]:
		_write("%s/%s.json" % [FAKE, id], _read("res://data/characters/%s.json" % id))
	for i: int in range(1, 39):
		var id := "f%02d" % i
		assets.append(id)
		if i == 38:
			continue
		var rec := {"id": id, "status": "final" if i % 5 == 0 else "test", "height_m": 1.4 + 0.1 * (i % 12), "tags": ["fake"],
			"card": "res://assets/characters/cards/card_20_korvax_sunfang.png" if i % 2 == 0 else "",
			"model": "res://assets/characters/korvax/korvax.glb" if i == 1 else "res://assets/characters/fake/%s.glb" % id}
		if i == 3:
			rec = {"id": id}   # a bare record: every other field defaults
		_write("%s/%s.json" % [FAKE, id], rec)
	var idx_path := FAKE + "/index.json"
	_write(idx_path, {"default": "korvax_card", "groups": {"playable": ["korvax_card", "gorran_card"], "assets": assets}})
	return idx_path


func _run() -> void:
	await process_frame
	root.get_node("Settings").call("set_v", "show_test_bodies", true)   # v4.0 (bugs40): these checks use the test bodies
	hub = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	await _frames(90)
	player = hub.get_node("Player")
	ctl = player.get_node_or_null("avatar_controller")
	_check(ctl != null and str(ctl.get("playable")) == str(["korvax_card", "gorran_card"]), "real index: korvax and gorran are playable", str(ctl.get("ids")) if ctl else "")
	if ctl == null:
		_finish()
		return
	var settings: Node = root.get_node("Settings")
	var keep_all: Variant = settings.call("get_v", "k_cycles_all")
	settings.call("set_v", "k_cycles_all", false)
	# --- 40 fake records ---
	ctl.call("reload", _make_fake())
	var ids: Array = ctl.get("ids")
	var recs: Dictionary = ctl.get("records")
	_check(ids.size() == 40 and (ctl.get("playable") as Array).size() == 2, "40 fake records load (2 playable, 38 assets)", "%d ids" % ids.size())
	var bare: Dictionary = recs.get("f03", {})
	var none: Dictionary = recs.get("f38", {})
	_check(str(bare.get("status")) == "test" and float(bare.get("height_m")) > 0.0 and bare.has("capsule") and bare.has("standin") and str(none.get("model")) == "res://assets/characters/f38/f38.glb",
		"bare and missing records get safe defaults", "%s / %s" % [bare.get("status"), none.get("model")])
	_check(bool(ctl.call("has_model", "f01")) and not bool(ctl.call("has_model", "f02")), "has_model sees the real model and the missing one")
	# --- the grid ---
	var use := _card_station(hub, ctl)   # A1: the garage's card station is gone (see _card_station)
	_check(use != null and use.is_in_group(&"usable"), "card station use (mounted by the test) is usable")
	if use:
		use.call("use")
	await _frames(4)
	var picker := root.get_node_or_null("character_picker")
	_check(picker != null and not bool(player.get("controls_enabled")), "E at the card station use opens the grid and stops the player")
	if picker == null:
		_finish()
		return
	var cards: Dictionary = picker.get("cards")
	var shown := 0
	for id: String in cards:
		if (cards[id] as Button).visible:
			shown += 1
	_check(cards.size() == 40 and shown == 40 and picker.find_child("card_f17", true, false) != null, "grid shows all 40 cards", "%d cards, %d shown, %d columns" % [cards.size(), shown, int(picker.get("columns"))])
	var thumb := (cards["f02"] as Button).find_child("thumb", true, false) as TextureRect
	_check(thumb != null and thumb.texture != null, "a card shows its reference picture")
	var note := (cards["f02"] as Button).find_child("note", true, false) as Label
	var note_ok := (cards["korvax_card"] as Button).find_child("note", true, false) as Label
	_check(note.text.contains("stand-in") and not note_ok.text.contains("stand-in"), "missing model says stand-in on its card", note.text)
	var badge := (cards["f05"] as Button).find_child("status", true, false) as Label
	_check(badge.text.strip_edges() == "FINAL", "status badge", badge.text)
	picker.call("set_filter", "playable")
	var vp: Array = picker.call("visible_ids")
	var vis_p := 0
	for id: String in cards:
		if (cards[id] as Button).visible:
			vis_p += 1
	_check(str(vp) == str(["korvax_card", "gorran_card"]) and vis_p == 2, "filter playable", str(vp))
	picker.call("set_filter", "assets")
	_check((picker.call("visible_ids") as Array).size() == 38 and str(picker.get("highlight")).begins_with("f"), "filter assets", str(picker.get("highlight")))
	OS.delay_msec(200)   # the grid swallows keys for its first 150 ms (the E press that opened it)
	await _key(KEY_TAB)
	_check(str(picker.get("filter")) == "all", "Tab cycles the filter back to all", str(picker.get("filter")))
	picker.call("set_highlight", "korvax_card")
	await _key(KEY_RIGHT)
	_check(str(picker.get("highlight")) == "gorran_card", "right arrow moves", str(picker.get("highlight")))
	var cols := int(picker.get("columns"))
	await _key(KEY_DOWN)
	var expect := str(ids[1 + cols])
	_check(str(picker.get("highlight")) == expect, "down arrow moves a row", "%s (expected %s, %d columns)" % [picker.get("highlight"), expect, cols])
	await _key(KEY_END)
	_check(str(picker.get("highlight")) == "f38", "End goes to the last", str(picker.get("highlight")))
	picker.call("set_highlight", "f01")
	await _frames(30)
	_check(int(picker.get("preview_builds")) >= 1 and str(picker.get("_preview_id")) == "f01", "3D turntable builds the highlighted one", "%d builds" % int(picker.get("preview_builds")))
	await _key(KEY_ENTER)
	await _frames(3)
	_check(str(ctl.get("current_id")) == "f01" and root.get_node_or_null("character_picker") == null and bool(player.get("controls_enabled")), "Enter picks the highlighted one and closes", str(ctl.get("current_id")))
	_check(not bool((ctl.get("avatar") as Node).get("using_standin")), "f01 plays with its real model")
	# --- picking by id, missing model ---
	picker = ctl.call("open_picker")
	await _frames(3)
	picker.call("choose", "f06")
	await _frames(3)
	var av := ctl.get("avatar") as Node
	_check(str(ctl.get("current_id")) == "f06" and av != null and bool(av.get("using_standin")), "picking f06 by id swaps to its stand-in", str(ctl.get("current_id")))
	# --- K: playable only, unless the F2 toggle is on ---
	var seen: Array[String] = []
	for _i in 4:
		ctl.call("cycle")
		await _frames(2)
		seen.append(str(ctl.get("current_id")))
	_check(str(seen) == str(["korvax_card", "gorran_card", "korvax_card", "gorran_card"]), "K cycles only playable (an asset goes to the first playable)", str(seen))
	await _key(KEY_K)
	await _frames(2)
	_check(str(ctl.get("current_id")) == "korvax_card", "the K key itself cycles", str(ctl.get("current_id")))
	settings.call("set_v", "k_cycles_all", true)
	ctl.call("cycle")
	ctl.call("cycle")
	await _frames(2)
	_check(str(ctl.get("current_id")) == "f01", "with 'K cycles every character' on, K reaches the assets", str(ctl.get("current_id")))
	settings.call("set_v", "k_cycles_all", keep_all)
	_check(((settings.get_script() as GDScript).get_script_constant_map()["SPEC"] as Array).any(func(s: Array) -> bool: return s[0] == "k_cycles_all") and bool(root.get_node("SettingsRegistry").call("has_setting", "k_cycles_all")), "the toggle is in Settings (registry)")
	# --- importer: a new GLB gets a default record ---
	var ip := ProjectSettings.globalize_path(IMP)
	OS.execute("rm", ["-rf", ip])
	DirAccess.make_dir_recursive_absolute(ip + "/p/data/characters")
	DirAccess.make_dir_recursive_absolute(ip + "/b/char_newbatch/out")
	DirAccess.copy_absolute(ProjectSettings.globalize_path("res://data/characters/index.json"), ip + "/p/data/characters/index.json")
	var body := ProjectSettings.globalize_path("res://assets/characters/standin/standin_body.glb")
	DirAccess.copy_absolute(body, ip + "/b/char_newbatch/out/zed_07.glb")
	DirAccess.copy_absolute(body, ip + "/b/char_newbatch/out/zed_07_test_anims.glb")
	_write(IMP + "/b/char_newbatch/out/zed_07.json", {"height_m": 2.6})
	var out: Array = []
	var code := OS.execute("bash", [ProjectSettings.globalize_path("res://tools/characters/import_characters.sh"), "-", ip + "/p", ip + "/b"], out, true)
	var rec := _read(IMP + "/p/data/characters/zed_07.json")
	var idx := _read(IMP + "/p/data/characters/index.json")
	_check(code == 0 and str(rec.get("status")) == "test" and is_equal_approx(float(rec.get("height_m", 0)), 2.6) and FileAccess.file_exists(IMP + "/p/assets/characters/zed_07/zed_07.glb"),
		"importer copies a new GLB and writes its default record", "exit %d, %s" % [code, str(out).replace("\n", " | ").left(200)])
	_check((idx.get("groups", {}) as Dictionary).get("assets", []).has("zed_07") and not FileAccess.file_exists(IMP + "/p/data/characters/zed_07_test_anims.json"), "importer lists it in assets and skips clip tests")
	ctl.call("reload", ip + "/p/data/characters/index.json")
	_check((ctl.get("ids") as Array).has("zed_07"), "the new record loads with no code", str(ctl.get("ids")))
	ctl.call("reload")
	ctl.call("switch_to", "korvax_card", false)
	await _frames(3)
	_finish()


func _finish() -> void:
	print("PICKER failures: %d" % fails)
	print("PICKER RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)


## build-1-40 A1 (2026-10-19): the garage and its card station are gone. The station's use script (card_station.gd)
## still opens the body chooser, so the test mounts one on its own in the hub.
func _card_station(where: Node, controller: Node) -> Node3D:
	var u: Node3D = load("res://scripts/avatar/card_station.gd").new()
	u.name = "character_picker_use"
	u.set("controller", controller)
	where.add_child(u)
	return u
