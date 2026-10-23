extends Node3D
## Woodland set dressing and art wiring (build-1-40 C5, Claude, 2026-10-20, PROVISIONAL). A hub module: mounted once from
## scripts/hub_main.gd _ready AFTER the homestead (one line; C0 owns hub_main, so the line is requested, not added here):
##   add_child(load("res://scripts/campaign/woodland_dressing.gd").new())
## It does three things:
##  1. art wiring: ArtRegistry.apply_item_art() (art-track icons and pickup models onto item records) and
##     WoodlandSet.register() (Tyler's woodland items and recipes); then every bag pickup and crafting station that enters
##     the tree is dressed with its art model (ArtRegistry.dress_node), so the stand-in box or sphere is replaced;
##  2. places the art track's set_dressing proposals (data/campaign/art_manifest.json "set_dressing") for the homestead
##     yard (OPEN_HOME), the enclosed first forest (OPEN_FOREST) and the house surroundings, in the homestead's own frame
##     (homestead_site.gd height_at, the pilot path, the canon routes, sites and placements kept clear);
##  3. keeps the GPU budget: one MultiMeshInstance3D per mesh per cell (no node per plant), LOD1 files past 55 m, only
##     tall trees cast shadows (at most 4 shadow casters per 30 m cell), understory hidden past 60 m, simple primitive
##     colliders only on trunks, rocks, logs and root arches.
## Not done here (PROVISIONAL, logged): the pilot's procedural house is NOT swapped for BLD_HOMESTEAD_HOUSE_A/B (the
## opening's indoor beats, floor colliders and the table / pack / shelf spots live in it); the R01 road verge and the
## Ford belong to C2. Every placed piece is art-track, accepted=false (meta on each group node), with no STAND-IN label.
## Deterministic: seed 20261020, so a placement never moves between runs.

const ArtRegistry := preload("res://scripts/campaign/art_registry.gd")
const WoodlandSet := preload("res://scripts/campaign/woodland_set.gd")
const TERRAIN_FIT := "res://data/canon/terrain_fit.json"
const PLACEMENTS := "res://data/campaign/placements.json"
const STARTER := "res://data/homestead/starter_resources.json"
const SEED := 20261020
## Dressed square around the house (homestead-local metres) and the cell size for multimesh groups and density.
const HALF := 105.0
const CELL := 30.0
## The opening camp keeps its own staging (homestead site.json future_scene_exclusions).
const CAMP := Vector2(120.0, 100.0)
const CAMP_R := 38.0
## The pilot's yard path (homestead_site.gd path_points) when the host does not give one.
const DEFAULT_PATH: Array[Vector2] = [Vector2(0, 8), Vector2(8, 14), Vector2(21, 17), Vector2(32, 26), Vector2(40, 37), Vector2(55, 45)]
## House keep-outs (local XZ): BIG for anything with height or collision, SMALL (plinth and threshold) for ground details.
const HOUSE_BIG := Rect2(-10.0, -9.0, 20.0, 22.0)
const HOUSE_SMALL := Rect2(-6.2, -4.7, 12.4, 9.4)
## The covered threshold, its steps and the smooth ramp in front of the door (homestead_site.gd _homestead).
const THRESHOLD := Rect2(-2.7, 3.8, 5.4, 4.9)
const DOOR := Vector2(0.0, 4.5)
const DOOR_CLEAR := 4.0
## Path keep-clear: the trail is 3 m wide (art proposal: 2.5 m clear), so a footprint edge stays 1.5 m from the centre
## line; anything with a collider stays 3 m off it.
const PATH_SMALL := 1.5
const PATH_BIG := 3.0
const LOD_SWITCH := 55.0
## Shadow casters allowed per 30 m cell (art proposal budget).
const SHADOW_PER_CELL := 4

## Layer recipes. assets: [art id, weight, min scale, max scale, footprint radius at scale 1 (m), trunk radius (m, 0 = box)]
const LAYERS := {
	"tall": {"assets": [["ENV_WL_TallVinePillar", 0.55, 0.85, 1.15, 2.2, 0.9],
			["ENV_RS_tree_titan_buttress_a_Woodland", 0.25, 0.45, 0.6, 4.0, 2.2],
			["ENV_RS_tree_titan_buttress_b_Woodland", 0.2, 0.55, 0.7, 3.4, 1.9]],
		"per_cell": [1, 2], "min_r": 24.0, "spacing": 13.0, "shadow": true, "collide": true, "cell": 1000.0, "vis": 450.0},
	"mid": {"assets": [["ENV_WL_MidUmbrella", 0.5, 0.8, 1.25, 1.2, 0.35],
			["ENV_RS_tree_lantern_twist_a_Woodland", 0.25, 0.42, 0.55, 2.0, 0.7],
			["ENV_RS_tree_lantern_twist_b_Woodland", 0.25, 0.5, 0.65, 1.8, 0.6]],
		"per_cell": [3, 5], "min_r": 15.0, "spacing": 6.0, "shadow": false, "collide": true, "cell": 60.0, "vis": 220.0},
	"under": {"assets": [["ENV_WL_FiddleFern", 0.42, 0.8, 1.3, 0.7, 0.0],
			["ENV_WL_GiantHeartLeaf", 0.33, 0.7, 1.2, 1.1, 0.0],
			["ENV_RS_shrub_jungle_green_Woodland", 0.12, 0.35, 0.5, 2.6, 0.0],
			["ENV_RS_shrub_jungle_teal_Woodland", 0.13, 0.45, 0.7, 1.9, 0.0]],
		"per_cell": [12, 20], "min_r": 9.0, "spacing": 1.6, "shadow": false, "collide": false, "cell": 30.0, "vis": 60.0},
}

