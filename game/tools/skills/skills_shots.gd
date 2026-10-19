extends SceneTree
## Preview pictures of the adventure skills (skills helper, Oct 12, 2026), at the window size (1280x720): the Skills
## tab, chopping a tree, fishing at the river with a bite, a level-up, the magic bolt in flight, the skill book and the
## abilities page. Scratch roster and saves (the player's own are not touched). Software rendering: 3D at reduced scale.
##   xvfb-run -a godot --rendering-driver vulkan --resolution 1280x720 --path <proj> --script res://tools/skills/skills_shots.gd -- --out=<dir>
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://skills_shots"
const FPS := 5.0   ## run with --fixed-fps 5 (software rendering: about 8 s a frame here)

var out := "user://skills_previews"
var only: PackedStringArray = []
var player: CharacterBody3D
var sk: Node
var ads: Node


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			only = a.trim_prefix("--only=").split(",")
	_run.call_deferred()


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


## Waits `sec` seconds of game time (run with --fixed-fps 15: one frame is 1/15 s).
func _wait(sec: float) -> void:
	await _frames(maxi(int(round(sec * FPS)), 1))


func _shot(name_: String) -> void:
	if not only.is_empty() and not only.has(name_):
		return
	print("SHOTS taking ", name_, " at frame ", Engine.get_process_frames())
	await _frames(1)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(out)
	img.save_png(out.path_join(name_ + ".png"))
	print("SHOT ", out.path_join(name_ + ".png"))


func _want(name_: String) -> bool:
	return only.is_empty() or only.has(name_)


## Puts the player beside `at`, facing it, with the camera orbited `orbit` radians around and tilted `pitch`.
func _pose(at: Vector3, stand: Vector3, orbit: float, pitch: float, dist: float = 3.4) -> void:
	print("SHOTS pose at frame ", Engine.get_process_frames(), " ", Time.get_ticks_msec())
	var god := player.get_node("god_mode")
	god.call("set_flying", true)
	player.global_position = stand + Vector3.UP * 0.3
	await _frames(2)
	god.call("set_flying", false)
	await _wait(1.2)
	player.look_at(Vector3(at.x, player.global_position.y, at.z), Vector3.UP)
	player.set("_cam_yaw", orbit)
	player.set("_pitch", pitch)
	var head: Node3D = player.get("head")
	head.rotation = Vector3(pitch, orbit, 0)
	(player.get("boom") as SpringArm3D).spring_length = dist
	root.get_node("Notify").call("clear_all")   # no "God mode" / "Landed" lines from the posing


