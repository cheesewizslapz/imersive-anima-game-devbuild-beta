extends Node
## Map sweep (world-build, Oct 14, 2026): looks for floating or buried layout pieces and for holes in the land.
## Plants take their height from the live ground when they appear, so they can't float; layout props and blocks
## only snap to the ground when it is within 25 m of their stored height (scripts/world/layout_world.gd), so terrain
## edits can leave them in the air or under the ground. This checks, with the live terrain:
##   1. every prop: does it snap? if not, how far above / below the ground it sits
##   2. every block marked "snap": same; blocks not marked snap are reported only if their bottom is > 3 m above
##      the ground AND not part of a group meant to stand high (bridges, walls on cliffs, Asgard, stairs, boardwalks)
##   3. the land every 16 m over the whole map: holes (no height) and spikes (a step of more than 40 m in 16 m)
## Writes captures/sweep/map_sweep.json and a picture of the worst spots, then quits.
const LAYOUT := "res://data/world8k/layout_v2_world.json"
const OUT := "res://captures/sweep"
const HIGH_OK := ["bifrost", "asgard", "bridge", "stair", "ramp", "boardwalk", "wall", "tower", "citadel", "dwarf", "orc", "gate", "lair", "world_tree"]
var td: Object


func _ready() -> void:
	_run.call_deferred()


func _g(x: float, z: float) -> float:
	var h: Variant = td.call("get_height", Vector3(x, 0, z)) if td else NAN
	return float(h) if h != null else NAN


func _run() -> void:
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 120:
		await get_tree().physics_frame
	for n: Node in hub.get_children():
		if String(n.name) in ["AmbientLife", "Life"]:
			n.process_mode = Node.PROCESS_MODE_DISABLED
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(LAYOUT))
	var bad_props: Array = []
	var bad_blocks: Array = []
	for i: int in (d.get("props", []) as Array).size():
		var p: Dictionary = d["props"][i]
		var pos: Array = p.get("pos", [0, 0, 0])
		var g := _g(float(pos[0]), float(pos[2]))
		if is_nan(g):
			bad_props.append({"i": i, "group": p.get("group", ""), "pos": pos, "why": "no ground under it"})
			continue
		var snap_mode: Variant = p.get("snap", "near")
		if snap_mode is String and str(snap_mode) == "always":
			continue  # the game drops these onto the ground when they load (layout_world.gd)
		var sink := float(p.get("sink", 0.15))
		var gap := float(pos[1]) + sink - g
		if absf(gap) >= 25.0:
			bad_props.append({"i": i, "group": p.get("group", ""), "model": str(p.get("model", "")).get_file(), "pos": pos, "gap_m": snappedf(gap, 0.1), "why": "floats %.0f m above the ground" % gap if gap > 0 else "buried %.0f m under the ground" % -gap})
	for i: int in (d.get("blocks", []) as Array).size():
		var b: Dictionary = d["blocks"][i]
		var pos: Array = b.get("pos", [0, 0, 0])
		var size: Array = b.get("size", [2, 2, 2])
		var g := _g(float(pos[0]), float(pos[2]))
		if is_nan(g):
			continue
		var grp := str(b.get("group", ""))
		if bool(b.get("snap", false)):
			var gap := float(pos[1]) - (g + float(b.get("y_off", 0.0)))
			if absf(gap) >= 25.0:
				bad_blocks.append({"i": i, "group": grp, "pos": pos, "gap_m": snappedf(gap, 0.1), "why": "set to sit on the ground but %.0f m %s it" % [absf(gap), "above" if gap > 0 else "below"]})
		else:
			var bottom := float(pos[1]) - float(size[1]) * 0.5
			var high_ok := false
			for k: String in HIGH_OK:
				if grp.contains(k):
					high_ok = true
			if bottom - g > 3.0 and not high_ok:
				bad_blocks.append({"i": i, "group": grp, "pos": pos, "gap_m": snappedf(bottom - g, 0.1), "why": "bottom %.0f m above the ground" % (bottom - g)})
			elif float(pos[1]) + float(size[1]) * 0.5 < g - 0.5:
				bad_blocks.append({"i": i, "group": grp, "pos": pos, "gap_m": snappedf(float(pos[1]) + float(size[1]) * 0.5 - g, 0.1), "why": "fully under the ground"})
	# the land
	var holes: Array = []
	var spikes: Array = []
	var step := 16.0
	var n := 0
	var x := -4088.0
	while x < 4088.0:
		var z := -4088.0
		var prev := NAN
		while z < 4088.0:
			var h := _g(x, z)
			n += 1
			if is_nan(h):
				if holes.size() < 400:
					holes.append([x, z])
			elif not is_nan(prev) and absf(h - prev) > 40.0:
				if spikes.size() < 400:
					spikes.append([x, z, snappedf(h - prev, 0.1)])
			prev = h
			z += step
		x += step
		if int(x) % 512 == 0:
			await get_tree().process_frame
	var res := {"props_checked": (d.get("props", []) as Array).size(), "blocks_checked": (d.get("blocks", []) as Array).size(),
		"bad_props": bad_props, "bad_blocks": bad_blocks, "land_samples": n, "holes": holes, "spikes": spikes}
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var f := FileAccess.open(OUT + "/map_sweep.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(res, " "))
	f.close()
	print("SWEEP props %d bad %d | blocks %d bad %d | land %d samples, holes %d, spikes %d" % [res["props_checked"], bad_props.size(), res["blocks_checked"], bad_blocks.size(), n, holes.size(), spikes.size()])
	for e: Variant in (bad_props + bad_blocks).slice(0, 25):
		print("SWEEP ", JSON.stringify(e))
	# pictures of the worst few
	var worst: Array = (bad_props + bad_blocks)
	worst.sort_custom(func(a: Variant, b: Variant) -> bool: return absf(float((a as Dictionary).get("gap_m", 0))) > absf(float((b as Dictionary).get("gap_m", 0))))
	var cam := Camera3D.new()
	cam.far = 6000.0
	hub.add_child(cam)
	cam.current = true
	var player: Node3D = hub.get_node_or_null("Player")
	var k := 0
	for e: Variant in worst.slice(0, 6):
		var pos: Array = (e as Dictionary)["pos"]
		var target := Vector3(float(pos[0]), float(pos[1]), float(pos[2]))
		var eye := target + Vector3(40, 18, 40)
		eye.y = maxf(eye.y, _g(eye.x, eye.z) + 3.0)
		cam.global_position = eye
		cam.look_at(target, Vector3.UP)
		for _f in 90:
			if player:
				player.global_position = Vector3(eye.x, _g(eye.x, eye.z) + 1.0, eye.z)
			await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("%s/worst_%d.png" % [OUT, k]))
		k += 1
	print("SWEEP DONE")
	get_tree().quit()
