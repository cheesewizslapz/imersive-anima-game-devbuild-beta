extends Node
## Loading screen pictures (world-build, Oct 14, 2026): the void glass loading screen with Echo at three points of a
## (pretend) load, then frames from Echo's grab (wind-up, lunge, swirl in, hold, reveal) over a game picture behind
## it. Saves res://captures/loading/*.png and quits. Run alone: tests/ui/loading_shots.tscn.
const Demo := preload("res://scenes/hud/hud_demo.gd")
const OUT := "res://captures/loading"


func _ready() -> void:
	_run.call_deferred()


func _frames(n: int) -> void:
	for i: int in n:
		await get_tree().process_frame


func _shot(name_: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, name_]))
	print("LOADSHOT ", name_)


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var behind := CanvasLayer.new()
	behind.layer = 0
	add_child(behind)
	behind.add_child(Demo.backdrop())
	var screen: CanvasLayer = (load("res://scenes/ui/loading_screen.tscn") as PackedScene).instantiate()
	add_child(screen)
	await _frames(3)
	screen.set("motion_override", 1)   # pictures of the full swirl, whatever the Reduce motion setting says
	screen.call("setup", {"title": "The World Tree", "caption": "Travelling to", "lore": "Ten thousand years old, and the capital of the elves lives inside it."})
	screen.call("fade_to", 1.0, 0.0)
	for p: Array in [[0.2, "load_20"], [0.6, "load_60"], [0.95, "load_95"]]:
		screen.call("set_progress", float(p[0]))
		for _i in 90:
			await get_tree().process_frame
		await _shot(str(p[1]))
	screen.call("set_progress", 1.0)
	await _frames(20)
	var total: float = screen.call("fade_to", 0.0, 0.35)
	print("LOADSHOT grab seconds ", total)
	var t0 := Time.get_ticks_msec()
	var sm: ShaderMaterial = screen.get("_swirl_mat")
	var root_c: Control = screen.get("_root")
	var echo_n: Node3D = screen.get("echo")
	# stages, picked by what the swirl is doing (a saved picture stalls the game, so clock times would drift)
	var stages := [
		["grab_1_windup", func() -> bool: return float(Time.get_ticks_msec() - t0) > 250.0],
		["grab_2_lunge", func() -> bool: return echo_n.scale.x > 1.2],
		["grab_3_swirl", func() -> bool: return float(sm.get_shader_parameter("ratio")) < 0.55],
		["grab_4_folded", func() -> bool: return float(sm.get_shader_parameter("ratio")) < 0.03],
		["grab_5_reveal", func() -> bool: return not root_c.visible and float(sm.get_shader_parameter("ratio")) > 0.45],
		["grab_6_almost", func() -> bool: return not root_c.visible and float(sm.get_shader_parameter("ratio")) > 0.9],
		["grab_7_done", func() -> bool: return not screen.visible]]
	for st: Array in stages:
		var lim := Time.get_ticks_msec() + 6000
		while not bool((st[1] as Callable).call()) and Time.get_ticks_msec() < lim:
			await get_tree().process_frame
		print("LOADSHOT t=%.2f ratio=%.2f root=%s screen=%s" % [float(Time.get_ticks_msec() - t0) / 1000.0, float(sm.get_shader_parameter("ratio")), str(root_c.visible), str(screen.visible)])
		await _shot(str(st[0]))
	print("LOADSHOT DONE visible=", screen.visible)
	get_tree().quit()
