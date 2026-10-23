extends Node3D
## Old Crown Ford, SET01 (build-1-40 C2, 2026-10-20, PROVISIONAL). One hub module, mounted from scripts/hub_main.gd
## _ready with one line AFTER the homestead (the opening director's greybox inn must exist) and BEFORE the npc spawner
## (story NPCs settle against these colliders three physics frames after they are built):
##   preload("res://scripts/campaign/settlement_ford.gd").mount(self)   # build-1-40 C2: Old Crown Ford (SET01)
## What it builds (world geometry, always; quest hooks act only in an adventure):
##   - the nine SET01 blocks at the canon terrain_fit survey positions (settlement_blocks names), each a public yard at
##     the canon centre (where the story NPCs and quest objects of data/campaign/placements.json stand) with the art
##     track's buildings (res://data/campaign/art_manifest.json: BLD_OCF_*, the BUILD_01_* stations and props, market
##     stalls, the wagon) set back on the flattest dry plot around it, door to the yard, on a stone footing with an entry
##     ramp. Asset paths resolve from art_manifest first and from asset_bindings.json (the KayKit/Kenney stand-ins)
##     only when an art file is missing, so every model stays swappable through data.
##   - Dena's inn: the art track's BLD_OCF_INN_DENA replaces opening_ford.gd's greybox (its meshes are hidden and its
##     colliders disabled; its interactables OPEN_INN_TABLE / OPEN_INN_BED stay). The walking floor is the canon
##     finished floor (-25.982); the upper floor is the art kit's (+2.46 m, canon says +3 m: logged). Its upper floor
##     over the stair is opened (collider replaced, floor triangles cut) and a hidden ramp makes the stair walkable.
##   - the trading yard: the greybox stalls become the art stalls; the art wagon stands in the wheel yard.
##   - enclosure and height (Tyler 2026-10-20, art_manifest set_dressing P01 and R01): the canon streets
##     (settlement_streets SET01_STREET01-03) and a lane from each block, as packed-earth ribbons with path-edge stones,
##     plank boardwalks with rails where they cross water; layered flora per block (giant reskinned titan buttress and
##     tall vine pillars, mid umbrella and lantern-twist trees, understory ferns and heart leaves, ground glowcaps and
##     bell flowers), rocks on slopes, fallen logs and root arches as sightline breaks; tall trees along the settlement
##     extent; verges, outcrops and logs on the R01 road from the camp to the inn (cart width kept clear). MultiMesh per
##     cluster with visibility ranges; trunk and rock colliders on one body per cluster.
##   - region graves (GRAVE_R01, the opening graves, the D13 waygrave): a marker stone, a lamp and canon OPEN_GRAVE_REST:
##     an optional 8-second uninterrupted rest that heals to full, costs nothing, grants nothing and stops on damage,
##     combat or moving away.
##   - MQ03 hooks: the three returned deliveries (OP_OBJ03, MQ03_01_B), the gathering-supplies choice at the public
##     kitchen (SET01_BLOCK05) and the paid-excursion board (C01) for MQ03_04, and the quest encounters
##     ENC_MQ03_01_OUTER_EDGE / ENC_S76_PASTURE_PACK started on dry ground (MK_MQ03_OUTER_EDGE, MK_S76_DEN) instead of
##     in the ford water at canon P01 (EncounterDirector.set_auto(false) + activate()).
## Every model here is a labelled stand-in or unaccepted art; nothing is accepted until Tyler says so.

const InteractionScript := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const NpcSpawner := preload("res://scripts/campaign/npc_spawner.gd")
const SELF_PATH := "res://scripts/campaign/settlement_ford.gd"
const NODE_NAME := "OldCrownFord"
const ART := "res://data/campaign/art_manifest.json"
const BINDINGS := "res://data/campaign/asset_bindings.json"
const STREETS := "res://data/canon/settlement_streets.json"
const EXTENTS := "res://data/canon/settlement_extents.json"
const PLACEMENTS := "res://data/campaign/placements.json"
const BLOCK_IDS: Array[String] = ["SET01_BLOCK01", "SET01_BLOCK02", "SET01_BLOCK03", "SET01_BLOCK04", "SET01_BLOCK05",
	"SET01_BLOCK06", "SET01_BLOCK07", "SET01_BLOCK08", "SET01_BLOCK09"]
const GRAVES: Array[String] = ["GRAVE_R01", "OPEN_GRAVE_HOME", "OPEN_GRAVE_CAMP", "OPEN_GRAVE_ROAD", "GRAVE_D13"]
const ROAD_ROUTES: Array[String] = ["FIT_SITE_OPEN_CAMP_SITE_OPEN_ROAD", "FIT_SITE_OPEN_ROAD_SITE_OPEN_ESCORT",
	"FIT_SITE_OPEN_ESCORT_SITE_OPEN_TOWN", "FIT_SITE_OPEN_TOWN_SITE_OPEN_INN"]
## Quest encounters started here on dry ground: encounter -> [record, marker].
const ENCOUNTERS := {"ENC_MQ03_01_OUTER_EDGE": ["MQ03_01_A", "MK_MQ03_OUTER_EDGE"], "ENC_S76_PASTURE_PACK": ["S76_2", "MK_S76_DEN"]}
const ENCOUNTER_M := 70.0
const REST_S := 8.0
const POLL_S := 0.5
## Art-track building kits (local metres, glTF frame, door on +z, origin at the feet): footprint rect [x, z, w, d],
## door centre [x, z] on the front wall, walking floor height, door width (measured from the -colonly boxes).
const KITS := {
	"BLD_OCF_INN_DENA": {"fp": [-6.16, -4.78, 12.0, 8.0], "door": [-0.16, 3.22], "floor": 1.26, "door_w": 1.3},
	"BLD_OCF_CIVIC_ROOM": {"fp": [-6.15, -4.62, 12.0, 8.0], "door": [-0.15, 3.38], "floor": 1.26, "door_w": 1.3},
	"BLD_OCF_HOME_A": {"fp": [-2.17, -4.23, 4.0, 8.0], "door": [-0.17, 3.77], "floor": 1.26, "door_w": 1.3},
	"BLD_OCF_HOME_B": {"fp": [-4.13, -2.62, 8.0, 4.0], "door": [1.87, 1.38], "floor": 1.26, "door_w": 1.3},
	"BLD_OCF_RIVER_STORE": {"fp": [-4.16, -5.02, 8.0, 8.0], "door": [1.84, 2.98], "floor": 1.26, "door_w": 1.3},
	"BLD_OCF_WORKSHOP": {"fp": [-4.14, -4.82, 8.0, 8.0], "door": [-0.14, 3.18], "floor": 0.6, "door_w": 6.0},
}
## Dena's inn: the art inn's origin from SITE_OPEN_INN (world x, z offset) and yaw (door to the trading yard, west).
## Chosen so the canon table (+3, +2), bed (-3, +2, upstairs) and Dena (0, 0) all fall inside it, clear of the stair.
const INN_OFFSET := Vector2(-0.8, 4.0)
const INN_YAW := -PI * 0.5
const INN_UPPER := 3.72          ## the art inn's upper walking floor (local); ground floor 1.26
## The stair well (art inn local): the stair rises from z 2.72 (y 1.26) to z -0.68 (y 3.72) between x 4.54 and 5.64.
const STAIR_X := Vector2(4.54, 5.64)
const STAIR_Z := Vector2(-0.68, 2.72)
const WELL_BOX := AABB(Vector3(4.38, 3.30, -0.80), Vector3(1.50, 0.55, 4.05))
## Scatter classes: spacing to their own kind, body radius share, keep-out pads (building rects, street lines, NPC and
## object spots), steepest ground, visibility range, shadow, collider.
const KINDS := {
	"giant": {"space": 9.0, "pad_rect": 3.0, "pad_line": 4.5, "pad_spot": 4.0, "slope": 26.0, "vis": 520.0, "shadow": true, "col": "trunk"},
	"tall": {"space": 7.0, "pad_rect": 2.5, "pad_line": 4.0, "pad_spot": 3.5, "slope": 30.0, "vis": 460.0, "shadow": true, "col": "trunk"},
	"mid": {"space": 4.5, "pad_rect": 2.0, "pad_line": 3.0, "pad_spot": 3.0, "slope": 30.0, "vis": 240.0, "shadow": false, "col": "thin"},
	"shrub": {"space": 1.5, "pad_rect": 0.6, "pad_line": 2.0, "pad_spot": 1.6, "slope": 34.0, "vis": 120.0, "shadow": false, "col": ""},
	"ground": {"space": 0.8, "pad_rect": 0.3, "pad_line": 1.8, "pad_spot": 1.2, "slope": 36.0, "vis": 60.0, "shadow": false, "col": ""},
	"rock": {"space": 5.0, "pad_rect": 1.5, "pad_line": 3.0, "pad_spot": 3.0, "slope": 50.0, "vis": 280.0, "shadow": true, "col": "box"},
	"log": {"space": 6.0, "pad_rect": 2.0, "pad_line": 3.2, "pad_spot": 3.0, "slope": 22.0, "vis": 160.0, "shadow": true, "col": "box"},
}
const GIANTS: Array[String] = ["ENV_RS_tree_titan_buttress_a_Woodland", "ENV_RS_tree_titan_buttress_b_Woodland", "ENV_WL_TallVinePillar"]
const MIDS: Array[String] = ["ENV_WL_MidUmbrella", "ENV_RS_tree_lantern_twist_a_Woodland", "ENV_RS_tree_lantern_twist_b_Woodland", "ENV_WL_MidUmbrella"]
const SHRUBS: Array[String] = ["ENV_WL_FiddleFern", "ENV_WL_GiantHeartLeaf", "ENV_RS_shrub_jungle_green_Woodland", "ENV_RS_shrub_jungle_teal_Woodland"]
const GROUNDS: Array[String] = ["ENV_WL_GlowcapCluster", "ENV_WL_BellFlower", "ENV_RS_flower_orb_Woodland", "ENV_RS_flower_spiral_Woodland"]
const ROCKS: Array[String] = ["ENV_WL_RockOutcrop", "ENV_RS_rock_medium_outcrop_Woodland"]
const LOGS: Array[String] = ["ENV_WL_FallenLog", "ENV_WL_RootArch"]

var built: bool = false
var build_ms: int = 0
## Counts for the test and the report: buildings, props, flora instances per kind, colliders, street metres ...
var stats: Dictionary = {}
## block or plot id -> {kit, asset, node, origin (Vector3), yaw, door (sill, world), front (outside, world), art}
var buildings: Dictionary = {}
## The art inn: {node, origin, yaw, floor_y, upper_y, greybox_hidden, well_cut_tris, well_collider_removed}
var inn: Dictionary = {}
var parcels: Array[Node3D] = []
var choose_points: Dictionary = {}     ## id -> Interactable
var grave_rests: Dictionary = {}       ## grave id -> Interactable
var encounter_spots: Dictionary = {}   ## encounter id -> Vector3 where it was started (tests)
var rests_completed: int = 0
var boardwalk_m: float = 0.0
var street_m: float = 0.0
var missing_assets: Array[String] = []
## Plans that could not be placed (no dry, clear plot) and similar notes for the report.
var notes: Array[String] = []
var last_error: String = ""

