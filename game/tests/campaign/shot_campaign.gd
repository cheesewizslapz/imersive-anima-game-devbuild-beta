extends SceneTree
## Campaign screenshot tool (build-1-40, 2026-10-23). Not a suite job: a picture for lookdev reviews.
## usage (software GL in the cloud, a real GPU on the PC):
##   xvfb-run -s "-screen 0 1600x900x24" godot --rendering-method gl_compatibility --path <game> \
##     --script res://tests/campaign/shot_campaign.gd -- --out /abs/shot.png --cam X Y Z --look X Y Z \
##     [--ff MQ01,MQ02,...] [--accept MQ06] [--record MQ06_03] [--player X Y Z] [--frames 240] [--night]
## Starts a scratch adventure (its own user:// folder), fast-forwards the listed quests through QuestRunner
## (stated), parks the player, frames the camera and saves one PNG.

const DIR := "user://shot_campaign"
const HUB := "res://scenes/hub/hub_main.tscn"


func _initialize() -> void:
	_run.call_deferred()


func _arg(key: String, n: int = 1) -> PackedStringArray:
	var args := OS.get_cmdline_user_args()
	var i := args.find(key)
	if i < 0 or i + n >= args.size():
		return PackedStringArray()
	return args.slice(i + 1, i + 1 + n)


func _v3(key: String) -> Variant:
	var a := _arg(key, 3)
	if a.size() != 3:
		return null
	return Vector3(float(a[0]), float(a[1]), float(a[2]))


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


func _run() -> void:
	await process_frame
	var camp := root.get_node("Campaign")
	var qr := root.get_node("QuestRunner")
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	var inv := root.get_node("Inventory")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	root.get_node("SaveManager").set("save_dir", DIR + "/saves/")
	root.get_node("SaveManager").set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	camp.set("profiles_dir", DIR + "/profiles/")
	if OS.get_cmdline_user_args().has("--light"):   # software rendering: thin the far flora so a frame takes seconds, not minutes
		ProjectSettings.set_setting("anima/flora/density", 0.1)
		ProjectSettings.set_setting("anima/flora/jungle_radius", 120.0)
		ProjectSettings.set_setting("anima/art/woodland_dressing", false)
	var cr: Dictionary = camp.call("create_profile", {"name": "Shot", "body": "warrior_orange"})
	await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	for _i: int in 3000:
		if current_scene != null and current_scene.scene_file_path == HUB and get_first_node_in_group(&"player") != null:
			break
		await process_frame
	await _frames(30)
	var ff := _arg("--ff")
	if not ff.is_empty():
		for q: String in ff[0].split(","):
			var qd: Dictionary = (qr.get("quests") as Dictionary).get(q, {})
			if ["available", "offered"].has(str(qr.call("quest_status", q))):
				qr.call("accept", q)
			for rid: Variant in qd.get("records", []):
				qr.call("complete_record", str(rid), {})
				await _frames(2)
	var acc := _arg("--accept")
	if not acc.is_empty():
		qr.call("accept", acc[0])
	var rec := _arg("--record")
	if not rec.is_empty():
		var q := str(((qr.get("records") as Dictionary).get(rec[0], {}) as Dictionary).get("quest", ""))
		for rid: Variant in ((qr.get("quests") as Dictionary).get(q, {}) as Dictionary).get("records", []):
			if str(rid) == rec[0]:
				break
			qr.call("complete_record", str(rid), {})
			await _frames(2)
	var player := get_first_node_in_group(&"player") as Node3D
	var pp: Variant = _v3("--player")
	if pp is Vector3 and player:
		player.global_position = pp
	var cam_at: Variant = _v3("--cam")
	var look: Variant = _v3("--look")
	if OS.get_cmdline_user_args().has("--night"):
		var dn: Variant = current_scene.get("day_night")
		if dn is Node:
			(dn as Node).set("mood", 1.0)
	var n := int(_arg("--frames")[0]) if not _arg("--frames").is_empty() else 240
	var cam := Camera3D.new()
	cam.far = 4000.0
	current_scene.add_child(cam)
	for i: int in n:
		if cam_at is Vector3:
			cam.global_position = cam_at
			if look is Vector3:
				cam.look_at(look)
			cam.current = true
		if pp is Vector3 and player and i % 30 == 0:
			player.global_position = pp
		await process_frame
	var img := root.get_viewport().get_texture().get_image()
	var out := _arg("--out")[0] if not _arg("--out").is_empty() else "/tmp/shot.png"
	img.save_png(out)
	print("SHOT saved ", out, " ", img.get_size())
	quit(0)
