extends SceneTree
## Run with APPDATA pointed at the labelled isolated test folder. Seed settings
## with save_mirror=false; this test also directs any mirror to its scratch folder.
var failures := 0
var shots := false
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/"

func _initialize() -> void:
	shots = OS.get_cmdline_user_args().has("--shots")
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("POLISH %s %s" % ["PASS" if ok else "FAIL", label])
	if not ok: failures += 1

func shot(name_: String) -> void:
	if not shots: return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OUT + name_ + ".png")

func run() -> void:
	check(OS.get_user_data_dir().contains("codex-tree-check"), "isolated user data")
	if failures > 0:
		quit(1)
		return
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", OUT + "mirror-test/")
	var reg := root.get_node("SettingsRegistry")
	reg.call("set_value", "save_mirror", false)
	reg.call("set_value", "reduce_motion", false)
	var menu: Control = load("res://scenes/ui/start_screen.tscn").instantiate()
	menu.set_meta("no_skip", true)
	root.add_child(menu)
	var title := menu.get_node("Title") as Label
	check(title.text == "IMMERSIVE ANIMA", "title retains the game name")
	check(menu.find_child("Emblem", true, false) == null, "old ornate Anima crest is absent")
	check(title.get_theme_font("font") is FontFile, "title uses the bundled catalogue sci-fi font")
	check(title.visible_characters == 0, "intro begins with unrevealed letters")
	check(menu.get_node("EchoView").mouse_filter == Control.MOUSE_FILTER_IGNORE, "Echo sweep does not intercept clicks")
	var actor: Node = menu.get("echo")
	var body := actor.find_child("Echo_Body", true, false) as MeshInstance3D
	var glass := body.get_active_material(0) as ShaderMaterial
	var shared := load("res://materials/void_glass.tres") as ShaderMaterial
	check(glass != shared and is_zero_approx(float(glass.get_shader_parameter("toon_spec_amount"))), "Echo's hard highlight is disabled locally")
	check(is_equal_approx(float(shared.get_shader_parameter("toon_spec_amount")), 1.4), "shared world glass retains its highlight")
	await create_timer(1.0, true, false, true).timeout
	await shot("title-building")
	var intro_deadline := Time.get_ticks_msec() + 8000
	while title.is_processing() and Time.get_ticks_msec() < intro_deadline:
		await process_frame
	for i in 2: await process_frame
	print("POLISH elapsed=", title.get("elapsed"), " time_scale=", Engine.time_scale, " processing=", title.is_processing(), " paused=", paused)
	check(title.visible_characters == -1, "full title revealed after intro")
	check(menu.get_node("EchoView").position.is_equal_approx(Vector2(90, 380)), "Echo returns to her menu position")
	await shot("title-finished")
	menu.queue_free()
	await process_frame
	reg.call("set_value", "reduce_motion", true)
	menu = load("res://scenes/ui/start_screen.tscn").instantiate()
	menu.set_meta("no_skip", true)
	root.add_child(menu)
	title = menu.get_node("Title") as Label
	check(title.visible_characters == -1 and not title.is_processing(), "reduce motion skips title animation")
	menu.queue_free()
	await process_frame
	print("POLISH RESULT ", "PASS" if failures == 0 else "FAIL", " failures=", failures)
	quit(0 if failures == 0 else 1)