## The homestead site (scripts/homestead/homestead_site.gd) or any node with height_at(x, z) in its local frame; set it
## before add_child to skip the lookup (tests use a stub).
var host: Node3D = null
var built: bool = false
var dressed: int = 0
## layer -> Array of {"id", "p": Vector3 (host local), "yaw", "s", "r": footprint radius (m), "collide": "" / "trunk" /
## "box", "trunk": trunk radius (m)}
var placed: Dictionary = {}
## Built numbers (tests and the performance pass): instances, triangles, groups, shadow groups, max shadow casters per
## 30 m cell, colliders.
var stats: Dictionary = {}
var _root: Node3D
var _rng := RandomNumberGenerator.new()
var _path: Array[Vector2] = []
var _routes: Array = []          ## Array of Array[Vector2] (canon routes in the dressed square, local)
var _sites: Array[Vector2] = []  ## canon sites, placements, campaign interactables (local)
var _nodes: Array[Vector2] = []  ## homestead gathering nodes
var _trees: Array[Vector2] = []  ## the pilot's own canopy trunks
var _water: Array = []           ## [Vector2 centre, float radius]
var _big: Array[Vector2] = []    ## every placed piece with height (spacing between layers)
var _templates: Dictionary = {}  ## res path -> Array of {"mesh", "xf"}
var _aabbs: Dictionary = {}      ## art id -> AABB of the model at scale 1


func _ready() -> void:
	name = "WoodlandDressing"
	ArtRegistry.apply_item_art()
	WoodlandSet.register()
	get_tree().node_added.connect(_on_node_added)
	for n: Node in get_tree().get_nodes_in_group(&"usable"):
		if ArtRegistry.wants(n):
			_dress.call_deferred(n)
	_build.call_deferred()


func _on_node_added(n: Node) -> void:
	if ArtRegistry.wants(n):
		_dress.call_deferred(n)   # after the node's own _ready built its stand-in


func _dress(n: Node) -> void:
	if ArtRegistry.dress_node(n):
		dressed += 1


# --- build -------------------------------------------------------------------------------------------------------------

func _find_host() -> Node3D:
	var p := get_parent()
	if p == null:
		return null
	var hs := p.get_node_or_null(^"Homestead") as Node3D
	if hs != null and hs.has_method("height_at"):
		return hs
	for c: Node in p.get_children():
		if c is Node3D and c.has_method("height_at") and c.has_method("origin_world"):
			return c as Node3D
	return null


func _build() -> void:
	if built:
		return
	if host == null:
		host = _find_host()
	if host == null:
		push_warning("WoodlandDressing: no homestead host; set dressing skipped")
		return
	_root = Node3D.new()
	_root.name = "Dressing"
	add_child(_root)
	_root.top_level = true
	_root.global_transform = Transform3D(Basis.IDENTITY, host.global_position)
	_collect_constraints()
	_rng.seed = SEED
	for k: String in ["yard", "tall", "mid", "breaks", "rocks", "mushrooms", "under", "glow"]:
		placed[k] = []
	_yard()
	_breaks()   # structure first: the sightline breaks and outcrops claim their spots before the trees fill in
	_rocks()
	_layer("tall")
	_layer("mid")
	_mushrooms()
	_layer("under")
	_glowcaps()
	_emit()
	built = true
	print("WOODLAND DRESSING built: %s" % str(stats))


func h(x: float, z: float) -> float:
	return float(host.call("height_at", x, z))


## World -> host-local XZ (the host sits at the homestead origin).
func _local(world: Vector3) -> Vector2:
	var o: Vector3 = host.call("origin_world") if host.has_method("origin_world") else host.global_position
	return Vector2(world.x - o.x, world.z - o.z)


func _in_square(p: Vector2, margin: float = 30.0) -> bool:
	return absf(p.x) <= HALF + margin and absf(p.y) <= HALF + margin


