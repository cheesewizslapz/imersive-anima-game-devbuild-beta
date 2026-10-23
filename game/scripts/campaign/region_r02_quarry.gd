extends Node3D
## Lantern Quarry, R02 (build-1-40 D1, 2026-10-20, PROVISIONAL). One hub module, mounted from scripts/hub_main.gd
## _ready with one line AFTER the homestead and BEFORE the npc spawner (the spawner settles the quarry's markers and
## the miner's token against these colliders three physics frames after it builds):
##   preload("res://scripts/campaign/region_r02_quarry.gd").mount(self)   # build-1-40 D1: Lantern Quarry (R02) and the S77 theft camp
## Light mode (Tyler 2026-10-20: no asset building or new imports): greybox geometry plus the art track's already
## imported set-dressing and props. Every model is a labelled stand-in or unaccepted art.
## What it builds (world geometry, always; quest hooks act only in an adventure):
##   - the quarry bowl around the D01 entrance (canon terrain_fit D01, the door dungeon_instance.gd puts there): a
##     terraced cut face (faces 24 / 32 / 40 m from the door, 7 / 12.5 / 18 m above the highest ground under each
##     segment, 8 m ledges) and a spoil ridge stepping back down behind it (11 and 5.5 m, out to 55 m), footings 2 m
##     below the lowest ground, on a 200 degree arc behind the door, so the door reads as an adit into the face; the
##     open mouth faces the canon grave (GRAVE_D01). Segments follow the real terrain (no flat pad). One mesh (five
##     strata surfaces, triplanar procedural-noise stone) and one static body of boxes.
##   - inside the bowl: the art lift frame, stacked cut-stone blocks, crates, a sorting bench, lamps (the "lantern"
##     quarry) and the S27 dangerous workface (loose rock at the face foot, warning posts); boulder clusters on both
##     sides of the mouth as sightline breaks; the old haul track (packed earth, path-edge stones) from the door past
##     the S27 working marks toward the R01 road, with a spur to the grave.
##   - enclosure and height outside the face and around the mouth: layered flora with the R02 look (PROVISIONAL
##     reskin choice): the hub's "wacky" trees as reskinned by the art track (crystal leaf, giant mushroom, tube coral,
##     fan palm, lantern twist) as the tall layer, titan buttress giants, mid umbrellas, ferns and jungle shrubs,
##     glowcaps and flowers, rocks on slopes and fallen logs. MultiMesh per cluster with visibility ranges.
##   - GRAVE_D01: marker stone, lamp and canon OPEN_GRAVE_REST (8 s uninterrupted rest heals to full; nothing else).
##   - the S77 theft camp on dry ground on the quarry road east of Old Crown Ford (canon site P01 is the ford water):
##     tents, a fire, Ketta's stamped load and the route record, ringed by a small layered wood.
## Quest hooks (canon order S77, S78, S27):
##   - ENC_S77_THEFT_CAMP (S77_2) and ENC_S27_WORKFACE (S27_2) never auto-start at their canon sites (P01 is water; D01
##     is the door); this module starts them at the camp and at the workface (EncounterDirector.set_auto(false) +
##     activate()) when the record is active and the player is within ENCOUNTER_M.
##   - two-item hand-overs to Ketta (S77_3 load + route record, S78_3 crate + marker): QuestRunner counts one distinct
##     item per deliver event and the dialogue sends one event, so the hand-over credits the other item(s) in the same
##     exchange (record_progress hook). S78_3's personal marker is the one OBJ_MINER_TOKEN recovery (canon OP_OBJ08:
##     "one recovery can satisfy both accounts"): it is credited when quarry_marker_returned is set (S27_3).
## S78_1 (goto D01), S78_2 (the D01 rooms) and S27_1 (goto the marks) need nothing here: QuestRunner, the spawner and
## dungeon_instance.gd report them.

const InteractionScript := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const NpcSpawner := preload("res://scripts/campaign/npc_spawner.gd")
const SELF_PATH := "res://scripts/campaign/region_r02_quarry.gd"
const NODE_NAME := "LanternQuarryR02"
const ART := "res://data/campaign/art_manifest.json"
const SITE := "D01"
const GRAVE := "GRAVE_D01"
## Fallbacks when QuestRunner cannot place a site (the same numbers as terrain_fit and placements.json).
const D01_FALLBACK := Vector3(1784.0, -73.138, 1416.0)
const GRAVE_FALLBACK := Vector3(1800.0, -71.98, 1400.0)
## PROVISIONAL: the theft camp hint (world x, z), 480 m east of P01 on the quarry road, 220 m beyond SET01's last block.
const CAMP_HINT := Vector2(-560.0, 1290.0)
## PROVISIONAL: the S27 workface (offset from the D01 door, x east, z south) and the miner's token beside it.
const WORKFACE_LOCAL := Vector2(0.0, 17.0)
const TOKEN_LOCAL := Vector2(5.2, 19.3)
## encounter -> the record it serves
const ENCOUNTERS := {"ENC_S77_THEFT_CAMP": "S77_2", "ENC_S27_WORKFACE": "S27_2"}
const ENCOUNTER_M := 70.0
const HANDOVER := {"S77_3": ["OP_OBJ06", "OP_OBJ07"], "S78_3": ["OP_OBJ09", "OP_OBJ08"]}
const MARKER_ITEM := "OP_OBJ08"
const MARKER_FLAG := "quarry_marker_returned"
const TURN_IN := "NPC003"
const REST_S := 8.0
const POLL_S := 0.5
## Cut-face tiers, contiguous rings: x = inner radius, y = depth, z = height above the highest ground under the segment.
## The first three step up from the bowl (ledges 8 m wide at 7 and 12.5 m); the last two step the spoil ridge back down.
const TIERS: Array[Vector3] = [Vector3(24.0, 8.0, 7.0), Vector3(32.0, 8.0, 12.5), Vector3(40.0, 5.0, 18.0),
	Vector3(45.0, 5.0, 11.0), Vector3(50.0, 5.0, 5.5)]
const TIER_COLOURS: Array[Color] = [Color(0.74, 0.66, 0.54), Color(0.66, 0.6, 0.52), Color(0.57, 0.53, 0.48),
	Color(0.6, 0.56, 0.49), Color(0.52, 0.5, 0.44)]
## The face arc in degrees: offset = r * (cos a, sin a) in world (x, z); the mouth is the rest (230 -> 390).
const FACE_FROM := 30.0
const FACE_TO := 230.0
const SEG_DEG := 10.0
const FOOTING_M := 2.0
## The old haul track (offsets from the door) and the spur to the grave.
const TRACK: Array[Vector2] = [Vector2(4.0, -4.0), Vector2(-4.0, -16.0), Vector2(-16.0, -34.0), Vector2(-40.0, -52.0),
	Vector2(-80.0, -58.0), Vector2(-130.0, -50.0)]
