extends RefCounted
## Hub polish steps for the builder (hub_polish, Oct 11, 2026). tools/build_hub.gd calls these from a few
## one-line hooks marked "polish (Oct 11)"; everything else lives here so the builder stays as it was.
##   terrain()        the clearing's cracked cream stone (look/anima_world/anima_clearing_stone.gdshaderinc)
##   tree_scale()     height variety and a few tall emergent trees in the jungle
##   tree_material()  a crown colour per tree (assets/polish/flora_tint.gdshaderinc) and a painted ink edge on
##                    the far, outline-free trees (no extra draw calls: same meshes, new materials)
##   flora()          data/flora_polish.json (tools/polish_placements.py): pebbles and stones on the clearing,
##                    mossy rim tufts, reeds, bank rocks, roots, sandbars and lily pads along the water
##   waterfall_fx()   toon mist and a foam ring where the waterfall lands (2 draw calls)
##   garage()         the bot dock's solid body and the interior culler (scripts/interior_cull.gd)
## Coordinates: Godot world, Y up; the clearing centre is (0, 0, 26).

const OUTDOOR_BIT := 1 << 4
const FLORA_MAT := "res://assets/flora/materials/"
const GEN := "res://assets/generated/"
const POLISH_DATA := "res://data/flora_polish.json"
const TINT_TOON := "res://assets/polish/flora_toon_tint.gdshader"
const TINT_FOLIAGE := "res://assets/polish/flora_foliage_tint.gdshader"

static var _tree_mats: Dictionary = {}


# ------------------------------------------------------------------------------------------ terrain
## The cracked cream stone of the clearing. The parameters go on the material (for the record) and on a small
## node that sets them on the live terrain when the game starts (scripts/terrain_params.gd): Terrain3D does not
## save parameters set on a material that is not running on a terrain yet, as here in the headless builder.
static func terrain(b: Object, g: Node3D, mat: Resource) -> void:
	var p := {"clearing_strength": 1.0, "clearing_centre": Vector2(0.0, 26.0), "clearing_radius": 23.0,
		"clearing_wobble": 2.4, "clearing_reach": 33.0}
	for k: String in p:
		mat.call("set_shader_param", k, p[k])
	var tp := Node.new()
	tp.set_script(load("res://scripts/terrain_params.gd"))
	tp.set("terrain_path", NodePath("../Terrain3D"))
	tp.set("params", p)
	b.call("_add", g, tp, "TerrainParams")


# ------------------------------------------------------------------------------------------ trees
static func _hash(x: float, z: float, salt: float) -> float:
	return fposmod(sin(x * 12.9898 + z * 78.233 + salt * 37.719) * 43758.5453, 1.0)


## Scale factor for a tree at (x, z). Jungle trees: 0.85..1.3 (taller toward the high end), ~4 % emergent
## giants (1.45..1.75) among the titans, palms and twist trees. The clearing's own ring keeps its layout:
## 0.95..1.2, and trees on or next to the garage mound are left alone.
static func tree_scale(sp: String, x: float, z: float, near: bool, snap: String) -> float:
	if not sp.begins_with("tree_"):
		return 1.0
	if snap == "mound" or Vector2(x, z).length() < 34.0:
		return 1.0
	var h := _hash(x, z, 1.0)
	if near:
		return 0.95 + 0.25 * h * h
	var tall := sp.begins_with("tree_titan") or sp.begins_with("tree_fan_palm") or sp.begins_with("tree_lantern")
	if tall and _hash(x, z, 2.0) < 0.04 and Vector2(x, z - 26.0).length() > 60.0:
		return 1.45 + 0.3 * h
	return 0.85 + 0.45 * h * h