func _collect_constraints() -> void:
	_path = []
	var hp: Variant = host.get("path_points")
	if hp is Array and (hp as Array).size() >= 2:
		for v: Variant in hp:
			_path.append(v as Vector2)
	else:
		_path.assign(DEFAULT_PATH)
	_routes = []
	_sites = []
	var tf: Variant = JSON.parse_string(FileAccess.get_file_as_string(TERRAIN_FIT)) if FileAccess.file_exists(TERRAIN_FIT) else null
	if tf is Dictionary:
		for r: Variant in (tf as Dictionary).get("routes", []):
			# Only the stretch inside the dressed square (plus one point either side) is kept: a route is thousands of
			# metres long and every candidate measures its distance to every kept segment.
			var pts: Array[Vector2] = []
			for pt: Variant in (r as Dictionary).get("points_xyz", []):
				var a: Array = pt
				pts.append(_local(Vector3(float(a[0]), 0.0, float(a[2]))))
			var line: Array[Vector2] = []
			for i: int in pts.size():
				var keep := _in_square(pts[i]) or (i > 0 and _in_square(pts[i - 1])) or (i < pts.size() - 1 and _in_square(pts[i + 1]))
				if keep:
					line.append(pts[i])
				elif line.size() >= 2:
					_routes.append(line)
					line = []
				else:
					line = []
			if line.size() >= 2:
				_routes.append(line)
		for r: Variant in (tf as Dictionary).get("records", []):
			var s: Variant = (r as Dictionary).get("survey_xyz")
			if s is Array and (s as Array).size() == 3 and (s as Array)[0] != null:
				var q := _local(Vector3(float((s as Array)[0]), 0.0, float((s as Array)[2])))
				if _in_square(q, 10.0):
					_sites.append(q)
	var pl: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACEMENTS)) if FileAccess.file_exists(PLACEMENTS) else null
	if pl is Dictionary:
		var spots: Array = []
		for npc: Variant in (pl as Dictionary).get("npcs", []):
			for st: Variant in (npc as Dictionary).get("stations", []):
				spots.append((st as Dictionary).get("pos"))
		for ob: Variant in (pl as Dictionary).get("objects", []):
			spots.append((ob as Dictionary).get("pos"))
		var esc: Variant = (pl as Dictionary).get("escorts", {})
		if esc is Dictionary:
			for e: Variant in (esc as Dictionary).values():
				for st: Variant in (e as Dictionary).get("stations", []):
					spots.append((st as Dictionary).get("pos"))
		for sp: Variant in spots:
			if sp is Array and (sp as Array).size() == 3:
				var q := _local(Vector3(float((sp as Array)[0]), 0.0, float((sp as Array)[2])))
				if _in_square(q, 10.0):
					_sites.append(q)
	if is_inside_tree():
		for n: Node in get_tree().get_nodes_in_group(&"campaign_interactable"):
			if n is Node3D and (n as Node3D).is_inside_tree():
				var q := _local((n as Node3D).global_position)
				if _in_square(q, 10.0):
					_sites.append(q)
	_nodes = []
	var sr: Variant = JSON.parse_string(FileAccess.get_file_as_string(STARTER)) if FileAccess.file_exists(STARTER) else null
	if sr is Dictionary:
		for nd: Variant in (sr as Dictionary).get("nodes", []):
			var xz: Array = (nd as Dictionary).get("xz", [0, 0])
			_nodes.append(Vector2(float(xz[0]), float(xz[1])))
	_trees = []
	var w: Variant = host.get("world")
	if w is Node3D:
		for c: Node in (w as Node3D).get_children():
			var nm := String(c.name)
			if c is Node3D and (nm.begins_with("ThaelunCanopy") or nm.begins_with("DistantNativeCanopy") or nm.begins_with("ProtectedMaturing")):
				var cp := (c as Node3D).position
				_trees.append(Vector2(cp.x, cp.z))
	_water = []
	var wx: Variant = host.get("water_exclusions")
	if wx is Array:
		for e: Variant in wx:
			if e is Dictionary:
				_water.append([(e as Dictionary).get("local_xz", Vector2.ZERO) as Vector2, float((e as Dictionary).get("radius", 5.0))])


# --- rules ---------------------------------------------------------------------------------------------------------------

static func seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var v := b - a
	var l2 := v.length_squared()
	if l2 < 0.0001:
		return p.distance_to(a)
	return p.distance_to(a + v * clampf((p - a).dot(v) / l2, 0.0, 1.0))


static func line_dist(p: Vector2, line: Array) -> float:
	var d := INF
	for i: int in range(line.size() - 1):
		d = minf(d, seg_dist(p, line[i] as Vector2, line[i + 1] as Vector2))
	return d


func path_dist(p: Vector2) -> float:
	var d := line_dist(p, _path)
	for r: Variant in _routes:
		d = minf(d, line_dist(p, r as Array))
	return d