var _art_by_name: Dictionary = {}      ## asset name -> runtime path
var _art_role: Dictionary = {}         ## asset name -> art row id (= binding role)
var _bind: Dictionary = {}             ## role / alias -> asset_bindings row
var _scenes: Dictionary = {}
var _boxes: Dictionary = {}            ## asset -> local AABB
var _parts: Dictionary = {}            ## asset -> Array of [Mesh, Transform3D]
var _mats: Dictionary = {}
var _rects: Array[Dictionary] = []     ## keep-outs: {c: Vector2, ax: Vector2, half: Vector2}
var _lines: Array[Dictionary] = []     ## keep-outs: {a: Vector2, b: Vector2, hw: float}
var _spots: Array[Vector2] = []        ## story NPC stations and quest objects in the town
var _occ: Dictionary = {}              ## grid cell -> Array of [Vector2, body radius, kind]
var _mm: Dictionary = {}               ## "cluster|asset" -> {asset, cluster, xfs, vis, shadow}
var _bodies: Dictionary = {}           ## cluster -> StaticBody3D
var _poll: float = 0.0
var _rest: Dictionary = {}
var _delivered: Dictionary = {}        ## parcel index -> true (this session; the quest receipt guards repeats)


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


# --- data and assets -------------------------------------------------------------------------------------------------

static func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


func _load_catalogs() -> void:
	var art: Variant = _json(ART)
	if art is Dictionary:
		for r: Variant in (art as Dictionary).get("rows", []):
			var d: Dictionary = r
			var p := str(d.get("runtime_path", ""))
			var nm := str(d.get("asset_name", p.get_file().get_basename()))
			if p == "":
				continue
			_art_by_name[nm] = p
			_art_role[nm] = str(d.get("id", nm))
			if not _art_by_name.has(str(d.get("id", ""))):
				_art_by_name[str(d.get("id", ""))] = p
	var b: Variant = _json(BINDINGS)
	if b is Dictionary:
		for r: Variant in (b as Dictionary).get("rows", []):
			var d: Dictionary = r
			_bind[str(d.get("role", ""))] = d
			for al: Variant in d.get("aliases", []):
				if not _bind.has(str(al)):
					_bind[str(al)] = d


## The model for an asset name: the art file when it exists, else the bound stand-in of the same role, else null.
func _packed(asset: String) -> PackedScene:
	if _scenes.has(asset):
		return _scenes[asset] as PackedScene
	var ps: PackedScene = null
	var p := str(_art_by_name.get(asset, ""))
	if p != "" and ResourceLoader.exists(p):
		ps = load(p) as PackedScene
	if ps == null:
		var row: Dictionary = _bind.get(str(_art_role.get(asset, asset)), {})
		var bp := str(row.get("runtime_path", ""))
		if bp != "" and ResourceLoader.exists(bp):
			ps = load(bp) as PackedScene
	if ps == null and not missing_assets.has(asset):
		missing_assets.append(asset)
	_scenes[asset] = ps
	return ps


func _is_art(asset: String) -> bool:
	var p := str(_art_by_name.get(asset, ""))
	return p != "" and ResourceLoader.exists(p)


## Merged mesh AABB of an asset in its own root frame.
func _box(asset: String) -> AABB:
	if _boxes.has(asset):
		return _boxes[asset] as AABB
	var out := AABB(Vector3(-0.5, 0.0, -0.5), Vector3.ONE)
	var parts := _mesh_parts(asset)
	var first := true
	for pr: Array in parts:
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


# --- ground ----------------------------------------------------------------------------------------------------------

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


static func _rot(v: Vector2, yaw: float) -> Vector2:
	# the 2D (x, z) image of Basis(Vector3.UP, yaw) * Vector3(v.x, 0, v.y)
	return Vector2(v.x * cos(yaw) + v.y * sin(yaw), -v.x * sin(yaw) + v.y * cos(yaw))


# --- keep-outs and occupancy -----------------------------------------------------------------------------------------

func _add_rect(c: Vector2, yaw: float, half: Vector2) -> void:
	_rects.append({"c": c, "ax": Vector2(cos(yaw), -sin(yaw)), "half": half})


func _in_rects(p: Vector2, pad: float) -> bool:
	for r: Dictionary in _rects:
		var d: Vector2 = p - (r["c"] as Vector2)
		var ax: Vector2 = r["ax"]
		var lx := d.dot(ax)
		var lz := d.dot(Vector2(-ax.y, ax.x))
		var h: Vector2 = r["half"]
		if absf(lx) < h.x + pad and absf(lz) < h.y + pad:
			return true
	return false


static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := 0.0 if ab.length_squared() < 0.0001 else clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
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
	return not _in_rects(p, float(k["pad_rect"])) and not _near_lines(p, float(k["pad_line"])) and not _near_spots(p, float(k["pad_spot"]))


func _load_spots() -> void:
	var d: Variant = _json(PLACEMENTS)
	if not (d is Dictionary):
		return
	var town := Rect2(Vector2(-1420.0, 1000.0), Vector2(720.0, 580.0))
	for r: Variant in (d as Dictionary).get("npcs", []):
		for st: Variant in (r as Dictionary).get("stations", []):
			var p: Variant = (st as Dictionary).get("pos")
			if p is Array and (p as Array).size() == 3:
				var v := Vector2(float((p as Array)[0]), float((p as Array)[2]))
				if town.has_point(v):
					_spots.append(v)
	for r: Variant in (d as Dictionary).get("objects", []):
		var p: Variant = (r as Dictionary).get("pos")
		if p is Array and (p as Array).size() == 3:
			var v := Vector2(float((p as Array)[0]), float((p as Array)[2]))
			if town.has_point(v):
				_spots.append(v)


# --- instancing --------------------------------------------------------------------------------------------------------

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


## An asset instanced at a world transform (its own colliders come from the art file's -colonly boxes).
func _inst(asset: String, xf: Transform3D, parent: Node3D, vis_end: float, shadow: bool = true) -> Node3D:
	var ps := _packed(asset)
	if ps == null:
		return null
	var n := ps.instantiate() as Node3D
	if n == null:
		return null
	n.name = asset
	parent.add_child(n)
	n.global_transform = xf
	_vis(n, vis_end, shadow)
	stats["props"] = int(stats.get("props", 0)) + 1
	return n


## A prop whose model box sits centred at (x, z) on the ground at `base_y` (any origin convention), turned by yaw.
func _fit(asset: String, at: Vector3, yaw: float, parent: Node3D, vis_end: float = 160.0, height: float = 0.0) -> Node3D:
	var bb := _box(asset)
	var s := 1.0
	if height > 0.0 and bb.size.y > 0.01:
		s = height / bb.size.y
	var c := bb.get_center() * s
	var off := Basis(Vector3.UP, yaw) * Vector3(c.x, 0.0, c.z)
	var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(at.x - off.x, at.y - bb.position.y * s, at.z - off.z))
	return _inst(asset, xf, parent, vis_end)


