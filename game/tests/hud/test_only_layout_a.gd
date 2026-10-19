extends SceneTree

const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/hud-only-a.png"
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	print("HUDONLY %s %s" % ["PASS" if ok else "FAIL", label])
	if not ok: failures += 1

func run() -> void:
	var svc := root.get_node("HudService")
	check(svc.get("preset") == "a", "older saved presets migrate to latest Layout A")
	check(not InputMap.has_action("hud_cycle_layout"), "F7 layout cycle is absent")
	svc.set("auto_attach", true)
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/mirror-test/")
	root.get_node("SettingsRegistry").call("set_value", "save_mirror", false)
	var hub: Node3D = load("res://scenes/hub/hub_main.tscn").instantiate()
	root.add_child(hub)
	current_scene = hub
	for i in 90: await process_frame
	svc.call("_check_scene", true)
	for i in 30: await process_frame
	check(hub.has_node("HudV2"), "latest HUD is attached in the live game")
	if hub.has_node("HudV2"):
		var ui := hub.get_node("HudV2/HudRoot")
		check(ui.get("preset") == "a", "attached HUD uses Layout A")
	if OS.get_cmdline_user_args().has("--shots"):
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(OUT)
	print("HUDONLY RESULT ", "PASS" if failures == 0 else "FAIL", " failures=", failures)
	hub.queue_free()
	for i in 3: await process_frame
	quit(0 if failures == 0 else 1)