## True when a footprint of radius r at p keeps every rule. big = it has height or a collider.
func clear_at(p: Vector2, r: float, big: bool) -> bool:
	if absf(p.x) > HALF or absf(p.y) > HALF or p.distance_to(CAMP) < CAMP_R + r:
		return false
	if (HOUSE_BIG.grow(r).has_point(p) if big else in_house_small(p, r)) or p.distance_to(DOOR) < DOOR_CLEAR + r:
		return false
	if path_dist(p) < r + (PATH_BIG if big else PATH_SMALL):
		return false
	for s: Vector2 in _sites:
		if p.distance_to(s) < r + (6.0 if big else 2.5):
			return false
	for n: Vector2 in _nodes:
		if p.distance_to(n) < r + (4.5 if big else 2.0):
			return false
	if big:
		for t: Vector2 in _trees:
			if p.distance_to(t) < r + 3.0:
				return false
	for wv: Variant in _water:
		var wa: Array = wv
		if p.distance_to(wa[0] as Vector2) < float(wa[1]) + r:
			return false
	return true


## Spacing lookups use a 4 m grid per layer (and one for every piece with height), so a candidate only measures its
## neighbours: the understory alone is several hundred pieces.
const GRID := 4.0
var _grid: Dictionary = {}   ## layer or "_big" -> {Vector2i: Array[Vector2]}


func _grid_add(layer: String, p: Vector2) -> void:
	if not _grid.has(layer):
		_grid[layer] = {}
	var g: Dictionary = _grid[layer]
	var k := Vector2i(int(floor(p.x / GRID)), int(floor(p.y / GRID)))
	if not g.has(k):
		g[k] = []
	(g[k] as Array).append(p)


func _grid_clear(layer: String, p: Vector2, d: float) -> bool:
	var g: Dictionary = _grid.get(layer, {})
	if g.is_empty():
		return true
	var c := Vector2i(int(floor(p.x / GRID)), int(floor(p.y / GRID)))
	var span := int(ceil(d / GRID))
	for gx: int in range(c.x - span, c.x + span + 1):
		for gz: int in range(c.y - span, c.y + span + 1):
			var cell: Variant = g.get(Vector2i(gx, gz))
			if cell == null:
				continue
			for q: Variant in cell:
				if p.distance_to(q as Vector2) < d:
					return false
	return true


func _spaced(p: Vector2, layer: String, d: float) -> bool:
	return _grid_clear(layer, p, d)


func _spaced_big(p: Vector2, d: float) -> bool:
	return _grid_clear("_big", p, d)


func _add_big(p: Vector2) -> void:
	_big.push_back(p)
	_grid_add("_big", p)


static func _xz(e: Dictionary) -> Vector2:
	var p: Vector3 = e["p"]
	return Vector2(p.x, p.z)


func _pick(assets: Array) -> Array:
	var total := 0.0
	for a: Variant in assets:
		total += float((a as Array)[1])
	var x := _rng.randf() * total
	for a: Variant in assets:
		x -= float((a as Array)[1])
		if x <= 0.0:
			return a as Array
	return assets[assets.size() - 1] as Array


func _put(layer: String, id: String, p: Vector2, yaw: float, s: float, r: float, collide: String = "", trunk: float = 0.0, sink: float = 0.05) -> Dictionary:
	var e := {"id": id, "p": Vector3(p.x, h(p.x, p.y) - sink * s, p.y), "yaw": yaw, "s": s, "r": r, "collide": collide, "trunk": trunk}
	(placed[layer] as Array).append(e)
	_grid_add(layer, p)
	return e


# --- layers --------------------------------------------------------------------------------------------------------------

## Tall, mid and understory per 30 m cell (art proposal OPEN_FOREST: 1-2 tall, 3-5 mid, 12-20 understory per cell).
func _layer(layer: String) -> void:
	var L: Dictionary = LAYERS[layer]
	var pc: Array = L["per_cell"]
	var big := bool(L["collide"]) or layer != "under"
	var cells := int(ceil(HALF * 2.0 / CELL))
	for ix: int in cells:
		for iz: int in cells:
			var x0 := -HALF + ix * CELL
			var z0 := -HALF + iz * CELL
			var want := _rng.randi_range(int(pc[0]), int(pc[1]))
			var got := 0
			var tries := 0
			while got < want and tries < want * 10:
				tries += 1
				var a := _pick(L["assets"] as Array)
				var s := _rng.randf_range(float(a[2]), float(a[3]))
				var r := float(a[4]) * s
				var p := Vector2(x0 + _rng.randf() * CELL, z0 + _rng.randf() * CELL)
				if p.length() < float(L["min_r"]) or not clear_at(p, r, big):
					continue
				if not _spaced(p, layer, float(L["spacing"]) + (r if layer != "under" else 0.0)):
					continue
				if big and not _spaced_big(p, r + 2.5):
					continue
				if not big and not _spaced_big(p, r * 0.5 + 1.0):
					continue
				_put(layer, str(a[0]), p, _rng.randf() * TAU, s, r, "trunk" if bool(L["collide"]) else "", float(a[5]) * s, 0.12 if big else 0.03)
				if big:
					_add_big(p)
				got += 1


