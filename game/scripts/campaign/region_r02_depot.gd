extends Node3D
## Lantern Depot, SET02 (build-1-40 D2, 2026-10-20, PROVISIONAL). One hub module, mounted from scripts/hub_main.gd
## _ready with one line AFTER the homestead (and the D1 quarry) and BEFORE the npc spawner:
##   preload("res://scripts/campaign/region_r02_depot.gd").mount(self)   # build-1-40 D2: Lantern Depot (SET02), MQ04-MQ05 hooks
## Light mode (Tyler 2026-10-20: no asset building or new imports): greybox boxes plus the art track's already imported
## flora and props. Every building is a labelled STAND-IN greybox.
## What it builds (always):
##   - the six SET02 blocks at their canon terrain_fit survey points (BLOCK01 y 191.8 ... BLOCK06 y 270.9; the depot
##     spans about 230 m of height): per block three to four greybox buildings (stone footing down to the lowest ground
##     under it, timber walls, a pitched slab roof), a lantern post, a STAND-IN label. The block centre stays open
##     (canon objects and NPC stations stand within 6 m of it).
##   - enclosure and height around every block (PROVISIONAL R02 reskin set, the same as D1): tall "wacky" trees, mid
##     umbrellas, shrubs, ground cover and outcrops on slopes, MultiMesh per block; never within the keep-outs (block
##     centres, the D02 door, GRAVE_D02, canon objects).
##   - MQ04_05's barricade (canon OP_OBJ11, "fastened from outside") at BLOCK05: greybox planks across a door frame and
##     an interactable OP_OBJ11 (no canon placement row exists for it).
## Quest hooks (only in an adventure):
##   - ENC_MQ04_03_PACK (MQ04_03, canon site D01 = the quarry door) never auto-starts at the door; this module starts it
##     on the broad haul-track approach below the door (D1's track, PACK_LOCAL from the door) when MQ04_03 is active and
##     the player is within ENCOUNTER_M.
##   - MQ05_02 (kill four CR001): the ENC_D02_WORK_SPINE pack retreats at 20 % (stage spec), so retreats send no kill;
##     once the encounter is resolved (killed or driven off) this module counts its four individuals (PROVISIONAL).
##   - MQ05_05 "survive" at D02_ROOM04 (the escape ramp): nothing in the dungeon sends it, so holding the ramp room for
##     HOLD_S seconds while MQ05_05 is current sends QuestRunner.notify("survive", {target D02_ROOM04, site D02}).
## MQ04_01/02/04/06, MQ05_01..04 and MQ05_06 need nothing here: QuestRunner, the spawner, dungeon_instance.gd and the
## encounter director report them.

const InteractionScript := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const NpcSpawner := preload("res://scripts/campaign/npc_spawner.gd")
const SELF_PATH := "res://scripts/campaign/region_r02_depot.gd"
const NODE_NAME := "LanternDepotR02"
const ART := "res://data/campaign/art_manifest.json"
const BLOCKS: Array[String] = ["SET02_BLOCK01", "SET02_BLOCK02", "SET02_BLOCK03", "SET02_BLOCK04", "SET02_BLOCK05", "SET02_BLOCK06"]
## terrain_fit survey points (fallbacks when QuestRunner has no site)
const BLOCK_FALLBACK: Array[Vector3] = [Vector3(2752.0, 191.839, 2088.0), Vector3(2872.0, 61.853, 2020.0), Vector3(3012.0, 36.648, 1920.0),
	Vector3(2996.0, 59.608, 2024.0), Vector3(2960.0, 61.884, 2128.0), Vector3(2728.0, 270.93, 2176.0)]
