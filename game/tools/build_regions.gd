extends SceneTree
## Regions 3 and 4 builder (regions_assembly helper, Claude, Oct 11, 2026). Re-runnable.
## Makes the content scene of each new region from the placement data in res://data/regions/<region>/
## (flora.json, life.json, props.json; written by tools/make_region_placements.py):
##   scenes/regions/<region>_content.tscn       plants (FloraChunk MultiMeshes with trunk/rock collision),
##                                               creatures (life systems), travel beacon, railing, arches, shards
##   data/regions/<region>/flora/<species>.json plants snapped to the real Terrain3D ground, by chunk
##   assets/regions/flora_meshes/*.res          each biome model merged into a few surfaces (+ LODs, far version)
##   assets/regions/merged/*.res, wrapped/*.tscn creatures with merged colours; critters with a clip player
## The region scenes themselves (scenes/regions/skyspine_main.tscn, hollowmaw_main.tscn) are small hand-written
## scenes on the travel helper's region shell that instance the terrain, this content scene and the backdrop.
## Run headless:  godot --headless --path <project> --script res://tools/build_regions.gd [-- skyspine]

const REGIONS: Array[String] = ["skyspine", "hollowmaw"]
const DATA := "res://data/regions/"
const MESH := "res://assets/regions/flora_meshes/"
const MATS := "res://assets/regions/flora_materials/"
const MERGED := "res://assets/regions/merged/"
const WRAPPED := "res://assets/regions/wrapped/"
const TOON := "res://look/anima_toon/toon_default.tres"
const OUTDOOR_BIT := 1 << 4

## Chunk size and draw distance per plant kind (metres from the camera to the chunk centre). Regions are vistas:
## trees and big rocks are drawn much further than in the hub (their far versions have no ink line and LODs).
const CLASS := {
	"tree": {"chunk": 192.0, "near_end": 190.0, "far_end": 1500.0},
	"bigrock": {"chunk": 192.0, "near_end": 260.0, "far_end": 1100.0},
	"rock": {"chunk": 128.0, "end": 230.0},
	"under": {"chunk": 96.0, "end": 130.0},
	"small": {"chunk": 96.0, "end": 80.0},
	"grass": {"chunk": 64.0, "end": 56.0},
}
## Region look per region: railing colours, flora reach
const LOOK := {
	"skyspine": {"post": Color("#6d5a9e"), "cap": Color("#e9b949"), "glow": Color("#3ff0d8"), "rail": Color("#efe9ff")},
	"hollowmaw": {"post": Color("#eee6d9"), "cap": Color("#ecbf5c"), "glow": Color("#3ff0d8"), "rail": Color("#c96a58")},
}

var scene_root: Node3D
var probe_root: Node3D
var terrain: Node3D
var stats: Dictionary = {}
var meshes: Dictionary = {}
var mat_ink: Material
var mat_plain: Material
var mat_glow: Material
var _saved_mats: Dictionary = {}
var _creature_cache: Dictionary = {}
var _wrapped_cache: Dictionary = {}
var region: String = ""
var t_start: int = 0


func _initialize() -> void:
	_main.call_deferred()