const SPUR: Array[Vector2] = [Vector2(4.0, -4.0), Vector2(13.0, -13.0)]
const TRACK_HW := 2.0
## Scatter classes (as settlement_ford.gd): spacing to their own kind, keep-out pads, steepest ground, visibility.
const KINDS := {
	"giant": {"space": 9.0, "pad_line": 4.5, "pad_spot": 4.0, "slope": 26.0, "vis": 560.0, "shadow": true, "col": "trunk"},
	"tall": {"space": 6.5, "pad_line": 4.0, "pad_spot": 3.5, "slope": 30.0, "vis": 480.0, "shadow": true, "col": "trunk"},
	"mid": {"space": 4.5, "pad_line": 3.0, "pad_spot": 3.0, "slope": 30.0, "vis": 240.0, "shadow": false, "col": "thin"},
	"shrub": {"space": 1.5, "pad_line": 2.0, "pad_spot": 1.6, "slope": 34.0, "vis": 120.0, "shadow": false, "col": ""},
	"ground": {"space": 0.8, "pad_line": 1.8, "pad_spot": 1.2, "slope": 36.0, "vis": 60.0, "shadow": false, "col": ""},
	"rock": {"space": 5.0, "pad_line": 3.0, "pad_spot": 3.0, "slope": 50.0, "vis": 300.0, "shadow": true, "col": "box"},
	"boulder": {"space": 7.0, "pad_line": 3.5, "pad_spot": 4.5, "slope": 50.0, "vis": 420.0, "shadow": true, "col": "box"},
	"log": {"space": 6.0, "pad_line": 3.2, "pad_spot": 3.0, "slope": 22.0, "vis": 160.0, "shadow": true, "col": "box"},
}
const GIANTS: Array[String] = ["ENV_RS_tree_titan_buttress_a_Woodland", "ENV_RS_tree_titan_buttress_b_Woodland"]
const TALLS: Array[String] = ["ENV_RS_tree_crystal_leaf_Woodland", "ENV_RS_tree_giant_mushroom_a_Woodland",
	"ENV_RS_tree_lantern_twist_a_Woodland", "ENV_RS_tree_tube_coral_Woodland", "ENV_RS_tree_giant_mushroom_b_Woodland",
	"ENV_RS_tree_fan_palm_a_Woodland", "ENV_RS_tree_lantern_twist_b_Woodland", "ENV_WL_TallVinePillar"]
const MIDS: Array[String] = ["ENV_WL_MidUmbrella", "ENV_RS_tree_lantern_twist_a_Woodland", "ENV_RS_tree_crystal_leaf_Woodland"]
const SHRUBS: Array[String] = ["ENV_WL_FiddleFern", "ENV_RS_shrub_jungle_teal_Woodland", "ENV_WL_GiantHeartLeaf", "ENV_RS_shrub_jungle_green_Woodland"]
const GROUNDS: Array[String] = ["ENV_WL_GlowcapCluster", "ENV_RS_flower_orb_Woodland", "ENV_WL_BellFlower", "ENV_RS_flower_spiral_Woodland"]
const ROCKS: Array[String] = ["ENV_WL_RockOutcrop", "ENV_RS_rock_medium_outcrop_Woodland"]
const LOGS: Array[String] = ["ENV_WL_FallenLog", "ENV_WL_RootArch"]

var built: bool = false
var build_ms: int = 0
## Counts for the test and the report: wall segments, wall heights, flora per kind, props, colliders, track metres ...
var stats: Dictionary = {}
var centre: Vector3 = D01_FALLBACK            ## the D01 door (terrain_fit survey)
var workface: Vector3 = Vector3.ZERO          ## where ENC_S27_WORKFACE starts
var camp: Vector3 = Vector3.ZERO              ## where ENC_S77_THEFT_CAMP starts (Vector3.ZERO: no dry spot found)
var grave_rest: Node3D = null
var encounter_spots: Dictionary = {}          ## encounter id -> Vector3 where it was started (tests)
var credited: Array[String] = []              ## "<record>:<item>" hand-over credits made here (tests)
var rests_completed: int = 0
var missing_assets: Array[String] = []
var notes: Array[String] = []
var last_error: String = ""

var _art: Dictionary = {}              ## asset name or id -> runtime path
var _scenes: Dictionary = {}
var _boxes: Dictionary = {}
var _parts: Dictionary = {}
var _mats: Dictionary = {}
var _lines: Array[Dictionary] = []     ## keep-outs: {a: Vector2, b: Vector2, hw: float}
var _spots: Array[Vector2] = []        ## keep-outs: markers, objects, the grave, the door front
var _arcs: Array[Vector3] = []         ## keep-outs: wall rings around the door: x = r0, y = r1 (radii), z = unused
var _occ: Dictionary = {}
var _mm: Dictionary = {}
var _bodies: Dictionary = {}
var _poll: float = 0.0
var _rest: Dictionary = {}
var _crediting: bool = false


static func mount(host: Node) -> Node3D:
	var have := host.get_node_or_null(NodePath(NODE_NAME)) as Node3D
	if have:
		return have
	var s := load(SELF_PATH) as GDScript
	var n := s.new() as Node3D
	host.add_child(n)
	return n


func _ready() -> void:
	name = NODE_NAME
	top_level = true
	global_transform = Transform3D.IDENTITY
	build()
	_disable_auto.call_deferred()
	var qr := get_node_or_null(^"/root/QuestRunner")
	if qr and qr.has_signal("record_progress") and not qr.is_connected("record_progress", _on_record_progress):
		qr.connect("record_progress", _on_record_progress)


# --- data, assets, ground ----------------------------------------------------------------------------------------------

static func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _load_art() -> void:
	var a: Variant = _json(ART)
	if not (a is Dictionary):
		return
	for r: Variant in (a as Dictionary).get("rows", []):
		var d: Dictionary = r
		var p := str(d.get("runtime_path", ""))
		if p == "":
			continue
		_art[str(d.get("asset_name", p.get_file().get_basename()))] = p
		_art[str(d.get("id", ""))] = p


func _packed(asset: String) -> PackedScene:
	if _scenes.has(asset):
		return _scenes[asset] as PackedScene
	var ps: PackedScene = null
	var p := str(_art.get(asset, ""))
	if p != "" and ResourceLoader.exists(p):
		ps = load(p) as PackedScene
	if ps == null and not missing_assets.has(asset):
		missing_assets.append(asset)
	_scenes[asset] = ps
	return ps


func _box(asset: String) -> AABB:
	if _boxes.has(asset):
		return _boxes[asset] as AABB
	var out := AABB(Vector3(-0.5, 0.0, -0.5), Vector3.ONE)
	var first := true
	for pr: Array in _mesh_parts(asset):
		var bb: AABB = (pr[1] as Transform3D) * (pr[0] as Mesh).get_aabb()
		out = bb if first else out.merge(bb)
		first = false
	_boxes[asset] = out
	return out


## [Mesh, transform relative to the scene root] for every MeshInstance3D of an asset (instanced once, then freed).
func _mesh_parts(asset: String) -> Array:
	if _parts.has(asset):
		return _parts[asset] as Array
	var out: Array = []
	var ps := _packed(asset)
	if ps != null:
		var n := ps.instantiate() as Node3D
		if n != null:
			for m: Node in n.find_children("*", "MeshInstance3D", true, false):
				var mi := m as MeshInstance3D
				if mi.mesh == null:
					continue
				var xf := Transform3D.IDENTITY
				var cur: Node = mi
				while cur != null and cur != n:
					if cur is Node3D:
						xf = (cur as Node3D).transform * xf
					cur = cur.get_parent()
				out.append([mi.mesh, xf])
			n.free()
	_parts[asset] = out
	return out


