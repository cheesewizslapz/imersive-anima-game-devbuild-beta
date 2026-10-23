extends SceneTree
## End-of-stage-A watchdog (build-1-40, 2026-10-20). Suite job "watchdog_start", prefix WATCHSTART, tier core.
##   python -I tests/run_suite.py --job watchdog_start
## The player's own route into a new adventure, with no test shortcut in the launch: the start screen's
## "Start a new character" page -> create_character -> the real Loader.start_game -> the hub. Checks that the campaign is
## active at OPEN01 / SITE_OPEN_HOME, that the player stands on the homestead floor (not Terrain3D) and stays there,
## that the garage hub is gone, that starter gathering is near, then a checkpoint save and the title's Continue
## adventure card (the real Loader again) bring the player back to the house. Reports, without failing, what the next
## stage still has to supply (World Tree visible from home, no stage runner reading the stage scripts).
## Saves, roster, inventory and profiles live in a scratch user:// folder.

const DIR := "user://watchdog_start_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const ORIGIN := Vector3(-1496.0, -14.354, 904.0)
const OURS: Array[String] = ["scripts/campaign/", "scripts/homestead/", "scripts/ui/start_screen.gd", "scripts/ui/loader.gd",
	"scripts/hub_main.gd", "tests/campaign/test_watchdog_start.gd"]


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("WATCHSTART %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _info(what: String, detail: String = "") -> void:
	print("WATCHSTART INFO  %s  %s" % [what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < s:
		await process_frame


func _isolate() -> void:
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	var inv := root.get_node("Inventory")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	var saves := root.get_node("SaveManager")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	root.get_node("Campaign").set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)


func _descendant_of(o: Object, top: Node) -> bool:
	var n := o as Node
	while n:
		if n == top:
			return true
		n = n.get_parent()
	return false


func _ray(from: Vector3, to: Vector3, exclude: Array[RID] = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = exclude
	return (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


## Waits until the hub is the current scene, a player exists and the arrival has settled (or the time runs out).
func _wait_hub(limit_s: float, old_scene: Node) -> CharacterBody3D:
	var t0 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < limit_s:
		await process_frame
		if current_scene == null or current_scene == old_scene or current_scene.scene_file_path != HUB:
			continue
		var p := get_first_node_in_group(&"player") as CharacterBody3D
		var arr: TravelArrival = AnimaTravel.arrival
		if p and (arr == null or arr.done):
			await _frames(30)
			return p
	return get_first_node_in_group(&"player") as CharacterBody3D


func _protect(p: CharacterBody3D) -> void:
	var cmb: Node = p.get_node_or_null(^"combat") if p else null
	if cmb:
		cmb.set("_invuln_until", 1.0e9)   # a passing monster must not knock the player out during the check


## On the house floor: a ray down hits a collider inside the Homestead module, near the house centre, at floor height.
func _on_house(p: CharacterBody3D, home: Node3D) -> Array:
	var floor_top := float(home.call("floor_world_y")) + 0.08
	var down := _ray(p.global_position + Vector3(0, 0.5, 0), p.global_position + Vector3(0, -2.0, 0), [p.get_rid()])
	var hit_house := not down.is_empty() and _descendant_of(down.get("collider"), home)
	var flat := Vector2(p.global_position.x - ORIGIN.x, p.global_position.z - ORIGIN.z).length()
	var ok := p.is_on_floor() and hit_house and absf(p.global_position.y - floor_top) < 0.15 and flat < 1.5
	var ground := "none"
	if not down.is_empty():
		ground = str((down.get("collider") as Node).name) if down.get("collider") is Node else str(down.get("collider"))
	return [ok, "at %s, %.2f m from the house centre, on_floor %s, floor top %.3f, ground %s" % [p.global_position, flat, p.is_on_floor(), floor_top, ground]]


func _run() -> void:
	await process_frame
	var camp := root.get_node_or_null("Campaign")
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return _end()
	_isolate()

	# --- 1) the player's route: start screen -> Start a new character -> the real Loader ---
	var ss := (load("res://scenes/ui/start_screen.tscn") as PackedScene).instantiate() as Control
	ss.set_meta(&"no_skip", true)
	root.add_child(ss)
	await _frames(4)
	ss.call("_new_adventure_page")   # what the main "Start a new character" pill calls
	await _frames(2)
	var ne := ss.get("name_edit") as LineEdit
	if ne:
		ne.text = "Watch Dog"
	ss.set("new_body", "warrior_orange")
	var old_scene := current_scene
	var t_launch := Time.get_ticks_msec()
	var why := str(ss.call("create_character"))
	var launched: Dictionary = ss.get("last_launch")
	_check(why == "" and str(launched.get("spawn", "")) == "opening_home" and str(launched.get("profile", "")) != "",
		"Start a new character makes an adventure profile and hands opening_home to the Loader", "%s %s" % [why, str(launched)])
	var player := await _wait_hub(180.0, old_scene)
	var load_s := float(Time.get_ticks_msec() - t_launch) / 1000.0
	if is_instance_valid(ss):
		ss.queue_free()
	_check(player != null and current_scene != null and current_scene.scene_file_path == HUB, "the real Loader reaches the hub with a player",
		"%.1f s" % load_s)
	if player == null or current_scene == null or current_scene.scene_file_path != HUB:
		return _end()
	_protect(player)
	_info("launch to settled arrival (headless, flora 0.25)", "%.1f s" % load_s)

	# --- 2) the campaign is at the start of the opening ---
	var prof := str(camp.get("profile"))
	var st: Dictionary = camp.get("state")
	var roster := root.get_node("CharacterRoster")
	var ads := root.get_node("AdventureSkills")
	var uid := str(camp.call("character_uid"))
	_check(bool(camp.call("is_active")) and prof == str(launched.get("profile", "")) and str(roster.get("active_uid")) == uid,
		"the adventure profile is active and its character is playing", "%s / %s" % [prof, uid])
	_check(str(st.get("active_beat", "")) == "OPEN01" and str(st.get("checkpoint_site", "")) == "SITE_OPEN_HOME" and int(camp.call("revision")) == 0,
		"the campaign starts at OPEN01, checkpoint site SITE_OPEN_HOME, revision 0", "%s %s rev %d" % [st.get("active_beat"), st.get("checkpoint_site"), int(camp.call("revision"))])
	_check(int(ads.call("class_level", uid)) == 1 and (root.get_node("Inventory").call("bag", uid) as Array).is_empty(),
		"class level 1 and an empty bag (no legacy kit)")

	# --- 3) the house: mounted once, the player on its floor, not on Terrain3D ---
	var homes: Array[Node] = current_scene.find_children("Homestead", "Node3D", false, false)
	var home := homes[0] as Node3D if homes.size() == 1 else null
	_check(home != null and home.global_position.distance_to(ORIGIN) < 0.01, "one Homestead module at the pilot origin", "%d found" % homes.size())
	if home == null:
		return _end()
	var on1: Array = _on_house(player, home)
	_check(bool(on1[0]), "the new adventure starts standing on the homestead floor", str(on1[1]))
	var y0 := player.global_position.y
	await _secs(2.0)
	_check(absf(player.global_position.y - y0) < 0.05 and player.is_on_floor(), "and stays there for 2 s", "%.3f -> %.3f" % [y0, player.global_position.y])

	# --- 4) the garage hub is gone; starter gathering is near ---
	var garage := current_scene.find_child("Garage", false, false)
	var holo := current_scene.find_children("gazebo_holotable*", "", true, false)
	var void_door := current_scene.find_children("*void_door*", "", true, false)
	_check(garage == null and holo.is_empty() and void_door.is_empty(), "no Garage, holotable or void door in the hub",
		"garage %s, holo %d, void door %d" % [garage != null, holo.size(), void_door.size()])
	var sr: Node = home.get("starter_resources")
	var near := 0
	if sr:
		for node: Dictionary in (sr.get("nodes") as Array):
			if node.get("root") is Node3D and (node["root"] as Node3D).global_position.distance_to(ORIGIN) < 200.0:
				near += 1
	_check(sr != null and near > 0, "the starter gathering module is mounted with nodes within 200 m of the house", "%d nodes" % near)

	# --- 5) what the next stage must supply (reported, not failed) ---
	var trees := current_scene.find_children("WorldTree", "", true, false)
	var visible_tree := 0
	for t: Node in trees:
		if t is Node3D and (t as Node3D).is_visible_in_tree():
			visible_tree += 1
	_info("World Tree nodes visible in the opening (canon hides it until the woodland exit)", "%d of %d" % [visible_tree, trees.size()])
	var runner := false
	for n: Node in root.get_children():
		var s: Script = n.get_script() as Script
		if s and (s.resource_path.contains("quest") or s.resource_path.contains("stage")):
			runner = true
	_info("an autoload that runs quests or stage scripts", str(runner))

	# --- 6) checkpoint, then the title's Continue adventure card through the real Loader ---
	var cp := bool(camp.call("critical_save", "watchdog"))
	_check(cp, "a checkpoint save is written in the profile")
	var rev_saved := int(camp.call("revision"))
	var ss2 := (load("res://scenes/ui/start_screen.tscn") as PackedScene).instantiate() as Control
	ss2.set_meta(&"no_skip", true)
	root.add_child(ss2)
	await _frames(4)
	var cards: Dictionary = ss2.get("adventure_buttons")
	_check(cards.has(prof), "the title shows a Continue adventure card for the profile", str(cards.keys()))
	if not cards.has(prof):
		ss2.queue_free()
		return _end()
	var hub1 := current_scene
	(cards[prof] as Button).emit_signal("pressed")
	var player2 := await _wait_hub(180.0, hub1)
	if is_instance_valid(ss2):
		ss2.queue_free()
	_check(player2 != null and current_scene != hub1 and bool(camp.call("is_active")) and str(camp.get("profile")) == prof
		and int(camp.call("revision")) == rev_saved, "Continue adventure reloads the hub in the same profile at the saved revision",
		"profile %s rev %d" % [str(camp.get("profile")), int(camp.call("revision"))])
	if player2 == null:
		return _end()
	_protect(player2)
	var homes2: Array[Node] = current_scene.find_children("Homestead", "Node3D", false, false)
	if homes2.size() == 1:
		var on2: Array = _on_house(player2, homes2[0] as Node3D)
		_check(bool(on2[0]), "...and puts the player back on the homestead floor", str(on2[1]))
	else:
		_check(false, "...and puts the player back on the homestead floor", "%d Homestead modules" % homes2.size())

	_check(catcher.ours.is_empty(), "no script errors or warnings from the campaign, homestead, start screen, loader or hub scripts", " / ".join(catcher.ours).left(900))
	_end()


func _end() -> void:
	var camp := root.get_node_or_null("Campaign")
	if camp and bool(camp.call("is_active")):
		camp.call("leave_profile")
	print("WATCHSTART RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
