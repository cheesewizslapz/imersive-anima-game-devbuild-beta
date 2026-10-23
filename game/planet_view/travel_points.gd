class_name AnimaTravelPoints
extends RefCounted
## Travel points of the alien Earth (Claude, Oct 11, 2026): a small data API listing the walkable regions, the
## scene to load for each, and where a traveller arrives, so a portal or the holotable UI can send the player there.
##
## Use (all static, no instance needed):
##   AnimaTravelPoints.region_ids()                  -> ["hub", "nile", "skyspine", "hollowmaw"]   # regions (Oct 11)
##   AnimaTravelPoints.get_region("nile")            -> Dictionary (see REGIONS)
##   AnimaTravelPoints.list_regions()                -> Array of Dictionaries (with "id")
##   AnimaTravelPoints.arrival_transform("nile")     -> Transform3D (spawn point + facing) in that scene's world
##   AnimaTravelPoints.scene_path("nile")            -> the scene to change to ("world_scene" if set, else "scene")
##   AnimaTravelPoints.region_for_place("sefarrun")  -> "nile" (places.json id -> region id, "" if none)
##   AnimaTravelPoints.planet_direction("nile")      -> unit Vector3 on the globe (AnimaGlobe convention)
##   AnimaTravelPoints.nearest_region(lat, lon)      -> region id closest on the planet
##   AnimaTravelPoints.travel(get_tree(), "nile")    -> changes scene; the new scene can read pending_arrival()
##
## Coordinates: each region scene has its own world origin (hub: the garage interior floor centre; nile: the
## Sefarrun settlement centre). Arrival positions are on the ground (feet); yaw is Godot rotation.y in degrees
## (0 = facing -Z / north). Planet lat/lon and uv follow world_data/out/planet (equirectangular).

## The glass door near the Sparring Grounds (voidroom, Oct 12): where it stands, and where you land coming back out.
const VOID_DOOR_X := 14.0
const VOID_DOOR_Z := 64.0
const VOID_DOOR_YAW := 180.0           ## the door's opening faces this way (Godot yaw; 180 = toward the clearing, -Z... see README)
const VOID_DOOR_LANDING_X := 14.0
const VOID_DOOR_LANDING_Z := 59.5
const VOID_DOOR_LANDING_YAW := 0.0