func _mat(key: String, c: Color, rough: float = 0.9, emit: float = 0.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	_mats[key] = m
	return m


## Cut stone: the strata colour over world-triplanar procedural noise (generated at runtime; no imported texture).
func _stone(key: String, c: Color, freq: float) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key] as StandardMaterial3D
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.95
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var fn := FastNoiseLite.new()
	fn.noise_type = FastNoiseLite.TYPE_CELLULAR
	fn.frequency = freq
	fn.seed = hash(key)
	var tex := NoiseTexture2D.new()
	tex.width = 256
	tex.height = 256
	tex.seamless = true
	tex.noise = fn
	var g := Gradient.new()
	g.set_color(0, Color(0.62, 0.6, 0.58))
	g.set_color(1, Color(1.0, 1.0, 1.0))
	tex.color_ramp = g
	m.albedo_texture = tex
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = Vector3(0.12, 0.12, 0.12)
	_mats[key] = m
	return m


func _ty(x: float, z: float) -> float:
	return RouteFollower.terrain_y(self, x, z)


func _ground(x: float, z: float, fallback: float) -> float:
	var t := _ty(x, z)
	return t if is_finite(t) else fallback


func _wet(x: float, z: float, t: float) -> bool:
	var w := NpcSpawner.water_y(self, x, z)
	if is_finite(w) and w > t - 0.05:
		return true
	return RouteFollower.below_canon_water(x, z, t)


func _slope(x: float, z: float) -> float:
	var hx := _ty(x + 1.0, z) - _ty(x - 1.0, z)
	var hz := _ty(x, z + 1.0) - _ty(x, z - 1.0)
	if not is_finite(hx) or not is_finite(hz):
		return 90.0
	return rad_to_deg(atan(maxf(absf(hx), absf(hz)) * 0.5))


## Terrain height at a dry spot no steeper than max_slope; NAN otherwise.
func _dry(x: float, z: float, max_slope: float) -> float:
	var t := _ty(x, z)
	if not is_finite(t) or _wet(x, z, t):
		return NAN
	if max_slope < 89.0 and _slope(x, z) > max_slope:
		return NAN
	return t


func _site(id: String) -> Variant:
	var qr := get_node_or_null(^"/root/QuestRunner")
	return qr.call("site_position", id) if qr else null


func _w(local: Vector2) -> Vector2:
	return Vector2(centre.x + local.x, centre.z + local.y)


static func _polar(r: float, deg: float) -> Vector2:
	return Vector2(cos(deg_to_rad(deg)), sin(deg_to_rad(deg))) * r


## Angle of a door-relative offset in degrees, 0..360.
static func _angle_of(local: Vector2) -> float:
	return fposmod(rad_to_deg(atan2(local.y, local.x)), 360.0)


static func _in_face_arc(deg: float) -> bool:
	var a := fposmod(deg, 360.0)
	return a >= FACE_FROM and a <= FACE_TO


# --- keep-outs and occupancy -----------------------------------------------------------------------------------------

static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p.distance_to(a + ab * t)


func _near_lines(p: Vector2, pad: float) -> bool:
	for l: Dictionary in _lines:
		if _seg_dist(p, l["a"] as Vector2, l["b"] as Vector2) < float(l["hw"]) + pad:
			return true
	return false


func _near_spots(p: Vector2, pad: float) -> bool:
	for s: Vector2 in _spots:
		if p.distance_to(s) < pad:
			return true
	return false


## Inside a wall ring of the face arc (plus a pad)?
func _in_walls(p: Vector2, pad: float) -> bool:
	var local := p - Vector2(centre.x, centre.z)
	if not _in_face_arc(_angle_of(local)):
		# the arc ends: keep the pad round the last segments too
		var r0 := local.length()
		for ring: Vector3 in _arcs:
			for end_deg: float in [FACE_FROM, FACE_TO]:
				var e := _polar((ring.x + ring.y) * 0.5, end_deg)
				if local.distance_to(e) < (ring.y - ring.x) * 0.5 + pad + 3.0 and r0 > ring.x - pad and r0 < ring.y + pad:
					return true
		return false
	var r := local.length()
	for ring: Vector3 in _arcs:
		if r > ring.x - pad and r < ring.y + pad:
			return true
	return false


func _cell(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / 8.0), floori(p.y / 8.0))


func _occupied(p: Vector2, body: float, kind: String, space: float) -> bool:
	var c := _cell(p)
	for dx: int in range(-2, 3):
		for dz: int in range(-2, 3):
			for e: Variant in _occ.get(c + Vector2i(dx, dz), []):
				var ea: Array = e
				var d := p.distance_to(ea[0] as Vector2)
				if d < body + float(ea[1]) or (str(ea[2]) == kind and d < space):
					return true
	return false


func _occupy(p: Vector2, body: float, kind: String) -> void:
	var c := _cell(p)
	if not _occ.has(c):
		_occ[c] = []
	(_occ[c] as Array).append([p, body, kind])


func _free_for(p: Vector2, kind: String) -> bool:
	var k: Dictionary = KINDS[kind]
	return not _near_lines(p, float(k["pad_line"])) and not _near_spots(p, float(k["pad_spot"])) and not _in_walls(p, 1.0)


## A dry, clear spot near `want` (rings out to 8 m); null when none.
func _spot_near(want: Vector2, rad: float, max_slope: float = 20.0) -> Variant:
	for ring: int in 11:
		var r := float(ring) * 0.8
		var n := 1 if ring == 0 else 6 + ring * 3
		for i: int in n:
			var a := TAU * float(i) / float(n)
			var p := want + Vector2(cos(a), sin(a)) * r
			var t := _dry(p.x, p.y, max_slope)
			if not is_finite(t) or _near_spots(p, rad + 0.5) or _near_lines(p, rad) or _in_walls(p, rad) or _occupied(p, rad, "prop", 0.0):
				continue
			_occupy(p, rad, "prop")
			return Vector3(p.x, t, p.y)
	return null


# --- instancing ----------------------------------------------------------------------------------------------------------

func _holder(nm: String) -> Node3D:
	var n := get_node_or_null(NodePath(nm)) as Node3D
	if n == null:
		n = Node3D.new()
		n.name = nm
		add_child(n)
	return n


func _vis(n: Node, vis_end: float, shadow: bool = true) -> void:
	for g: Node in n.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		gi.visibility_range_end = vis_end
		gi.visibility_range_end_margin = 12.0
		gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		if not shadow:
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A prop whose model box sits centred at (x, z) on the ground at at.y, turned by yaw (height > 0 scales to it).
func _fit(asset: String, at: Vector3, yaw: float, parent: Node3D, vis_end: float = 160.0, height: float = 0.0) -> Node3D:
	var ps := _packed(asset)
	if ps == null:
		return null
	var bb := _box(asset)
	var s := 1.0
	if height > 0.0 and bb.size.y > 0.01:
		s = height / bb.size.y
	var c := bb.get_center() * s
	var off := Basis(Vector3.UP, yaw) * Vector3(c.x, 0.0, c.z)
	var n := ps.instantiate() as Node3D
	if n == null:
		return null
	n.name = asset
	parent.add_child(n)
	n.global_transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(at.x - off.x, at.y - bb.position.y * s, at.z - off.z))
	_vis(n, vis_end)
	stats["props"] = int(stats.get("props", 0)) + 1
	return n


func _box_mesh(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, collide: bool, nm: String, yaw: float = 0.0, tilt: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	parent.add_child(mi)
	mi.global_transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt), pos)
	mi.visibility_range_end = 260.0
	if collide:
		var body := StaticBody3D.new()
		body.name = nm + "Body"
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		mi.add_child(body)
		stats["colliders"] = int(stats.get("colliders", 0)) + 1
	return mi