## The material a tree's merged surface uses: same look plus a per-tree crown colour. `m` is what the builder
## picked (its shared inked / plain materials, or the species' own leaf-card material).
static func tree_material(b: Object, sp: String, m: Material) -> Material:
	if not sp.begins_with("tree_") or m == null:
		return m
	if _tree_mats.has(m):
		return _tree_mats[m]
	var out: Material = m
	if m == b.get("mat_ink") or m == b.get("mat_plain"):
		var sm := (m as ShaderMaterial).duplicate() as ShaderMaterial
		sm.shader = load(TINT_TOON)
		var plain: bool = m == b.get("mat_plain")
		# the plain material is the far trees' (and outer jungle's): no ink pass, so paint a dark edge instead
		sm.set_shader_parameter("ink_edge", 1.0 if plain else 0.0)
		out = b.call("_save_res", sm, FLORA_MAT + ("flora_tree_plain.tres" if plain else "flora_tree_ink.tres"))
	elif m is ShaderMaterial and (m as ShaderMaterial).shader != null and (m as ShaderMaterial).shader.resource_path.get_file() == "toon_foliage.gdshader":
		var sm2 := m as ShaderMaterial      # the species' own leaf-card material (one per species): tint in place
		sm2.shader = load(TINT_FOLIAGE)
		b.call("_save_res", sm2, sm2.resource_path if sm2.resource_path != "" else FLORA_MAT + sp + "_tint.tres")
		out = sm2
	_tree_mats[m] = out
	_tree_mats[out] = out
	return out


## True when a plant placed on the mound reaches inside the hangar (its mesh pokes through the vault, like
## the mossy surface root that showed in the ceiling). Checked with the model's own vertices against the inner
## vault: floor x -14..14, z -13..13, an arch 28 m wide and 11 m high (taken as a half ellipse).
static var _model_points: Dictionary = {}

static func pokes_inside(sp: String, pos: Vector3, rot_deg: float, scale: float) -> bool:
	if absf(pos.x) > 30.0 or absf(pos.z) > 30.0:
		return false
	if not _model_points.has(sp):
		var pts := PackedVector3Array()
		var path := "res://assets/flora/%s.glb" % sp
		if ResourceLoader.exists(path):
			var inst := (load(path) as PackedScene).instantiate()
			for n: Node in inst.find_children("*", "MeshInstance3D", true, false):
				var mi := n as MeshInstance3D
				var xf := Transform3D.IDENTITY
				var cur: Node = mi
				while cur != inst and cur is Node3D:
					xf = (cur as Node3D).transform * xf
					cur = cur.get_parent()
				for si in mi.mesh.get_surface_count():
					var v: PackedVector3Array = mi.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX]
					for k in range(0, v.size(), 3):
						pts.append(xf * v[k])
			inst.free()
		_model_points[sp] = pts
	var row := Transform3D(Basis(Vector3.UP, deg_to_rad(rot_deg)).scaled(Vector3.ONE * scale), pos)
	for p: Vector3 in _model_points[sp]:
		var w := row * p
		if absf(w.x) < 13.9 and absf(w.z) < 12.9 and w.y > 0.3:
			var roof := 11.0 * sqrt(maxf(0.0, 1.0 - (w.x / 14.0) * (w.x / 14.0)))
			if w.y < roof - 0.15:
				return true
	return false


# ------------------------------------------------------------------------------------------ extra plants
static func flora(b: Object, fl: Node3D) -> void:
	if not FileAccess.file_exists(POLISH_DATA):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(POLISH_DATA))
	if not d is Dictionary:
		return
	var rows: Array = []
	var dropped := 0
	var high_reeds := 0
	for e: Dictionary in (d as Dictionary)["plants"]:
		var sp: String = e["s"]
		var p: Array = e["p"]
		var x := float(p[0])
		var z := float(p[2])
		var y := float(p[1])
		if e.get("snap", "terrain") != "water":
			var h: float = b.call("_height", x, z)
			if is_nan(h):
				dropped += 1
				continue
			if e.has("wl") and sp == "polish_reeds" and (h > float(e["wl"]) + 1.1 or h < float(e["wl"]) - 0.6):
				high_reeds += 1      # reeds only at the water line: not on top of a high bank, not drowned
				continue
			y = h - 0.03
		rows.append([sp, Vector3(x, y, z), float(e["r"]), float(e["k"])])
	b.call("_chunks", fl, "polish", rows)
	var st: Dictionary = b.get("stats")
	st["polish_rows"] = rows.size()
	st["polish_dropped"] = dropped
	st["polish_reeds_on_high_banks_dropped"] = high_reeds
	# draw distances: sandbars are big shapes seen from far; the clearing's pebbles and stones only up close
	var g := fl.get_node_or_null(^"Polish")
	if g == null:
		return
	var ends := {"polish_sandbar": 320.0, "polish_reeds": 110.0, "polish_lily_pads": 100.0, "polish_pebbles": 60.0}
	for sp: String in ends:
		var sg := g.get_node_or_null(NodePath(sp))
		if sg == null:
			continue
		for c: Node in sg.get_children():
			(c as GeometryInstance3D).visibility_range_end = float(ends[sp]) + 45.0