## The yard (art proposal OPEN_HOME): path edge stones every 1.2-1.6 m on both sides, 3-5 bell-flower / glowcap clumps
## per 10 m of path, giant heart leaves at the house corners, planters at the porch, two path lamps.
func _yard() -> void:
	var total := 0.0
	var lens: Array[float] = []
	for i: int in range(_path.size() - 1):
		lens.append(_path[i].distance_to(_path[i + 1]))
		total += lens[i]
	# edge stones
	var d := 3.0
	while d < total - 0.5:
		for side: float in [-1.0, 1.0]:
			var f := _frame_at(d)
			var p: Vector2 = f[0] + (f[1] as Vector2) * side * 1.6
			if p.distance_to(DOOR) > DOOR_CLEAR and _clear_yard(p, 0.25):
				_put("yard", "ENV_WL_PathEdgeStones", p, (f[2] as float) + _rng.randf_range(-0.15, 0.15), _rng.randf_range(0.85, 1.15), 0.7, "", 0.0, 0.02)
		d += _rng.randf_range(1.2, 1.6)
	# flower clumps
	d = 4.0
	var side_k := 1.0
	while d < total - 1.0:
		var f := _frame_at(d)
		var c: Vector2 = f[0] + (f[1] as Vector2) * side_k * _rng.randf_range(2.8, 3.8)
		side_k = -side_k
		if _clear_yard(c, 0.8):
			var accent := _rng.randf() < 0.14
			if accent:
				var aid := "ENV_RS_flower_orb_Woodland" if _rng.randf() < 0.5 else "ENV_RS_flower_spiral_Woodland"
				_put("yard", aid, c, _rng.randf() * TAU, _rng.randf_range(0.6, 0.9), 0.5, "", 0.0, 0.02)
			else:
				for _k: int in _rng.randi_range(3, 5):
					var q := c + Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(0.0, 0.7)
					if _clear_yard(q, 0.3):
						var fid := "ENV_WL_BellFlower" if _rng.randf() < 0.62 else "ENV_WL_GlowcapCluster"
						_put("yard", fid, q, _rng.randf() * TAU, _rng.randf_range(0.8, 1.3), 0.3, "", 0.0, 0.01)
		d += _rng.randf_range(2.0, 3.2)
	# giant heart leaves at the house corners (not the door side's 4 m)
	for c2: Vector2 in [Vector2(-7.4, -5.6), Vector2(7.4, -5.6), Vector2(-7.7, 2.6), Vector2(7.7, 2.6), Vector2(-9.6, -1.2), Vector2(9.6, 0.6)]:
		if _clear_yard(c2, 1.0):
			_put("yard", "ENV_WL_GiantHeartLeaf", c2, _rng.randf() * TAU, _rng.randf_range(0.8, 1.1), 1.0, "", 0.0, 0.02)
	# planters flanking the porch, lamps along the path (low colliders)
	for c3: Vector2 in [Vector2(-4.2, 6.6), Vector2(4.2, 6.6)]:
		if _clear_yard(c3, 0.6, false):
			_put("yard", "BUILD_01_PLANTER", c3, 0.0, 1.0, 0.6, "box", 0.0, 0.0)
	for dd: float in [9.0, 22.0]:
		var f2 := _frame_at(dd)
		var lp: Vector2 = f2[0] + (f2[1] as Vector2) * 2.9
		if _clear_yard(lp, 0.4, false):
			_put("yard", "BUILD_01_LAMP", lp, f2[2] as float, 1.0, 0.4, "box", 0.0, 0.0)


## The plinth or the threshold / steps / ramp, grown by r.
static func in_house_small(p: Vector2, r: float) -> bool:
	return HOUSE_SMALL.grow(r).has_point(p) or THRESHOLD.grow(r).has_point(p)


## Yard pieces only keep off the plinth, the door, the paths' walking width, sites and gathering nodes.
func _clear_yard(p: Vector2, r: float, door_ok: bool = false) -> bool:
	if in_house_small(p, r):
		return false
	if not door_ok and p.distance_to(DOOR) < DOOR_CLEAR + r:
		return false
	if path_dist(p) < r + PATH_SMALL - 0.45:
		return false
	for s: Vector2 in _sites:
		if p.distance_to(s) < r + 1.5:
			return false
	for n: Vector2 in _nodes:
		if p.distance_to(n) < r + 2.0:
			return false
	return true


## Position, left normal and yaw at arc length d along the pilot path.
func _frame_at(d: float) -> Array:
	return _frame_on(_path, d)