func _label(parent: Node3D, at: Vector3, text: String, range_m: float = 45.0) -> Label3D:
	var l := Label3D.new()
	l.name = "StandInLabel"
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.005
	l.font_size = 40
	l.outline_size = 10
	l.modulate = Color(1.0, 0.85, 0.2)
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.visibility_range_end = range_m
	parent.add_child(l)
	l.global_position = at
	return l


func _lamp(parent: Node3D, at: Vector3, energy: float = 1.4, range_m: float = 9.0) -> void:
	_fit("BUILD_01_LAMP", at, 0.0, parent, 180.0)
	var l := OmniLight3D.new()
	l.name = "QuarryLamp"
	l.light_color = Color(1.0, 0.72, 0.4)
	l.light_energy = energy
	l.omni_range = range_m
	l.distance_fade_enabled = true
	l.distance_fade_begin = 80.0
	l.distance_fade_length = 20.0
	parent.add_child(l)
	l.global_position = at + Vector3(0.0, 1.9, 0.0)
	l.add_to_group(&"lamps")
	stats["lamps"] = int(stats.get("lamps", 0)) + 1


# --- multimesh flora -------------------------------------------------------------------------------------------------

func _mm_add(cluster: String, asset: String, xf: Transform3D, vis: float, shadow: bool) -> void:
	var key := cluster + "|" + asset
	if not _mm.has(key):
		_mm[key] = {"asset": asset, "cluster": cluster, "xfs": [], "vis": vis, "shadow": shadow}
	((_mm[key] as Dictionary)["xfs"] as Array).append(xf)


func _flush_mm() -> void:
	var root := _holder("Flora")
	for key: String in _mm.keys():
		var e: Dictionary = _mm[key]
		var xfs: Array = e["xfs"]
		for pr: Array in _mesh_parts(str(e["asset"])):
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = pr[0] as Mesh
			mm.instance_count = xfs.size()
			for i: int in xfs.size():
				mm.set_instance_transform(i, (xfs[i] as Transform3D) * (pr[1] as Transform3D))
			var mmi := MultiMeshInstance3D.new()
			mmi.name = (str(e["cluster"]) + "_" + str(e["asset"])).validate_node_name()
			mmi.multimesh = mm
			mmi.visibility_range_end = float(e["vis"])
			mmi.visibility_range_end_margin = 15.0
			mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if bool(e["shadow"]) else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(mmi)
		stats["flora_instances"] = int(stats.get("flora_instances", 0)) + xfs.size()
	_mm.clear()


func _body(cluster: String) -> StaticBody3D:
	if _bodies.has(cluster):
		return _bodies[cluster] as StaticBody3D
	var b := StaticBody3D.new()
	b.name = ("Col_" + cluster).validate_node_name()
	_holder("Colliders").add_child(b)
	_bodies[cluster] = b
	return b


func _collider(cluster: String, shape: Shape3D, xf: Transform3D) -> void:
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_body(cluster).add_child(cs)
	cs.global_transform = xf
	stats["colliders"] = int(stats.get("colliders", 0)) + 1


## One flora / rock instance of `kind` at (x, z) when the ground and the keep-outs allow it. Returns true when placed.
func _plant(cluster: String, kind: String, asset: String, p: Vector2, height: float, yaw: float, check: bool = true) -> bool:
	var k: Dictionary = KINDS[kind]
	var t := _dry(p.x, p.y, float(k["slope"]))
	if not is_finite(t):
		return false
	if check and not _free_for(p, kind):
		return false
	var bb := _box(asset)
	if bb.size.y < 0.01:
		return false
	var s := height / bb.size.y
	var foot := maxf(bb.size.x, bb.size.z) * s * 0.5
	var body := 0.15
	match kind:
		"giant", "tall":
			body = clampf(height * 0.05, 0.45, 1.7) * 1.4
		"mid":
			body = 0.6
		"rock", "boulder", "log":
			body = foot * 0.8
		"shrub":
			body = clampf(foot * 0.5, 0.3, 1.0)
	if _occupied(p, body, kind, float(k["space"])):
		return false
	_occupy(p, body, kind)
	var sink := 0.25 if kind == "giant" or kind == "tall" or kind == "rock" or kind == "boulder" else 0.05
	if kind == "boulder":
		sink = height * 0.15
	var bs := Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s))
	var xf := Transform3D(bs, Vector3(p.x, t - sink - bb.position.y * s, p.y))
	_mm_add(cluster, asset, xf, float(k["vis"]), bool(k["shadow"]))
	stats["flora_" + kind] = int(stats.get("flora_" + kind, 0)) + 1
	match str(k["col"]):
		"trunk":
			var cy := CylinderShape3D.new()
			cy.radius = clampf(height * 0.05, 0.45, 1.7)
			cy.height = 6.0
			_collider(cluster, cy, Transform3D(Basis.IDENTITY, Vector3(p.x, t + 3.0 - sink, p.y)))
		"thin":
			var cy2 := CylinderShape3D.new()
			cy2.radius = 0.28
			cy2.height = 3.0
			_collider(cluster, cy2, Transform3D(Basis.IDENTITY, Vector3(p.x, t + 1.5, p.y)))
		"box":
			var bx := BoxShape3D.new()
			bx.size = Vector3(bb.size.x * s * 0.75, bb.size.y * s * 0.8, bb.size.z * s * 0.75)
			var c := bb.get_center() * s
			_collider(cluster, bx, Transform3D(Basis(Vector3.UP, yaw), Vector3(p.x, 0.0, p.y) + Basis(Vector3.UP, yaw) * Vector3(c.x, 0.0, c.z) + Vector3(0.0, t - sink + bx.size.y * 0.5, 0.0)))
	return true


## Scatters up to `count` instances of a kind in a ring sector around `c` (degrees a0 -> a1, may pass 360).
func _scatter(cluster: String, c: Vector2, r0: float, r1: float, a0: float, a1: float, count: int, kind: String, assets: Array[String], h0: float, h1: float, rng: RandomNumberGenerator) -> int:
	var placed := 0
	for i: int in count * 8:
		if placed >= count:
			break
		var a := deg_to_rad(lerpf(a0, a1, rng.randf()))
		var r := sqrt(lerpf(r0 * r0, r1 * r1, rng.randf()))
		var p := c + Vector2(cos(a), sin(a)) * r
		if kind == "rock" and rng.randf() < 0.6 and _slope(p.x, p.y) < 12.0:
			continue   # rocks favour slopes (art set_dressing: outcrops on slopes)
		if _plant(cluster, kind, assets[(placed + i) % assets.size()], p, lerpf(h0, h1, rng.randf()), rng.randf() * TAU):
			placed += 1
	return placed