# ------------------------------------------------------------------------------------------ waterfall
## Where the falling water meets the pool: the builder's own profile (lip -> base along the ground), the
## first point past the cliff edge that is below the pool's surface.
static func _fall_landing(b: Object, wf: Dictionary) -> Vector4:
	var lip := Vector3(float(wf["lip"][0]), float(wf["lip"][1]), float(wf["lip"][2]))
	var base := Vector3(float(wf["base"][0]), float(wf["base"][1]), float(wf["base"][2]))
	var flat := Vector2(base.x - lip.x, base.z - lip.z)
	var total := flat.length()
	var dir := flat / total
	var ss: Array[float] = []
	var hs: Array[float] = []
	var s := -2.0
	while s <= total + 0.01:
		var hgt: float = b.call("_height", lip.x + dir.x * s, lip.z + dir.y * s)
		if is_nan(hgt):
			hgt = lerpf(lip.y, base.y, clampf(s / total, 0.0, 1.0))
		ss.append(s)
		hs.append(hgt)
		s += 0.5
	var edge := ss.size() - 1
	for i in range(4, ss.size() - 1):
		if hs[i + 1] - hs[i] < -1.0:
			edge = i
			break
	var land := ss.size() - 1
	for i in range(edge + 1, ss.size()):
		if hs[i] < base.y - 0.3:
			land = i
			break
	# w = turn (radians about Y) that lines local X up with the falling ribbon's width
	return Vector4(lip.x + dir.x * ss[land], base.y, lip.z + dir.y * ss[land], atan2(-dir.x, -dir.y))


static func waterfall_fx(b: Object, parent: Node3D, wf: Dictionary) -> void:
	var land := _fall_landing(b, wf)
	# 2.5 m on into the pool: the very foot of the fall is at the water's edge, under the cliff's lip
	var at := Vector3(land.x, land.y, land.z) + Vector3(-sin(land.w), 0.0, -cos(land.w)) * 2.5   # = the fall's direction
	var width := float(wf["width"]) * 0.8
	var root := Node3D.new()
	root.position = at
	root.rotation.y = land.w
	b.call("_add", parent, root, "WaterfallSplash")
	# foam ring: a flat disc on the water, toon foam bands rolling outward (alpha-cut, no sorting issues)
	var ring := MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(width * 2.6, width * 2.6)
	disc.subdivide_width = 0
	disc.subdivide_depth = 0
	var fm := ShaderMaterial.new()
	fm.shader = load("res://assets/polish/waterfall_foam.gdshader")
	fm.set_shader_parameter("fall_half_width", width * 0.5)
	disc.material = b.call("_save_res", fm, GEN + "water/waterfall_foam.tres")
	ring.mesh = b.call("_save_res", disc, GEN + "water/waterfall_foam_disc.res")
	ring.position = Vector3(0.0, 0.16, 0.0)   # above the pool's wave tops (0.12 m), or the water paints over it
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	ring.layers = OUTDOOR_BIT
	ring.visibility_range_end = 700.0
	b.call("_add", root, ring, "FoamRing")
	# mist: 14 soft camera-facing puffs in one mesh (one draw call). Each puff is a quad whose 4 corners all
	# carry the puff's centre (VERTEX), the corner (UV), its size (UV2.x) and phase, rise, drift, shape (COLOR);
	# the shader turns it to the camera. (A MultiMesh made here, headless, would keep no instance data.)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1011
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var uv2s := PackedVector2Array()
	var cols := PackedColorArray()
	var idx := PackedInt32Array()
	var corners := [Vector2(-0.5, -0.5), Vector2(0.5, -0.5), Vector2(0.5, 0.5), Vector2(-0.5, 0.5)]
	for i in 14:
		var a := rng.randf() * TAU
		var r := rng.randf_range(0.2, 1.0) * width * 0.75
		var sz := rng.randf_range(4.5, 8.0) * (1.25 if i < 4 else 1.0)
		var c := Vector3(cos(a) * r, rng.randf_range(0.4, 2.2), sin(a) * r * 0.6)
		var custom := Color(rng.randf(), rng.randf_range(0.18, 0.35), rng.randf_range(0.0, 1.0), rng.randf())
		var base := verts.size()
		for k in 4:
			verts.append(c)
			uvs.append(corners[k] + Vector2(0.5, 0.5))
			uv2s.append(Vector2(sz, 0.0))
			cols.append(custom)
		for k: int in [0, 1, 2, 0, 2, 3]:
			idx.append(base + k)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_TEX_UV2] = uv2s
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_INDEX] = idx
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var mist := ShaderMaterial.new()
	mist.shader = load("res://assets/polish/waterfall_mist.gdshader")
	am.surface_set_material(0, b.call("_save_res", mist, GEN + "water/waterfall_mist.tres"))
	am.custom_aabb = AABB(Vector3(-width * 2.0, -1.0, -width * 2.0), Vector3(width * 4.0, 16.0, width * 4.0))
	var mist_mi := MeshInstance3D.new()
	mist_mi.mesh = b.call("_save_res", am, GEN + "water/waterfall_mist_puffs.res")
	mist_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mist_mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mist_mi.layers = OUTDOOR_BIT
	mist_mi.visibility_range_end = 700.0
	b.call("_add", root, mist_mi, "Mist")
	var st: Dictionary = b.get("stats")
	st["waterfall_splash_at"] = [snappedf(at.x, 0.1), snappedf(at.y, 0.1), snappedf(at.z, 0.1)]