func _main() -> void:
	t_start = Time.get_ticks_msec()
	for d: String in [MESH, MATS, MERGED, WRAPPED, "res://scenes/regions/"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	mat_ink = load("res://assets/flora/materials/flora_ink.tres")
	mat_plain = load("res://assets/flora/materials/flora_plain.tres")
	mat_glow = load("res://assets/flora/materials/flora_glow.tres")
	var only := OS.get_cmdline_user_args()
	for r: String in REGIONS:
		if not only.is_empty() and not only.has(r):
			continue
		region = r
		stats = {}
		await _build_region()
		print("BUILD %s stats %s" % [r, JSON.stringify(stats)])
	print("BUILD done in %.1f s" % (float(Time.get_ticks_msec() - t_start) / 1000.0))
	quit(0)


# --------------------------------------------------------------------------------------------- helpers

func _json(path: String) -> Dictionary:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if v is Dictionary:
		return v
	push_error("BUILD cannot read " + path)
	return {}


func _v3(a: Variant) -> Vector3:
	var arr: Array = a
	return Vector3(float(arr[0]), float(arr[1]), float(arr[2]))


func _add(parent: Node, n: Node, name_hint: String = "") -> Node:
	if name_hint != "":
		n.name = name_hint
	parent.add_child(n, true)
	n.owner = scene_root
	return n


func _group(parent: Node, name_hint: String) -> Node3D:
	return _add(parent, Node3D.new(), name_hint) as Node3D


func _instance(parent: Node, path: String, pos: Vector3, rot_y: float, name_hint: String = "") -> Node3D:
	var ps: PackedScene = load(path)
	var inst := ps.instantiate() as Node3D
	inst.position = pos
	inst.rotation_degrees = Vector3(0.0, rot_y, 0.0)
	_add(parent, inst, name_hint if name_hint != "" else path.get_file().get_basename())
	return inst


func _save_res(res: Resource, path: String) -> Resource:
	var flags := ResourceSaver.FLAG_COMPRESS if path.ends_with(".res") else 0
	var err := ResourceSaver.save(res, path, flags)
	if err != OK:
		push_error("BUILD cannot save %s (%d)" % [path, err])
	res.take_over_path(path)
	return res


func _toon(color: Color, ink: bool = true, glow: Color = Color(0, 0, 0), energy: float = 1.0) -> ShaderMaterial:
	var m: ShaderMaterial = (load(TOON) as ShaderMaterial).duplicate()
	m.set_shader_parameter("albedo", color)
	if glow.r + glow.g + glow.b > 0.0:
		m.set_shader_parameter("emission", glow)
		m.set_shader_parameter("emission_energy", energy)
	if not ink:
		m.next_pass = null
	return m


func _meshes_under(n: Node, out: Array[MeshInstance3D]) -> void:
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for c: Node in n.get_children():
		if c is CollisionObject3D:
			continue
		_meshes_under(c, out)


func _rel(n: Node3D, top: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != top:
		if cur is Node3D:
			t = (cur as Node3D).transform * t
		cur = cur.get_parent()
	return t


func _data() -> Object:
	return terrain.call("get_data") as Object


func _height(x: float, z: float) -> float:
	return float(_data().call("get_height", Vector3(x, 0.0, z)))


## Ground slope in degrees from four heights 1.5 m around (x, z); NAN when there is no ground.
func _slope(x: float, z: float) -> float:
	var hx0 := _height(x - 1.5, z)
	var hx1 := _height(x + 1.5, z)
	var hz0 := _height(x, z - 1.5)
	var hz1 := _height(x, z + 1.5)
	if is_nan(hx0) or is_nan(hx1) or is_nan(hz0) or is_nan(hz1):
		return NAN
	var gx := (hx1 - hx0) / 3.0
	var gz := (hz1 - hz0) / 3.0
	return rad_to_deg(atan(sqrt(gx * gx + gz * gz)))


# --------------------------------------------------------------------------------------------- one region

func _build_region() -> void:
	var dir := DATA + region + "/"
	var flora: Dictionary = _json(dir + "flora.json")
	var life: Dictionary = _json(dir + "life.json")
	var props: Dictionary = _json(dir + "props.json")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir + "flora/"))
	# terrain probe (heights only, no collision)
	probe_root = Node3D.new()
	probe_root.name = "Probe"
	get_root().add_child(probe_root)
	var cam := Camera3D.new()
	probe_root.add_child(cam)
	cam.make_current()
	terrain = ClassDB.instantiate("Terrain3D") as Node3D
	terrain.set("collision_mode", 0)
	probe_root.add_child(terrain)
	terrain.call("set_camera", cam)
	terrain.set("data_directory", "res://world_data_%s/region_data" % region)
	for _i: int in 3:
		await process_frame
	var pad: Dictionary = props["pad"]
	var centre := _v3(pad["centre"])
	print("BUILD %s terrain: regions=%d h(pad)=%.2f (want %.2f)" % [region, int(_data().call("get_region_count")), _height(centre.x, centre.z), centre.y])
	scene_root = Node3D.new()
	scene_root.name = region.capitalize() + "Content"
	scene_root.set_script(load("res://scripts/regions/region_content.gd"))
	scene_root.set("region_id", region)
	scene_root.set("flora_centre", centre)
	scene_root.set_meta(&"about", "regions_assembly (Oct 11, 2026): plants, creatures and props of region '%s', made by tools/build_regions.gd" % region)
	_flora(flora, centre)
	_props(props)
	_life(life)
	_save("res://scenes/regions/%s_content.tscn" % region)
	probe_root.queue_free()
	await process_frame


# --------------------------------------------------------------------------------------------- flora

func _flora(flora: Dictionary, origin: Vector3) -> void:
	var rules: Dictionary = flora["rules"]
	var by: Dictionary = {}
	var dropped := {"no ground": 0, "slope": 0}
	for e: Dictionary in flora["plants"]:
		var sp: String = e["s"]
		var p: Array = e["p"]
		var x := float(p[0])
		var z := float(p[2])
		var h := _height(x, z)
		if is_nan(h):
			dropped["no ground"] += 1
			continue
		var rule: Dictionary = rules[sp]
		var lim: Array = rule["slope"]
		var s := _slope(x, z)
		if is_nan(s) or s < float(lim[0]) or s > float(lim[1]):
			dropped["slope"] += 1
			continue
		if not by.has(sp):
			by[sp] = []
		(by[sp] as Array).append([Vector3(x, h - float(rule["sink"]), z), float(e["r"]), float(e["k"])])
	stats["flora_dropped"] = dropped
	var fl := _group(scene_root, "Flora")
	var nodes := 0
	var total := 0
	for sp: String in by:
		var kind: String = rules[sp]["kind"]
		var cfg: Dictionary = CLASS[kind]
		var size := _chunk_size(by[sp], origin, float(cfg["chunk"]), 10.0 if kind == "grass" or kind == "small" else 6.0)
		var chunks: Dictionary = {}
		for r: Array in by[sp]:
			var p: Vector3 = r[0]
			var ci := int(floor((p.x - origin.x) / size + 0.5))
			var cj := int(floor((p.z - origin.z) / size + 0.5))
			var key := "%d:%d,%d" % [int(size), ci, cj]
			var cx := origin.x + float(ci) * size
			var cz := origin.z + float(cj) * size
			if not chunks.has(key):
				chunks[key] = []
			(chunks[key] as Array).append([snappedf(p.x - cx, 0.01), snappedf(p.y, 0.01), snappedf(p.z - cz, 0.01),
				snappedf(float(r[1]), 0.1), snappedf(float(r[2]), 0.001)])
		var path := DATA + region + "/flora/" + sp + ".json"
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(JSON.stringify({"species": sp, "region": region, "kind": kind,
			"note": "chunk key = size:i,j; chunk centre = origin + (i, j) * size; rows = [x, y, z, turn_deg, scale], x and z relative to the centre, y absolute",
			"origin": [origin.x, origin.z], "chunks": chunks}))
		f.close()
		var fm := _flora_mesh(sp)
		if fm.is_empty():
			continue
		var sg := _group(fl, sp)
		for key: String in chunks:
			var head := key.split(":")
			var parts := head[1].split(",")
			var c := Vector3(origin.x + float(parts[0]) * size, 0.0, origin.z + float(parts[1]) * size)
			var nm := "c_%s_%s" % [parts[0], parts[1]]
			var half_diag := size * 0.7071
			if kind == "tree" or kind == "bigrock":
				var near_end := float(cfg["near_end"]) + half_diag * 0.5
				var far_end := float(cfg["far_end"]) + half_diag
				var n1 := _chunk_node(sg, nm, fm["near"], path, key, c, 0.0, near_end, true, fm)
				n1.visibility_range_end_margin = 4.0
				var n2 := _chunk_node(sg, nm + "_far", fm["far"], path, key, c, near_end, far_end, false, {})
				n2.visibility_range_begin_margin = 4.0
				n2.lod_bias = 0.8
				nodes += 2
			else:
				var end := float(cfg["end"]) + half_diag * 0.5
				_chunk_node(sg, nm, fm["near"], path, key, c, 0.0, end, kind == "rock" or kind == "under", fm)
				nodes += 1
		stats["n_" + sp] = (by[sp] as Array).size()
		total += (by[sp] as Array).size()
	stats["flora_plants"] = total
	stats["flora_nodes"] = nodes