const KEEP_SITES: Array[String] = ["D02", "GRAVE_D02"]
const KEEP_OBJECTS: Array[String] = ["OBJ_MQ04_ABANDONED_TOOLS", "NPC007"]
const BARRICADE_ID := "OP_OBJ11"
const BARRICADE_BLOCK := 4                       ## index of SET02_BLOCK05
const BARRICADE_LOCAL := Vector2(-7.0, 5.0)      ## from the block centre (PROVISIONAL)
const PACK_ENC := "ENC_MQ04_03_PACK"
const PACK_RECORD := "MQ04_03"
const PACK_SITE := "D01"
const PACK_FALLBACK := Vector3(1784.0, -73.138, 1416.0)
const PACK_LOCAL := Vector2(-18.0, -38.0)        ## on D1's haul track below the door (broad approach, open retreat)
const ENCOUNTER_M := 70.0
const SPINE_RECORD := "MQ05_02"
const SPINE_ENC := "ENC_D02_WORK_SPINE"
const SPINE_CREATURE := "CR001"
const SPINE_COUNT := 4
const SURVIVE_RECORD := "MQ05_05"
const SURVIVE_ROOM := "D02_ROOM04"
const SURVIVE_DUNGEON := "D02"
const SURVIVE_M := 30.0                          ## canon objective radius_m
const HOLD_S := 20.0                             ## PROVISIONAL hold time for the escape ramp
const POLL_S := 0.5
const CENTRE_CLEAR_M := 9.0
const KEEP_M := 6.0

const KINDS := {
	"tall": {"space": 6.5, "slope": 30.0, "vis": 480.0, "shadow": true},
	"mid": {"space": 4.5, "slope": 30.0, "vis": 240.0, "shadow": false},
	"shrub": {"space": 1.5, "slope": 34.0, "vis": 120.0, "shadow": false},
	"ground": {"space": 0.8, "slope": 36.0, "vis": 60.0, "shadow": false},
	"rock": {"space": 5.0, "slope": 55.0, "vis": 300.0, "shadow": true},
}
const TALLS: Array[String] = ["ENV_RS_tree_crystal_leaf_Woodland", "ENV_RS_tree_giant_mushroom_a_Woodland",
	"ENV_RS_tree_lantern_twist_a_Woodland", "ENV_RS_tree_tube_coral_Woodland", "ENV_RS_tree_giant_mushroom_b_Woodland",
	"ENV_RS_tree_fan_palm_a_Woodland", "ENV_RS_tree_lantern_twist_b_Woodland", "ENV_WL_TallVinePillar"]
const MIDS: Array[String] = ["ENV_WL_MidUmbrella", "ENV_RS_tree_lantern_twist_a_Woodland", "ENV_RS_tree_crystal_leaf_Woodland"]
const SHRUBS: Array[String] = ["ENV_WL_FiddleFern", "ENV_RS_shrub_jungle_teal_Woodland", "ENV_WL_GiantHeartLeaf", "ENV_RS_shrub_jungle_green_Woodland"]
const GROUNDS: Array[String] = ["ENV_WL_GlowcapCluster", "ENV_RS_flower_orb_Woodland", "ENV_WL_BellFlower", "ENV_RS_flower_spiral_Woodland"]
const ROCKS: Array[String] = ["ENV_WL_RockOutcrop", "ENV_RS_rock_medium_outcrop_Woodland"]
const WALL_COLOURS: Array[Color] = [Color(0.55, 0.42, 0.3), Color(0.48, 0.4, 0.33), Color(0.6, 0.5, 0.38)]

var built: bool = false
var build_ms: int = 0
var stats: Dictionary = {}
var blocks: Array[Vector3] = []          ## the six block centres on the ground
var buildings: Array[Dictionary] = []    ## {block, pos: Vector3, size: Vector3}
var barricade: Node3D = null
var pack_spot: Vector3 = Vector3.ZERO
var encounter_spots: Dictionary = {}
var survive_sent: bool = false
var hold_s: float = 0.0
var missing_assets: Array[String] = []
var notes: Array[String] = []

var _art: Dictionary = {}
var _scenes: Dictionary = {}
var _boxes: Dictionary = {}
var _parts: Dictionary = {}
var _mats: Dictionary = {}
var _keep: Array[Vector2] = []
var _occ: Array[Vector3] = []          ## x, z, body radius
var _mm: Dictionary = {}
var _poll: float = 0.0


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


func _ty(x: float, z: float) -> float:
	return RouteFollower.terrain_y(self, x, z)


func _ground(x: float, z: float, fallback: float) -> float:
	var t := _ty(x, z)
	return t if is_finite(t) else fallback


func _slope(x: float, z: float) -> float:
	var hx := _ty(x + 1.0, z) - _ty(x - 1.0, z)
	var hz := _ty(x, z + 1.0) - _ty(x, z - 1.0)
	if not is_finite(hx) or not is_finite(hz):
		return 90.0
	return rad_to_deg(atan(maxf(absf(hx), absf(hz)) * 0.5))