func _box_mesh(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, collide: bool, nm: String, yaw: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	parent.add_child(mi)
	mi.global_transform = Transform3D(Basis(Vector3.UP, yaw), pos)
	mi.visibility_range_end = 220.0
	if collide:
		var body := StaticBody3D.new()
		body.name = nm + "Body"
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		mi.add_child(body)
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


func _lamp_light(parent: Node3D, at: Vector3, energy: float = 1.2, range_m: float = 7.0) -> void:
	var l := OmniLight3D.new()
	l.name = "FordLamp"
	l.light_color = Color(1.0, 0.7, 0.42)
	l.light_energy = energy
	l.omni_range = range_m
	l.distance_fade_enabled = true
	l.distance_fade_begin = 70.0
	l.distance_fade_length = 20.0
	parent.add_child(l)
	l.global_position = at
	l.add_to_group(&"lamps")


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
	var body := 0.0
	match kind:
		"giant", "tall":
			body = clampf(height * 0.05, 0.45, 1.7) * 1.4
		"mid":
			body = 0.6
		"rock", "log":
			body = foot * 0.8
		"shrub":
			body = clampf(foot * 0.5, 0.3, 1.0)
		_:
			body = 0.15
	if _occupied(p, body, kind, float(k["space"])):
		return false
	_occupy(p, body, kind)
	var sink := 0.25 if kind == "giant" or kind == "tall" or kind == "rock" else 0.05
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


## Scatters up to `count` instances of a kind in a ring around `c` (deterministic per cluster).
func _scatter(cluster: String, c: Vector2, r0: float, r1: float, count: int, kind: String, assets: Array[String], h0: float, h1: float, rng: RandomNumberGenerator) -> int:
	var placed := 0
	var tries := count * 8
	for i: int in tries:
		if placed >= count:
			break
		var a := rng.randf() * TAU
		var r := sqrt(lerpf(r0 * r0, r1 * r1, rng.randf()))
		var p := c + Vector2(cos(a), sin(a)) * r
		if kind == "rock" and rng.randf() < 0.6 and _slope(p.x, p.y) < 12.0:
			continue   # rocks favour slopes (set_dressing: outcrops on slopes > 15 degrees)
		if _plant(cluster, kind, assets[(placed + i) % assets.size()], p, lerpf(h0, h1, rng.randf()), rng.randf() * TAU):
			placed += 1
	return placed


## The layered woodland of one plot cluster: giants, mid trees, understory, ground details, rocks and a sightline break.
func _woodland(cluster: String, c: Vector2, r_in: float, r_out: float, scale_n: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(cluster)
	_scatter(cluster, c, r_in + 6.0, r_out, int(5 * scale_n), "giant", GIANTS, 22.0, 32.0, rng)
	_scatter(cluster, c, r_in + 3.0, r_out, int(9 * scale_n), "mid", MIDS, 6.0, 10.5, rng)
	_scatter(cluster, c, r_in + 4.0, r_out, int(4 * scale_n), "rock", ROCKS, 2.2, 4.6, rng)
	_scatter(cluster, c, r_in + 6.0, r_out, maxi(int(2 * scale_n), 1), "log", LOGS, 1.0, 1.6, rng)
	_scatter(cluster, c, r_in, r_out, int(48 * scale_n), "shrub", SHRUBS, 1.1, 2.6, rng)
	_scatter(cluster, c, maxf(r_in - 3.0, 4.0), r_out * 0.8, int(44 * scale_n), "ground", GROUNDS, 0.35, 0.7, rng)


# --- build -----------------------------------------------------------------------------------------------------------

func build() -> void:
	if built:
		return
	built = true
	var t0 := Time.get_ticks_msec()
	_load_catalogs()
	_load_spots()
	var centres: Dictionary = {}
	for id: String in BLOCK_IDS:
		var p: Variant = _site(id)
		if p is Vector3:
			centres[id] = p
	if centres.size() < BLOCK_IDS.size():
		last_error = "terrain_fit has %d of the 9 SET01 blocks" % centres.size()
		push_warning("settlement_ford: " + last_error)
	_streets()
	_early_keepouts()
	_disable_auto.call_deferred()
	_inn_real()
	_yard()
	for id: String in BLOCK_IDS:
		if centres.has(id) and id != "SET01_BLOCK03":
			_block(id, centres[id] as Vector3)
	_mq03_hooks()
	# flora last: every building, street and keep-out exists now
	for id: String in centres.keys():
		var c: Vector3 = centres[id]
		_woodland(id, Vector2(c.x, c.z), 13.0, 46.0, 1.0)
	var town: Variant = _site("SITE_OPEN_TOWN")
	if town is Vector3:
		_woodland("YARD", Vector2((town as Vector3).x, (town as Vector3).z), 17.0, 40.0, 0.7)
	_d13_approach()
	_graves()
	_street_verges()
	_perimeter()
	_road()
	_flush_mm()
	build_ms = Time.get_ticks_msec() - t0
	stats["build_ms"] = build_ms
	stats["buildings"] = buildings.size()
	stats["street_m"] = roundi(street_m)
	stats["boardwalk_m"] = roundi(boardwalk_m)
	stats["missing_assets"] = missing_assets.size()


# --- buildings ---------------------------------------------------------------------------------------------------------

## World (x, z) of a building-local point.
static func _w2(at: Vector2, yaw: float, local: Vector2) -> Vector2:
	return at + _rot(local, yaw)


## The flattest dry plot `dist` metres from `centre` (door facing the centre) clear of every keep-out:
## {ok, at: Vector2, yaw, gmin, gmax}. prefer_deg biases the direction (0 = +x, 90 = +z).
func _plot(centre: Vector2, kit: String, dist: float, prefer_deg: float) -> Dictionary:
	var k: Dictionary = KITS[kit]
	var fp: Array = k["fp"]
	var door: Array = k["door"]
	var best := {"ok": false}
	var best_score := INF
	for i: int in 24:
		var a := deg_to_rad(float(i) * 15.0)
		var dir := Vector2(cos(a), sin(a))
		var at := centre + dir * dist
		var yaw := atan2(-dir.x, -dir.y)
		var fc := Vector2(float(fp[0]) + float(fp[2]) * 0.5, float(fp[1]) + float(fp[3]) * 0.5)
		var half := Vector2(float(fp[2]) * 0.5, float(fp[3]) * 0.5)
		var wc := _w2(at, yaw, fc)
		var gmin := INF
		var gmax := -INF
		var ok := true
		var samples: Array[Vector2] = []
		for sx: float in [-1.0, 0.0, 1.0]:
			for sz: float in [-1.0, 0.0, 1.0]:
				samples.append(fc + Vector2(half.x * sx, half.y * sz))
		samples.append(Vector2(float(door[0]), float(door[1]) + 2.5))
		for s: Vector2 in samples:
			var w := _w2(at, yaw, s)
			var t := _dry(w.x, w.y, 89.0)
			if not is_finite(t):
				ok = false
				break
			gmin = minf(gmin, t)
			gmax = maxf(gmax, t)
		if not ok or gmax - gmin > 4.5:
			continue
		# keep-outs: the footprint (padded) must not cover a street, another building or an NPC / object spot
		var blocked := false
		for s2: Vector2 in samples:
			var w2 := _w2(at, yaw, s2)
			if _near_lines(w2, 1.2) or _in_rects(w2, 1.5):
				blocked = true
				break
		if not blocked:
			for sp: Vector2 in _spots:
				var d := sp - wc
				var ax := Vector2(cos(yaw), -sin(yaw))
				if absf(d.dot(ax)) < half.x + 1.8 and absf(d.dot(Vector2(-ax.y, ax.x))) < half.y + 1.8:
					blocked = true
					break
		if blocked:
			continue
		var diff := absf(wrapf(float(i) * 15.0 - prefer_deg, -180.0, 180.0))
		var score := (gmax - gmin) + diff * 0.012
		if score < best_score:
			best_score = score
			best = {"ok": true, "at": at, "yaw": yaw, "gmin": gmin, "gmax": gmax}
	return best


## Places an art building: footing down to the lowest ground, the door ramp, the keep-out and the interior props.
## floor_y NAN = 0.91 m above the highest ground of the plot.
func _put_building(id: String, asset: String, at: Vector2, yaw: float, gmin: float, gmax: float, floor_y: float = NAN) -> Dictionary:
	var k: Dictionary = KITS.get(asset, {})
	var holder := _holder("Buildings")
	var art := _is_art(asset) and not k.is_empty()
	var fl := float(k.get("floor", 0.0))
	var oy := (floor_y - fl) if is_finite(floor_y) else (gmax - 0.35)
	var xf := Transform3D(Basis(Vector3.UP, yaw), Vector3(at.x, oy, at.y))
	var n: Node3D = null
	if art:
		n = _inst(asset, xf, holder, 320.0)
	else:
		# the bound stand-in (KayKit / Kenney) at its binding scale
		var row: Dictionary = _bind.get(str(_art_role.get(asset, asset)), {})
		var s := float(row.get("scale", 1.0))
		n = _inst(asset, Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), Vector3(at.x, gmin, at.y)), holder, 320.0)
		if n:
			_label(n, Vector3(at.x, gmax + 9.0, at.y), "STAND-IN: " + str(row.get("name", asset)), 90.0)
	if n == null:
		return {}
	stats["props"] = int(stats.get("props", 0)) - 1
	var rec := {"id": id, "asset": asset, "node": n, "origin": Vector3(at.x, oy, at.y), "yaw": yaw, "art": art}
	if not art:
		_add_rect(at, yaw, Vector2(6.0, 6.0))
		buildings[id] = rec
		return rec
	var fp: Array = k["fp"]
	var door: Array = k["door"]
	var fc := Vector2(float(fp[0]) + float(fp[2]) * 0.5, float(fp[1]) + float(fp[3]) * 0.5)
	var half := Vector2(float(fp[2]) * 0.5, float(fp[3]) * 0.5)
	_add_rect(_w2(at, yaw, fc), yaw, half + Vector2(0.4, 0.4))
	# footing: a stone block under the footprint down to below the lowest ground
	if gmin < oy - 0.05:
		var depth := oy - gmin + 0.5
		var wc := _w2(at, yaw, fc)
		_box_mesh(holder, Vector3(wc.x, oy - depth * 0.5 + 0.02, wc.y), Vector3(float(fp[2]) - 0.06, depth, float(fp[3]) - 0.06), _mat("footing", Color(0.46, 0.44, 0.4)), true, id + "_Footing", yaw)
	var sill := xf * Vector3(float(door[0]), fl, float(door[1]))
	var out_dir := Basis(Vector3.UP, yaw) * Vector3(0, 0, 1)
	var foot := _ramp(holder, id, xf, Vector2(float(door[0]), float(door[1])), fl, float(k["door_w"]) + 0.6)
	rec["door"] = sill
	rec["front"] = foot + Vector3(out_dir.x, 0.0, out_dir.z) * 1.5
	rec["floor_y"] = oy + fl
	buildings[id] = rec
	stats["buildings_art"] = int(stats.get("buildings_art", 0)) + 1
	_lines.append({"a": Vector2(sill.x, sill.z), "b": Vector2(foot.x, foot.z) + Vector2(out_dir.x, out_dir.z) * 3.0, "hw": 1.6})
	return rec


## The entry ramp outside a door (local door point on the front wall, walking floor height fl): a stepped stone
## visual and a smooth convex collider (the player steps 0.42 m and walks 46 degrees). Returns the ramp foot (world).
func _ramp(parent: Node3D, id: String, xf: Transform3D, door: Vector2, fl: float, w: float) -> Vector3:
	var len_m := 1.2
	var ground_l := 0.0
	for _i: int in 3:
		var pw := xf * Vector3(door.x, 0.0, door.y + len_m)
		ground_l = _ground(pw.x, pw.z, xf.origin.y) - xf.origin.y
		len_m = clampf((fl - ground_l) / tan(deg_to_rad(30.0)), 0.8, 9.0)
	var rise := fl - ground_l
	var foot := xf * Vector3(door.x, ground_l, door.y + len_m)
	if rise < 0.12:
		return xf * Vector3(door.x, fl, door.y)
	var body := StaticBody3D.new()
	body.name = id + "_Ramp"
	var cs := CollisionShape3D.new()
	var conv := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for sx: float in [-0.5, 0.5]:
		var x := door.x + sx * w
		pts.append(Vector3(x, fl - 0.02, door.y - 0.05))
		pts.append(Vector3(x, ground_l - 0.6, door.y - 0.05))
		pts.append(Vector3(x, ground_l - 0.02, door.y + len_m))
		pts.append(Vector3(x, ground_l - 0.6, door.y + len_m))
	conv.points = pts
	cs.shape = conv
	body.add_child(cs)
	parent.add_child(body)
	body.global_transform = xf
	var steps := clampi(ceili(rise / 0.2), 1, 30)
	var mat := _mat("steps", Color(0.52, 0.49, 0.44))
	for i: int in steps:
		var top := ground_l + rise * float(i + 1) / float(steps)
		var z0 := door.y + len_m * (1.0 - float(i + 1) / float(steps))
		var dz := len_m / float(steps)
		var h := top - (ground_l - 0.3)
		var c := xf * Vector3(door.x, ground_l - 0.3 + h * 0.5, z0 + dz * 0.5 + 0.02)
		_box_mesh(parent, c, Vector3(w, h, dz + 0.04), mat, false, id + "_Step", xf.basis.get_euler().y)
	stats["ramps"] = int(stats.get("ramps", 0)) + 1
	return foot


## Interior props of an art building (chest, table, chairs), on its walking floor, clear of the door path.
func _furnish(rec: Dictionary, extra: Array) -> void:
	var k: Dictionary = KITS.get(str(rec.get("asset", "")), {})
	if k.is_empty() or not bool(rec.get("art", false)):
		return
	var fp: Array = k["fp"]
	var o: Vector3 = rec["origin"]
	var yaw := float(rec["yaw"])
	var fl := float(k["floor"])
	var parent := rec["node"] as Node3D
	if str(rec.get("asset", "")) == "BLD_OCF_WORKSHOP":
		return   # the workshop carries its own benches
	var x0 := float(fp[0]) + 0.9
	var x1 := float(fp[0]) + float(fp[2]) - 0.9
	var z0 := float(fp[1]) + 0.8
	# the table on the side away from the door, the chest in the back corner on the door's side
	var door_x := float((k["door"] as Array)[0])
	var far_x := x0 + 0.3 if door_x >= float(fp[0]) + float(fp[2]) * 0.5 else x1 - 0.3
	var near_x := x1 if far_x < door_x else x0
	var picks: Array[Array] = [["BUILD_01_STORAGE_CHEST", Vector2(near_x, z0), 0.0], ["BUILD_01_TABLE", Vector2(far_x, z0 + 0.9), 0.0],
		["BUILD_01_CHAIR", Vector2(far_x, z0 + 1.7), PI]]
	var i := 0
	for e: Variant in extra:
		picks.append([str(e), Vector2(x0 + 0.4, z0 + 1.6 + float(i) * 1.6), PI * 0.5])
		i += 1
	for pk: Array in picks:
		var lp: Vector2 = pk[1]
		var w := _w2(Vector2(o.x, o.z), yaw, lp)
		_fit(str(pk[0]), Vector3(w.x, o.y + fl, w.y), yaw + float(pk[2]), parent, 90.0)


## Two lamps beside a building's door (on the ground outside) and one warm light.
func _door_lamps(rec: Dictionary) -> void:
	if not rec.has("door"):
		return
	var k: Dictionary = KITS[str(rec["asset"])]
	var o: Vector3 = rec["origin"]
	var yaw := float(rec["yaw"])
	var door: Array = k["door"]
	var dw := float(k["door_w"])
	for sx: float in [-1.0, 1.0]:
		var lp := Vector2(float(door[0]) + sx * (dw * 0.5 + 1.0), float(door[1]) + 0.7)
		var w := _w2(Vector2(o.x, o.z), yaw, lp)
		var g := _dry(w.x, w.y, 40.0)
		if is_finite(g):
			_fit("BUILD_01_LAMP", Vector3(w.x, g, w.y), yaw, rec["node"] as Node3D, 140.0)
	var d: Vector3 = rec["door"]
	_lamp_light(rec["node"] as Node3D, d + Basis(Vector3.UP, yaw) * Vector3(0, 2.0, 1.2), 1.0, 8.0)