const REGIONS := {
	"hub": {
		"name": "Anima Hub",
		"alien_name": "Anima Hub clearing (Glowcanopy Jungle)",
		"earth_analogue": "Manaus / central Amazon",
		"place_id": "hub",
		"scene": "res://world_data/region.tscn",
		"world_scene": "res://scenes/hub/hub_main.tscn",   # the assembled hub (Oct 11)
		"arrival": {"position": Vector3(0.0, 0.0, 26.0), "yaw_deg": 0.0,
			"note": "clearing centre, facing north toward the garage's big door"},
		"spawn_points": {
			"clearing_centre": {"position": Vector3(0.0, 0.0, 26.0), "yaw_deg": 0.0},
			"garage_floor": {"position": Vector3(0.0, 0.0, 0.0), "yaw_deg": 180.0},
			"void_door": {"position": Vector3(VOID_DOOR_LANDING_X, 0.0, VOID_DOOR_LANDING_Z), "yaw_deg": VOID_DOOR_LANDING_YAW},   # voidroom (Oct 12): by the glass door near the Sparring Grounds
			"gazebo_holotable": {"position": Vector3(-14.24, 0.0, 36.68), "yaw_deg": -53.13},   # gazebo v2 (Oct 12): on the deck by the floor projector (2.2 m from the centre), facing the clearing
			# build-1-40 A2 (Oct 20): the adventure's start and the three opening graves, from canon terrain_fit.json
			# (survey_xyz; the home uses proposed_finished_floor_y). Yaw 0 faces -Z: at home, toward OPEN_HOME_TABLE.
			"opening_home": {"position": Vector3(-1496.0, -14.125, 904.0), "yaw_deg": 0.0},
			"opening_grave_home": {"position": Vector3(-1484.0, -14.356, 936.0), "yaw_deg": 0.0},
			"opening_grave_camp": {"position": Vector3(-1412.0, -18.51, 989.0), "yaw_deg": 0.0},
			"opening_grave_road": {"position": Vector3(-1284.0, -19.914, 1086.0), "yaw_deg": 0.0},
		},
		"planet": {"lat": -2.6488, "lon": -60.0044, "uv": Vector2(0.3333, 0.5147)},
		"size_m": Vector2(4096, 4096),
		"water_y": -38.0,
		"origin_note": "garage origin (interior floor centre) = world (0, 0, 0); region heights - 60 m",
	},
	"nile": {
		"name": "Sefarrun",
		"alien_name": "Sefarrun on the Lumen River (Coral Salt Dunes)",
		"earth_analogue": "Giza / Cairo on the Nile",
		"place_id": "sefarrun",
		"scene": "res://world_data_nile/region_nile.tscn",
		"world_scene": "res://scenes/regions/nile_main.tscn",   # travel (Oct 11): region 2 on the region shell (was res://world_data_nile/nile_world.tscn)
		"arrival": {"position": Vector3(-575.0, 14.0, -48.0), "yaw_deg": 78.0,
			"note": "Traveller's Landing pad on the causeway, facing the pyramid plateau"},
		"spawn_points": {
			"travellers_landing": {"position": Vector3(-575.0, 14.0, -48.0), "yaw_deg": 78.0},
			"settlement_plaza": {"position": Vector3(0.0, 0.0, 0.0), "yaw_deg": -90.0},
			"plateau_east_rim": {"position": Vector3(-949.0, 38.0, -145.0), "yaw_deg": -98.7},
			"harbour_mole_head": {"position": Vector3(217.7, -5.0, 50.0), "yaw_deg": -85.8},
			"escarpment_rim": {"position": Vector3(1741.9, 55.54, -120.0), "yaw_deg": 90.5},
		},
		"planet": {"lat": 28.9917, "lon": 31.0073, "uv": Vector2(0.586131, 0.338935)},
		"size_m": Vector2(4096, 4096),
		"water_y": -8.0,
		"origin_note": "settlement centre (main plaza) = world (0, 0, 0); region heights - 112 m",
	},
	# regions (Oct 11): region 3 (from region_skyspine's travel_entry_skyspine.gd), on the region shell
	"skyspine": {
		"name": "Skyspine",
		"alien_name": "The Skyspine above Stillglass Tarn (Pearl Spire Peaks)",
		"earth_analogue": "Mount Everest and the Khumbu valley, Himalaya",
		"place_id": "skyspine",
		"scene": "res://world_data_skyspine/region_skyspine.tscn",
		"world_scene": "res://scenes/regions/skyspine_main.tscn",   # regions (Oct 11): on the region shell (was res://world_data_skyspine/skyspine_world.tscn)
		"arrival": {"position": Vector3(-540.0, 200.00, 900.0), "yaw_deg": -17.5,
			"note": "the Landing: the cliff monastery's round travel pad on the spur tip, facing the Skyspine"},
		"spawn_points": {
			"monastery_pad": {"position": Vector3(-540.0, 200.00, 900.0), "yaw_deg": -17.5},
			"village_square": {"position": Vector3(-673.0, 214.00, 899.0), "yaw_deg": 90.0},
			"west_ridge_knife": {"position": Vector3(-1130.0, 711.40, -605.0), "yaw_deg": -53.3},
			"lake_south_shore": {"position": Vector3(-40.0, 2.12, 285.0), "yaw_deg": -5.8},
			"moraine_crest": {"position": Vector3(-238.0, 13.40, -250.0), "yaw_deg": -34.3},
			"falls_alcove": {"position": Vector3(560.0, 44.08, -66.0), "yaw_deg": -75.7},
			"gorge_rim": {"position": Vector3(-40.0, -56.12, 1420.0), "yaw_deg": 164.6},
			"hanging_valley": {"position": Vector3(900.0, 266.84, -98.0), "yaw_deg": 92.8},
			"lake_ice": {"position": Vector3(0.0, 0.00, 0.0), "yaw_deg": 0.0},
		},
		"planet": {"lat": 27.8039, "lon": 87.2678, "uv": Vector2(0.742411, 0.345534)},
		"size_m": Vector2(4096, 4096),
		"water_y": 0.0,
		"origin_note": "frozen lake centre on the ice = world (0, 0, 0); region heights value x 0.04 - 400 m; planet metres = 4400 + 3.0 x world y",
	},
	# regions (Oct 11): region 4 (from region_hollowmaw's travel_points_hollowmaw_entry.gd.txt), on the region shell
	"hollowmaw": {
		"name": "The Hollowmaw",
		"alien_name": "The Hollowmaw (Saffron Whisper Steppe)",
		"earth_analogue": "Grand Canyon",
		"place_id": "hollowmaw",
		"scene": "res://world_data_hollowmaw/region_hollowmaw.tscn",
		"world_scene": "res://scenes/regions/hollowmaw_main.tscn",   # regions (Oct 11): on the region shell (was res://world_data_hollowmaw/hollowmaw_world.tscn)
		"arrival": {"position": Vector3(40.00, 731.07, 872.00), "yaw_deg": -9.1,
			"note": "Maw's Edge lookout: the travel pad on the tip of the south rim's lookout point, facing across the canyon toward the Glimmerfall"},
		"spawn_points": {
			"maws_edge_lookout": {"position": Vector3(40.00, 731.07, 872.00), "yaw_deg": -9.1},
			"north_rim_point": {"position": Vector3(40.00, 797.35, -1308.00), "yaw_deg": -180.0},
			"tealshale_overlook": {"position": Vector3(103.70, 214.95, 271.40), "yaw_deg": 20.9},
			"ripple_beach": {"position": Vector3(51.14, 1.21, 53.94), "yaw_deg": -45.6},
			"glimmerfall_pool": {"position": Vector3(287.00, 11.19, -128.90), "yaw_deg": -1.6},
			"travertine_terraces": {"position": Vector3(306.00, 77.81, -255.50), "yaw_deg": 167.2},
			"lantern_butte_top": {"position": Vector3(953.00, 561.94, 488.00), "yaw_deg": 70.2},
			"east_rim_edge": {"position": Vector3(1300.00, 728.81, 972.00), "yaw_deg": 61.4},
		},
		"planet": {"lat": 36.9246, "lon": -111.7951, "uv": Vector2(0.189458, 0.294864)},
		"size_m": Vector2(4096, 4096),
		"water_y": 0.0,
		"origin_note": "river surface at the region centre = world (0, 0, 0); region heights - 1397 m",
	},
}