func _seeded(key: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash(key)
	return r


# --- build -----------------------------------------------------------------------------------------------------------

func build() -> void:
	if built:
		return
	built = true
	var t0 := Time.get_ticks_msec()
	_load_art()
	var d: Variant = _site(SITE)
	centre = d if d is Vector3 else D01_FALLBACK
	if not (d is Vector3):
		notes.append("QuestRunner has no D01 site; the terrain_fit fallback was used")
	centre.y = _ground(centre.x, centre.z, centre.y)
	_keepouts()
	_face()
	_track()
	_bowl()
	_mouth()
	_rim()
	_grave()
	_camp()
	_flush_mm()
	build_ms = Time.get_ticks_msec() - t0
	stats["build_ms"] = build_ms
	stats["missing_assets"] = missing_assets.size()


## Keep-outs known before anything is placed: the track and spur, the door front, the grave, the quest spots.
func _keepouts() -> void:
	for pl: Array[Vector2] in [TRACK, SPUR]:
		for i: int in pl.size() - 1:
			_lines.append({"a": _w(pl[i]), "b": _w(pl[i + 1]), "hw": TRACK_HW})
	# the door and its approach (dungeon_instance's portal faces the grave)
	var g: Variant = _site(GRAVE)
	var gv: Vector3 = g if g is Vector3 else GRAVE_FALLBACK
	var door := Vector2(centre.x, centre.z)
	var face := (Vector2(gv.x, gv.z) - door).normalized()
	_lines.append({"a": door - face * 2.0, "b": door + face * 9.0, "hw": 4.5})
	_spots.append(Vector2(gv.x, gv.z))
	_spots.append(Vector2(gv.x + 2.2, gv.z))
	for local: Vector2 in [WORKFACE_LOCAL, TOKEN_LOCAL]:
		_spots.append(_w(local))
	var pd: Variant = _json("res://data/campaign/placements.json")
	if pd is Dictionary:
		for r: Variant in (pd as Dictionary).get("objects", []):
			var p: Variant = (r as Dictionary).get("pos")
			if p is Array and (p as Array).size() == 3:
				var v := Vector2(float((p as Array)[0]), float((p as Array)[2]))
				if v.distance_to(door) < 120.0 or v.distance_to(CAMP_HINT) < 60.0:
					_spots.append(v)
	for tier: Vector3 in TIERS:
		_arcs.append(Vector3(tier.x, tier.x + tier.y, 0.0))


## The terraced cut face: three tiers of box segments on the face arc, following the terrain.
func _face() -> void:
	var mesh := ArrayMesh.new()
	var body := _body("FACE")
	var top_max := 0.0
	var segs := 0
	for ti: int in TIERS.size():
		var tier: Vector3 = TIERS[ti]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rc := tier.x + tier.y * 0.5
		var n := ceili((FACE_TO - FACE_FROM) / SEG_DEG)
		var step := (FACE_TO - FACE_FROM) / float(n)
		var chord := 2.0 * (tier.x + tier.y) * sin(deg_to_rad(step * 0.5)) * 1.12
		for i: int in n:
			var a := FACE_FROM + step * (float(i) + 0.5)
			var u := _polar(1.0, a)
			var mid := _w(u * rc)
			var tang := Vector2(-u.y, u.x)
			var gmin := INF
			var gmax := -INF
			for k: Vector2 in [Vector2.ZERO, tang * chord * 0.5 + u * tier.y * 0.5, tang * chord * 0.5 - u * tier.y * 0.5,
					-tang * chord * 0.5 + u * tier.y * 0.5, -tang * chord * 0.5 - u * tier.y * 0.5]:
				var h := _ty(mid.x + k.x, mid.y + k.y)
				if is_finite(h):
					gmin = minf(gmin, h)
					gmax = maxf(gmax, h)
			if not is_finite(gmin):
				gmin = centre.y
				gmax = centre.y
			# a jagged top: every other segment a little lower (a cut face, not a city wall)
			var jag := 0.0 if i % 2 == 0 else -tier.z * 0.12
			var bottom := gmin - FOOTING_M
			var top := gmax + tier.z + jag
			var size := Vector3(chord, top - bottom, tier.y)
			var yaw := atan2(u.x, u.y)
			var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(mid.x, (top + bottom) * 0.5, mid.y))
			_add_box(st, xf, size)
			var cs := CollisionShape3D.new()
			var sh := BoxShape3D.new()
			sh.size = size
			cs.shape = sh
			body.add_child(cs)
			cs.global_transform = xf
			stats["colliders"] = int(stats.get("colliders", 0)) + 1
			top_max = maxf(top_max, top - centre.y)
			segs += 1
		st.generate_normals()
		st.commit(mesh)
		mesh.surface_set_material(ti, _stone("strata_%d" % ti, TIER_COLOURS[ti], 0.035 + 0.01 * float(ti)))
	var mi := MeshInstance3D.new()
	mi.name = "CutFace"
	mi.mesh = mesh
	mi.visibility_range_end = 1200.0
	_holder("Quarry").add_child(mi)
	stats["wall_segments"] = segs
	stats["wall_top_above_door_m"] = snappedf(top_max, 0.1)
	var lbl_at := _w(_polar(TIERS[0].x - 3.0, 250.0))
	_label(_holder("Quarry"), Vector3(lbl_at.x, _ground(lbl_at.x, lbl_at.y, centre.y) + 3.2, lbl_at.y),
		"GREYBOX: Lantern Quarry cut face (R02, provisional)", 60.0)


## Six faces of a box into a SurfaceTool (flat faces; normals generated afterwards).
func _add_box(st: SurfaceTool, xf: Transform3D, size: Vector3) -> void:
	var h := size * 0.5
	var c: Array[Vector3] = []
	for k: int in 8:
		c.append(xf * Vector3(h.x if (k & 1) != 0 else -h.x, h.y if (k & 2) != 0 else -h.y, h.z if (k & 4) != 0 else -h.z))
	var faces: Array[PackedInt32Array] = [PackedInt32Array([0, 2, 6, 4]), PackedInt32Array([1, 5, 7, 3]),
		PackedInt32Array([0, 4, 5, 1]), PackedInt32Array([2, 3, 7, 6]), PackedInt32Array([0, 1, 3, 2]), PackedInt32Array([4, 6, 7, 5])]
	for f: PackedInt32Array in faces:
		for idx: int in [0, 1, 2, 0, 2, 3]:
			st.add_vertex(c[f[idx]])


## The old haul track: a packed-earth ribbon on the terrain with path-edge stones.
func _track() -> void:
	var parent := _holder("Track")
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var metres := 0.0
	var stones := 0
	var stone_box := _box("ENV_WL_PathEdgeStones")
	for pl: Array[Vector2] in [TRACK, SPUR]:
		var pts: Array[Vector2] = []
		for i: int in pl.size() - 1:
			var a := _w(pl[i])
			var b := _w(pl[i + 1])
			var n := maxi(ceili(a.distance_to(b) / 2.0), 1)
			for k: int in n:
				pts.append(a.lerp(b, float(k) / float(n)))
			metres += a.distance_to(b)
		pts.append(_w(pl[pl.size() - 1]))
		for i: int in pts.size() - 1:
			var a2 := pts[i]
			var b2 := pts[i + 1]
			var dir := (b2 - a2).normalized()
			var side := Vector2(-dir.y, dir.x) * TRACK_HW
			var q: Array[Vector3] = []
			for p2: Vector2 in [a2 - side, a2 + side, b2 + side, b2 - side]:
				q.append(Vector3(p2.x, _ground(p2.x, p2.y, centre.y) + 0.06, p2.y))
			for idx: int in [0, 1, 2, 0, 2, 3]:
				st.add_vertex(q[idx])
			if i % 2 == 0 and stone_box.size.y > 0.01:
				var s := 0.45 / stone_box.size.y
				for sgn: float in [-1.0, 1.0]:
					var sp := a2 + side.normalized() * (TRACK_HW + 0.35) * sgn
					var t := _ty(sp.x, sp.y)
					if not is_finite(t) or _in_walls(sp, 0.3):
						continue
					_mm_add("TRACK", "ENV_WL_PathEdgeStones", Transform3D(Basis(Vector3.UP, atan2(dir.x, dir.y)).scaled(Vector3(s, s, s)),
						Vector3(sp.x, t - stone_box.position.y * s - 0.05, sp.y)), 90.0, false)
					stones += 1
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = "HaulTrack"
	mi.mesh = st.commit()
	var m := _mat("track", Color(0.44, 0.36, 0.27), 1.0)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	mi.visibility_range_end = 400.0
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	stats["track_m"] = roundi(metres)
	stats["edge_stones"] = stones