## Sparse species get bigger chunks (fewer nodes): the smallest of base, 2x, 4x base (at most 512 m) whose
## non-empty chunks hold at least `want` plants on average.
func _chunk_size(rows: Array, origin: Vector3, base: float, want: float) -> float:
	var size := base
	while size < 512.0:
		var keys := {}
		for r: Array in rows:
			var p: Vector3 = r[0]
			keys[Vector2i(int(floor((p.x - origin.x) / size + 0.5)), int(floor((p.z - origin.z) / size + 0.5)))] = true
		if float(rows.size()) / float(maxi(keys.size(), 1)) >= want:
			break
		size *= 2.0
	return minf(size, 512.0)


func _chunk_node(parent: Node3D, nm: String, mesh: Mesh, data_path: String, key: String, c: Vector3,
		begin: float, end: float, shadow: bool, fm: Dictionary) -> FloraChunk:
	var fc := FloraChunk.new()
	fc.position = c
	fc.data_file = data_path
	fc.chunk_key = key
	fc.plant_mesh = mesh
	fc.visibility_range_begin = begin
	fc.visibility_range_end = end
	fc.visibility_range_end_margin = 2.0
	fc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fc.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	fc.layers = OUTDOOR_BIT | 1
	if fm.has("shape"):
		fc.collision_shape = fm["shape"]
		fc.collision_offset = fm["shape_xform"]
	_add(parent, fc, nm)
	return fc


