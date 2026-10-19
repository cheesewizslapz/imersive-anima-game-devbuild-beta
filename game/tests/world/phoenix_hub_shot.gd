extends Node
## (copy) Phoenix Rise glide in the real hub (build lead, Oct 15 overnight); based on trial_shot.gd
## Trial of Flame in the real hub (build lead, Oct 15 overnight): roster and saves in a test folder, autosave off.
## Puts the player beside the ring (picture), then in it until the trial runs (picture), then quits without finishing
## (so no best score is written). captures/trial/ (TS lines in trial_log.txt).
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://phoenix_shot_test"
const OUT := "res://captures/phoenix_hub"
var lines: PackedStringArray = []


func _ready() -> void:
	_run.call_deferred()


func _say(t: String) -> void:
	print(t)
	lines.append(t)


func _frames(n: int) -> void:
	for _i in n:
		await get_tree().process_frame


func _shot(nm: String) -> void:
	await _frames(6)
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/%s.png" % [OUT, nm]))
	_say("TS shot " + nm)


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var tree := get_tree()
	var roster := tree.root.get_node("CharacterRoster")
	var d := DirAccess.open(ProjectSettings.globalize_path("user://"))
	if d and d.dir_exists("phoenix_shot_test"):
		d.rename("phoenix_shot_test", "phoenix_shot_test_old_%d" % Time.get_unix_time_from_system())   # moved aside, never deleted
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	tree.root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	tree.root.get_node("SaveManager").set("autosave_enabled", false)
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	tree.root.add_child(hub)
	tree.current_scene = hub
	await _frames(90)
	var pl := tree.get_first_node_in_group(&"player") as CharacterBody3D
	var cb := pl.get_node_or_null(^"combat")
	pl.global_position = Vector3(6.0, 2.0, 36.0)
	await get_tree().create_timer(1.5).timeout
	# sprint embers (Oct 15 overnight): hold run + forward for a moment
	Input.action_press("move_forward")
	Input.action_press("run")
	await get_tree().create_timer(2.4).timeout
	var av0: Node = pl.get_node("avatar_controller").get("avatar")
	var em := av0.get_node_or_null(^"sprint_embers") as CPUParticles3D
	_say("TS sprinting: state %s, speed %.1f, embers %s" % [str(av0.get("state")), float(av0.get("speed_now")), str(em != null and em.emitting)])
	await _shot("00_sprint")
	Input.action_release("move_forward")
	Input.action_release("run")
	await get_tree().create_timer(1.0).timeout
	_say("TS stopped: embers %s" % str(em != null and em.emitting))
	pl.global_position = Vector3(6.0, 2.0, 36.0)
	await get_tree().create_timer(1.0).timeout
	_say("TS phoenix started %s" % str(cb.call("start_ability_move", "wo_phoenix_rise")))
	await get_tree().create_timer(1.3).timeout
	var av: Node = pl.get_node("avatar_controller").get("avatar")
	_say("TS mid-glide: action %s, held %s, on floor %s" % [str(av.get("action_clip")), str(av.call("in_action")), str(pl.is_on_floor())])
	await _shot("01_glide")
	var t0 := Time.get_ticks_msec()
	while not pl.is_on_floor() and Time.get_ticks_msec() - t0 < 8000:
		await get_tree().process_frame
	await get_tree().create_timer(0.5).timeout
	_say("TS landed: action '%s', held %s" % [str(av.get("action_clip")), str(av.call("in_action"))])
	await _shot("02_landed")
	_end()


func _end() -> void:
	var f := FileAccess.open(OUT + "/trial_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\nTS DONE\n")
	f.close()
	get_tree().quit()