## Inside the bowl: the lift frame, cut-stone stacks, crates, a sorting bench, lamps, the S27 workface.
func _bowl() -> void:
	var parent := _holder("Bowl")
	var rng := _seeded("D01_BOWL")
	var to_door := func(at: Vector3) -> float: return atan2(centre.x - at.x, centre.z - at.z)
	var lift: Variant = _spot_near(_w(_polar(19.0, 160.0)), 2.2, 24.0)
	if lift is Vector3:
		_fit("BUILD_01_LIFT_FRAME", lift as Vector3, float(to_door.call(lift)), parent, 260.0, 7.5)
		_label(parent, (lift as Vector3) + Vector3(0, 8.4, 0), "STAND-IN: quarry lift frame (art track, not accepted)", 50.0)
	var stone := _stone("cut_blocks", Color(0.78, 0.7, 0.58), 0.08)
	for want: Vector2 in [_polar(17.0, 115.0), _polar(17.0, 200.0), _polar(15.0, 140.0)]:
		var base: Variant = _spot_near(_w(want), 2.0, 22.0)
		if not (base is Vector3):
			continue
		var b3: Vector3 = base
		var yaw := rng.randf() * TAU
		var levels := 2 + rng.randi() % 2
		for lv: int in levels:
			for k: int in 3 - lv:
				var off := Basis(Vector3.UP, yaw) * Vector3((float(k) - float(2 - lv) * 0.5) * 1.55, 0.0, 0.0)
				var sz := Vector3(1.45, 1.1, 1.2)
				_box_mesh(parent, b3 + off + Vector3(0.0, 0.55 + 1.1 * float(lv) - 0.1, 0.0), sz, stone, true, "CutBlock", yaw + rng.randf_range(-0.08, 0.08))
		stats["block_stacks"] = int(stats.get("block_stacks", 0)) + 1
	for want2: Vector2 in [_polar(15.0, 175.0), _polar(14.0, 182.0), _polar(16.0, 60.0)]:
		var cp: Variant = _spot_near(_w(want2), 0.9, 24.0)
		if cp is Vector3:
			_fit("BUILD_01_STORAGE_CHEST", cp as Vector3, rng.randf() * TAU, parent, 120.0)
	var bench: Variant = _spot_near(_w(_polar(14.0, 135.0)), 1.6, 20.0)
	if bench is Vector3:
		_fit("BUILD_01_WORKBENCH", bench as Vector3, float(to_door.call(bench)), parent, 120.0)
	for la: Vector2 in [_polar(20.0, 290.0), _polar(20.0, 340.0), _polar(18.0, 82.0), _polar(19.0, 190.0)]:
		var lp: Variant = _spot_near(_w(la), 0.6, 30.0)
		if lp is Vector3:
			_lamp(parent, lp as Vector3)
	# the S27 workface: loose rock fallen at the foot of the face, warning posts, a pick left in the rubble
	var wf := _w(WORKFACE_LOCAL)
	workface = Vector3(wf.x, _ground(wf.x, wf.y, centre.y), wf.y)
	var loose := 0
	for i: int in 24:
		if loose >= 7:
			break
		var p := _w(_polar(rng.randf_range(20.5, 23.0), rng.randf_range(55.0, 115.0)))
		if p.distance_to(_w(TOKEN_LOCAL)) < 3.0 or p.distance_to(wf) < 4.0:
			continue
		if _plant("WORKFACE", "rock", ROCKS[i % 2], p, rng.randf_range(0.9, 2.2), rng.randf() * TAU, false):
			loose += 1
	stats["workface_loose_rock"] = loose
	var red := _mat("warning_cloth", Color(0.75, 0.16, 0.1), 0.8)
	var post := _mat("post", Color(0.42, 0.31, 0.2))
	for a: float in [70.0, 92.0, 112.0]:
		var pp := _w(_polar(13.5, a))
		var t := _ground(pp.x, pp.y, centre.y)
		_box_mesh(parent, Vector3(pp.x, t + 0.9, pp.y), Vector3(0.14, 1.8, 0.14), post, true, "WarningPost")
		_box_mesh(parent, Vector3(pp.x, t + 1.55, pp.y), Vector3(0.55, 0.32, 0.04), red, false, "WarningCloth", deg_to_rad(a))
	_label(parent, workface + Vector3(0, 2.8, 0), "STAND-IN: the dangerous workface (S27)", 45.0)
	var pick: Variant = _spot_near(_w(_polar(18.5, 98.0)), 0.5, 30.0)
	if pick is Vector3:
		_fit("TOOL_01_PICK", (pick as Vector3) + Vector3(0, 0.05, 0), rng.randf() * TAU, parent, 60.0, 0.35)


## Boulder clusters on both sides of the mouth (sightline breaks) and the mouth's layered flora.
func _mouth() -> void:
	var c := Vector2(centre.x, centre.z)
	var rng := _seeded("D01_MOUTH")
	_scatter("MOUTH_W", c, 26.0, 42.0, 262.0, 300.0, 5, "boulder", ROCKS, 3.5, 7.0, rng)
	_scatter("MOUTH_E", c, 26.0, 42.0, 335.0, 380.0, 5, "boulder", ROCKS, 3.5, 7.0, rng)
	# the cut ends of the face and ridge, softened by spoil boulders
	_scatter("END_W", c, 28.0, 58.0, 231.0, 250.0, 5, "boulder", ROCKS, 4.0, 8.0, rng)
	_scatter("END_E", c, 28.0, 58.0, 10.0, 29.0, 5, "boulder", ROCKS, 4.0, 8.0, rng)
	_scatter("MOUTH", c, 36.0, 95.0, 232.0, 392.0, 6, "giant", GIANTS, 22.0, 32.0, rng)
	_scatter("MOUTH", c, 32.0, 95.0, 232.0, 392.0, 16, "tall", TALLS, 9.0, 16.0, rng)
	_scatter("MOUTH", c, 30.0, 90.0, 232.0, 392.0, 22, "mid", MIDS, 5.5, 9.5, rng)
	_scatter("MOUTH", c, 30.0, 90.0, 232.0, 392.0, 6, "rock", ROCKS, 2.0, 4.2, rng)
	_scatter("MOUTH", c, 34.0, 90.0, 232.0, 392.0, 3, "log", LOGS, 1.0, 1.6, rng)
	_scatter("MOUTH", c, 26.0, 85.0, 232.0, 392.0, 170, "shrub", SHRUBS, 1.1, 2.6, rng)
	_scatter("MOUTH", c, 24.0, 70.0, 232.0, 392.0, 150, "ground", GROUNDS, 0.35, 0.7, rng)