# ------------------------------------------------------------------------------------------ garage
## The bot dock's solid body: boxes around the pylon, the end panels and the spare-parts shelf (on top of the
## station's own trimesh, which has open shelves and gaps you could slip into). The three pad lanes, from the
## front ramps to the contact plates, stay open, so the bots drive in and charge as before.
## Dock-local Godot coordinates (the dock faces +Z, toward the room); measured from its meshes.
const DOCK_BOXES := [
	# [centre, size]
	[Vector3(-0.27, 0.84, -0.87), Vector3(3.44, 1.68, 0.34)],   # pylon, across the dock (x -1.99..1.45, z -1.04..-0.70)
	[Vector3(-1.93, 0.84, -0.27), Vector3(0.14, 1.68, 1.54)],   # left end panel (x -2.0..-1.86, z -1.04..0.5)
	[Vector3(1.61, 0.75, -0.14), Vector3(0.78, 1.50, 1.80)],    # right section: shelf, reel, bucket (x 1.22..2.0)
]


static func garage(b: Object, g: Node3D) -> void:
	var dock := g.get_node_or_null(^"Stations/station_bot_dock") as Node3D
	if dock:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		b.call("_add", dock, body, "solid_body")
		var nav_obstacles: Array = b.get("nav_obstacles")
		var i := 0
		for bx: Array in DOCK_BOXES:
			var shape := BoxShape3D.new()
			shape.size = bx[1]
			var cs := CollisionShape3D.new()
			cs.shape = shape
			cs.position = bx[0]
			b.call("_add", body, cs, "box_%d" % i)
			nav_obstacles.append([shape, dock.transform * cs.transform])
			i += 1
		var st: Dictionary = b.get("stats")
		st["dock_solid_boxes"] = i
	# the mound stays out of the static batching, so the interior culler can hide it with the other outdoor things
	var batcher := g.get_node_or_null(^"Batched")
	if batcher:
		var kn: PackedStringArray = batcher.get("keep_names")
		kn.append("hub_mound")
		batcher.set("keep_names", kn)
	# when the camera is inside and cannot see the door, nothing outside is drawn (or shadow-rendered)
	var ic := Node3D.new()
	ic.set_script(load("res://scripts/interior_cull.gd"))
	b.call("_add", g, ic, "InteriorCull")