## One biome model merged into a few surfaces: inked toon parts (colour in the vertices), plain parts, glows and
## each leaf-card material; plus its collider. Same method as the hub builder (tools/build_hub.gd, _flora_mesh).
func _flora_mesh(sp: String) -> Dictionary:
	if meshes.has(sp):
		return meshes[sp]
	var path := "res://assets/regions/biomes/%s.glb" % sp
	if not ResourceLoader.exists(path):
		push_warning("BUILD missing model " + path)
		meshes[sp] = {}
		return {}
	var inst := (load(path) as PackedScene).instantiate()
	var list: Array[MeshInstance3D] = []
	_meshes_under(inst, list)
	var groups: Dictionary = {}
	var order: Array[String] = []
	for mi: MeshInstance3D in list:
		if mi.mesh == null:
			continue
		var xf := _rel(mi, inst)
		var nxf := xf.basis.inverse().transposed()
		for s: int in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			var key := ""
			var vcol := Color(1, 1, 1, 1)
			var keep_mat: Material = null
			if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null and (mat as ShaderMaterial).shader.resource_path.get_file() == "toon.gdshader":
				var sm := mat as ShaderMaterial
				var em: Variant = sm.get_shader_parameter("emission")
				var al: Variant = sm.get_shader_parameter("albedo")
				var albedo: Color = al if al is Color else Color(0.8, 0.8, 0.8)
				var tex: Variant = sm.get_shader_parameter("albedo_texture")
				if tex is Texture2D:
					key = "mat:%d" % sm.get_instance_id()
					keep_mat = sm
				elif em is Color and ((em as Color).r + (em as Color).g + (em as Color).b) > 0.01:
					key = "glow"
					var en: Variant = sm.get_shader_parameter("emission_energy")
					var energy := float(en) if en != null else 1.0
					var ec := (em as Color).srgb_to_linear()
					vcol = Color(ec.r, ec.g, ec.b, clampf(energy / 8.0, 0.0, 1.0))
				elif sm.next_pass != null:
					key = "ink"
					vcol = albedo.srgb_to_linear()
				else:
					key = "plain"
					vcol = albedo.srgb_to_linear()
			else:
				key = "mat:%d" % (mat.get_instance_id() if mat else 0)
				keep_mat = mat
			if not groups.has(key):
				groups[key] = {"mat": keep_mat, "v": PackedVector3Array(), "n": PackedVector3Array(),
					"uv": PackedVector2Array(), "c": PackedColorArray(), "i": PackedInt32Array()}
				order.append(key)
			var grp: Dictionary = groups[key]
			var arr := mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var gv: PackedVector3Array = grp["v"]
			var gn: PackedVector3Array = grp["n"]
			var guv: PackedVector2Array = grp["uv"]
			var gc: PackedColorArray = grp["c"]
			var gi: PackedInt32Array = grp["i"]
			var base := gv.size()
			for k: int in verts.size():
				gv.append(xf * verts[k])
				gn.append((nxf * (norms[k] if k < norms.size() else Vector3.UP)).normalized())
				guv.append(uvs[k] if k < uvs.size() else Vector2.ZERO)
				if key.begins_with("mat:"):
					gc.append(cols[k] if k < cols.size() else Color(1, 1, 1, 1))
				else:
					gc.append(vcol)
			if idx.is_empty():
				for k: int in verts.size():
					gi.append(base + k)
			else:
				for k: int in idx.size():
					gi.append(base + idx[k])
			grp["v"] = gv
			grp["n"] = gn
			grp["uv"] = guv
			grp["c"] = gc
			grp["i"] = gi
	var near := _build_mesh(sp, groups, order, false)
	var far := _build_mesh(sp, groups, order, true)
	var out := {"near": near, "far": far}
	for c: Node in inst.find_children("*", "CollisionShape3D", true, false):
		var cs := c as CollisionShape3D
		if cs.shape:
			var sh: Shape3D = cs.shape.duplicate()
			_save_res(sh, MESH + sp + "_collider.res")
			out["shape"] = sh
			out["shape_xform"] = _rel(cs, inst)
			break
	var tris := 0
	for s: int in near.get_surface_count():
		tris += int((near.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0)
	stats["mesh_" + sp] = "%d surfaces (%d far), %d tris%s" % [near.get_surface_count(), far.get_surface_count(), tris, ", collider" if out.has("shape") else ""]
	inst.free()
	meshes[sp] = out
	return out


func _build_mesh(sp: String, groups: Dictionary, order: Array[String], far: bool) -> ArrayMesh:
	var im := ImporterMesh.new()
	var mat_n := 0
	var keys: Array[String] = []
	for key: String in order:
		keys.append(key)
	var g := groups
	if far and g.has("ink") and g.has("plain"):
		var a: Dictionary = g["ink"]
		var b: Dictionary = g["plain"]
		var mv: PackedVector3Array = (a["v"] as PackedVector3Array).duplicate()
		var mn: PackedVector3Array = (a["n"] as PackedVector3Array).duplicate()
		var muv: PackedVector2Array = (a["uv"] as PackedVector2Array).duplicate()
		var mc: PackedColorArray = (a["c"] as PackedColorArray).duplicate()
		var mi: PackedInt32Array = (a["i"] as PackedInt32Array).duplicate()
		var base := mv.size()
		mv.append_array(b["v"])
		mn.append_array(b["n"])
		muv.append_array(b["uv"])
		mc.append_array(b["c"])
		var bi: PackedInt32Array = b["i"]
		for k: int in bi.size():
			mi.append(base + bi[k])
		g = g.duplicate()
		g["plain"] = {"mat": null, "v": mv, "n": mn, "uv": muv, "c": mc, "i": mi}
		keys.erase("ink")
	for key: String in keys:
		var grp: Dictionary = g[key]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = grp["v"]
		arrays[Mesh.ARRAY_NORMAL] = grp["n"]
		arrays[Mesh.ARRAY_TEX_UV] = grp["uv"]
		arrays[Mesh.ARRAY_COLOR] = grp["c"]
		arrays[Mesh.ARRAY_INDEX] = grp["i"]
		var m: Material
		match key:
			"ink":
				m = mat_ink
			"plain":
				m = mat_plain
			"glow":
				m = mat_glow
			_:
				var km: Material = grp["mat"]
				if km:
					var mkey := "%s_%d" % [sp, mat_n]
					if not _saved_mats.has(mkey):
						_saved_mats[mkey] = _save_res(km.duplicate(), MATS + mkey + ".tres")
					m = _saved_mats[mkey]
					mat_n += 1
		if far and m == mat_ink:
			m = mat_plain
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, m, key)
	im.generate_lods(25.0, 60.0, [])
	var mesh := im.get_mesh()
	_save_res(mesh, MESH + sp + ("_far.res" if far else ".res"))
	return mesh


# --------------------------------------------------------------------------------------------- props

func _props(props: Dictionary) -> void:
	var pg := _group(scene_root, "Props")
	# the planet's shared travel beacon (from the Nile landmarks' Traveller's Landing), on the pad
	var b: Dictionary = props["beacon"]
	var at := _v3(b["at"])
	at.y = _height(at.x, at.z)
	var beacon := _instance(pg, b["file"], at, float(b["rot_y"]), "TravelBeacon")
	beacon.set_meta(&"about", "the planet's travel-network beacon (nile_landmarks' travellers_landing beacon parts): E here travels home")
	# the pedestal is 2.6 m wide: a 4.5 m use bubble so E works from anywhere around it (RegionShell merges it)
	var reach := Node3D.new()
	reach.add_to_group(&"travel_beacon", true)
	reach.set_meta(&"travel_radius", 4.5)
	_add(beacon, reach, "UseBubble")
	stats["beacon_at"] = str(at.snapped(Vector3.ONE * 0.01))
	_railing(pg, props["pad"])
	if props.has("stairs"):
		var stg := _group(pg, "Stairs")
		for st: Dictionary in props["stairs"]:
			_stair(stg, st)
	if props.has("arches"):
		var ag := _group(pg, "Arches")
		for a: Dictionary in props["arches"]:
			var p := _v3(a["at"])
			var h := _height(p.x, p.z)
			if not is_nan(h):
				p.y = minf(p.y, h)
			_instance(ag, a["file"], p, float(a["rot_y"]), String(a["name"]).to_pascal_case())
		stats["arches"] = ag.get_child_count()
	if props.has("shards"):
		var sg := _group(pg, "FloatingShards")
		for s: Dictionary in props["shards"]:
			var holder := Node3D.new()
			holder.set_script(load("res://scripts/regions/drift_bob.gd"))
			holder.position = _v3(s["at"])
			holder.rotation_degrees = Vector3(float(s["tilt"]), float(s["yaw"]), 0.0)
			holder.set("bob_m", float(s["bob_m"]))
			holder.set("period_s", float(s["bob_period_s"]))
			_add(sg, holder, String(s["name"]).to_pascal_case())
			_instance(holder, s["file"], Vector3.ZERO, 0.0, "model")
		stats["shards"] = sg.get_child_count()