## A plot fence (kit rails) on the back and both sides of a building, `gap` metres out, segment by segment on the ground.
func _fence(rec: Dictionary, gap: float) -> void:
	var k: Dictionary = KITS.get(str(rec.get("asset", "")), {})
	if k.is_empty() or not bool(rec.get("art", false)):
		return
	var fp: Array = k["fp"]
	var o: Vector3 = rec["origin"]
	var yaw := float(rec["yaw"])
	var x0 := float(fp[0]) - gap
	var x1 := float(fp[0]) + float(fp[2]) + gap
	var z0 := float(fp[1]) - gap
	var z1 := float(fp[1]) + float(fp[3]) + gap * 0.3
	var corners: Array[Vector2] = [Vector2(x0, z1), Vector2(x0, z0), Vector2(x1, z0), Vector2(x1, z1)]
	var parent := rec["node"] as Node3D
	for e: int in 3:
		var a := corners[e]
		var b := corners[e + 1]
		var n := maxi(int((b - a).length() / 4.0), 1)
		for i: int in n:
			var pa := a.lerp(b, (float(i) + 0.5) / float(n))
			var w := _w2(Vector2(o.x, o.z), yaw, pa)
			var g := _dry(w.x, w.y, 35.0)
			if not is_finite(g) or _near_lines(w, 0.6) or _near_spots(w, 1.5):
				continue
			var seg_yaw := yaw + atan2(-(b - a).y, (b - a).x)
			_fit("BLD_KIT_Rail_4m", Vector3(w.x, g, w.y), seg_yaw, parent, 120.0)
			stats["fence_segments"] = int(stats.get("fence_segments", 0)) + 1


# --- blocks ------------------------------------------------------------------------------------------------------------

## Building plans per block: [plot id suffix, kit, distance from the block centre, preferred direction in degrees].
const PLANS := {
	"SET01_BLOCK01": [["HOME", "BLD_OCF_HOME_B", 15.5, 90.0], ["HOME2", "BLD_OCF_HOME_A", 16.5, 200.0]],
	"SET01_BLOCK02": [["CIVIC", "BLD_OCF_CIVIC_ROOM", 13.5, 90.0]],
	"SET01_BLOCK04": [["WORKSHOP", "BLD_OCF_WORKSHOP", 12.5, 0.0], ["HOME", "BLD_OCF_HOME_B", 16.0, 180.0]],
	"SET01_BLOCK05": [["KITCHEN_HOUSE", "BLD_OCF_HOME_B", 15.0, 90.0]],
	"SET01_BLOCK06": [["HOME", "BLD_OCF_HOME_A", 11.5, 0.0]],
	"SET01_BLOCK07": [["KEEPER", "BLD_OCF_HOME_B", 15.0, 270.0]],
	"SET01_BLOCK08": [["STORE", "BLD_OCF_RIVER_STORE", 12.5, 90.0]],
	"SET01_BLOCK09": [["HOME", "BLD_OCF_HOME_B", 13.5, 270.0], ["HOME2", "BLD_OCF_HOME_A", 15.0, 150.0], ["HOME3", "BLD_OCF_HOME_B", 17.0, 30.0]],
}


func _block(id: String, c3: Vector3) -> void:
	var c := Vector2(c3.x, c3.z)
	var plans: Array = PLANS.get(id, [])
	for pl: Variant in plans:
		var p: Array = pl
		var pid := id + "_" + str(p[0])
		var plot := _plot(c, str(p[1]), float(p[2]), float(p[3]))
		if not bool(plot.get("ok", false)):
			plot = _plot(c, str(p[1]), float(p[2]) + 5.0, float(p[3]))
		if not bool(plot.get("ok", false)):
			stats["plots_failed"] = int(stats.get("plots_failed", 0)) + 1
			notes.append("no dry plot for %s near %s" % [pid, str(c)])
			continue
		var rec := _put_building(pid, str(p[1]), plot["at"] as Vector2, float(plot["yaw"]), float(plot["gmin"]), float(plot["gmax"]))
		if rec.is_empty():
			continue
		_furnish(rec, [])
		_door_lamps(rec)
		if str(p[1]).begins_with("BLD_OCF_HOME"):
			_fence(rec, 2.6)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(id + ":props")
	var parent := _holder(id)
	match id:
		"SET01_BLOCK01":
			_green(c3, parent, rng)
		"SET01_BLOCK02":
			_props_ring(id, c, parent, ["BUILD_01_DISPLAY_CASE", "BUILD_01_TABLE", "BUILD_01_PLANTER", "BUILD_01_PLANTER", "BUILD_01_LAMP"], 7.0, 11.0, rng)
		"SET01_BLOCK04":
			_workyard(c3, parent, rng)
		"SET01_BLOCK05":
			_kitchen(c3, parent, rng)
		"SET01_BLOCK06":
			_props_ring(id, c, parent, ["BUILD_01_CHAIR", "BUILD_01_CHAIR", "BUILD_01_PLANTER", "BUILD_01_PLANTER", "BUILD_01_LAMP"], 4.5, 9.0, rng)
		"SET01_BLOCK07":
			_keeper(c3, parent, rng)
		"SET01_BLOCK08":
			_props_ring(id, c, parent, ["BUILD_01_STORAGE_CHEST", "BUILD_01_STORAGE_CHEST", "BUILD_01_STORAGE_CHEST", "BUILD_01_DISPLAY_CASE", "BUILD_01_LAMP", "BUILD_01_PLANTER"], 6.0, 11.0, rng)
		"SET01_BLOCK09":
			_gardens(c3, parent, rng)
	_label(parent, Vector3(c3.x, c3.y + 4.5, c3.z), "STAND-IN: Old Crown Ford, %s (greybox)" % _block_name(id), 70.0)


func _block_name(id: String) -> String:
	return str({"SET01_BLOCK01": "gathering green", "SET01_BLOCK02": "Elda's civic room", "SET01_BLOCK03": "Dena Marr's inn",
		"SET01_BLOCK04": "Ketta and Orla workshops", "SET01_BLOCK05": "public kitchen", "SET01_BLOCK06": "Nell family home",
		"SET01_BLOCK07": "keeper shelter", "SET01_BLOCK08": "river store", "SET01_BLOCK09": "small home plots"}.get(id, id))


## Solid props in a ring around a yard, each clear of the NPC / object spots, streets and buildings. Returns the count.
func _props_ring(id: String, c: Vector2, parent: Node3D, assets: Array, r0: float, r1: float, rng: RandomNumberGenerator) -> int:
	var placed := 0
	for av: Variant in assets:
		var asset := str(av)
		for _try: int in 24:
			var a := rng.randf() * TAU
			var p := c + Vector2(cos(a), sin(a)) * lerpf(r0, r1, rng.randf())
			var t := _dry(p.x, p.y, 18.0)
			var bb := _box(asset)
			var rad := maxf(bb.size.x, bb.size.z) * 0.5 + 0.4
			if not is_finite(t) or _near_spots(p, rad + 1.2) or _near_lines(p, rad) or _in_rects(p, rad) or _occupied(p, rad, "prop", 0.0):
				continue
			_occupy(p, rad, "prop")
			# face the yard centre
			var face := atan2(c.x - p.x, c.y - p.y)
			if _fit(asset, Vector3(p.x, t, p.y), face, parent, 120.0) != null:
				placed += 1
				if asset == "BUILD_01_LAMP":
					_lamp_light(parent, Vector3(p.x, t + 1.9, p.y), 0.8, 6.0)
			break
	stats["yard_props_" + id] = placed
	return placed


## A free spot near `want` (rings of 0.8 m up to 8 m) for a solid of radius rad; Vector3 with the ground y, or null.
func _spot_near(want: Vector2, rad: float, max_slope: float = 18.0) -> Variant:
	for ring: int in 11:
		var r := float(ring) * 0.8
		var n := 1 if ring == 0 else 6 + ring * 3
		for i: int in n:
			var a := TAU * float(i) / float(n)
			var p := want + Vector2(cos(a), sin(a)) * r
			var t := _dry(p.x, p.y, max_slope)
			if not is_finite(t) or _near_spots(p, rad + 1.0) or _near_lines(p, rad) or _in_rects(p, rad) or _occupied(p, rad, "prop", 0.0):
				continue
			_occupy(p, rad, "prop")
			return Vector3(p.x, t, p.y)
	return null