## Behind the spoil ridge: boulders at its foot and the quarry rim wood (the face reads against a wall of trees).
func _rim() -> void:
	var c := Vector2(centre.x, centre.z)
	var rng := _seeded("D01_RIM")
	_scatter("RIM_FOOT", c, 56.0, 61.0, 25.0, 235.0, 8, "boulder", ROCKS, 2.5, 5.0, rng)
	_scatter("RIM", c, 58.0, 100.0, 20.0, 240.0, 12, "giant", GIANTS, 24.0, 34.0, rng)
	_scatter("RIM", c, 57.0, 100.0, 20.0, 240.0, 24, "tall", TALLS, 10.0, 18.0, rng)
	_scatter("RIM", c, 57.0, 95.0, 20.0, 240.0, 22, "mid", MIDS, 5.5, 9.5, rng)
	_scatter("RIM", c, 57.0, 95.0, 20.0, 240.0, 10, "rock", ROCKS, 2.2, 4.8, rng)
	_scatter("RIM", c, 60.0, 95.0, 20.0, 240.0, 4, "log", LOGS, 1.0, 1.6, rng)
	_scatter("RIM", c, 57.0, 90.0, 20.0, 240.0, 180, "shrub", SHRUBS, 1.1, 2.6, rng)
	_scatter("RIM", c, 57.0, 80.0, 20.0, 240.0, 110, "ground", GROUNDS, 0.35, 0.7, rng)


# --- GRAVE_D01 and OPEN_GRAVE_REST -------------------------------------------------------------------------------------

func _grave() -> void:
	var parent := _holder("Grave")
	var p: Variant = _site(GRAVE)
	var g: Vector3 = p if p is Vector3 else GRAVE_FALLBACK
	var at := Vector2(g.x + 2.2, g.z)   # beside the respawn point, never on it
	var t := _ground(at.x, at.y, g.y)
	_fit("ENV_RS_rock_medium_outcrop_Woodland", Vector3(at.x, t - 0.15, at.y), 0.4, parent, 220.0, 1.8)
	_lamp(parent, Vector3(at.x - 0.9, _ground(at.x - 0.9, at.y + 1.0, t), at.y + 1.0), 0.9, 6.0)
	var rng := _seeded(GRAVE)
	for k: int in 8:
		var a := TAU * float(k) / 8.0 + rng.randf() * 0.4
		var q := at + Vector2(cos(a), sin(a)) * rng.randf_range(1.2, 2.2)
		_plant("GRAVE", "ground", GROUNDS[k % 2], q, 0.45, rng.randf() * TAU, false)
	_label(parent, Vector3(at.x, t + 2.6, at.y), "STAND-IN: %s waygrave" % GRAVE, 35.0)
	var it: Node3D = InteractionScript.Interactable.new("REST_" + GRAVE, "rest", "the waygrave (rest 8 s)")
	it.set_meta(&"campaign_owned", true)
	parent.add_child(it)
	it.global_position = Vector3(at.x - 0.6, t + 0.6, at.y - 0.6)
	it.set("on_use", func(pl: Node3D) -> void: begin_rest(pl))
	grave_rest = it


# --- the S77 theft camp ----------------------------------------------------------------------------------------------

func _camp() -> void:
	var parent := _holder("TheftCamp")
	var sp: Variant = null
	# the hint first, then rings out to 48 m for a dry, gentle spot
	for ring: int in 7:
		for k: int in maxi(ring * 8, 1):
			var a := TAU * float(k) / float(maxi(ring * 8, 1))
			var want := CAMP_HINT + Vector2(cos(a), sin(a)) * float(ring) * 8.0
			var ok := true
			for probe: Vector2 in [Vector2.ZERO, Vector2(5, 0), Vector2(-5, 0), Vector2(0, 5), Vector2(0, -5)]:
				if not is_finite(_dry(want.x + probe.x, want.y + probe.y, 16.0)):
					ok = false
					break
			if ok:
				sp = Vector3(want.x, _ty(want.x, want.y), want.y)
				break
		if sp is Vector3:
			break
	if not (sp is Vector3):
		last_error = "no dry ground for the S77 theft camp within 48 m of %s" % str(CAMP_HINT)
		notes.append(last_error)
		push_warning("region_r02_quarry: " + last_error)
		return
	camp = sp
	var c2 := Vector2(camp.x, camp.z)
	_spots.append(c2)
	var rng := _seeded("S77_CAMP")
	var canvas := _mat("canvas", Color(0.56, 0.5, 0.38), 0.95)
	var post := _mat("post", Color(0.42, 0.31, 0.2))
	# two lean-to tents (greybox), facing the fire
	for i: int in 2:
		var a := deg_to_rad(40.0 + 140.0 * float(i))
		var tp := c2 + Vector2(cos(a), sin(a)) * 5.5
		var tt := _ground(tp.x, tp.y, camp.y)
		var yaw := atan2(c2.x - tp.x, c2.y - tp.y)
		_box_mesh(parent, Vector3(tp.x, tt + 1.0, tp.y), Vector3(3.2, 0.06, 2.6), canvas, false, "TentRoof", yaw, deg_to_rad(-38.0))
		_box_mesh(parent, Vector3(tp.x, tt + 0.8, tp.y) + Basis(Vector3.UP, yaw) * Vector3(0, 0, 1.0), Vector3(0.1, 1.6, 0.1), post, true, "TentPole")
		_spots.append(tp)
	# the fire: a ring of stones, embers, a low light
	for k: int in 7:
		var a2 := TAU * float(k) / 7.0
		_plant("CAMP", "ground", "ENV_WL_PathEdgeStones", c2 + Vector2(cos(a2), sin(a2)) * 0.9, 0.3, a2, false)
	_box_mesh(parent, Vector3(camp.x, camp.y + 0.1, camp.z), Vector3(0.7, 0.18, 0.7), _mat("embers", Color(1.0, 0.42, 0.12), 0.6, 2.5), false, "Embers")
	var fire := OmniLight3D.new()
	fire.name = "CampFire"
	fire.light_color = Color(1.0, 0.55, 0.25)
	fire.light_energy = 1.6
	fire.omni_range = 9.0
	fire.distance_fade_enabled = true
	fire.distance_fade_begin = 70.0
	fire.distance_fade_length = 20.0
	parent.add_child(fire)
	fire.global_position = camp + Vector3(0, 0.8, 0)
	# Ketta's stamped load and the quarry route record
	var load_at: Variant = _spot_near(c2 + Vector2(-3.5, 2.5), 1.2, 22.0)
	if load_at is Vector3:
		for k2: int in 3:
			_fit("BUILD_01_STORAGE_CHEST", (load_at as Vector3) + Vector3(float(k2) * 0.9 - 0.9, 0.0, 0.0), rng.randf_range(-0.2, 0.2), parent, 120.0)
		_label(parent, (load_at as Vector3) + Vector3(0, 1.6, 0), "STAND-IN: Ketta's stamped load (S77)", 35.0)
	var rec_at: Variant = _spot_near(c2 + Vector2(3.0, 3.0), 0.8, 22.0)
	if rec_at is Vector3:
		var r3: Vector3 = rec_at
		_box_mesh(parent, r3 + Vector3(0, 0.9, 0), Vector3(0.12, 1.8, 0.12), post, true, "RecordPost")
		_box_mesh(parent, r3 + Vector3(0, 1.45, 0.08), Vector3(0.7, 0.5, 0.04), _mat("notice", Color(0.9, 0.86, 0.72)), false, "RouteRecord")
		_label(parent, r3 + Vector3(0, 2.2, 0), "STAND-IN: quarry route record (S77)", 35.0)
	_label(parent, camp + Vector3(0, 3.4, 0), "GREYBOX: the S77 theft camp (provisional site)", 60.0)
	# a small layered wood around the camp (enclosure)
	_scatter("CAMP", c2, 12.0, 40.0, 0.0, 360.0, 3, "giant", GIANTS, 20.0, 28.0, rng)
	_scatter("CAMP", c2, 10.0, 40.0, 0.0, 360.0, 6, "tall", TALLS, 8.0, 14.0, rng)
	_scatter("CAMP", c2, 9.0, 36.0, 0.0, 360.0, 8, "mid", MIDS, 5.0, 8.5, rng)
	_scatter("CAMP", c2, 9.0, 36.0, 0.0, 360.0, 4, "rock", ROCKS, 1.8, 3.6, rng)
	_scatter("CAMP", c2, 10.0, 36.0, 0.0, 360.0, 2, "log", LOGS, 1.0, 1.5, rng)
	_scatter("CAMP", c2, 8.0, 34.0, 0.0, 360.0, 60, "shrub", SHRUBS, 1.0, 2.4, rng)
	_scatter("CAMP", c2, 7.0, 30.0, 0.0, 360.0, 40, "ground", GROUNDS, 0.35, 0.7, rng)
	stats["camp"] = [snappedf(camp.x, 0.1), snappedf(camp.y, 0.01), snappedf(camp.z, 0.1)]


