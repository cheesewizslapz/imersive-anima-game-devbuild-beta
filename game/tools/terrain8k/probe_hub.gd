extends SceneTree
## terrain8k (Oct 12, 2026): headless probe of the hub's terrain setup. Loads the hub scene, waits, prints the
## live terrain shader parameters, the terrain data (regions, height range), the camera far plane, the fog, the
## backdrop and the memory monitors, plus the load time. Read-only; used for the before/after numbers.
## Run: godot --headless --path <proj> --script res://tools/terrain8k/probe_hub.gd

const KEYS := ["water_level", "high_height", "snow_height", "snow_max_slope", "rock_slope", "biome_map_mode",
	"biome_map_origin", "biome_map_size", "biome_map_strength", "color_map_strength", "clearing_strength"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var m0 := Performance.get_monitor(Performance.MEMORY_STATIC)
	var v0 := Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)
	var t0 := Time.get_ticks_msec()
	var ps: PackedScene = load("res://scenes/hub/hub_main.tscn")
	var hub := ps.instantiate()
	hub.set_meta(&"no_batching", true)
	get_root().add_child(hub)
	var t1 := Time.get_ticks_msec()
	for i in 10:
		await process_frame
	var t2 := Time.get_ticks_msec()
	print("PROBE load_ms instantiate=%d ready+10frames=%d" % [t1 - t0, t2 - t0])
	var t: Node = hub.get_node("Terrain/Terrain3D")
	var data: Object = t.get("data")
	print("PROBE regions=", data.call("get_region_count"), " height_range=", data.call("get_height_range"), " locations=", data.call("get_region_locations"))
	var mat: Object = t.get("material")
	for k: String in KEYS:
		print("PROBE param ", k, " = ", mat.call("get_shader_param", k))
	print("PROBE world_background=", mat.get("world_background"))
	var cam := get_root().get_viewport().get_camera_3d()
	if cam:
		print("PROBE camera ", cam.get_path(), " far=", cam.far, " near=", cam.near)
	var we := hub.get_node_or_null("Sky/WorldEnvironment") as WorldEnvironment
	if we and we.environment:
		var e := we.environment
		print("PROBE fog_enabled=", e.fog_enabled, " fog_mode=", e.fog_mode, " density=", e.fog_density, " depth_begin=", e.fog_depth_begin, " depth_end=", e.fog_depth_end, " sky_affect=", e.fog_sky_affect, " vol=", e.volumetric_fog_enabled)
	for n: Node in hub.get_children():
		if n.name.to_lower().contains("backdrop"):
			print("PROBE backdrop node ", n.name, " ", n.get_class(), " children=", n.get_child_count())
	print("PROBE mem_static_MB=%.1f (+%.1f) video_MB=%.1f (+%.1f) texture_MB=%.1f buffer_MB=%.1f" % [
		Performance.get_monitor(Performance.MEMORY_STATIC) / 1e6, (Performance.get_monitor(Performance.MEMORY_STATIC) - m0) / 1e6,
		Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1e6, (Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) - v0) / 1e6,
		Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1e6, Performance.get_monitor(Performance.RENDER_BUFFER_MEM_USED) / 1e6])
	quit(0)
