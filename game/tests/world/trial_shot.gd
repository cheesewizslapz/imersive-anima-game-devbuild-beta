extends Node
## Trial of Flame in the real hub (build lead, Oct 15 overnight): roster and saves in a test folder, autosave off.
## Puts the player beside the ring (picture), then in it until the trial runs (picture), then quits without finishing
## (so no best score is written). captures/trial/ (TS lines in trial_log.txt).
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://trial_shot_test"
const OUT := "res://captures/trial"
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
	if d and d.dir_exists("trial_shot_test"):
		d.rename("trial_shot_test", "trial_shot_test_old_%d" % Time.get_unix_time_from_system())   # moved aside, never deleted
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	tree.root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	tree.root.get_node("SaveManager").set("autosave_enabled", false)
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	tree.root.add_child(hub)
	tree.current_scene = hub
	await _frames(90)
	var trial := hub.find_child("trial_of_flame", true, false) as Node3D
	var pl := tree.get_first_node_in_group(&"player") as CharacterBody3D
	_say("TS trial found %s player %s" % [str(trial != null), str(pl != null)])
	if trial == null or pl == null:
		_end()
		return
	trial.set("best_file", OUT + "/trial_test.cfg")
	var gr := trial.get_parent() as Node3D
	var away := (trial.global_position - gr.global_position)
	away.y = 0.0
	away = away.normalized() if away.length() > 0.1 else Vector3.FORWARD
	pl.global_position = trial.global_position + away * 5.0 + Vector3.UP * 0.5
	pl.velocity = Vector3.ZERO
	pl.look_at(Vector3(trial.global_position.x, pl.global_position.y, trial.global_position.z), Vector3.UP)
	await get_tree().create_timer(1.5).timeout
	await _shot("01_ring")
	pl.global_position = trial.global_position + Vector3.UP * 0.5
	pl.velocity = Vector3.ZERO
	await get_tree().create_timer(2.2).timeout
	await _shot("02_countdown")
	await get_tree().create_timer(3.0).timeout
	_say("TS state %s" % str(trial.get("state")))
	await _shot("03_running")
	# Oct 15: an enemy's attack warning ("!" and closing ring), if one winds up within 8 s
	var seen := false
	for i: int in 160:
		await get_tree().create_timer(0.05).timeout
		if not get_tree().root.find_children("telegraph", "", true, false).is_empty():
			seen = true
			await get_tree().create_timer(0.2).timeout
			await _shot("04_telegraph")
			break
	_say("TS telegraph seen %s" % str(seen))
	_end()


func _end() -> void:
	var f := FileAccess.open(OUT + "/trial_log.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\nTS DONE\n")
	f.close()
	get_tree().quit()