## A short railing on the pad's rim wherever the ground just outside the pad drops away (a deadly fall):
## stone posts with a cap, two bars and a glowing top rail; box colliders between the posts.
func _railing(parent: Node3D, pad: Dictionary) -> void:
	var c := _v3(pad["centre"])
	var r := float(pad["radius"])
	var steps := 120
	var drop: Array[bool] = []
	for i: int in steps:
		var a := TAU * float(i) / float(steps)
		var d := Vector3(cos(a), 0.0, sin(a))
		var worst := -INF
		for k: float in [2.0, 4.0, 7.0]:
			var p := c + d * (r + k)
			var h := _height(p.x, p.z)
			worst = maxf(worst, (c.y - h) if not is_nan(h) else 99.0)
		drop.append(worst > 3.5)
	# group into runs, starting the scan where there is no drop so a run never wraps twice
	var runs: Array[Vector2i] = []
	var first_open := drop.find(false)
	if first_open < 0:
		runs.append(Vector2i(0, steps))
	else:
		var start := -1
		for k: int in range(first_open, first_open + steps + 1):
			var on := drop[k % steps] and k < first_open + steps
			if on and start < 0:
				start = k
			elif not on and start >= 0:
				runs.append(Vector2i(start, k))
				start = -1
	var look: Dictionary = LOOK[region]
	var st_stone := SurfaceTool.new()
	var st_glow := SurfaceTool.new()
	st_stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	st_glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body := StaticBody3D.new()
	body.name = "RailingCollision"
	body.collision_layer = 1
	var rr := r - 0.45
	var posts := 0
	var covered := 0.0
	for run: Vector2i in runs:
		var a0 := TAU * float(run.x) / float(steps)
		var a1 := TAU * float(run.y) / float(steps)
		var arc := (a1 - a0) * rr
		if arc < 3.0:
			continue
		covered += arc
		var n := maxi(2, int(ceil(arc / 2.4)) + 1)
		var prev := Vector3.ZERO
		for j: int in n:
			var a := lerpf(a0, a1, float(j) / float(n - 1))
			var p := c + Vector3(cos(a), 0.0, sin(a)) * rr
			p.y = c.y
			_box(st_stone, p + Vector3(0, 0.55, 0), Vector3(0.26, 1.1, 0.26), a, look["post"])
			_box(st_stone, p + Vector3(0, 1.16, 0), Vector3(0.36, 0.12, 0.36), a, look["cap"])
			posts += 1
			if j > 0:
				var mid := (prev + p) * 0.5
				var seg := prev.distance_to(p)
				var ang := atan2(p.z - prev.z, p.x - prev.x)
				_box_dir(st_stone, mid + Vector3(0, 0.45, 0), Vector3(seg, 0.07, 0.09), ang, look["rail"])
				_box_dir(st_stone, mid + Vector3(0, 0.78, 0), Vector3(seg, 0.07, 0.09), ang, look["rail"])
				_box_dir(st_glow, mid + Vector3(0, 1.06, 0), Vector3(seg, 0.08, 0.12), ang, look["glow"])
				var cs := CollisionShape3D.new()
				var bs := BoxShape3D.new()
				bs.size = Vector3(seg + 0.2, 1.3, 0.35)
				cs.shape = bs
				cs.transform = Transform3D(Basis(Vector3.UP, -ang), mid + Vector3(0, 0.65, 0))
				body.add_child(cs)
			prev = p
	if posts == 0:
		stats["railing"] = "none (no drop at the pad edge)"
		body.free()
		return
	var g := _group(parent, "PadRailing")
	g.set_meta(&"about", "railing where the ground falls away just outside the pad (regions_assembly, Oct 11)")
	var m1 := MeshInstance3D.new()
	st_stone.generate_normals()
	m1.mesh = st_stone.commit()
	m1.material_override = _vcol_toon(true)
	_add(g, m1, "Rail")
	var m2 := MeshInstance3D.new()
	st_glow.generate_normals()
	m2.mesh = st_glow.commit()
	m2.material_override = _toon(look["glow"], false, look["glow"], 3.0)
	m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(g, m2, "RailGlow")
	_add(g, body)
	for cs: Node in body.get_children():
		cs.owner = scene_root
	stats["railing"] = "%d posts, %.0f m of rail" % [posts, covered]