## Sightline breaks: a root arch or fallen log beside the trail every 25-40 m, alternating sides (art proposal).
func _breaks() -> void:
	var lines: Array = [_path]
	lines.append_array(_routes)
	var side := 1.0
	for lv: Variant in lines:
		var line: Array = lv
		var total := 0.0
		for i: int in range(line.size() - 1):
			total += (line[i] as Vector2).distance_to(line[i + 1] as Vector2)
		var d := _rng.randf_range(18.0, 32.0)
		while d < total:
			var f := _frame_on(line, d)
			var dir: Vector2 = f[3]
			var arch := _rng.randf() < 0.45
			var id := "ENV_WL_RootArch" if arch else "ENV_WL_FallenLog"
			var s := _rng.randf_range(0.9, 1.2)
			var r := 2.3 * s
			var done := false
			for off: float in [r + PATH_BIG + 0.5, r + PATH_BIG + 2.0, r + PATH_BIG + 3.5]:
				for sd: float in [side, -side]:
					var p: Vector2 = (f[0] as Vector2) + (f[1] as Vector2) * sd * off
					if done or not clear_at(p, r, true) or not _spaced_big(p, r + 3.0):
						continue
					var yaw := atan2(dir.x, dir.y) + PI * 0.5 + (0.0 if arch else _rng.randf_range(-0.4, 0.4))
					_put("breaks", id, p, yaw, s, r, "box", 0.0, 0.1)
					_add_big(p)
					done = true
			side = -side
			d += _rng.randf_range(25.0, 40.0)


## Position, left normal, yaw and direction at arc length d along a polyline.
static func _frame_on(line: Array, d: float) -> Array:
	var left := d
	for i: int in range(line.size() - 1):
		var a: Vector2 = line[i]
		var b: Vector2 = line[i + 1]
		var l := a.distance_to(b)
		if left <= l or i == line.size() - 2:
			var t := clampf(left / maxf(l, 0.001), 0.0, 1.0)
			var dir := (b - a).normalized()
			return [a.lerp(b, t), Vector2(-dir.y, dir.x), atan2(dir.x, dir.y), dir]
		left -= l
	return [line[0] as Vector2, Vector2.RIGHT, 0.0, Vector2.DOWN]


## Rock outcrops on slopes over 15 degrees (and a few on gentler slopes), at least 10 m apart.
func _rocks() -> void:
	var x := -HALF
	while x <= HALF:
		var z := -HALF
		while z <= HALF:
			var p := Vector2(x + _rng.randf_range(-2.0, 2.0), z + _rng.randf_range(-2.0, 2.0))
			var sl := slope_deg(p)
			var chance := 0.6 if sl > 15.0 else (0.12 if sl > 8.0 else 0.0)
			if chance > 0.0 and _rng.randf() < chance and (placed["rocks"] as Array).size() < 40:
				var wl := _rng.randf() < 0.6
				var id := "ENV_WL_RockOutcrop" if wl else "ENV_RS_rock_medium_outcrop_Woodland"
				var s := _rng.randf_range(0.7, 1.3)
				var r := (2.2 if wl else 1.7) * s
				if clear_at(p, r, true) and _spaced(p, "rocks", 10.0) and _spaced_big(p, r + 2.0):
					_put("rocks", id, p, _rng.randf() * TAU, s, r, "box", 0.0, 0.25)
					_add_big(p)
			z += 6.0
		x += 6.0


func slope_deg(p: Vector2) -> float:
	var dx := (h(p.x + 2.0, p.y) - h(p.x - 2.0, p.y)) / 4.0
	var dz := (h(p.x, p.y + 2.0) - h(p.x, p.y - 2.0)) / 4.0
	return rad_to_deg(atan(sqrt(dx * dx + dz * dz)))


## Giant mushrooms only in damp hollows (lower than their 8 m ring, or beside water), at most one per 60 m.
func _mushrooms() -> void:
	var x := -HALF + 5.0
	while x <= HALF:
		var z := -HALF + 5.0
		while z <= HALF:
			var p := Vector2(x, z)
			if (placed["mushrooms"] as Array).size() < 6 and (hollow(p) > 0.35 or _near_water(p, 8.0)):
				var s := _rng.randf_range(0.3, 0.42)
				var id := "ENV_RS_tree_giant_mushroom_a_Woodland" if _rng.randf() < 0.5 else "ENV_RS_tree_giant_mushroom_b_Woodland"
				var r := 4.0 * s
				if p.length() > 20.0 and clear_at(p, r, true) and _spaced(p, "mushrooms", 60.0) and _spaced_big(p, r + 3.0):
					_put("mushrooms", id, p, _rng.randf() * TAU, s, r, "trunk", 1.2 * s, 0.15)
					_add_big(p)
			z += 10.0
		x += 10.0


func hollow(p: Vector2) -> float:
	var ring := 0.0
	for k: int in 8:
		var q := p + Vector2.from_angle(TAU * k / 8.0) * 8.0
		ring += h(q.x, q.y)
	return ring / 8.0 - h(p.x, p.y)


func _near_water(p: Vector2, extra: float) -> bool:
	for wv: Variant in _water:
		var wa: Array = wv
		var d := p.distance_to(wa[0] as Vector2)
		if d > float(wa[1]) and d < float(wa[1]) + extra:
			return true
	return false