# --- quest hooks -----------------------------------------------------------------------------------------------------

func _director() -> Node:
	var drops := get_node_or_null(^"/root/Drops")
	return drops.call("encounters") as Node if drops and drops.has_method("encounters") else null


## The quest encounters this module starts never auto-start at their canon sites (P01 water, the D01 door).
func _disable_auto() -> void:
	var ed := _director()
	if ed:
		for eid: String in ENCOUNTERS.keys():
			ed.call("set_auto", eid, false)


func _where(eid: String) -> Vector3:
	return camp if eid == "ENC_S77_THEFT_CAMP" else workface


func _hud() -> Node:
	var scene := get_tree().current_scene if is_inside_tree() else null
	return scene.get("hud") as Node if scene and scene.get("hud") is Node else null


func _flash(text: String) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 2.5)


## A deliver step of a two-item hand-over moved by one item: the other item(s) go over in the same exchange.
func _on_record_progress(rid: String, _cur: int, _need: int) -> void:
	if HANDOVER.has(rid) and not _crediting:
		_credit_rest(rid)


func _credit_rest(rid: String) -> void:
	var qr := get_node_or_null(^"/root/QuestRunner")
	if qr == null:
		return
	var q := rid.get_slice("_", 0)
	if str(qr.call("current_record", q)) != rid:
		return
	_crediting = true
	for item: String in HANDOVER[rid]:
		var done: Array = (qr.call("entry", q) as Dictionary).get("done", [])
		if str(qr.call("current_record", q)) != rid or done.has(item):
			continue
		if item == MARKER_ITEM and not _flag(MARKER_FLAG):
			_flash("Ketta still needs the worker's personal marker from the quarry workface (S27).")
			continue
		_credit(qr, rid, item)
	_crediting = false


func _credit(qr: Node, rid: String, item: String) -> bool:
	var moved: Array = qr.call("notify", "deliver", {"npc": TURN_IN, "role": TURN_IN, "item": item, "event_id": "d1:handover:%s:%s" % [rid, item]})
	if moved.has(rid):
		credited.append("%s:%s" % [rid, item])
		return true
	return false


func _flag(f: String) -> bool:
	var c := get_node_or_null(^"/root/Campaign")
	return c != null and bool(c.call("flag", f))


func _process(delta: float) -> void:
	if not _rest.is_empty():
		_tick_rest(delta)
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	var c := get_node_or_null(^"/root/Campaign")
	var qr := get_node_or_null(^"/root/QuestRunner")
	if c == null or qr == null or not bool(c.call("is_active")):
		return
	# S78_3: the one marker recovery (S27_3 sets quarry_marker_returned) also answers S78's account
	if str(qr.call("current_record", "S78")) == "S78_3" and _flag(MARKER_FLAG):
		var done: Array = (qr.call("entry", "S78") as Dictionary).get("done", [])
		if not done.has(MARKER_ITEM) and not _crediting:
			_crediting = true
			if _credit(qr, "S78_3", MARKER_ITEM):
				_flash("Ketta has the worker's marker: it answers the quarry account too.")
			_crediting = false
	var ed := _director()
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if ed == null or p == null:
		return
	var active: Array = qr.call("active_records")
	for eid: String in ENCOUNTERS.keys():
		ed.call("set_auto", eid, false)
		var spot := _where(eid)
		if spot == Vector3.ZERO or not active.has(str(ENCOUNTERS[eid])) or bool(ed.call("is_encounter_resolved", eid)):
			continue
		if RouteFollower._flat(p.global_position, spot) <= ENCOUNTER_M:
			var got: Array = ed.call("activate", eid, spot)
			if not got.is_empty():
				encounter_spots[eid] = spot


# --- OPEN_GRAVE_REST (canon: an optional 8 s uninterrupted rest heals to full; it grants nothing else) -----------------

func _combat_of(p: Node3D) -> Node:
	return p.get_node_or_null(^"combat") if p else null


func begin_rest(p: Node3D) -> bool:
	var cmb := _combat_of(p)
	var c := get_node_or_null(^"/root/Campaign")
	if cmb == null or c == null or not bool(c.call("is_active")) or not _rest.is_empty() or bool(cmb.get("knocked")):
		return false
	if float(cmb.call("seconds_since_combat")) < 3.0:
		_flash("You cannot rest while fighting.")
		return false
	if float(cmb.get("hp")) >= float(cmb.get("max_hp")):
		_flash("You are already rested.")
		return false
	_rest = {"t": 0.0, "at": p.global_position, "player": p, "since": float(cmb.call("seconds_since_combat"))}
	if not cmb.is_connected("took_hit", _on_rest_hit):
		cmb.connect("took_hit", _on_rest_hit)
	_flash("Resting at the waygrave... (%d s)" % int(REST_S))
	return true


func is_resting() -> bool:
	return not _rest.is_empty()


func _on_rest_hit(_amount: float) -> void:
	if not _rest.is_empty():
		_end_rest(false, "Rest interrupted.")


func _end_rest(done: bool, text: String) -> void:
	var pv: Variant = _rest.get("player")
	var cmb: Node = _combat_of(pv as Node3D) if is_instance_valid(pv) else null
	_rest = {}
	if cmb and cmb.is_connected("took_hit", _on_rest_hit):
		cmb.disconnect("took_hit", _on_rest_hit)
	if done and cmb:
		cmb.call("campaign_heal", float(cmb.get("max_hp")))
		rests_completed += 1
	_flash(text)


func _tick_rest(delta: float) -> void:
	var pv: Variant = _rest.get("player")
	if not is_instance_valid(pv):
		_rest = {}
		return
	var p := pv as Node3D
	var cmb := _combat_of(p)
	_rest["t"] = float(_rest["t"]) + delta
	var elapsed := float(_rest["t"])
	if cmb == null or bool(cmb.get("knocked")) or float(cmb.call("seconds_since_combat")) < float(_rest["since"]) + elapsed - 1.0:
		_end_rest(false, "Rest interrupted.")
		return
	if RouteFollower._flat(p.global_position, _rest["at"] as Vector3) > 1.0:
		_end_rest(false, "Rest stopped.")
		return
	if elapsed >= REST_S:
		_end_rest(true, "Rested: health restored.")