## A stone stair up a terrace wall (the Skyspine's Landing -> lower court -> village terrace have sheer 6 m and
## 8 m walls): solid stepped blocks, stepped side cheeks, a glow strip on every step's nose, and one smooth
## tilted ramp collider under the step noses (the player walks up slopes, not 25 cm ledges). The top is put
## where the upper level really starts (found from the terrain), the foot on the lower level.
func _stair(parent: Node3D, st: Dictionary) -> void:
	var z := float(st["axis_z"])
	var dir := float(st["dir"])
	var lower := float(st["lower"])
	var upper := float(st["upper"])
	var width := float(st["width"])
	var xs: Array = st["x_search"]
	var x := float(xs[0])
	var edge := NAN
	while (x - float(xs[1])) * dir < 0.0:
		var h := _height(x, z)
		if not is_nan(h) and h >= upper - 0.05:
			edge = x
			break
		x += dir * 0.1
	if is_nan(edge):
		push_warning("BUILD stair %s: no upper edge found" % str(st["name"]))
		return
	var rise := upper - lower
	var run := rise / tan(deg_to_rad(26.0))
	var top_x := edge   # the ramp reaches the upper level exactly where the terrain does
	var foot_x := top_x - dir * run
	var n := maxi(4, int(round(rise / 0.25)))
	var look: Dictionary = LOOK[region]
	var stone := SurfaceTool.new()
	var glow := SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	glow.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tread := run / float(n)
	var worst := 0.0
	for k: int in n:
		var x0 := foot_x + dir * tread * float(k)
		var x1 := x0 + dir * tread
		var top := lower + rise * float(k + 1) / float(n)
		var bottom := lower - 0.6
		var cx := (x0 + x1) * 0.5
		_box_dir(stone, Vector3(cx, (top + bottom) * 0.5, z), Vector3(tread + 0.02, top - bottom, width), 0.0, look["rail"])
		for side: float in [-1.0, 1.0]:
			_box_dir(stone, Vector3(cx, (top + 0.45 + bottom) * 0.5, z + side * (width * 0.5 + 0.2)), Vector3(tread + 0.02, top + 0.45 - bottom, 0.4), 0.0, look["post"])
		_box_dir(glow, Vector3(x0 + dir * 0.05, top - 0.03, z), Vector3(0.1, 0.06, width - 0.3), 0.0, look["glow"])
		# the ground must never stand above the ramp under the step noses (else the walk is blocked)
		for q: float in [0.0, 0.25, 0.5, 0.75]:
			var xq := lerpf(x0, x1, q)
			var hg := _height(xq, z)
			var ramp_y := lower + rise * absf(xq - foot_x) / run
			if not is_nan(hg):
				worst = maxf(worst, hg - ramp_y)
	var g := _group(parent, str(st["name"]))
	g.set_meta(&"about", "stair up a terrace wall from %.1f to %.1f m (regions_assembly, Oct 11)" % [lower, upper])
	var m1 := MeshInstance3D.new()
	stone.generate_normals()
	m1.mesh = stone.commit()
	m1.material_override = _vcol_toon(true)
	_add(g, m1, "Steps")
	var m2 := MeshInstance3D.new()
	glow.generate_normals()
	m2.mesh = glow.commit()
	m2.material_override = _toon(look["glow"], false, look["glow"], 2.5)
	m2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(g, m2, "StepGlow")
	# ramp collider: a slab whose top runs from the foot (lower) to the top edge (upper), plus a short landing
	var body := StaticBody3D.new()
	body.collision_layer = 1
	_add(g, body, "RampCollision")
	var a := Vector3(foot_x, lower, z)
	var b := Vector3(top_x, upper, z)
	var along := (b - a)
	var length := along.length()
	var ang := atan2(rise, run)
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(length + 0.6, 0.5, width)
	cs.shape = bs
	var basis := Basis(Vector3(0, 0, 1), ang * dir)   # rises toward dir along x
	cs.transform = Transform3D(basis, (a + b) * 0.5 - basis.y * 0.25)
	_add(body, cs, "Ramp")
	stats["stair_" + str(st["name"])] = "edge x %.1f, foot x %.1f, %d steps, rise %.1f m over %.1f m, ground above steps by %.2f m at most" % [edge, foot_x, n, rise, run, worst]


var _vcol_mat: ShaderMaterial


func _vcol_toon(ink: bool) -> ShaderMaterial:
	if _vcol_mat == null:
		_vcol_mat = (load(TOON) as ShaderMaterial).duplicate()
		_vcol_mat.set_shader_parameter("albedo", Color(1, 1, 1))
		_vcol_mat.set_shader_parameter("use_vertex_color", true)
		if not ink:
			_vcol_mat.next_pass = null
	return _vcol_mat


## A box at p, turned so its local X runs along the circle's tangent at angle a (radians around Y).
func _box(st: SurfaceTool, p: Vector3, size: Vector3, a: float, col: Color) -> void:
	_box_dir(st, p, size, a + PI * 0.5, col)


## A box at p whose local X runs along direction angle ang (radians, atan2(z, x)).
func _box_dir(st: SurfaceTool, p: Vector3, size: Vector3, ang: float, col: Color) -> void:
	var bx := Vector3(cos(ang), 0.0, sin(ang)) * size.x * 0.5
	var by := Vector3(0.0, size.y * 0.5, 0.0)
	var bz := Vector3(-sin(ang), 0.0, cos(ang)) * size.z * 0.5
	var cl := col.srgb_to_linear()
	var corners: Array[Vector3] = []
	for i: int in 8:
		var sx := -1.0 if (i & 1) == 0 else 1.0
		var sy := -1.0 if (i & 2) == 0 else 1.0
		var sz := -1.0 if (i & 4) == 0 else 1.0
		corners.append(p + bx * sx + by * sy + bz * sz)
	var faces := [[0, 1, 3, 2], [4, 6, 7, 5], [0, 4, 5, 1], [2, 3, 7, 6], [0, 2, 6, 4], [1, 5, 7, 3]]
	for f: Array in faces:
		var q0: Vector3 = corners[int(f[0])]
		var q1: Vector3 = corners[int(f[1])]
		var q2: Vector3 = corners[int(f[2])]
		var q3: Vector3 = corners[int(f[3])]
		# Godot's front faces wind clockwise seen from outside: flip quads whose right-hand normal points out
		var nrm := (q1 - q0).cross(q2 - q0)
		if nrm.dot((q0 + q2) * 0.5 - p) > 0.0:
			var t := q1
			q1 = q3
			q3 = t
		for q: Vector3 in [q0, q1, q2, q0, q2, q3]:
			st.set_color(cl)
			st.add_vertex(q)


# --------------------------------------------------------------------------------------------- life

## Picks the flattest usable home among the candidates (nearest first): ground on all 8 sides within `radius`
## and a height range under 35 % of the radius.
func _home(cands: Array, radius: float) -> Vector3:
	var best := Vector3(NAN, NAN, NAN)
	var best_score := INF
	for cv: Variant in cands:
		var cc: Array = cv
		var x := float(cc[0])
		var z := float(cc[1])
		var h0 := _height(x, z)
		if is_nan(h0):
			continue
		var rr := minf(radius, 12.0)
		var lo := h0
		var hi := h0
		var ok := true
		for k: int in 8:
			var a := TAU * float(k) / 8.0
			var h := _height(x + cos(a) * rr, z + sin(a) * rr)
			if is_nan(h):
				ok = false
				break
			lo = minf(lo, h)
			hi = maxf(hi, h)
		if not ok:
			continue
		var score := (hi - lo) / rr
		if score < 0.35:
			return Vector3(x, h0, z)
		if score < best_score:
			best_score = score
			best = Vector3(x, h0, z)
	return best