## Glowcaps on the shaded (north, -Z: PROVISIONAL) side of rocks, roots and logs.
func _glowcaps() -> void:
	for layer: String in ["rocks", "breaks"]:
		for ev: Variant in placed[layer]:
			var e: Dictionary = ev
			var c := _xz(e)
			for _k: int in _rng.randi_range(2, 3):
				var q := c + Vector2(_rng.randf_range(-0.8, 0.8), -(float(e["r"]) * 0.75 + _rng.randf_range(0.2, 0.6)))
				if clear_at(q, 0.2, false):
					_put("glow", "ENV_WL_GlowcapCluster", q, _rng.randf() * TAU, _rng.randf_range(0.9, 1.5), 0.2, "", 0.0, 0.01)


# --- emit: multimeshes, LOD, shadows, colliders --------------------------------------------------------------------------

## Group cell per layer: 30 m wherever a LOD1 file switches at LOD_SWITCH (the switch is measured from the group's
## centre, so the cell must stay small), larger for the rare unswitched pieces.
const LAYER_DRAW := {
	"yard": {"cell": 30.0, "vis": 80.0, "shadow": false},
	"tall": {"cell": 30.0, "vis": 450.0, "shadow": true},
	"mid": {"cell": 30.0, "vis": 220.0, "shadow": false},
	"breaks": {"cell": 30.0, "vis": 160.0, "shadow": false},
	"rocks": {"cell": 30.0, "vis": 160.0, "shadow": false},
	"mushrooms": {"cell": 1000.0, "vis": 300.0, "shadow": false},
	"under": {"cell": 30.0, "vis": 60.0, "shadow": false},
	"glow": {"cell": 30.0, "vis": 50.0, "shadow": false},
}


func _emit() -> void:
	var inst := 0
	var tris := 0
	var groups := 0
	var shadow_groups := 0
	var colliders := 0
	var body := StaticBody3D.new()
	body.name = "DressingColliders"
	_root.add_child(body)
	for layer: String in placed.keys():
		var D: Dictionary = LAYER_DRAW[layer]
		var buckets: Dictionary = {}   # "id|cx|cz" -> Array of entries
		for ev: Variant in placed[layer]:
			var e: Dictionary = ev
			var p: Vector3 = e["p"]
			var cs := float(D["cell"])
			var key := "%s|%d|%d" % [e["id"], int(floor(p.x / cs)), int(floor(p.z / cs))]
			if not buckets.has(key):
				buckets[key] = []
			(buckets[key] as Array).append(e)
			inst += 1
			tris += ArtRegistry.tri_count(str(e["id"]))
			colliders += _collider(body, e)
		for bk: String in buckets.keys():
			var list: Array = buckets[bk]
			var id := str(bk.get_slice("|", 0))
			var lod1 := ArtRegistry.lod1_path(id)
			var far := float(D["vis"])
			var near := LOD_SWITCH if lod1 != "" and far > LOD_SWITCH else far
			var made := _group(layer, id, ArtRegistry.model_path(id), list, 0.0, near, bool(D["shadow"]))
			groups += made
			if bool(D["shadow"]):
				shadow_groups += made
			if lod1 != "" and near < far:
				var m2 := _group(layer, id + "_LOD1", lod1, list, near, far, bool(D["shadow"]))
				groups += m2
				if bool(D["shadow"]):
					shadow_groups += m2
	stats = {"instances": inst, "triangles_lod0": tris, "groups": groups, "shadow_groups": shadow_groups,
		"shadow_casters_max_per_cell": shadow_casters_max_per_cell(), "colliders": colliders}
	for layer: String in placed.keys():
		stats[layer] = (placed[layer] as Array).size()


## MultiMeshInstance3D per mesh of the model for one bucket. Returns how many groups it made.
func _group(layer: String, gname: String, path: String, list: Array, vis_begin: float, vis_end: float, shadow: bool) -> int:
	if path == "" or list.is_empty():
		return 0
	var parts := _template(path)
	if parts.is_empty():
		return 0
	var centre := Vector3.ZERO
	for ev: Variant in list:
		centre += (ev as Dictionary)["p"] as Vector3
	centre /= float(list.size())
	var n := 0
	for pv: Variant in parts:
		var part: Dictionary = pv
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = part["mesh"] as Mesh
		mm.instance_count = list.size()
		for i: int in list.size():
			var e: Dictionary = list[i]
			var xf := Transform3D(Basis(Vector3.UP, float(e["yaw"])).scaled(Vector3.ONE * float(e["s"])), (e["p"] as Vector3) - centre)
			mm.set_instance_transform(i, xf * (part["xf"] as Transform3D))
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "%s_%s_%d" % [layer, gname, n]
		mmi.multimesh = mm
		mmi.position = centre
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mmi.visibility_range_begin = vis_begin
		mmi.visibility_range_end = vis_end
		mmi.set_meta(&"art_id", gname.trim_suffix("_LOD1"))
		mmi.set_meta(&"accepted", false)
		mmi.set_meta(&"layer", layer)
		_root.add_child(mmi)
		n += 1
	return n


