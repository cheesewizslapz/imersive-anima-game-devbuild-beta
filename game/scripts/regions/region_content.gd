class_name RegionContent
extends Node3D
## Root of a region's content scene (scenes/regions/<region>_content.tscn, made by tools/build_regions.gd;
## regions_assembly, Oct 11, 2026): plants, creatures and props of one walkable region.
## When the region starts it sets the plant knobs before the plant chunks build themselves (the hub sets them
## for itself in hub_main.gd, so each scene gets its own): density from Project Settings > Anima > flora/density
## (or --preview / --density=0.5 on the command line, or RegionContent.density_override from a test), every
## chunk of the region is built (the draw distances keep far plants cheap), and the parsed plant files are freed
## once every chunk has built itself.

## Set by tests and the capture tool before travelling (-1 = use the project setting / command line).
static var density_override: float = -1.0

@export var region_id: String = ""
## Where the plant chunks are measured from (the arrival pad).
@export var flora_centre: Vector3 = Vector3.ZERO
## Chunks further than this from flora_centre are skipped (the region is 4 km square: all of it by default).
@export var flora_reach: float = 100000.0


func _enter_tree() -> void:
	var dens := float(ProjectSettings.get_setting("anima/flora/density", 1.0))
	for a: String in OS.get_cmdline_user_args():
		if a == "--preview":
			dens = 0.25
		elif a.begins_with("--density="):
			dens = clampf(a.trim_prefix("--density=").to_float(), 0.0, 1.0)
	if density_override >= 0.0:
		dens = density_override
	FloraChunk.density = dens
	FloraChunk.max_radius = flora_reach
	FloraChunk.centre = flora_centre


func _ready() -> void:
	FloraChunk.clear_cache()   # every plant chunk has built itself: free the parsed plant files (memory)