func _dry(x: float, z: float, max_slope: float) -> float:
	var t := _ty(x, z)
	if not is_finite(t):
		return NAN
	var w := NpcSpawner.water_y(self, x, z)
	if (is_finite(w) and w > t - 0.05) or RouteFollower.below_canon_water(x, z, t):
		return NAN
	if _slope(x, z) > max_slope:
		return NAN
	return t


func _site(id: String) -> Variant:
	var qr := get_node_or_null(^"/root/QuestRunner")
	return qr.call("site_position", id) if qr else null


func _holder(nm: String) -> Node3D:
	var n := get_node_or_null(NodePath(nm)) as Node3D
	if n == null:
		n = Node3D.new()
		n.name = nm
		add_child(n)
	return n


func _seeded(key: String) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = hash(key)
	return r


# --- build -------------------------------------------------------------------------------------------------------------

func build() -> void:
	if built:
		return
	built = true
	var t0 := Time.get_ticks_msec()
	_load_art()
	for i: int in BLOCKS.size():
		var s: Variant = _site(BLOCKS[i])
		var p: Vector3 = s if s is Vector3 else BLOCK_FALLBACK[i]
		if not (s is Vector3):
			notes.append("no QuestRunner site for %s; terrain_fit fallback used" % BLOCKS[i])
		p.y = _ground(p.x, p.z, p.y)
		blocks.append(p)
		_keep.append(Vector2(p.x, p.z))
	for id: String in KEEP_SITES:
		var k: Variant = _site(id)
		if k is Vector3:
			_keep.append(Vector2((k as Vector3).x, (k as Vector3).z))
	for id: String in KEEP_OBJECTS:
		var k2: Variant = _site(id)
		if k2 is Vector3:
			_keep.append(Vector2((k2 as Vector3).x, (k2 as Vector3).z))
	var bc := blocks[BARRICADE_BLOCK]
	_keep.append(Vector2(bc.x, bc.z) + BARRICADE_LOCAL)
	for i: int in blocks.size():
		_block(i)
	_barricade()
	for i: int in blocks.size():
		_flora(i)
	_flush_mm()
	var d: Variant = _site(PACK_SITE)
	var door: Vector3 = d if d is Vector3 else PACK_FALLBACK
	pack_spot = Vector3(door.x + PACK_LOCAL.x, 0.0, door.z + PACK_LOCAL.y)
	pack_spot.y = _ground(pack_spot.x, pack_spot.z, door.y)
	build_ms = Time.get_ticks_msec() - t0
	stats["build_ms"] = build_ms
	stats["buildings"] = buildings.size()
	stats["missing_assets"] = missing_assets.size()
	var lo := INF
	var hi := -INF
	for b: Vector3 in blocks:
		lo = minf(lo, b.y)
		hi = maxf(hi, b.y)
	stats["height_span_m"] = snappedf(hi - lo, 0.1)


func _near_keep(p: Vector2, pad: float) -> bool:
	for k: Vector2 in _keep:
		if p.distance_to(k) < pad:
			return true
	return false


func _occupied(p: Vector2, r: float, space: float) -> bool:
	for o: Vector3 in _occ:
		if p.distance_to(Vector2(o.x, o.y)) < maxf(r + o.z, space):
			return true
	return false