## The meshes of a model and their transforms relative to its root (colliders and empties skipped), cached per file.
func _template(path: String) -> Array:
	if _templates.has(path):
		return _templates[path]
	var out: Array = []
	var ps := load(path) as PackedScene
	var inst := ps.instantiate() as Node3D if ps else null
	if inst:
		for mi: Node in inst.find_children("*", "MeshInstance3D", true, false):
			var m := mi as MeshInstance3D
			if m.mesh == null:
				continue
			var xf := Transform3D.IDENTITY
			var c: Node = m
			while c != null and c != inst:
				if c is Node3D:
					xf = (c as Node3D).transform * xf
				c = c.get_parent()
			var mesh := m.mesh
			if m.material_override != null or _has_surface_overrides(m):
				mesh = _baked_mesh(m)
			out.append({"mesh": mesh, "xf": xf})
		inst.free()
	_templates[path] = out
	return out


func _has_surface_overrides(m: MeshInstance3D) -> bool:
	for i: int in m.mesh.get_surface_count():
		if m.get_surface_override_material(i) != null:
			return true
	return false


## A copy of the mesh with the instance's override materials written onto its surfaces (a MultiMesh draws the mesh's
## own surface materials).
func _baked_mesh(m: MeshInstance3D) -> Mesh:
	var dup := m.mesh.duplicate() as Mesh
	for i: int in dup.get_surface_count():
		var mat: Material = m.material_override if m.material_override != null else m.get_surface_override_material(i)
		if mat != null:
			dup.surface_set_material(i, mat)
	return dup


func _aabb_of(id: String) -> AABB:
	if _aabbs.has(id):
		return _aabbs[id]
	var box := AABB()
	var first := true
	for pv: Variant in _template(ArtRegistry.model_path(id)):
		var part: Dictionary = pv
		var b := (part["xf"] as Transform3D) * (part["mesh"] as Mesh).get_aabb()
		box = b if first else box.merge(b)
		first = false
	_aabbs[id] = box
	return box


## Simple primitive collider for one placement: a trunk cylinder, or a box of 80% of the model's footprint (at most 2.5 m
## high). Returns 1 when it made one.
func _collider(body: StaticBody3D, e: Dictionary) -> int:
	var kind := str(e["collide"])
	if kind == "":
		return 0
	var p: Vector3 = e["p"]
	var s := float(e["s"])
	var cs := CollisionShape3D.new()
	if kind == "trunk":
		var cyl := CylinderShape3D.new()
		cyl.radius = maxf(float(e["trunk"]), 0.2)
		cyl.height = 6.0
		cs.shape = cyl
		cs.position = p + Vector3(0, 3.0, 0)
	else:
		var box := _aabb_of(str(e["id"]))
		var bs := BoxShape3D.new()
		bs.size = Vector3(maxf(box.size.x * s * 0.8, 0.2), clampf(box.size.y * s, 0.2, 2.5), maxf(box.size.z * s * 0.8, 0.2))
		cs.shape = bs
		var c := box.get_center() * s
		cs.transform = Transform3D(Basis(Vector3.UP, float(e["yaw"])), p + Basis(Vector3.UP, float(e["yaw"])) * Vector3(c.x, bs.size.y * 0.5, c.z))
	body.add_child(cs)
	return 1


## The most shadow casters (tall layer) in any 30 m cell.
func shadow_casters_max_per_cell() -> int:
	var per: Dictionary = {}
	var best := 0
	for ev: Variant in placed.get("tall", []):
		var p: Vector3 = (ev as Dictionary)["p"]
		var key := "%d|%d" % [int(floor((p.x + HALF) / CELL)), int(floor((p.z + HALF) / CELL))]
		per[key] = int(per.get(key, 0)) + 1
		best = maxi(best, int(per[key]))
	return best


## Every rule broken by a placed piece (tests): house, door, paths, sites, gathering nodes, water, shadow budget.
func violations() -> Array[String]:
	var out: Array[String] = []
	for layer: String in placed.keys():
		var big := layer in ["tall", "mid", "breaks", "rocks", "mushrooms"]
		for ev: Variant in placed[layer]:
			var e: Dictionary = ev
			var p := _xz(e)
			var r := float(e["r"])
			if big and not clear_at(p, r * 0.999, true):
				out.append("%s %s at %s" % [layer, e["id"], p])
			elif not big:
				if in_house_small(p, 0.0):
					out.append("%s %s on the plinth at %s" % [layer, e["id"], p])
				if path_dist(p) < 0.9:
					out.append("%s %s on the path at %s" % [layer, e["id"], p])
				for n: Vector2 in _nodes:
					if p.distance_to(n) < 1.5:
						out.append("%s %s on gathering node at %s" % [layer, e["id"], p])
	if shadow_casters_max_per_cell() > SHADOW_PER_CELL:
		out.append("shadow casters per cell %d > %d" % [shadow_casters_max_per_cell(), SHADOW_PER_CELL])
	return out