## Side places (voidroom, Oct 12): scenes reached by the same portal that are not regions of the planet. They answer
## has_region / get_region / scene_path / arrival_transform like a region, but are NOT in region_ids() / list_regions(),
## so the maps, the planet view, the holotable and the waypoint lists never show them (they have no "planet").
const SIDE_PLACES := {
	"voidroom": {
		"name": "The Void Hall",
		"alien_name": "A hall of black glass with other skies inside",
		"earth_analogue": "",
		"blurb": "Step through the glass.",
		"place_id": "",
		"scene": "res://scenes/dungeon/void_room_test.tscn",
		"world_scene": "res://scenes/dungeon/void_room_test.tscn",
		# on the fight floor, west of the middle, facing the far end (the boss step)
		"arrival": {"position": Vector3(-6.0, 0.12, 0.0), "yaw_deg": -90.0, "note": "the fight floor, facing the far end"},
		"spawn_points": {},
	},
}

## Set by travel() just before the scene changes; the arriving scene reads it (and clears it).
static var _pending := {}


static func region_ids() -> PackedStringArray:
	return PackedStringArray(REGIONS.keys())


static func has_region(id: String) -> bool:
	return REGIONS.has(id) or SIDE_PLACES.has(id)


static func get_region(id: String) -> Dictionary:
	return REGIONS.get(id, SIDE_PLACES.get(id, {}))


static func list_regions() -> Array:
	var out := []
	for id: String in REGIONS:   # travel (Oct 11): typed, so --debug runs print no warning
		var d: Dictionary = REGIONS[id].duplicate(true)
		d["id"] = id
		out.append(d)
	return out


static func scene_path(id: String) -> String:
	var r := get_region(id)
	if r.is_empty():
		return ""
	return r["world_scene"] if String(r.get("world_scene", "")) != "" else r["scene"]


## Spawn transform in the region scene's world coordinates. spawn = "" uses the main arrival point.
static func arrival_transform(id: String, spawn: String = "") -> Transform3D:
	var r := get_region(id)
	if r.is_empty():
		return Transform3D.IDENTITY
	var a: Dictionary = r["arrival"]
	if spawn != "" and r.get("spawn_points", {}).has(spawn):
		a = r["spawn_points"][spawn]
	return Transform3D(Basis(Vector3.UP, deg_to_rad(float(a["yaw_deg"]))), a["position"])


static func region_for_place(place_id: String) -> String:
	for id: String in REGIONS:   # travel (Oct 11): typed, so --debug runs print no warning
		if REGIONS[id]["place_id"] == place_id:
			return id
	return ""


## Unit direction on the globe for a region (same convention as AnimaGlobe.lat_lon_to_dir).
static func planet_direction(id: String) -> Vector3:
	var r := get_region(id)
	if r.is_empty() or not r.has("planet"):
		return Vector3.ZERO
	var la := deg_to_rad(float(r["planet"]["lat"]))
	var lo := deg_to_rad(float(r["planet"]["lon"]))
	return Vector3(cos(la) * sin(lo), sin(la), cos(la) * cos(lo))


static func nearest_region(lat_deg: float, lon_deg: float) -> String:
	var best := ""
	var best_d := 1e9
	var la := deg_to_rad(lat_deg)
	var lo := deg_to_rad(lon_deg)
	var p := Vector3(cos(la) * sin(lo), sin(la), cos(la) * cos(lo))
	for id: String in REGIONS:   # travel (Oct 11): typed, so --debug runs print no warning
		var d := p.angle_to(planet_direction(id))
		if d < best_d:
			best_d = d
			best = id
	return best


## Change to the region's scene. The new scene (or the player) calls pending_arrival() to find where to stand.
static func travel(tree: SceneTree, id: String, spawn: String = "") -> Error:
	var path := scene_path(id)
	if path == "" or not ResourceLoader.exists(path):
		push_warning("AnimaTravelPoints: no scene for region '%s' (%s)" % [id, path])
		return ERR_DOES_NOT_EXIST
	_pending = {"region": id, "spawn": spawn, "transform": arrival_transform(id, spawn)}
	return tree.change_scene_to_file(path)


## The arrival requested by the last travel() call ({} if none); clears it.
static func pending_arrival() -> Dictionary:
	var p := _pending
	_pending = {}
	return p