func _life(life: Dictionary) -> void:
	var g := _group(scene_root, "Life")
	var rng := RandomNumberGenerator.new()
	rng.seed = 311 if region == "skyspine" else 411
	var beasts := _group(g, "Beasts")
	var n := 0
	var homes: Array[String] = []
	for b: Dictionary in life["beasts"]:
		var home := _home(b["candidates"], float(b["radius"]))
		if is_nan(home.x):
			push_warning("BUILD no home for " + str(b["file"]))
			continue
		homes.append("%s @ %s" % [String(b["file"]).get_file().get_basename(), str(home.snapped(Vector3.ONE * 0.1))])
		for i: int in int(b["count"]):
			var a := rng.randf() * TAU
			var rr := rng.randf_range(0.0, float(b["radius"]) * 0.5)
			var p := home + Vector3(cos(a) * rr, 0.0, sin(a) * rr)
			var h := _height(p.x, p.z)
			p.y = h if not is_nan(h) else home.y
			var w := _wanderer(p, float(b["radius"]), float(b["walk"]), float(b["run"]), float(b["flee"]))
			w.set("home_is_spawn", false)
			w.set("home_position", Vector3(home.x, p.y, home.z))
			w.rotation_degrees.y = rng.randf() * 360.0
			_add(beasts, w, String(b["file"]).get_file().get_basename())
			_instance(w, b["file"], Vector3.ZERO, 0.0, "model")
			_view_range(w, 180.0, true, b["file"])
			n += 1
	stats["beasts"] = n
	stats["beast_homes"] = homes
	var herds := _group(g, "Herds")
	for h: Dictionary in life["herds"]:
		var home := _home(h["candidates"], float(h["radius"]))
		if is_nan(home.x):
			continue
		var hm := Node3D.new()
		hm.set_script(load("res://life/herd_manager.gd"))
		hm.position = home
		hm.set("count", int(h["count"]))
		hm.set("critter_scene", _wrapped(h["file"], PackedStringArray([h["anim"], "walk"]), PackedStringArray(["idle"])))
		hm.set("area_radius", float(h["radius"]))
		var sp: Array = h["speed"]
		hm.set("speed", Vector2(float(sp[0]), float(sp[1])))
		hm.set("rest_at_night", true)
		hm.set("ground_ray_up", 3.0)
		_add(herds, hm, String(h["file"]).get_file().get_basename())
	stats["herds"] = herds.get_child_count()
	var flyers := _group(g, "Flyers")
	for f: Dictionary in life["flyers"]:
		var centre := _v3(f["centre"])
		var size := _v3(f["size"])
		for i: int in int(f["count"]):
			var fly := Node3D.new()
			fly.set_script(load("res://life/flyer.gd"))
			fly.set("style", 1)
			fly.set("volume_center", centre)
			fly.set("volume_size", size)
			fly.set("speed", float(f["speed"]))
			fly.set("sway_amount", 0.12)
			fly.set("rng_seed", 500 + i + int(centre.x))
			fly.position = centre + Vector3(rng.randf_range(-0.4, 0.4) * size.x, rng.randf_range(-0.4, 0.4) * size.y, rng.randf_range(-0.4, 0.4) * size.z)
			_add(flyers, fly, String(f["file"]).get_file().get_basename())
			_instance(fly, f["file"], Vector3.ZERO, 0.0, "model")
			var ca := Node.new()
			ca.set_script(load("res://scripts/creature_anim.gd"))
			ca.set("moving_clips", PackedStringArray(["swim"]))
			ca.set("still_clips", PackedStringArray(["idle"]))
			ca.set("alternate", true)
			_add(fly, ca, "CreatureAnim")
			var big := String(f["file"]).contains("skyray")
			_view_range(fly, 700.0 if big else 260.0, big, f["file"])
	stats["flyers"] = flyers.get_child_count()


func _wanderer(pos: Vector3, radius: float, walk: float, run: float, flee: float) -> Node3D:
	var w := Node3D.new()
	w.set_script(load("res://life/wanderer.gd"))
	w.position = pos
	w.set("kind", "creature")
	w.set("home_radius", radius)
	w.set("walk_speed", walk)
	w.set("run_speed", run)
	w.set("flee_radius", flee)
	w.set("use_navigation", false)
	w.set("step_height", 0.9)
	w.set("probe_height", 1.0)
	return w


func _view_range(parent: Node, range_end: float, shadows: bool, file: String) -> void:
	var v := Node.new()
	v.set_script(load("res://scripts/view_range.gd"))
	v.set("range_end", range_end)
	v.set("cast_shadows", shadows)
	v.set("mesh_swaps", _merged_creature(file))
	_add(parent, v, "ViewRange")


func _wrapped(file: String, moving: PackedStringArray, still: PackedStringArray, range_end: float = 60.0) -> PackedScene:
	if _wrapped_cache.has(file):
		return _wrapped_cache[file]
	var nm := file.get_file().get_basename()
	var path := WRAPPED + nm + ".tscn"
	var w := Node3D.new()
	w.name = nm
	var inst := (load(file) as PackedScene).instantiate()
	w.add_child(inst)
	inst.owner = w
	var ca := Node.new()
	ca.set_script(load("res://scripts/creature_anim.gd"))
	ca.set("moving_clips", moving)
	ca.set("still_clips", still)
	w.add_child(ca)
	ca.owner = w
	ca.name = "CreatureAnim"
	var vr := Node.new()
	vr.set_script(load("res://scripts/view_range.gd"))
	vr.set("range_end", range_end)
	vr.set("cast_shadows", false)
	vr.set("mesh_swaps", _merged_creature(file))
	w.add_child(vr)
	vr.owner = w
	vr.name = "ViewRange"
	var ps := PackedScene.new()
	ps.pack(w)
	ResourceSaver.save(ps, path)
	w.free()
	var out: PackedScene = load(path)
	_wrapped_cache[file] = out
	return out