## Three to four greybox buildings on a ring around the block centre, footed to the lowest ground under each.
func _block(i: int) -> void:
	var c := blocks[i]
	var parent := _holder("Block%d" % (i + 1))
	var rng := _seeded(BLOCKS[i])
	var want := 3 + (i % 2)
	var placed := 0
	var wall := _mat("wall%d" % (i % 3), WALL_COLOURS[i % 3])
	var stone := _mat("footing", Color(0.42, 0.4, 0.38), 0.95)
	var roof := _mat("roof", Color(0.32, 0.22, 0.18), 0.85)
	for _tries: int in 60:
		if placed >= want:
			break
		var a := rng.randf() * TAU
		var r := rng.randf_range(15.0, 22.0)
		var p := Vector2(c.x, c.z) + Vector2(cos(a), sin(a)) * r
		var size := Vector3(rng.randf_range(6.0, 9.0), rng.randf_range(4.0, 6.0), rng.randf_range(5.0, 7.0))
		var half := Vector2(size.x, size.z).length() * 0.5
		if _near_keep(p, half + KEEP_M) or _occupied(p, half, 0.0):
			continue
		var lo := INF
		var hi := -INF
		for k: int in 9:
			var q := p + Vector2((float(k % 3) - 1.0) * size.x * 0.5, (floorf(float(k) / 3.0) - 1.0) * size.z * 0.5)
			var t := _ty(q.x, q.y)
			if not is_finite(t):
				lo = NAN
				break
			lo = minf(lo, t)
			hi = maxf(hi, t)
		if not is_finite(lo) or hi - lo > 6.0 or not is_finite(_dry(p.x, p.y, 89.0)):
			continue
		var yaw := atan2(c.x - p.x, c.z - p.y)   # doors face the block centre
		var foot_h := hi - lo + 0.8
		var floor_y := hi + 0.3
		_box_mesh(parent, Vector3(p.x, lo - 0.5 + foot_h * 0.5, p.y), Vector3(size.x + 0.4, foot_h, size.z + 0.4), stone, true, "Footing", yaw)
		_box_mesh(parent, Vector3(p.x, floor_y + size.y * 0.5, p.y), size, wall, true, "Walls", yaw)
		var b := Basis(Vector3.UP, yaw)
		for side: float in [-1.0, 1.0]:
			var off := b * Vector3(side * size.x * 0.25, 0.0, 0.0)
			_box_mesh(parent, Vector3(p.x, floor_y + size.y + 0.9, p.y) + off, Vector3(size.x * 0.56, 0.35, size.z + 1.2), roof, false, "Roof", yaw, 0.0)
			(parent.get_child(parent.get_child_count() - 1) as Node3D).rotate_object_local(Vector3.FORWARD, side * -0.45)
		var door_at := Vector3(p.x, floor_y + 1.2, p.y) + b * Vector3(0.0, 0.0, size.z * 0.5 + 0.03)
		_box_mesh(parent, door_at, Vector3(1.6, 2.4, 0.1), _mat("door", Color(0.2, 0.14, 0.1)), false, "Door", yaw)
		_label(parent, Vector3(p.x, floor_y + size.y + 2.4, p.y), "STAND-IN: %s building" % BLOCKS[i], 60.0)
		_occ.append(Vector3(p.x, p.y, half))
		buildings.append({"block": BLOCKS[i], "pos": Vector3(p.x, floor_y, p.y), "size": size})
		placed += 1
	if placed < want:
		notes.append("%s: %d of %d buildings found room" % [BLOCKS[i], placed, want])
	# a lantern post a little off the centre
	var lp := Vector2(c.x, c.z) + Vector2(3.5, -3.5)
	_lamp(parent, Vector3(lp.x, _ground(lp.x, lp.y, c.y), lp.y))
	_label(parent, c + Vector3(0.0, 4.0, 0.0), "STAND-IN: Lantern Depot %s (greybox)" % BLOCKS[i], 80.0)


func _box_mesh(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, collide: bool, nm: String, yaw: float = 0.0, tilt: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	parent.add_child(mi)
	mi.global_transform = Transform3D(Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt), pos)
	mi.visibility_range_end = 420.0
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


func _lamp(parent: Node3D, at: Vector3) -> void:
	var ps := _packed("BUILD_01_LAMP")
	if ps != null:
		var n := ps.instantiate() as Node3D
		parent.add_child(n)
		n.global_position = at
	else:
		_box_mesh(parent, at + Vector3(0.0, 1.2, 0.0), Vector3(0.18, 2.4, 0.18), _mat("post", Color(0.25, 0.2, 0.15)), false, "LampPost")
	var l := OmniLight3D.new()
	l.name = "DepotLamp"
	l.light_color = Color(1.0, 0.72, 0.4)
	l.light_energy = 1.4
	l.omni_range = 10.0
	l.distance_fade_enabled = true
	l.distance_fade_begin = 80.0
	l.distance_fade_length = 20.0
	parent.add_child(l)
	l.global_position = at + Vector3(0.0, 2.2, 0.0)
	l.add_to_group(&"lamps")
	stats["lamps"] = int(stats.get("lamps", 0)) + 1


