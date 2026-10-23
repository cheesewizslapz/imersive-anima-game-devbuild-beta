class_name AnimaTravel
extends RefCounted
## Travel between the hub and the planet's regions (travel helper, Oct 11, 2026). All static, no instance needed.
##
##   AnimaTravel.go(get_tree(), "nile")      plays the portal moment, loads the region in the background,
##                                           changes scene and puts the player at the arrival point
##   AnimaTravel.is_busy()                   true while a portal is running (a second go() is ignored)
##   AnimaTravel.current_region(get_tree())  "hub", "nile", ... for the scene being played ("" if unknown)
##   AnimaTravel.region_info("nile")         the travel_points entry plus places.json words (description, landmark)
##   AnimaTravel.distance_km("hub", "nile")  great-circle distance on the planet (Earth-sized)
##
## Where regions live and where you arrive: planet_view/travel_points.gd (AnimaTravelPoints). Adding a region is
## one entry there plus one scene built on scenes/regions/region_shell.tscn (see the travel README).
##
## Who puts the player down after the scene change: a RegionShell scene does it itself (it reads
## AnimaTravelPoints.pending_arrival() and sets arrival_handled); for any other scene (the hub) the portal does it.

const PLACES_PATH := "res://planet_view/textures/places.json"
const PLANET_RADIUS_KM := 6371.0

## The portal that is running now (null when nobody is travelling).
static var portal: TravelPortal = null
## Set to true by a scene that placed the player itself (RegionShell); the portal then leaves arrival alone.
static var arrival_handled: bool = false
## The arrival in progress in the new scene (the portal waits for it to settle before fading in).
static var arrival: TravelArrival = null
## Region the last trip went to ("" before the first trip).
static var last_region: String = ""

static var _places: Dictionary = {}


## Start the portal moment toward a region (spawn = "" uses its main arrival point). False if already
## travelling, the region is unknown or it is the region you are in.
static func go(tree: SceneTree, region_id: String, spawn: String = "") -> bool:
	if tree == null or is_busy():
		return false
	if not AnimaTravelPoints.has_region(region_id):
		push_warning("AnimaTravel: unknown region '%s'" % region_id)
		return false
	if region_id == current_region(tree) and spawn == "":
		return false
	# build-1-40 B1: the one travel gate while an adventure is entered (map, holotable, beacons, void doors and saves
	# all come through here); only trips the Campaign approves (or the way back into its world) go ahead.
	var camp := tree.root.get_node_or_null(^"Campaign")
	if camp != null and bool(camp.call("is_active")) and not bool(camp.call("travel_allowed", region_id, spawn, current_region(tree))):
		return false
	var p := TravelPortal.new()
	p.name = "TravelPortal"
	tree.root.add_child(p)
	portal = p
	p.start(region_id, spawn)
	return true


static func is_busy() -> bool:
	return portal != null and is_instance_valid(portal)


## The region of the scene being played: the scene's "region_id" meta (RegionShell sets it), else the region whose
## scene file it is.
static func current_region(tree: SceneTree) -> String:
	if tree == null or tree.current_scene == null:
		return ""
	var s := tree.current_scene
	if s.has_meta(&"region_id"):
		return str(s.get_meta(&"region_id"))
	var path := s.scene_file_path
	for id: String in AnimaTravelPoints.region_ids():
		var r := AnimaTravelPoints.get_region(id)
		if path != "" and (path == AnimaTravelPoints.scene_path(id) or path == str(r.get("world_scene", "")) or path == str(r.get("scene", ""))):
			return id
	return ""


## travel_points entry + "id" + the words from places.json for its place ("description", "landmark", "biome").
static func region_info(region_id: String) -> Dictionary:
	var d: Dictionary = AnimaTravelPoints.get_region(region_id).duplicate(true)
	if d.is_empty():
		return d
	d["id"] = region_id
	var place := place_info(str(d.get("place_id", "")))
	for k: String in ["description", "landmark", "biome"]:
		if place.has(k):
			d[k] = place[k]
	return d


## One place from places.json ({} if missing).
static func place_info(place_id: String) -> Dictionary:
	if _places.is_empty() and FileAccess.file_exists(PLACES_PATH):
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACES_PATH))
		if js is Dictionary and (js as Dictionary).has("places"):
			for p: Variant in (js as Dictionary)["places"]:
				if p is Dictionary:
					_places[str((p as Dictionary).get("id", ""))] = p
	return _places.get(place_id, {})


static func distance_km(a: String, b: String) -> float:
	var da := AnimaTravelPoints.planet_direction(a)
	var db := AnimaTravelPoints.planet_direction(b)
	if da == Vector3.ZERO or db == Vector3.ZERO:
		return 0.0
	return da.angle_to(db) * PLANET_RADIUS_KM


## "28.99° N, 31.01° E" for a region.
static func lat_lon_text(region_id: String) -> String:
	var r := AnimaTravelPoints.get_region(region_id)
	if r.is_empty() or not r.has("planet"):
		return ""
	var la: float = float(r["planet"]["lat"])
	var lo: float = float(r["planet"]["lon"])
	return "%.2f° %s, %.2f° %s" % [absf(la), "N" if la >= 0.0 else "S", absf(lo), "E" if lo >= 0.0 else "W"]
