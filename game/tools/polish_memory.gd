extends SceneTree
## Memory check (hub_polish, Oct 11, 2026): loads the hub as the game does (full plant density unless
## --density= is given), waits for the bounce-light bake and a few frames, then prints Godot's own memory
## monitors and the biggest users it can name. Needs a renderer for the video-memory numbers:
##   godot --path . --script res://tools/polish_memory.gd -- [--density=1.0]
## Prints MEM lines.

const HUB := "res://scenes/hub/hub_main.tscn"


func _initialize() -> void:
	_main.call_deferred()


func _mb(v: float) -> String:
	return "%.1f MB" % (v / 1048576.0)


func _snap(label: String) -> void:
	print("MEM %-28s static %s (peak %s) | video %s = textures %s + buffers %s | objects %d, resources %d, nodes %d" % [label,
		_mb(Performance.get_monitor(Performance.MEMORY_STATIC)), _mb(Performance.get_monitor(Performance.MEMORY_STATIC_MAX)),
		_mb(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)), _mb(Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED)),
		_mb(Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED)), int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)), int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT))])


func _main() -> void:
	var dens := 1.0
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--density="):
			dens = a.trim_prefix("--density=").to_float()
	for _i in 3:
		await process_frame
	_snap("empty engine")
	var ps: PackedScene = load(HUB)
	_snap("scene file loaded")
	var hub := ps.instantiate() as Node3D
	hub.set_meta(&"flora_density", dens)
	root.add_child(hub)
	_snap("hub in the tree")
	var waited := 0
	while hub.get("bake_finished") != true and waited < 600:
		await process_frame
		waited += 1
	for _i in 4:
		await process_frame
	_snap("running (after bake)")
	# the parsed plant files (FloraChunk's cache). With the polish, hub_main.gd frees them once every chunk is
	# built; then they are loaded again here to see what holding them costs. Without it, they are freed here.
	var left := FloraChunk._files.size()
	var before := Performance.get_monitor(Performance.MEMORY_STATIC)
	var rows := 0
	var n := 0
	if left == 0:
		for f: String in DirAccess.get_files_at("res://data/flora"):
			if f.ends_with(".json"):
				var d: Dictionary = FloraChunk._load("res://data/flora/" + f)
				n += 1
				for k: String in d.get("chunks", {}):
					rows += (d["chunks"][k] as Array).size()
		var after := Performance.get_monitor(Performance.MEMORY_STATIC)
		print("MEM plant files cached while running: none (freed at start). Holding all %d files (%d plant rows) would cost %s" % [n, rows, _mb(after - before)])
		FloraChunk.clear_cache()
	else:
		FloraChunk.clear_cache()
		await process_frame
		var after2 := Performance.get_monitor(Performance.MEMORY_STATIC)
		print("MEM plant files cached while running: %d files; freeing them gives back %s" % [left, _mb(before - after2)])
	await process_frame
	# Terrain3D's maps (kept on the CPU and copied to the GPU)
	var terr := hub.get_node_or_null(^"Terrain/Terrain3D")
	var data: Object = terr.get("data") if terr else null
	if data:
		var regions: Array = data.call("get_regions_all").values() if data.has_method("get_regions_all") else []
		var bytes := 0
		for r: Object in regions:
			for m: String in ["height_map", "control_map", "color_map"]:
				var img := r.get(m) as Image
				if img:
					bytes += img.get_data_size()
		print("MEM Terrain3D: %d regions, height+control+colour maps %s (CPU copy; the GPU holds the same again)" % [regions.size(), _mb(bytes)])
	_snap("after dropping the cache")
	quit(0)