## MQ04_05: the lower entrance fastened from outside (canon OP_OBJ11): planks across a frame, and the interactable.
func _barricade() -> void:
	var c := blocks[BARRICADE_BLOCK]
	var parent := _holder("Barricade")
	var p := Vector2(c.x, c.z) + BARRICADE_LOCAL
	var t := _ground(p.x, p.y, c.y)
	var wood := _mat("plank", Color(0.45, 0.32, 0.2))
	var yaw := atan2(c.x - p.x, c.z - p.y)
	var b := Basis(Vector3.UP, yaw)
	var back := b * Vector3(0.0, 0.0, -1.4)
	for side: float in [-1.0, 1.0]:
		_box_mesh(parent, Vector3(p.x, t + 1.4, p.y) + back + b * Vector3(side * 1.4, 0.0, 0.0), Vector3(0.35, 2.8, 0.35), wood, true, "Frame", yaw)
	for k: int in 4:
		_box_mesh(parent, Vector3(p.x, t + 0.5 + float(k) * 0.6, p.y) + back + b * Vector3(0.0, 0.0, 0.2), Vector3(3.2, 0.22, 0.1), wood, false, "Plank", yaw, 0.0)
	_label(parent, Vector3(p.x, t + 3.4, p.y) + back, "STAND-IN: lower entrance, barricaded from outside", 40.0)
	var it: Node3D = InteractionScript.Interactable.new(BARRICADE_ID, "interact", "the barricaded lower entrance")
	it.set_meta(&"campaign_owned", true)
	parent.add_child(it)
	it.global_position = Vector3(p.x, t + 0.6, p.y)
	barricade = it


func _flora(i: int) -> void:
	var c := Vector2(blocks[i].x, blocks[i].z)
	var rng := _seeded(BLOCKS[i] + ":flora")
	var cl := "B%d" % (i + 1)
	_scatter(cl, c, 24.0, 55.0, 26, "tall", TALLS, 9.0, 16.0, rng)
	_scatter(cl, c, 18.0, 50.0, 24, "mid", MIDS, 3.5, 6.0, rng)
	_scatter(cl, c, 12.0, 48.0, 70, "shrub", SHRUBS, 0.8, 1.8, rng)
	_scatter(cl, c, CENTRE_CLEAR_M, 40.0, 50, "ground", GROUNDS, 0.3, 0.6, rng)
	_scatter(cl, c, 16.0, 55.0, 10, "rock", ROCKS, 1.5, 3.5, rng)


func _scatter(cl: String, c: Vector2, r0: float, r1: float, count: int, kind: String, assets: Array[String], h0: float, h1: float, rng: RandomNumberGenerator) -> int:
	var k: Dictionary = KINDS[kind]
	var placed := 0
	for tries: int in count * 6:
		if placed >= count:
			break
		var a := rng.randf() * TAU
		var r := sqrt(lerpf(r0 * r0, r1 * r1, rng.randf()))
		var p := c + Vector2(cos(a), sin(a)) * r
		var t := _dry(p.x, p.y, float(k["slope"]))
		if not is_finite(t):
			continue
		var body := 1.0 if kind == "tall" else (0.6 if kind == "mid" or kind == "rock" else 0.2)
		if _near_keep(p, CENTRE_CLEAR_M if kind != "ground" else 3.0) or _occupied(p, body, float(k["space"]) * 0.5):
			continue
		var asset := assets[(placed + tries) % assets.size()]
		var bb := _box(asset)
		if bb.size.y < 0.01:
			continue
		var s := lerpf(h0, h1, rng.randf()) / bb.size.y
		var sink := 0.25 if kind == "tall" or kind == "rock" else 0.05
		var xf := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s, s, s)), Vector3(p.x, t - sink - bb.position.y * s, p.y))
		var key := cl + "|" + asset
		if not _mm.has(key):
			_mm[key] = {"asset": asset, "cluster": cl, "xfs": [], "vis": float(k["vis"]), "shadow": bool(k["shadow"])}
		((_mm[key] as Dictionary)["xfs"] as Array).append(xf)
		if kind == "tall" or kind == "mid" or kind == "rock":
			_occ.append(Vector3(p.x, p.y, body))
			var cs := CollisionShape3D.new()
			var cy := CylinderShape3D.new()
			cy.radius = 0.6 if kind == "tall" else 0.3
			cy.height = 4.0
			if kind == "rock":
				cy.radius = maxf(bb.size.x, bb.size.z) * s * 0.35
			cs.shape = cy
			_body().add_child(cs)
			cs.global_position = Vector3(p.x, t + 2.0, p.y)
		stats["flora_" + kind] = int(stats.get("flora_" + kind, 0)) + 1
		placed += 1
	return placed


