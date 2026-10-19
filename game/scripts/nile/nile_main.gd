class_name NileMain
extends RegionShell
## Region 2, Sefarrun on the Lumen River (nile assembly, Oct 11, 2026): the root script of
## scenes/regions/nile_main.tscn (made by tools/build_nile.gd). Everything the region shell does (arrival, beacon,
## HUD, settings, Terrain3D camera) plus, when the region starts:
##  - the plant knobs for this region (FloraChunk is shared with the hub): density from the project setting
##    anima/flora/density or the command line (--preview = 25 %, --density=0.5), reach = the whole region
##  - the townsfolk's lines (data/nile/sayings_nile.json) merged into the sayings book before anyone talks
##  - --night / --day on the command line snap the time of day (the capture tour and tests use them)
##  - the parsed plant and city files are freed once every chunk has built itself (memory)

const SAYINGS := "res://data/nile/sayings_nile.json"

## Plants drawn (0..1); -1 = from the project setting / command line.
@export var flora_density: float = -1.0


func _enter_tree() -> void:
	super._enter_tree()
	var dens := float(ProjectSettings.get_setting("anima/flora/density", 1.0))
	for a: String in OS.get_cmdline_user_args():
		if a == "--preview":
			dens = 0.25
		elif a.begins_with("--density="):
			dens = clampf(a.trim_prefix("--density=").to_float(), 0.0, 1.0)
	if flora_density >= 0.0:
		dens = flora_density
	if has_meta(&"flora_density"):
		dens = float(get_meta(&"flora_density"))
	FloraChunk.density = dens
	FloraChunk.max_radius = 100000.0
	FloraChunk.centre = Vector3.ZERO
	GrassPatch.density_scale = maxf(dens, 0.2)
	merge_sayings()


static func merge_sayings() -> void:
	if not FileAccess.file_exists(SAYINGS):
		return
	var extra: Variant = JSON.parse_string(FileAccess.get_file_as_string(SAYINGS))
	if extra is Dictionary and (extra as Dictionary).has("kinds"):
		SayingsBook.shared().kinds.merge((extra as Dictionary)["kinds"], true)


func _ready() -> void:
	super._ready()
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	FloraChunk.clear_cache()
	for a: String in OS.get_cmdline_user_args():
		if a == "--night" and day_night:
			day_night.snap_to(1.0)
		elif a == "--day" and day_night:
			day_night.snap_to(0.0)


func _exit_tree() -> void:
	NileTint.clear_cache()


## Point Terrain3D at another camera (the capture tour uses this).
func set_terrain_camera(cam: Camera3D) -> void:
	for t: Node in find_children("*", "Terrain3D", true, false):
		t.call("set_camera", cam)