## SET01_BLOCK01 gathering green: the shared tables, the shelter frame where Jory and Ketta test the joints (MQ03_03),
## two covered stalls on the road side, lamps.
func _green(c3: Vector3, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var c := Vector2(c3.x, c3.z)
	# the shelter frame: corner posts and an awning, west of the two joint test pieces
	var sp: Variant = _spot_near(c + Vector2(-9.0, 0.6), 2.6)
	if sp is Vector3:
		if _canopy(sp as Vector3, PI * 0.5, parent):
			stats["green_shelter"] = 1
	# the long shared tables (three in a row) with chairs, east of the green centre
	var tp: Variant = _spot_near(c + Vector2(7.5, -2.0), 2.4)
	if tp is Vector3:
		var t: Vector3 = tp
		for i: int in 3:
			var o := Vector3(0.0, 0.0, (float(i) - 1.0) * 1.45)
			var g := _ground(t.x, t.z + o.z, t.y)
			_fit("BUILD_01_TABLE", Vector3(t.x, g, t.z + o.z), PI * 0.5, parent, 110.0)
			for sx: float in [-0.75, 0.75]:
				_fit("BUILD_01_CHAIR", Vector3(t.x + sx, _ground(t.x + sx, t.z + o.z, g), t.z + o.z), -PI * 0.5 if sx > 0.0 else PI * 0.5, parent, 90.0)
		stats["green_tables"] = 3
	_stalls("SET01_BLOCK01", c, parent, 3, rng)
	_props_ring("SET01_BLOCK01", c, parent, ["BUILD_01_LAMP", "BUILD_01_LAMP", "BUILD_01_PLANTER", "BUILD_01_PLANTER", "BUILD_01_STORAGE_CHEST"], 8.0, 12.5, rng)


## A canopy: the kit awning standing on the ground at `at` (its box centred there) and a 3 m post at each corner.
func _canopy(at: Vector3, yaw: float, parent: Node3D) -> bool:
	var aw := _fit("BLD_KIT_Awning_4m", at, yaw, parent, 160.0)
	if aw == null:
		return false
	var bb := _box("BLD_KIT_Awning_4m")
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var off := Basis(Vector3.UP, yaw) * Vector3(sx * (bb.size.x * 0.5 - 0.15), 0.0, sz * (bb.size.z * 0.5 - 0.15))
			var px := at.x + off.x
			var pz := at.z + off.z
			_fit("BLD_KIT_CornerPost_3m", Vector3(px, _ground(px, pz, at.y) - 0.1, pz), 0.0, parent, 160.0)
	return true


## A group of covered market stalls on the side of the yard nearest a street (set_dressing: groups of 2-4 on the
## road frontage), facing the yard.
func _stalls(id: String, c: Vector2, parent: Node3D, n: int, rng: RandomNumberGenerator) -> void:
	var near := c + Vector2(1.0, 0.0)
	var best := INF
	for l: Dictionary in _lines:
		if float(l["hw"]) < 1.4:
			continue
		var a: Vector2 = l["a"]
		var b: Vector2 = l["b"]
		var ab := b - a
		var tt := 0.0 if ab.length_squared() < 0.0001 else clampf((c - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		var q := a + ab * tt
		if c.distance_to(q) < best:
			best = c.distance_to(q)
			near = q
	var dir := (near - c).normalized() if near.distance_to(c) > 0.5 else Vector2(1, 0)
	var side := Vector2(-dir.y, dir.x)
	var kinds: Array[String] = ["PRP_MARKET_STALL_OCHRE", "PRP_MARKET_STALL_TEAL", "PRP_MARKET_STALL_RUST"]
	var placed := 0
	for i: int in n + 3:
		if placed >= n:
			break
		var p := c + dir * (10.0 + rng.randf() * 1.5) + side * ((float(i) - float(n - 1) * 0.5) * 3.6)
		var t := _dry(p.x, p.y, 16.0)
		if not is_finite(t) or _near_spots(p, 2.6) or _in_rects(p, 1.8) or _near_lines(p, 1.6) or _occupied(p, 1.7, "prop", 0.0):
			continue
		_occupy(p, 1.7, "prop")
		_fit(kinds[placed % kinds.size()], Vector3(p.x, t, p.y), atan2(-dir.x, -dir.y), parent, 160.0)
		placed += 1
	stats["stalls_" + id] = placed


## SET01_BLOCK04 workshop yards: forge, anvil, kiln, lapidary wheel and a workbench under two awnings beside the yard.
func _workyard(c3: Vector3, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var c := Vector2(c3.x, c3.z)
	var n := _props_ring("SET01_BLOCK04", c, parent, ["BUILD_01_FORGE", "BUILD_01_ANVIL_PROP", "BUILD_01_KILN", "BUILD_01_LAPIDARY_WHEEL",
		"BUILD_01_WORKBENCH", "BUILD_01_STORAGE_CHEST", "BUILD_01_LAMP"], 7.0, 12.0, rng)
	stats["workyard_stations"] = n


## SET01_BLOCK05 public kitchen: an open-air kitchen of two awnings on posts, two hearths, tables and benches.
func _kitchen(c3: Vector3, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var c := Vector2(c3.x, c3.z)
	var sp: Variant = _spot_near(c + Vector2(6.5, -3.5), 3.2)
	if sp is Vector3:
		var v: Vector3 = sp
		for k: int in 2:
			var o := Vector3(float(k) * 4.6 - 2.3, 0.0, 0.0)
			var g := _ground(v.x + o.x, v.z, v.y)
			_canopy(Vector3(v.x + o.x, g, v.z), 0.0, parent)
			_fit("BUILD_01_HEARTH", Vector3(v.x + o.x, g, v.z - 0.2), 0.0, parent, 120.0)
		_lamp_light(parent, Vector3(v.x, v.y + 2.0, v.z), 1.3, 9.0)
		stats["kitchen_awnings"] = 2
	_props_ring("SET01_BLOCK05", c, parent, ["BUILD_01_TABLE", "BUILD_01_TABLE", "BUILD_01_CHAIR", "BUILD_01_CHAIR", "BUILD_01_CHAIR",
		"BUILD_01_DISPLAY_CASE", "BUILD_01_STORAGE_CHEST", "BUILD_01_PLANTER"], 5.0, 11.0, rng)


## SET01_BLOCK07 keeper shelter: two animal shelters, a hoist frame, a rail paddock.
func _keeper(c3: Vector3, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var c := Vector2(c3.x, c3.z)
	_props_ring("SET01_BLOCK07", c, parent, ["BUILD_01_ANIMAL_SHELTER", "BUILD_01_ANIMAL_SHELTER", "BUILD_01_LIFT_FRAME", "BUILD_01_STORAGE_CHEST",
		"BUILD_01_LAMP"], 7.0, 13.0, rng)
	# a paddock ring of rails beyond the shelters (gaps where the ground is wet, steep or a spot is near)
	var pad_c := c + Vector2(-14.0, 6.0)
	for i: int in 10:
		var a := TAU * float(i) / 10.0
		var p := pad_c + Vector2(cos(a), sin(a)) * 6.5
		var t := _dry(p.x, p.y, 25.0)
		if not is_finite(t) or _near_spots(p, 1.5) or _near_lines(p, 0.6) or _in_rects(p, 0.5):
			continue
		_fit("BLD_KIT_Rail_4m", Vector3(p.x, t, p.y), -a + PI * 0.5, parent, 120.0)
		stats["paddock_rails"] = int(stats.get("paddock_rails", 0)) + 1


## SET01_BLOCK09 small home plots: garden beds (soil boxes planted with ground flowers) and planters.
func _gardens(c3: Vector3, parent: Node3D, rng: RandomNumberGenerator) -> void:
	var c := Vector2(c3.x, c3.z)
	var soil := _mat("soil", Color(0.33, 0.24, 0.17))
	var beds := 0
	for i: int in 14:
		if beds >= 5:
			break
		var a := rng.randf() * TAU
		var p := c + Vector2(cos(a), sin(a)) * lerpf(9.0, 16.0, rng.randf())
		var t := _dry(p.x, p.y, 12.0)
		if not is_finite(t) or _near_spots(p, 2.6) or _near_lines(p, 1.8) or _in_rects(p, 2.0) or _occupied(p, 1.8, "prop", 0.0):
			continue
		_occupy(p, 1.8, "prop")
		var yaw := rng.randf() * PI
		_box_mesh(parent, Vector3(p.x, t + 0.1, p.y), Vector3(3.0, 0.3, 1.2), soil, false, "GardenBed", yaw)
		for k: int in 6:
			var lp := Basis(Vector3.UP, yaw) * Vector3(-1.2 + float(k) * 0.48, 0.0, 0.25 * (1.0 if k % 2 == 0 else -1.0))
			var asset := GROUNDS[(i + k) % GROUNDS.size()]
			var bb := _box(asset)
			var s := 0.45 / maxf(bb.size.y, 0.01)
			_mm_add("SET01_BLOCK09", asset, Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(p.x + lp.x, t + 0.25 - bb.position.y * s, p.y + lp.z)), 60.0, false)
		beds += 1
	stats["garden_beds"] = beds
	_props_ring("SET01_BLOCK09", c, parent, ["BUILD_01_PLANTER", "BUILD_01_PLANTER", "BUILD_01_PLANTER", "BUILD_01_CHAIR", "BUILD_01_LAMP"], 6.0, 12.0, rng)


# --- Dena's inn (the art inn replaces the opening greybox) ----------------------------------------------------------------

func _ford() -> Node3D:
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene == null:
		return null
	var found: Array[Node] = scene.find_children("OpeningFord", "", true, false)
	return found[0] as Node3D if not found.is_empty() else null


func _is_kept(n: Node) -> bool:
	var cur: Node = n
	while cur != null:
		if cur.is_in_group(InteractionScript.CAMPAIGN_GROUP):
			return true
		cur = cur.get_parent()
	return false


## Hides the greybox meshes, labels and lights under `holder` and disables its colliders (interactables are kept).
func _retire_greybox(holder: Node) -> int:
	var n := 0
	for ch: Node in holder.find_children("*", "", true, false):
		if _is_kept(ch):
			continue
		if ch is CollisionShape3D:
			(ch as CollisionShape3D).disabled = true
			n += 1
		elif ch is GeometryInstance3D or ch is Light3D:
			(ch as Node3D).visible = false
	return n


## Hides the opening director's greybox inn (meshes off, colliders off) once the art inn stands. True when done.
func _retire_greybox_inn() -> bool:
	if inn.is_empty() or not bool(inn.get("art", false)) or bool(inn.get("greybox_hidden", false)):
		return true   # nothing to do: no art inn (keep the greybox) or already retired
	var ford := _ford()
	var dena := ford.get_node_or_null(^"DenaInn") if ford else null
	if dena == null or dena.get_child_count() == 0:
		return false
	inn["greybox_colliders_disabled"] = _retire_greybox(dena)
	inn["greybox_hidden"] = true
	# the art storey is 2.46 m (canon finished floor +3 m): the bed's use spot moves down onto the art upper floor
	if inn.has("bed_floor_y"):
		var spot0: Vector3 = (ford.get("spots") as Dictionary).get("OPEN_INN_BED", Vector3.ZERO)
		var drop: float = float(inn["bed_floor_y"]) - spot0.y
		var bu := (ford.get("uses") as Dictionary).get("OPEN_INN_BED") as Node3D
		if bu != null and absf(drop) < 2.0:
			bu.global_position.y += drop
			var sp: Vector3 = (ford.get("spots") as Dictionary)["OPEN_INN_BED"]
			(ford.get("spots") as Dictionary)["OPEN_INN_BED"] = Vector3(sp.x, float(inn["bed_floor_y"]), sp.z)
			inn["bed_spot_moved_m"] = drop
	return true


func _on_node_added_for_inn(n: Node) -> void:
	if n.name != &"DenaInn":
		return
	# the holder's meshes and colliders are added right after it: retire on the next frame
	await get_tree().process_frame
	if _retire_greybox_inn() and get_tree().node_added.is_connected(_on_node_added_for_inn):
		get_tree().node_added.disconnect(_on_node_added_for_inn)


func _inn_real() -> void:
	var site: Variant = _site("SITE_OPEN_INN")
	if not (site is Vector3):
		return
	var s: Vector3 = site
	var k: Dictionary = KITS["BLD_OCF_INN_DENA"]
	var fl := float(k["floor"])
	var at := Vector2(s.x + INN_OFFSET.x, s.z + INN_OFFSET.y)
	var fp: Array = k["fp"]
	var fc := Vector2(float(fp[0]) + float(fp[2]) * 0.5, float(fp[1]) + float(fp[3]) * 0.5)
	var gmin := INF
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var w := _w2(at, INN_YAW, fc + Vector2(float(fp[2]) * 0.5 * sx, float(fp[3]) * 0.5 * sz))
			gmin = minf(gmin, _ground(w.x, w.y, s.y - 1.0))
	var rec := _put_building("SET01_BLOCK03_INN", "BLD_OCF_INN_DENA", at, INN_YAW, gmin, s.y, s.y)
	if rec.is_empty():
		return
	var n := rec["node"] as Node3D
	var oy := s.y - fl
	inn = {"node": n, "origin": Vector3(at.x, oy, at.y), "yaw": INN_YAW, "floor_y": s.y, "upper_y": oy + INN_UPPER, "art": bool(rec["art"])}
	if not _retire_greybox_inn():
		# The opening director builds its greybox ford when an adventure starts, which can be after this module
		# (hub_main mounts us first). Retire it as soon as its DenaInn holder appears.
		get_tree().node_added.connect(_on_node_added_for_inn)
	if not bool(rec["art"]):
		return
	_open_stair_well(n)
	var xf := n.global_transform
	# the stair: a smooth hidden ramp over the art steps
	var sb := StaticBody3D.new()
	sb.name = "InnStairRamp"
	var cs := CollisionShape3D.new()
	var cv := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for x: float in [STAIR_X.x, STAIR_X.y]:
		pts.append(Vector3(x, fl - 0.02, STAIR_Z.y + 0.05))
		pts.append(Vector3(x, INN_UPPER - 0.02, STAIR_Z.x))
		pts.append(Vector3(x, fl - 0.02, STAIR_Z.x))
	cv.points = pts
	cs.shape = cv
	sb.add_child(cs)
	n.add_child(sb)
	sb.transform = Transform3D.IDENTITY
	# the rail on the well's open side, upstairs
	var rail := _box_mesh(n, xf * Vector3(WELL_BOX.position.x - 0.04, INN_UPPER + 0.5, 1.45), Vector3(0.08, 1.0, 3.3), _mat("rail", Color(0.42, 0.3, 0.2)), true, "InnWellRail", INN_YAW)
	rail.visibility_range_end = 120.0
	# furniture under the opening interactables (the table below, the bed upstairs), Dena's counter, a hearth
	var tbl: Variant = _site("OPEN_INN_TABLE")
	if tbl is Vector3:
		var tv: Vector3 = tbl
		_fit("BUILD_01_TABLE", Vector3(tv.x, s.y, tv.z), INN_YAW, n, 90.0)
		for sz: float in [-0.75, 0.75]:
			var cp := Vector3(tv.x, s.y, tv.z) + Basis(Vector3.UP, INN_YAW) * Vector3(0, 0, sz)
			_fit("BUILD_01_CHAIR", cp, INN_YAW + (PI if sz > 0.0 else 0.0), n, 90.0)
	var bed: Variant = _site("OPEN_INN_BED")
	if bed is Vector3:
		var bv: Vector3 = bed
		_fit("BUILD_01_BED", Vector3(bv.x, oy + INN_UPPER - 0.02, bv.z), INN_YAW, n, 90.0)
		inn["bed_floor_y"] = oy + INN_UPPER
	_fit("BUILD_01_DISPLAY_CASE", Vector3(s.x - 1.3, s.y, s.z + 0.9), INN_YAW, n, 90.0)
	var hp := xf * Vector3(3.3, fl, -2.8)
	_fit("BUILD_01_HEARTH", hp, INN_YAW + PI * 0.5, n, 90.0)
	_fit("BUILD_01_STORAGE_CHEST", xf * Vector3(-5.2, INN_UPPER, -3.6), INN_YAW, n, 90.0)
	for lp: Vector3 in [Vector3(0.0, 2.9, -1.0), Vector3(-3.5, INN_UPPER + 1.9, 0.0), Vector3(2.5, INN_UPPER + 1.9, -2.5)]:
		_lamp_light(n, xf * lp, 1.3, 8.0)
	_door_lamps(rec)
	_label(n, xf * Vector3(0.0, 11.5, 0.0), "Dena Marr's inn (art track, not accepted)", 80.0)


## Opens the art inn's upper floor over the stair: the floor collider over the well is replaced by one that stops at the
## well, and the floor triangles inside WELL_BOX are cut from the visual mesh (art_manifest: "open it when placing").
func _open_stair_well(n: Node3D) -> void:
	var inv := n.global_transform.affine_inverse()
	var removed := 0
	for c: Node in n.find_children("*", "CollisionShape3D", true, false):
		var cs := c as CollisionShape3D
		if cs.shape == null:
			continue
		var bb := _shape_box(cs.shape)
		var lb := (inv * cs.global_transform) * bb
		var cc := lb.get_center()
		# the upper-floor module over the stair: a thin horizontal slab at y 3.49-3.69 covering x 1.84-5.84, z -0.78-3.22
		if lb.size.y < 0.4 and absf(cc.y - 3.59) < 0.2 and cc.x > 3.0 and cc.x < 4.5 and cc.z > 0.6 and cc.z < 1.8:
			cs.disabled = true
			removed += 1
			var keep := BoxShape3D.new()
			var x0 := lb.position.x
			var x1 := WELL_BOX.position.x
			keep.size = Vector3(x1 - x0, lb.size.y, lb.size.z)
			var b := StaticBody3D.new()
			b.name = "InnUpperFloorKept"
			var ks := CollisionShape3D.new()
			ks.shape = keep
			b.add_child(ks)
			n.add_child(b)
			b.transform = Transform3D(Basis.IDENTITY, Vector3((x0 + x1) * 0.5, cc.y, cc.z))
	inn["well_collider_removed"] = removed
	var cut := 0
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		var am := mi.mesh as ArrayMesh
		if am == null:
			continue
		var to_b := inv * mi.global_transform
		var out := ArrayMesh.new()
		var any := false
		for si: int in am.get_surface_count():
			var arr := am.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			if idx.is_empty():
				for i: int in verts.size():
					idx.append(i)
			var kept := PackedInt32Array()
			for t: int in range(0, idx.size() - 2, 3):
				var cen := to_b * ((verts[idx[t]] + verts[idx[t + 1]] + verts[idx[t + 2]]) / 3.0)
				if WELL_BOX.has_point(cen):
					cut += 1
					any = true
					continue
				kept.append(idx[t])
				kept.append(idx[t + 1])
				kept.append(idx[t + 2])
			arr[Mesh.ARRAY_INDEX] = kept
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			out.surface_set_material(si, am.surface_get_material(si))
		if any:
			mi.mesh = out
	inn["well_cut_tris"] = cut


static func _shape_box(sh: Shape3D) -> AABB:
	if sh is BoxShape3D:
		var s := (sh as BoxShape3D).size
		return AABB(-s * 0.5, s)
	var pts := PackedVector3Array()
	if sh is ConcavePolygonShape3D:
		pts = (sh as ConcavePolygonShape3D).get_faces()
	elif sh is ConvexPolygonShape3D:
		pts = (sh as ConvexPolygonShape3D).points
	if pts.is_empty():
		return AABB()
	var bb := AABB(pts[0], Vector3.ZERO)
	for p: Vector3 in pts:
		bb = bb.expand(p)
	return bb


# --- the trading yard ----------------------------------------------------------------------------------------------------

func _yard() -> void:
	var ford := _ford()
	var town: Variant = _site("SITE_OPEN_TOWN")
	if not (town is Vector3):
		return
	var tv: Vector3 = town
	var parent := _holder("TradingYard")
	if ford:
		var yard := ford.get_node_or_null(^"TradingYard") as Node3D
		if yard:
			var kinds: Array[String] = ["PRP_MARKET_STALL_OCHRE", "PRP_MARKET_STALL_TEAL", "PRP_MARKET_STALL_RUST"]
			var i := 0
			for st: Node in yard.get_children():
				if not str(st.name).contains("MarketStall"):
					continue
				var s3 := st as Node3D
				_retire_greybox(s3)
				var g := s3.global_transform
				_fit(kinds[i % kinds.size()], g.origin, g.basis.get_euler().y, parent, 160.0)
				_occupy(Vector2(g.origin.x, g.origin.z), 1.7, "prop")
				i += 1
			stats["yard_stalls_replaced"] = i
	# the wagon under repair in the wheel yard (the art wagon; Bartle's escort wagon keeps its bound stand-in)
	var kp: Variant = _site("OPEN_KETTA")
	if kp is Vector3:
		var kv: Vector3 = kp
		var bb := _box("PRP_WAGON_BARTLE")
		var rad := maxf(bb.size.x, bb.size.z) * 0.5
		var wp: Variant = _spot_near(Vector2(kv.x + 3.0, kv.z - 4.5), rad, 14.0)
		if wp is Vector3:
			var w: Vector3 = wp
			_fit("PRP_WAGON_BARTLE", w, 0.35, parent, 180.0)
			stats["yard_wagon"] = 1
	_props_ring("YARD", Vector2(tv.x, tv.z), parent, ["BUILD_01_LAMP", "BUILD_01_LAMP", "BUILD_01_STORAGE_CHEST", "BUILD_01_STORAGE_CHEST",
		"BUILD_01_PLANTER", "BUILD_01_DISPLAY_CASE"], 9.0, 15.0, _seeded("YARD:props"))


# --- streets, lanes, boardwalks ------------------------------------------------------------------------------------------

func _polylines() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var d: Variant = _json(STREETS)
	var rows: Array = d if d is Array else ((d as Dictionary).get("rows", []) if d is Dictionary else [])
	for r: Variant in rows:
		var rd: Dictionary = r
		if str(rd.get("settlement", "")) != "SET01":
			continue
		var pts: Array[Vector2] = []
		for p: Variant in rd.get("points_xz", []):
			pts.append(Vector2(float((p as Array)[0]), float((p as Array)[1])))
		out.append({"id": str(rd.get("id", "")), "pts": pts, "hw": 1.6})
	return out


## The canon streets and a lane from each block to the nearest street: keep-outs first (so buildings avoid them), then
## the ribbons, edge stones and boardwalks.
func _streets() -> void:
	var lines := _polylines()
	var blocks: Array[Vector2] = []
	for id: String in BLOCK_IDS:
		var p: Variant = _site(id)
		if p is Vector3 and id != "SET01_BLOCK03":   # the inn joins the yard by the canon FIT route
			blocks.append(Vector2((p as Vector3).x, (p as Vector3).z))
	var town: Variant = _site("SITE_OPEN_TOWN")
	if town is Vector3:
		blocks.append(Vector2((town as Vector3).x, (town as Vector3).z))
	var lanes: Array[Dictionary] = []
	for b: Vector2 in blocks:
		var best := INF
		var q := b
		for l: Dictionary in lines:
			var pts: Array[Vector2] = l["pts"]
			for i: int in pts.size() - 1:
				var ab := pts[i + 1] - pts[i]
				var tt := clampf((b - pts[i]).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
				var cand := pts[i] + ab * tt
				if b.distance_to(cand) < best:
					best = b.distance_to(cand)
					q = cand
		if best > 6.0 and best < 160.0:
			# the lane stops at the yard edge (the yard itself stays open)
			var dir := (q - b).normalized()
			var lane_pts: Array[Vector2] = [b + dir * 7.0, q]
			lanes.append({"id": "LANE", "pts": lane_pts, "hw": 1.1})
	lines.append_array(lanes)
	for l: Dictionary in lines:
		var pts: Array[Vector2] = l["pts"]
		for i: int in pts.size() - 1:
			_lines.append({"a": pts[i], "b": pts[i + 1], "hw": float(l["hw"])})
	var k := 0
	for l: Dictionary in lines:
		_lay_path("%s_%d" % [str(l["id"]), k], l["pts"] as Array[Vector2], float(l["hw"]))
		k += 1


## One street or lane: resampled every 2 m; dry runs get a packed-earth ribbon draped on the terrain and edge stones;
## wet runs get a plank boardwalk (deck 0.45 m above the highest water of the run, rails, piles) with ramps to the banks.
func _lay_path(id: String, pts: Array[Vector2], hw: float) -> void:
	var samples: Array[Vector3] = []   # x, ground, z
	var wet: Array[bool] = []
	var water: Array[float] = []
	for i: int in pts.size() - 1:
		var a := pts[i]
		var b := pts[i + 1]
		var n := maxi(ceili(a.distance_to(b) / 2.0), 1)
		for j: int in n + (1 if i == pts.size() - 2 else 0):
			var p := a.lerp(b, float(j) / float(n))
			var t := _ty(p.x, p.y)
			if not is_finite(t):
				t = 0.0
			var w := NpcSpawner.water_y(self, p.x, p.y)
			samples.append(Vector3(p.x, t, p.y))
			var is_wet := (is_finite(w) and w > t - 0.05) or RouteFollower.below_canon_water(p.x, p.y, t)
			wet.append(is_wet)
			water.append(w if is_finite(w) else t)
	if samples.size() < 2:
		return
	var parent := _holder("Streets")
	# runs
	var i0 := 0
	while i0 < samples.size():
		var i1 := i0
		while i1 + 1 < samples.size() and wet[i1 + 1] == wet[i0]:
			i1 += 1
		if wet[i0]:
			_boardwalk(parent, id, samples, water, maxi(i0 - 1, 0), mini(i1 + 1, samples.size() - 1), hw)
		elif i1 > i0:
			_ribbon(parent, id, samples, i0, i1, hw)
		i0 = i1 + 1
	street_m += float(samples.size()) * 2.0


func _side(samples: Array[Vector3], i: int) -> Vector2:
	var a := samples[maxi(i - 1, 0)]
	var b := samples[mini(i + 1, samples.size() - 1)]
	var d := Vector2(b.x - a.x, b.z - a.z)
	if d.length() < 0.001:
		return Vector2(1, 0)
	d = d.normalized()
	return Vector2(-d.y, d.x)


func _ribbon(parent: Node3D, id: String, samples: Array[Vector3], i0: int, i1: int, hw: float) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rows: Array[PackedVector3Array] = []
	for i: int in range(i0, i1 + 1):
		var s := samples[i]
		var sd := _side(samples, i)
		var row := PackedVector3Array()
		for f: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			var x := s.x + sd.x * hw * f
			var z := s.z + sd.y * hw * f
			row.append(Vector3(x, _ground(x, z, s.y) + 0.06, z))
		rows.append(row)
	for r: int in rows.size() - 1:
		for c: int in 4:
			var a := rows[r][c]
			var b := rows[r][c + 1]
			var cc := rows[r + 1][c]
			var d := rows[r + 1][c + 1]
			for v: Vector3 in [a, cc, b, b, cc, d]:
				st.add_vertex(v)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.name = ("Path_" + id).validate_node_name()
	mi.mesh = st.commit()
	mi.material_override = _mat("earth", Color(0.47, 0.38, 0.27), 1.0)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 260.0
	parent.add_child(mi)
	# path-edge stones every ~1.5 m on both sides (set_dressing P01 / R01)
	var cluster := "ST_%s_%d" % [id, int(float(i0) / 40.0)]
	for i: int in range(i0, i1 + 1):
		var s := samples[i]
		var sd := _side(samples, i)
		var yaw := atan2(-sd.y, sd.x) + PI * 0.5
		for f: float in [-1.0, 1.0]:
			var p := Vector2(s.x, s.z) + sd * (hw + 0.45) * f
			if _near_spots(p, 1.0) or _in_rects(p, 0.4):
				continue
			var t := _dry(p.x, p.y, 40.0)
			if not is_finite(t):
				continue
			var bb := _box("ENV_WL_PathEdgeStones")
			var sc := 0.85 + 0.1 * float(i % 3)
			_mm_add(cluster, "ENV_WL_PathEdgeStones", Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(sc, sc, sc)), Vector3(p.x, t - 0.08 - bb.position.y * sc, p.y)), 90.0, false)
			stats["edge_stones"] = int(stats.get("edge_stones", 0)) + 1
	stats["ribbons"] = int(stats.get("ribbons", 0)) + 1


func _boardwalk(parent: Node3D, id: String, samples: Array[Vector3], water: Array[float], i0: int, i1: int, hw: float) -> void:
	var top := -INF
	for i: int in range(i0, i1 + 1):
		top = maxf(top, water[i])
	var deck_y := top + 0.45
	var plank := _mat("plank", Color(0.5, 0.37, 0.24))
	var body := StaticBody3D.new()
	body.name = ("Boardwalk_" + id).validate_node_name()
	parent.add_child(body)
	var w := hw * 2.0 + 0.4
	for i: int in range(i0, i1):
		var a := samples[i]
		var b := samples[i + 1]
		var mid := (a + b) * 0.5
		var seg := Vector2(b.x - a.x, b.z - a.z)
		var yaw := atan2(seg.x, seg.y)
		# the end segments slope from the bank ground to the deck (no step to climb)
		var ya := a.y + 0.05 if i == i0 else deck_y
		var yb := b.y + 0.05 if i + 1 == i1 else deck_y
		var y := (ya + yb) * 0.5
		var length := seg.length() + 0.1
		var pitch := atan2(yb - ya, seg.length())
		var xf := Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -pitch), Vector3(mid.x, y - 0.1, mid.z))
		var mi := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(w, 0.2, length)
		mi.mesh = bm
		mi.material_override = plank
		mi.visibility_range_end = 260.0
		parent.add_child(mi)
		mi.global_transform = xf
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = Vector3(w, 0.2, length)
		cs.shape = sh
		body.add_child(cs)
		cs.global_transform = xf
		# rails both sides and a pile every second segment, down to the bed
		for f: float in [-1.0, 1.0]:
			var rx := xf * Vector3(f * (w * 0.5 - 0.05), 0.6, 0.0)
			var rail := MeshInstance3D.new()
			var rm := BoxMesh.new()
			rm.size = Vector3(0.08, 0.08, length)
			rail.mesh = rm
			rail.material_override = plank
			rail.visibility_range_end = 160.0
			parent.add_child(rail)
			rail.global_transform = Transform3D(xf.basis, rx + Vector3(0, 0.45, 0))
			var rcs := CollisionShape3D.new()
			var rsh := BoxShape3D.new()
			rsh.size = Vector3(0.1, 1.0, length)
			rcs.shape = rsh
			body.add_child(rcs)
			rcs.global_transform = Transform3D(xf.basis, rx + Vector3(0, 0.1, 0))
			if i % 2 == 0:
				var bed_y := minf(a.y, b.y)
				var ph := maxf(y - bed_y, 0.5)
				var pile := MeshInstance3D.new()
				var pm := BoxMesh.new()
				pm.size = Vector3(0.22, ph, 0.22)
				pile.mesh = pm
				pile.material_override = plank
				pile.visibility_range_end = 160.0
				parent.add_child(pile)
				pile.global_transform = Transform3D(xf.basis, xf * Vector3(f * (w * 0.5 - 0.1), -ph * 0.5, 0.0))
		boardwalk_m += length
	stats["boardwalks"] = int(stats.get("boardwalks", 0)) + 1


## Verges along the streets: a shrub every ~7 m on alternating sides, a mid or tall tree every ~22 m set back, an
## outcrop on the outer side of bends.
func _street_verges() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("verges")
	var k := 0
	for l: Dictionary in _lines:
		var a: Vector2 = l["a"]
		var b: Vector2 = l["b"]
		var hw := float(l["hw"])
		var length := a.distance_to(b)
		if length < 1.0:
			continue
		var dir := (b - a) / length
		var side := Vector2(-dir.y, dir.x)
		var cluster := "VERGE_%d" % int(float(k) / 6.0)
		var d := 3.0
		var flip := 1.0
		while d < length:
			var p := a + dir * d
			_plant(cluster, "shrub", SHRUBS[k % SHRUBS.size()], p + side * flip * (hw + 1.6 + rng.randf() * 1.6), lerpf(1.0, 2.2, rng.randf()), rng.randf() * TAU)
			if int(d) % 22 < 7:
				var kind := "tall" if rng.randf() < 0.35 else "mid"
				var asset := GIANTS[2] if kind == "tall" else MIDS[k % MIDS.size()]
				_plant(cluster, kind, asset, p - side * flip * (hw + 5.5 + rng.randf() * 3.0), lerpf(9.0, 18.0, rng.randf()) if kind == "tall" else lerpf(6.0, 9.0, rng.randf()), rng.randf() * TAU)
			if rng.randf() < 0.18:
				_plant(cluster, "ground", GROUNDS[k % GROUNDS.size()], p + side * flip * (hw + 1.0), 0.5, rng.randf() * TAU)
			flip = -flip
			d += lerpf(6.0, 9.0, rng.randf())
			k += 1


## Tall trees along the settlement extent (EXTENT_SET01) so the town reads as enclosed woodland, not an open plain.
func _perimeter() -> void:
	var d: Variant = _json(EXTENTS)
	var rows: Array = d if d is Array else ((d as Dictionary).get("rows", []) if d is Dictionary else [])
	var poly: Array[Vector2] = []
	for r: Variant in rows:
		if str((r as Dictionary).get("settlement", "")) == "SET01":
			for p: Variant in (r as Dictionary).get("polygon_xz", []):
				poly.append(Vector2(float((p as Array)[0]), float((p as Array)[1])))
	if poly.size() < 3:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("EXTENT_SET01")
	for i: int in poly.size():
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var length := a.distance_to(b)
		var dir := (b - a) / maxf(length, 0.001)
		var side := Vector2(-dir.y, dir.x)
		var cluster := "EDGE_%d" % i
		var s := 4.0
		while s < length:
			var p := a + dir * s + side * rng.randf_range(-6.0, 6.0)
			var giant := rng.randf() < 0.3
			_plant(cluster, "giant" if giant else "tall", GIANTS[i % 2] if giant else GIANTS[2], p, lerpf(20.0, 30.0, rng.randf()) if giant else lerpf(15.0, 21.0, rng.randf()), rng.randf() * TAU)
			for _j: int in 2:
				_plant(cluster, "shrub", SHRUBS[rng.randi() % SHRUBS.size()], p + Vector2(rng.randf_range(-5.0, 5.0), rng.randf_range(-5.0, 5.0)), lerpf(1.2, 2.4, rng.randf()), rng.randf() * TAU)
			if rng.randf() < 0.4:
				_plant(cluster, "mid", MIDS[rng.randi() % MIDS.size()], p + side * rng.randf_range(5.0, 9.0), lerpf(6.0, 9.5, rng.randf()), rng.randf() * TAU)
			s += rng.randf_range(12.0, 17.0)


## The R01 road from the camp to the inn (set_dressing R01): verge shrubs every 6-10 m on alternating sides, outcrops
## or logs on the outer side of bends, flowers in gaps, path-edge stones near the town; the cart width (3.5 m) stays clear.
func _road() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("R01_ROAD")
	var k := 0
	for rid: String in ROAD_ROUTES:
		var pts := RouteFollower.route_points(rid)
		if pts.size() < 2:
			continue
		var cluster := "ROAD_" + rid.substr(4, 22)
		var travelled := 0.0
		var next_at := 4.0
		var flip := 1.0
		for i: int in pts.size() - 1:
			var a := Vector2(pts[i].x, pts[i].z)
			var b := Vector2(pts[i + 1].x, pts[i + 1].z)
			var seg := a.distance_to(b)
			if seg < 0.01:
				continue
			var dir := (b - a) / seg
			var side := Vector2(-dir.y, dir.x)
			var bend := 0.0
			if i + 2 < pts.size():
				var dn := Vector2(pts[i + 2].x - pts[i + 1].x, pts[i + 2].z - pts[i + 1].z).normalized()
				bend = dir.angle_to(dn)
			while next_at <= travelled + seg:
				var p := a + dir * (next_at - travelled)
				_plant(cluster, "shrub", SHRUBS[k % SHRUBS.size()], p + side * flip * rng.randf_range(3.0, 4.6), lerpf(1.0, 2.2, rng.randf()), rng.randf() * TAU)
				if rng.randf() < 0.25:
					_plant(cluster, "ground", GROUNDS[k % GROUNDS.size()], p - side * flip * rng.randf_range(2.6, 3.4), 0.55, rng.randf() * TAU)
				if rng.randf() < 0.3:
					_plant(cluster, "mid", MIDS[k % MIDS.size()], p + side * flip * rng.randf_range(6.5, 10.0), lerpf(6.0, 9.0, rng.randf()), rng.randf() * TAU)
				flip = -flip
				next_at += rng.randf_range(6.0, 10.0)
				k += 1
			if absf(bend) > deg_to_rad(18.0):
				var outer := -signf(bend)
				var asset := ROCKS[k % ROCKS.size()] if rng.randf() < 0.6 else LOGS[0]
				_plant(cluster, "rock" if asset != LOGS[0] else "log", asset, b + side * outer * rng.randf_range(5.0, 7.0), lerpf(1.6, 3.4, rng.randf()), rng.randf() * TAU)
			travelled += seg
		stats["road_routes"] = int(stats.get("road_routes", 0)) + 1


## The D13 entrance: outcrops, a root arch and two giant trees frame the door; the approach (east) stays open.
func _d13_approach() -> void:
	var p: Variant = _site("D13")
	if not (p is Vector3):
		return
	var c := Vector2((p as Vector3).x, (p as Vector3).z)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("D13_APPROACH")
	var placed := 0
	for _i: int in 30:
		if placed >= 7:
			break
		var a := deg_to_rad(rng.randf_range(70.0, 290.0))
		var q := c + Vector2(cos(a), sin(a)) * rng.randf_range(7.0, 16.0)
		var kind := "rock" if placed < 4 else ("log" if placed == 4 else "giant")
		var asset := ROCKS[placed % 2] if kind == "rock" else (LOGS[1] if kind == "log" else GIANTS[placed % 2])
		var h := rng.randf_range(2.8, 5.0) if kind == "rock" else (1.0 if kind == "log" else rng.randf_range(24.0, 30.0))
		if _plant("D13", kind, asset, q, h, rng.randf() * TAU):
			placed += 1
	stats["d13_frame"] = placed


## Keep-outs known before anything is placed: the R01 road (cart width), the D13 door and its approach, the graves.
func _early_keepouts() -> void:
	for rid: String in ROAD_ROUTES:
		var pts := RouteFollower.route_points(rid)
		for i: int in pts.size() - 1:
			_lines.append({"a": Vector2(pts[i].x, pts[i].z), "b": Vector2(pts[i + 1].x, pts[i + 1].z), "hw": 1.75})
	var d: Variant = _site("D13")
	if d is Vector3:
		var c := Vector2((d as Vector3).x, (d as Vector3).z)
		_spots.append(c)
		_lines.append({"a": c, "b": c + Vector2(14.0, 0.0), "hw": 3.0})
	for gid: String in GRAVES:
		var g: Variant = _site(gid)
		if g is Vector3:
			_spots.append(Vector2((g as Vector3).x, (g as Vector3).z))
			_spots.append(Vector2((g as Vector3).x + 2.2, (g as Vector3).z))


func _seeded(key: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash(key)
	return r


## Quest encounters this module starts on dry ground never auto-start at their canon site (the ford water).
func _disable_auto() -> void:
	var drops := get_node_or_null(^"/root/Drops")
	var ed: Node = drops.call("encounters") as Node if drops and drops.has_method("encounters") else null
	if ed:
		for eid: String in ENCOUNTERS.keys():
			ed.call("set_auto", eid, false)


# --- graves and OPEN_GRAVE_REST ------------------------------------------------------------------------------------------

func _graves() -> void:
	var parent := _holder("Graves")
	for gid: String in GRAVES:
		var p: Variant = _site(gid)
		if not (p is Vector3):
			continue
		var g: Vector3 = p
		var at := Vector2(g.x + 2.2, g.z)   # beside the respawn point, never on it
		var t := _ground(at.x, at.y, g.y)
		var stone := _fit("ENV_RS_rock_medium_outcrop_Woodland", Vector3(at.x, t - 0.15, at.y), 0.4, parent, 220.0, 1.8)
		_fit("BUILD_01_LAMP", Vector3(at.x - 0.9, _ground(at.x - 0.9, at.y + 1.0, t), at.y + 1.0), 0.0, parent, 140.0)
		_lamp_light(parent, Vector3(at.x - 0.9, t + 1.8, at.y + 1.0), 0.9, 6.0)
		var rng := RandomNumberGenerator.new()
		rng.seed = hash(gid)
		for k: int in 8:
			var a := TAU * float(k) / 8.0 + rng.randf() * 0.4
			var q := at + Vector2(cos(a), sin(a)) * rng.randf_range(1.2, 2.2)
			_plant("GRAVES", "ground", GROUNDS[k % 2], q, 0.45, rng.randf() * TAU, false)
		var nm := "waygrave" if gid.begins_with("GRAVE_") else "grave of the road"
		_label(parent, Vector3(at.x, t + 2.6, at.y), "STAND-IN: %s %s" % [gid, nm], 35.0)
		var it: Node3D = InteractionScript.Interactable.new("REST_" + gid, "rest", "the %s (rest 8 s)" % nm)
		it.set_meta(&"campaign_owned", true)
		parent.add_child(it)
		it.global_position = Vector3(at.x - 0.6, t + 0.6, at.y - 0.6)
		it.set("on_use", func(pl: Node3D) -> void: begin_rest(gid, pl))
		grave_rests[gid] = it
		if stone:
			stats["grave_props"] = int(stats.get("grave_props", 0)) + 1


func _combat_of(p: Node3D) -> Node:
	return p.get_node_or_null(^"combat") if p else null


func _hud() -> Node:
	var scene := get_tree().current_scene if is_inside_tree() else null
	return scene.get("hud") as Node if scene and scene.get("hud") is Node else null


func _flash(text: String) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 2.5)


## canon OPEN_GRAVE_REST: an optional 8 s uninterrupted rest at a grave heals to full; it costs nothing and grants no
## XP, resource bonus, buff or cooldown reset; damage, combat or walking away stops it. Returns true when it started.
func begin_rest(grave_id: String, p: Node3D) -> bool:
	var cmb := _combat_of(p)
	var camp := get_node_or_null(^"/root/Campaign")
	if cmb == null or camp == null or not bool(camp.call("is_active")):
		return false
	if not _rest.is_empty():
		return false
	if bool(cmb.get("knocked")):
		return false
	if float(cmb.call("seconds_since_combat")) < 3.0:
		_flash("You cannot rest while fighting.")
		return false
	if float(cmb.get("hp")) >= float(cmb.get("max_hp")):
		_flash("You are already rested.")
		return false
	_rest = {"grave": grave_id, "t": 0.0, "at": p.global_position, "player": p, "since": float(cmb.call("seconds_since_combat"))}
	if not cmb.is_connected("took_hit", _on_rest_hit):
		cmb.connect("took_hit", _on_rest_hit)
	_flash("Resting at the grave... (%d s)" % int(REST_S))
	return true


func _on_rest_hit(_amount: float) -> void:
	if not _rest.is_empty():
		_end_rest(false, "Rest interrupted.")


func is_resting() -> bool:
	return not _rest.is_empty()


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


# --- MQ03 hooks ----------------------------------------------------------------------------------------------------------

func _mq03_hooks() -> void:
	var parent := _holder("QuestHooks")
	# the three returned deliveries (OP_OBJ03): at the doors of the green's home, the civic room and a garden home
	var doors: Array[String] = ["SET01_BLOCK01_HOME", "SET01_BLOCK02_CIVIC", "SET01_BLOCK09_HOME"]
	var i := 0
	for bid: String in doors:
		var rec: Dictionary = buildings.get(bid, {})
		var at: Vector3
		if rec.has("front"):
			at = rec["front"]
		else:
			var c: Variant = _site(bid.substr(0, 13))
			if not (c is Vector3):
				continue
			at = (c as Vector3) + Vector3(4.0, 0.0, -4.0)
		at.y = _ground(at.x, at.z, at.y)
		var idx := i
		var it: Node3D = InteractionScript.Interactable.new("OP_OBJ03", "interact", "Bartle's delivery parcel %d" % (idx + 1))
		it.set_meta(&"campaign_owned", true)
		parent.add_child(it)
		it.global_position = at + Vector3(0, 0.4, 0)
		it.set("on_use", func(_pl: Node3D) -> void: deliver_parcel(idx))
		_box_mesh(it, at + Vector3(0, 0.2, 0), Vector3(0.55, 0.4, 0.45), _mat("parcel", Color(0.66, 0.52, 0.33)), false, "Parcel")
		_label(it, at + Vector3(0, 1.1, 0), "STAND-IN: delivery parcel %d (MQ03)" % (idx + 1), 30.0)
		it.visible = false
		parcels.append(it)
		i += 1
	# MQ03_04: the public supplies at the kitchen (SET01_BLOCK05) and the paid-excursion board (C01)
	var kc: Variant = _site("SET01_BLOCK05")
	if kc is Vector3:
		var k3: Vector3 = kc
		for pair: Array in [["SET01_BLOCK05", "Public kitchen supplies", Vector2(-4.5, 3.5)], ["C01", "Paid excursion contract board (C01)", Vector2(4.0, 4.5)]]:
			var want := Vector2(k3.x, k3.z) + (pair[2] as Vector2)
			var sp: Variant = _spot_near(want, 0.8, 22.0)
			if not (sp is Vector3):
				continue
			var v: Vector3 = sp
			var it2: Node3D = InteractionScript.Interactable.new(str(pair[0]), "choose", str(pair[1]))
			it2.set_meta(&"campaign_owned", true)
			parent.add_child(it2)
			it2.global_position = v + Vector3(0, 0.9, 0)
			if str(pair[0]) == "C01":
				_box_mesh(it2, v + Vector3(0, 1.0, 0), Vector3(0.14, 2.0, 0.14), _mat("plank", Color(0.5, 0.37, 0.24)), true, "BoardPost")
				_box_mesh(it2, v + Vector3(0, 1.6, 0.08), Vector3(1.0, 0.7, 0.05), _mat("notice", Color(0.9, 0.86, 0.72)), false, "Board")
			else:
				_fit("BUILD_01_DISPLAY_CASE", v, 0.0, it2, 90.0)
			_label(it2, v + Vector3(0, 2.4, 0), "STAND-IN: " + str(pair[1]), 30.0)
			choose_points[str(pair[0])] = it2


## E on parcel `i` while MQ03_01_B is current: one delivery (event id per parcel, so a parcel never counts twice).
func deliver_parcel(i: int) -> bool:
	var qr := get_node_or_null(^"/root/QuestRunner")
	if qr == null or str(qr.call("current_record", "MQ03")) != "MQ03_01_B":
		_flash("Nothing to deliver right now.")
		return false
	var moved: Array = qr.call("notify", "deliver", {"item": "OP_OBJ03", "target": "OP_OBJ03", "count": 1, "event_id": "MQ03_parcel_%d" % i})
	if not moved.has("MQ03_01_B"):
		_flash("Already returned.")
		return false
	_delivered[i] = true
	if i >= 0 and i < parcels.size():
		parcels[i].visible = false
	_flash("Delivery returned.")
	return true


func _process(delta: float) -> void:
	if not _rest.is_empty():
		_tick_rest(delta)
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	var camp := get_node_or_null(^"/root/Campaign")
	var qr := get_node_or_null(^"/root/QuestRunner")
	var on := camp != null and qr != null and bool(camp.call("is_active"))
	var cur := str(qr.call("current_record", "MQ03")) if on else ""
	for i: int in parcels.size():
		parcels[i].visible = cur == "MQ03_01_B" and not _delivered.has(i)
	if not on:
		_delivered.clear()
		return
	var drops := get_node_or_null(^"/root/Drops")
	var ed: Node = drops.call("encounters") as Node if drops and drops.has_method("encounters") else null
	if ed == null:
		return
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	var active: Array = qr.call("active_records")
	for eid: String in ENCOUNTERS.keys():
		ed.call("set_auto", eid, false)
		var pair: Array = ENCOUNTERS[eid]
		if not active.has(str(pair[0])) or p == null or bool(ed.call("is_encounter_resolved", eid)):
			continue
		var spot: Variant = qr.call("site_position", str(pair[1]))
		if spot is Vector3 and RouteFollower._flat(p.global_position, spot as Vector3) <= ENCOUNTER_M:
			var got: Array = ed.call("activate", eid, spot)
			if not got.is_empty():
				encounter_spots[eid] = spot
