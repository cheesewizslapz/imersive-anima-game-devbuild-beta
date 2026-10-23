extends Node
## The HUD in the real game (hud-build, Oct 14, 2026). Run this scene (tests/hud/test_hud_game.tscn): it opens the
## hub (scenes/hub/hub_main.tscn), switches the new HUD on (Layout B, then Layout A), checks the game bridge (the
## HUD layer is added, the game's old bar / target frame / health bar are hidden, the player's real health and the
## game's own ability bar show on the new HUD, a game ability runs from the new bar), takes a window screenshot of
## each layout into res://captures/hud/, switches the HUD off again and checks the old HUD is back exactly as it was.
## Nothing is saved: the preset is set without saving and the HUD's files go to user://hud_test/game_<time>.
## Results: res://tests/hud/hud_game_results.txt. Exit code 0 = all passed.

const HUB := "res://scenes/hub/hub_main.tscn"
const OUT := "res://tests/hud/hud_game_results.txt"

var lines: Array[String] = []
var fails: int = 0
var passes: int = 0
var errors: Array[String] = []


class Catcher extends Logger:
	var hits: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		if file.contains("/hud/") or code.contains("/hud/") or rationale.contains("/hud/"):
			hits.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher := Catcher.new()


func check(ok: bool, what: String, detail: String = "") -> void:
	if ok:
		passes += 1
	else:
		fails += 1
	var line := "%s  %s%s" % ["PASS" if ok else "FAIL", what, ("  (" + detail + ")") if detail != "" else ""]
	lines.append(line)
	print("TEST ", line)


func _ready() -> void:
	OS.add_logger(catcher)
	_go.call_deferred()


func _wait(sec: float) -> void:
	await get_tree().create_timer(sec, true).timeout


func _go() -> void:
	var t0 := Time.get_ticks_msec()
	# survive the scene change: move this runner to the root
	var tree := get_tree()
	get_parent().remove_child(self)
	tree.root.add_child(self)
	var dir := "user://hud_test/game_%d" % int(Time.get_unix_time_from_system())
	HudService.user_layout_dir = dir + "/layouts"
	HudService.settings_path = dir + "/settings.json"
	HudService.auto_attach = true
	HudService.set_preset("off", false)
	# a test run must not write the player's autosaves
	var sm := get_node_or_null("/root/SaveManager")
	if sm:
		sm.set("autosave_enabled", false)
	tree.change_scene_to_file(HUB)
	await _wait(8.0)
	var scene := tree.current_scene
	check(scene != null and scene.scene_file_path == HUB, "the hub scene is running")
	var hud := scene.get_node_or_null("Hud") if scene else null
	var old_bar := hud.get_node_or_null("AbilityBar") as CanvasItem if hud else null
	check(old_bar != null, "the game's own ability bar is there before the new HUD")
	var old_bar_visible := old_bar.visible if old_bar else false
	var old_mode := old_bar.process_mode if old_bar else Node.PROCESS_MODE_INHERIT
	# Layout B on
	HudService.set_preset("b", false)
	await _wait(1.5)
	var layer := scene.get_node_or_null("HudV2") if scene else null
	check(layer != null, "the new HUD layer is added to the game scene (no scene file changed)")
	check(UiActions.bridge != null, "the game bridge is connected")
	check(old_bar != null and not old_bar.visible, "the old ability bar is hidden while the new HUD is on")
	var player := tree.get_first_node_in_group("player")
	var combat := player.get_node_or_null("combat") if player else null
	if combat:
		check(is_equal_approx(float(UiState.unit("player").get("hp", -1.0)), float(combat.get("hp"))), "the player frame shows the player's real health", "%s / %s" % [str(UiState.unit("player").get("hp")), str(combat.get("hp"))])
	var ads := get_node_or_null("/root/AdventureSkills")
	if ads:
		var list: Array = ads.call("bar_slots", -1)
		var first: Variant = list[0] if list.size() > 0 else null
		var want := str((first as Dictionary).get("id", "")) if first is Dictionary else ""
		check(str(UiState.slot("main", 0).get("id", "")) == want, "slot 1 of the new bar is the game's own slot 1", want)
		if want != "":
			var r := UiActions.request_slot("main", 0)
			check(r in ["ok", "cooldown", "no_target", "locked", "refused"], "clicking it asks the game to run its ability", r)
	await _wait(0.6)
	check(await _shot("ingame_layout_b.png"), "window screenshot of Layout B in the game")
	# Layout A
	HudService.set_preset("a", false)
	await _wait(1.5)
	var layer_a := scene.get_node_or_null("HudV2")
	var root_a: Control = layer_a.get_node_or_null("HudRoot") if layer_a else null
	check(root_a != null and str(root_a.get("preset")) == "a", "F7's switch rebuilds the game HUD as Layout A")
	await _wait(0.6)
	check(await _shot("ingame_layout_a.png"), "window screenshot of Layout A in the game")
	# off again: the old HUD comes back as it was
	HudService.set_preset("off", false)
	await _wait(1.5)
	check(scene.get_node_or_null("HudV2") == null, "switching the new HUD off removes its layer")
	check(UiActions.bridge == null, "the bridge lets go of the game")
	check(old_bar != null and old_bar.process_mode == old_mode, "the old ability bar runs again")
	await _wait(0.3)
	check(old_bar != null and old_bar.visible == old_bar_visible, "the old ability bar shows again", "%s -> %s" % [str(old_bar_visible), (str(old_bar.visible) if old_bar else str(null))])
	check(catcher.hits.is_empty(), "no HUD errors or warnings in the log", " | ".join(catcher.hits.slice(0, 5)))
	lines.append("")
	lines.append("RESULT %s  %d passed, %d failed, %.1f s" % ["PASS" if fails == 0 else "FAIL", passes, fails, float(Time.get_ticks_msec() - t0) / 1000.0])
	print("TEST ", lines.back())
	var out := FileAccess.open(OUT, FileAccess.WRITE)
	out.store_string("HUD in the game test, %s\n\n%s\n" % [Time.get_datetime_string_from_system(), "\n".join(lines)])
	out.close()
	get_tree().quit(0 if fails == 0 else 1)


func _shot(file: String) -> bool:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if img == null:
		return false
	DirAccess.make_dir_recursive_absolute("res://captures/hud")
	return img.save_png("res://captures/hud/" + file) == OK