func _run() -> void:
	await process_frame
	var roster := root.get_node("CharacterRoster")
	ads = root.get_node("AdventureSkills")
	OS.execute("rm", ["-rf", ProjectSettings.globalize_path(DIR)])
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	root.get_node("Inventory").set("path", DIR + "/inventory.json")
	root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("GamePhotos").set("folder_override", ProjectSettings.globalize_path(DIR + "/photos/"))
	root.scaling_3d_scale = 0.4
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.2)
	hub.set_meta(&"flora_reach", 140.0)
	root.add_child(hub)
	current_scene = hub
	player = get_first_node_in_group(&"player") as CharacterBody3D
	print("SHOTS hub loaded at frame ", Engine.get_process_frames(), " ", Time.get_ticks_msec())
	var sun := hub.find_child("Sun", true, false) as DirectionalLight3D
	if sun:
		sun.shadow_enabled = false   # software render: no sun shadow maps (they are the slowest part)
	await _wait(1.5)
	print("SHOTS settled at frame ", Engine.get_process_frames(), " ", Time.get_ticks_msec())
	sk = player.get_node("skills")
	var me := str(roster.get("active_uid"))
	roster.call("set_body", me, "korvax_card")
	roster.call("set_aura", me, Color(0.62, 0.3, 1.0))
	await _frames(20)
	# levels like the concept picture
	for p: Array in [["woodcutting", 18], ["fishing", 12], ["mining", 16], ["foraging", 14], ["attack", 20], ["strength", 17], ["defence", 15], ["magic", 13], ["ranged", 11]]:
		ads.call("set_level", str(p[0]), int(p[1]))
	for p: Array in [["woodcutting", 0.55], ["fishing", 0.3], ["mining", 0.7], ["attack", 0.8], ["magic", 0.45]]:
		var lv := int(ads.call("level", str(p[0])))
		var a := float(ads.call("xp_for_level", lv))
		var b := float(ads.call("xp_for_level", lv + 1))
		(ads.call("record") as Dictionary)["xp"][str(p[0])] = a + (b - a) * float(p[1])
	ads.call("set_slot", 0, 4, {"kind": "ability", "id": "earth_breaker"})
	ads.call("set_slot", 0, 5, {"kind": "ability", "id": "swift_slash"})
	ads.call("set_slot", 0, 6, {"kind": "ability", "id": "storm_combo"})
	ads.call("set_slot", 0, 7, {"kind": "ability", "id": "stone_guard"})
	ads.call("set_slot", 0, 8, {"kind": "ability", "id": "thorn_throw"})
	ads.call("set_slot", 0, 9, {"kind": "ability", "id": "chop"})
	var notify := root.get_node("Notify")

	# --- chopping ---
	var tree: Node3D = null
	for n: Node in get_nodes_in_group(&"gather_node"):
		if str(n.get("kind")) == "tree_lantern_twist_a" or (tree == null and str(n.get("skill")) == "woodcutting" and int(n.get("level_needed")) <= 15):
			tree = n as Node3D
	if _want("chopping") and tree:
		var r := float(tree.get("radius"))
		var dir := (Vector3(0, 0, 30) - tree.global_position)
		dir.y = 0
		dir = dir.normalized()
		await _pose(tree.global_position, tree.global_position + dir * (r + 0.9), 1.15, -0.18, 3.6)
		notify.call("clear_all")
		sk.call("set_target", tree)
		var g: Node = sk.get("gathering")
		g.set("force_roll", 0.0)
		sk.call("act")
		await _wait(1.75)
		await _shot("chopping")
		sk.call("stop_acting")

	# --- a small tree falls (the real plant is hidden and a copy tips over) ---
	if _want("tree_fall"):
		var palm: Node3D = null
		for n: Node in get_nodes_in_group(&"gather_node"):
			if str(n.get("kind")).begins_with("tree_fan_palm") and not bool(n.get("is_depleted")):
				palm = n as Node3D
				break
		if palm:
			var dirp := (Vector3(0, 0, 30) - palm.global_position)
			dirp.y = 0
			dirp = dirp.normalized()
			await _pose(palm.global_position, palm.global_position + dirp * (float(palm.get("radius")) + 1.0), 1.4, -0.12, 6.0)
			sk.call("set_target", palm)
			var gp: Node = sk.get("gathering")
			gp.set("force_roll", 0.0)
			sk.call("act")
			await _wait(2.3)
			await _shot("tree_fall")
			palm.set("respawn_left", 0.2)

	# --- fishing ---
	var spot: Node3D = null
	for n: Node in get_nodes_in_group(&"gather_node"):
		if str(n.get("kind")) == "river":
			spot = n as Node3D
			break
	if _want("fishing") and spot:
		var bank := Vector3(-540, 0, 590)
		var dir2 := (bank - spot.global_position)
		dir2.y = 0
		dir2 = dir2.normalized()
		# stand on the bank: step from the spot toward the River bank place until the ground is above the water
		var stand := spot.global_position + dir2 * 2.6
		var terr: Object = null
		for t3: Node in hub.find_children("*", "Terrain3D", true, false):
			terr = t3.get("data")
		var gy := spot.global_position.y
		for k: int in 12:
			var probe := spot.global_position + dir2 * (1.5 + k * 0.5)
			var h: Variant = terr.call("get_height", Vector3(probe.x, 0.0, probe.z)) if terr else null
			if h != null and not is_nan(float(h)) and float(h) > spot.global_position.y + 0.05:
				stand = probe
				gy = float(h)
				break
		if gy - spot.global_position.y > 8.0 or Vector2(stand.x - spot.global_position.x, stand.z - spot.global_position.z).length() > 3.3:
			stand = spot.global_position + dir2 * 2.4   # a high or far bank: stand at the water's edge instead
			gy = spot.global_position.y
		await _pose(spot.global_position, Vector3(stand.x, gy, stand.z), 0.55, -0.45, 5.0)
		player.get_node("god_mode").call("set_flying", true)   # hold still at the edge (the bank may have no collision this far out)
		player.global_position = Vector3(stand.x, gy + 0.05, stand.z)
		await _wait(2.0)
		notify.call("clear_all")
		sk.call("set_target", spot)
		sk.call("act")
		var g2: Node = sk.get("gathering")
		for _i in 40:
			if str(g2.get("state")) == "waiting" or not bool(g2.call("is_active")):
				break
			await _frames(1)
		print("SHOTS fishing state ", g2.get("state"), " active ", g2.call("is_active"))
		g2.set("bite_left", 0.01)
		await _wait(0.25)
		await _shot("fishing")
		sk.call("stop_acting")

	# --- level-up and the magic bolt at the sparring grounds ---
	var dummy: Node3D = null
	for t: Node in get_nodes_in_group(&"combat_target"):
		if str(t.get("section_name")) == "dummy":
			dummy = t as Node3D
			break
	if dummy:
		var side := dummy.global_position + Vector3(-1, 0, 1).normalized() * 9.0
		await _pose(dummy.global_position, side, 1.0, -0.15, 4.2)
		await _wait(0.5)
		if _want("magic_bolt"):
			notify.call("clear_all")
			sk.call("set_target", dummy)
			Engine.time_scale = 0.15   # one frame is 0.2 s of game time here: slow the world so the bolt is caught in flight
			sk.call("run_ability", "tide_bolt")
			await _frames(1)
			await _shot("magic_bolt")
			Engine.time_scale = 1.0
			await _wait(1.0)
		if _want("level_up"):
			notify.call("clear_all")
			sk.call("clear_target")
			await _pose(Vector3(0, 0, 30), Vector3(4, 0, 38), 0.5, -0.2, 4.4)   # in the clearing, away from the sparring targets
			await _wait(0.6)
			ads.call("set_level", "magic", 49)
			ads.call("add_xp", "magic", (float(ads.call("xp_for_level", 50)) - float(ads.call("xp", "magic"))) / float(ads.call("multiplier")) + 1.0)
			await _wait(0.45)
			await _shot("level_up")
			ads.call("set_level", "magic", 13)

	# --- the Skills tab, the abilities page, the skill book ---
	if _want("skills_tab") or _want("abilities"):
		notify.call("clear_all")
		var screen: Control = roster.call("open_screen")
		await _frames(5)
		screen.call("set_tab", "skills")
		await _frames(30)
		var st: Node = screen.get("skills_tab")
		var card: Control = (st.get("cards") as Dictionary)["woodcutting"]["card"]
		card.grab_focus()
		await _shot("skills_tab")
		st.call("set_page", "abilities")
		await _shot("abilities")
		screen.call("close")
		await _frames(10)
	if _want("skill_book"):
		notify.call("clear_all")
		sk.call("open_book", "tide_bolt", "magic")
		await _frames(20)
		await _shot("skill_book")
		var book := root.find_child("SkillBook", true, false)
		if book:
			book.call("show_skill", "woodcutting")
			await _frames(5)
			await _shot("skill_book_woodcutting")
			book.call("close")
	print("SHOTS done")
	quit()