func _body() -> StaticBody3D:
	var b := get_node_or_null(^"FloraBody") as StaticBody3D
	if b == null:
		b = StaticBody3D.new()
		b.name = "FloraBody"
		add_child(b)
	return b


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


# --- quest hooks -------------------------------------------------------------------------------------------------------

func _director() -> Node:
	var drops := get_node_or_null(^"/root/Drops")
	return drops.call("encounters") as Node if drops and drops.has_method("encounters") else null


func _disable_auto() -> void:
	var ed := _director()
	if ed:
		ed.call("set_auto", PACK_ENC, false)


func _hud() -> Node:
	var scene := get_tree().current_scene if is_inside_tree() else null
	return scene.get("hud") as Node if scene and scene.get("hud") is Node else null


func _flash(text: String) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 2.5)


## The live D02 instance, or null.
func _d02() -> Node3D:
	var scene := get_tree().current_scene
	var hub := scene.find_child("CampaignDungeons", false, false) if scene else null
	var cur: Variant = hub.get("current") if hub else null
	if cur is Node3D and is_instance_valid(cur) and str((cur as Node3D).get("dungeon_id")) == SURVIVE_DUNGEON and bool((cur as Node3D).get("active")):
		return cur as Node3D
	return null


func _process(delta: float) -> void:
	_poll += delta
	if _poll < POLL_S:
		return
	var step := _poll
	_poll = 0.0
	var c := get_node_or_null(^"/root/Campaign")
	var qr := get_node_or_null(^"/root/QuestRunner")
	if c == null or qr == null or not bool(c.call("is_active")):
		return
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null:
		return
	var active: Array = qr.call("active_records")
	# MQ04_03: the territorial pack on the broad approach below the D01 door
	var ed := _director()
	if ed != null and active.has(PACK_RECORD) and not bool(ed.call("is_encounter_resolved", PACK_ENC)):
		ed.call("set_auto", PACK_ENC, false)
		if not encounter_spots.has(PACK_ENC) and RouteFollower._flat(p.global_position, pack_spot) <= ENCOUNTER_M:
			var got: Array = ed.call("activate", PACK_ENC, pack_spot)
			if not got.is_empty():
				encounter_spots[PACK_ENC] = pack_spot
	# MQ05_02: the spine pack retreats at 20 % (stage spec), so a resolved spine (killed or driven off) counts its four
	if ed != null and str(qr.call("current_record", "MQ05")) == SPINE_RECORD and bool(ed.call("is_encounter_resolved", SPINE_ENC)):
		for i: int in SPINE_COUNT:
			var who := "D02_ROOM02#%d" % (i + 1)
			qr.call("notify", "kill", {"target": SPINE_CREATURE, "creature": SPINE_CREATURE, "actor_id": who, "event_id": "d2:spine:" + who})
	# MQ05_05: hold the escape ramp
	if survive_sent or str(qr.call("current_record", "MQ05")) != SURVIVE_RECORD:
		hold_s = 0.0
		return
	var inst := _d02()
	if inst == null:
		hold_s = 0.0
		return
	var room: Vector3 = inst.to_global(inst.call("room_origin", SURVIVE_ROOM) as Vector3)
	if RouteFollower._flat(p.global_position, room) > SURVIVE_M:
		hold_s = 0.0
		return
	if hold_s == 0.0:
		_flash("Hold the escape ramp while Nell leads the crew out.")
	hold_s += step
	if hold_s >= HOLD_S:
		var moved: Array = qr.call("notify", "survive", {"target": SURVIVE_ROOM, "room": SURVIVE_ROOM, "site": SURVIVE_DUNGEON, "event_id": "d2:survive:" + SURVIVE_ROOM})
		if not moved.is_empty():
			survive_sent = true
			_flash("The ramp held: the crew is out.")