## A creature's skinned meshes with their flat colours merged into ink / plain / glow surfaces (bones kept), as
## the hub builder does. Hub creatures reuse the hub builder's merged files.
func _merged_creature(file: String) -> Dictionary:
	if _creature_cache.has(file):
		return _creature_cache[file]
	var out: Dictionary = {}
	var inst := (load(file) as PackedScene).instantiate()
	var list: Array[MeshInstance3D] = []
	_meshes_under(inst, list)
	for mi: MeshInstance3D in list:
		var hub_path := "res://assets/creatures/merged/%s_%s.res" % [file.get_file().get_basename(), String(mi.name)]
		if ResourceLoader.exists(hub_path):
			out[String(mi.name)] = load(hub_path)
			continue
		if mi.mesh == null or mi.mesh.get_surface_count() < 3 or not (mi.mesh is ArrayMesh):
			continue
		if (mi.mesh as ArrayMesh).get_blend_shape_count() > 0:
			continue
		var groups: Dictionary = {}
		var order: Array[String] = []
		var flags := 0
		var ok := true
		for s: int in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			var sm := mat as ShaderMaterial
			if sm == null or sm.shader == null or sm.shader.resource_path.get_file() != "toon.gdshader" or sm.get_shader_parameter("albedo_texture") is Texture2D:
				ok = false
				break
			flags |= (mi.mesh.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
			var em: Variant = sm.get_shader_parameter("emission")
			var al: Variant = sm.get_shader_parameter("albedo")
			var albedo: Color = al if al is Color else Color(0.8, 0.8, 0.8)
			var key := "plain"
			var vcol := albedo.srgb_to_linear()
			if em is Color and ((em as Color).r + (em as Color).g + (em as Color).b) > 0.01:
				key = "glow"
				var en: Variant = sm.get_shader_parameter("emission_energy")
				var ec := (em as Color).srgb_to_linear()
				vcol = Color(ec.r, ec.g, ec.b, clampf((float(en) if en != null else 1.0) / 8.0, 0.0, 1.0))
			elif sm.next_pass != null:
				key = "ink"
			if not groups.has(key):
				groups[key] = []
				order.append(key)
			(groups[key] as Array).append([s, vcol])
		if not ok:
			continue
		var am := ArrayMesh.new()
		for key: String in order:
			var arrays := []
			arrays.resize(Mesh.ARRAY_MAX)
			var v := PackedVector3Array()
			var nrm := PackedVector3Array()
			var col := PackedColorArray()
			var bones := PackedInt32Array()
			var weights := PackedFloat32Array()
			var idx := PackedInt32Array()
			var has_bones := false
			for entry: Array in groups[key]:
				var src := mi.mesh.surface_get_arrays(int(entry[0]))
				var sv: PackedVector3Array = src[Mesh.ARRAY_VERTEX]
				var sn: PackedVector3Array = src[Mesh.ARRAY_NORMAL]
				var base := v.size()
				v.append_array(sv)
				nrm.append_array(sn)
				var c: Color = entry[1]
				for _k: int in sv.size():
					col.append(c)
				if src[Mesh.ARRAY_BONES] != null:
					has_bones = true
					var bv: Variant = src[Mesh.ARRAY_BONES]
					if bv is PackedInt32Array:
						bones.append_array(bv)
					else:
						for fv: float in (bv as PackedFloat32Array):
							bones.append(int(fv))
					weights.append_array(src[Mesh.ARRAY_WEIGHTS])
				var si: PackedInt32Array = src[Mesh.ARRAY_INDEX] if src[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				if si.is_empty():
					for k: int in sv.size():
						idx.append(base + k)
				else:
					for k: int in si.size():
						idx.append(base + si[k])
			arrays[Mesh.ARRAY_VERTEX] = v
			arrays[Mesh.ARRAY_NORMAL] = nrm
			arrays[Mesh.ARRAY_COLOR] = col
			if has_bones:
				arrays[Mesh.ARRAY_BONES] = bones
				arrays[Mesh.ARRAY_WEIGHTS] = weights
			arrays[Mesh.ARRAY_INDEX] = idx
			am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
			am.surface_set_material(am.get_surface_count() - 1, mat_ink if key == "ink" else (mat_plain if key == "plain" else mat_glow))
		var path := MERGED + "%s_%s.res" % [file.get_file().get_basename(), String(mi.name)]
		_save_res(am, path)
		out[String(mi.name)] = am
		stats["creature_merge_" + file.get_file().get_basename()] = "%d -> %d surfaces" % [mi.mesh.get_surface_count(), am.get_surface_count()]
	inst.free()
	_creature_cache[file] = out
	return out


# --------------------------------------------------------------------------------------------- save

func _save(path: String) -> void:
	var ps := PackedScene.new()
	var err := ps.pack(scene_root)
	if err != OK:
		push_error("BUILD pack failed %d" % err)
		return
	err = ResourceSaver.save(ps, path)
	if err != OK:
		push_error("BUILD save failed %d" % err)
		return
	stats["scene_nodes"] = _count(scene_root)
	print("BUILD saved %s (%d nodes)" % [path, int(stats["scene_nodes"])])
	scene_root.free()


func _count(n: Node) -> int:
	var c := 1
	for k: Node in n.get_children():
		c += _count(k)
	return c
