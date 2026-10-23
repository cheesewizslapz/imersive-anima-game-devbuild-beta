extends SceneTree
## Preview pictures of the holotable's hologram (holo, Oct 12, 2026), over the real gazebo table, by day and night:
## the disc from outside the gazebo, then in holo mode the disc, the disc zoomed in with a place card, the river up
## close, the disc from low down, the mid-morph frame, the globe and the globe with a region card.
##   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <proj> --script res://scripts/holo/holo_shots.gd
##     -- --out=<dir> [--only=day|night] [--shots=2_disc,3d_minis] [--quit-after=3e_minis_close]

const SCENE := "res://scenes/hub/hub_main.tscn"

var out_dir: String = "/tmp/holo_shots"
var hub: Node3D
## --shots=2_disc,3d_minis : only the pictures whose names end like this (quick looks)
var shots: PackedStringArray = PackedStringArray()
## --quit-after=3e_minis_close : stop once this picture is saved (quick looks need not wait for the rest)
var quit_after: String = ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--shots="):
			shots = a.substr(8).split(",")
		elif a.begins_with("--quit-after="):
			quit_after = a.substr(13)
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run.call_deferred()


func _run() -> void:
	var only := ""
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--only="):
			only = a.substr(7)
	hub = (load(SCENE) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.08)
	hub.set_meta(&"flora_reach", 250.0)
	root.add_child(hub)
	current_scene = hub
	for _i: int in 30:
		await process_frame
	var map: Node3D = hub.find_child("HoloMap", true, false) as Node3D
	var ht: Node = hub.find_child("HolotableTravel", true, false)
	map.call("build_now")
	var hm: Node = ht.get("holo_mode")
	var player := hub.get_node("Player") as Node3D
	player.global_position = Vector3(-11.3, 0.05, 26.0)
	player.rotation.y = deg_to_rad(90.0)
	var dn := hub.get_node_or_null(^"Sky/DayNight")
	for mood: String in ["day", "night"]:
		if only != "" and only != mood:
			continue
		if dn:
			dn.call("snap_to", 0.0 if mood == "day" else 1.0)
		# outside: the disc over the table, seen from the clearing
		var cam := Camera3D.new()
		cam.fov = 55.0
		cam.far = 2000.0
		hub.add_child(cam)
		var c: Vector3 = map.global_position
		cam.global_position = c + Vector3(5.2, 0.4, 3.6)
		cam.look_at(c + Vector3(0, 0.1, 0), Vector3.UP)
		cam.make_current()
		if hub.has_method("set_terrain_camera"):
			hub.call("set_terrain_camera", cam)
		await _shot("%s_1_outside" % mood, 12)
		cam.queue_free()
		await process_frame
		hm.call("enter")
		await _settle(60)
		await _shot("%s_2_disc" % mood)
		# zoom in on home and open a place card
		map.call("zoom_at", 4.0, Vector2(-30.0, 60.0))
		await _settle(10)
		var ms: Array = map.call("markers")
		for m: Dictionary in ms:
			if str(m["id"]) == "gazebo" or str(m["id"]) == "sparring":
				hm.call("_open_card", m)
				break
		await _shot("%s_3_disc_zoom_card" % mood)
		hm.call("_close_card")
		# round 3: the garage, the gazebo and the Sparring Grounds as tiny models, close up
		map.call("set_zoom", 5.0)
		map.call("set_focus", Vector2(-6.0, 30.0))
		hm.set("tilt", 34.0)
		var dist0: float = float(hm.get("dist"))
		hm.set("dist", dist0 * 0.62)
		await _settle(20)
		await _shot("%s_3d_minis" % mood)
		# and as close as the camera goes: the garage with its door, the shapes of the models
		map.call("set_zoom", 8.0)
		map.call("set_focus", Vector2(-4.0, 22.0))
		hm.set("dist", float(hm.get("dist_min")))
		hm.set("tilt", 42.0)
		await _settle(20)
		await _shot("%s_3e_minis_close" % mood)
		hm.set("dist", dist0)
		hm.set("tilt", 38.0)
		# round 2: the river and the oxbow lake up close, then the disc from low down (relief and slab side)
		map.call("set_zoom", 3.0)
		map.call("set_focus", Vector2(-1050.0, 900.0))
		await _settle(12)
		await _shot("%s_3b_river" % mood)
		map.call("set_zoom", 1.0)
		hm.set("tilt", 24.0)
		await _settle(45)
		await _shot("%s_3c_low_side" % mood)
		hm.set("tilt", 38.0)
		await _settle(30)
		hm.call("toggle_globe")
		# hold the morph half way for the picture (software frames are slow), then let it finish
		(map.get("_morph_tw") as Tween).kill()
		map.set("morph", 0.5)
		hm.set("dist", (float(hm.get("dist_disc")) + float(hm.get("dist_globe"))) * 0.5)
		await _settle(20)
		await _shot("%s_4_mid_morph" % mood, 2)
		map.call("set_globe", true)
		await _seconds(float(map.get("morph_seconds")) * 0.6)
		await _settle(30)
		await _shot("%s_5_globe" % mood)
		for m: Dictionary in map.call("markers"):
			if str(m["id"]) == "nile":
				hm.call("_open_card", m)
		await _shot("%s_6_globe_card" % mood)
		hm.call("_close_card")
		hm.call("toggle_globe")
		await _seconds(float(map.get("morph_seconds")) + 0.2)
		hm.call("leave", true)
		await _settle(5)
	quit(0)


func _settle(frames: int) -> void:
	for _i: int in frames:
		await process_frame


func _seconds(t: float) -> void:
	await create_timer(t).timeout


func _shot(nm: String, frames: int = 6) -> void:
	if not shots.is_empty():
		var wanted := false
		for w: String in shots:
			wanted = wanted or nm.ends_with(w)
		if not wanted:
			return
	for _i: int in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var path := "%s/%s.png" % [out_dir, nm]
	img.save_png(path)
	print("HOLOSHOTS saved %s" % path)
	if nm.ends_with("2_disc"):
		# where every mini stands on the picture (pixels), for reading the x1 layout without squinting
		var m := hub.find_child("HoloMap", true, false)
		var cam := root.get_camera_3d()
		if m and cam:
			for e: Dictionary in m.get("_places"):
				if (e["mini"] as Dictionary).is_empty():
					continue
				var id := str((e["p"] as Dictionary)["id"])
				var sp := cam.unproject_position(m.call("mini_foot", id))
				print("HOLOSHOTS mini %s px (%.0f, %.0f) shown %s nudge %.1f cm width %.1f cm" % [id, sp.x, sp.y, str(e["shown"]), (e["nudge"] as Vector2).length() * 100.0, float(m.call("mini_extent", e["mini"])) * 100.0])
	if quit_after != "" and nm.ends_with(quit_after):
		quit(0)
