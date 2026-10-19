extends SceneTree
## Sefarrun builder (nile assembly, Oct 11, 2026). Re-runnable, like tools/build_hub.gd for the hub.
## Writes the region 2 scene res://scenes/regions/nile_main.tscn on the region shell (scenes/regions/region_shell.tscn,
## kept as its base: arrival, beacons, HUD and settings come from there) from the parts' data in res://data/nile/
## (copied from the helpers' folders by tools/nile_copy_parts.sh; the landmark plan v3 by tools/nile_landmarks_v3.py):
##   city_placements.json    3,182 city pieces    -> World/City (repeated pieces as chunked MultiMeshes, near + far)
##   landmarks.json          the Nine Prism Tombs  -> World/Landmarks (great tomb 1.3x, big tombs 1.25x)
##   flora_src/*.json        52,001 plants         -> World/Flora (chunked MultiMeshes, like the hub's plants)
##   spawns.json             creatures             -> World/Life/Creatures
##   routines.json           townsfolk             -> World/Life/Townsfolk (+ sayings_nile.json at run time)
## Everything it writes is overwritten on the next run:
##   data/nile/kit/<piece>.json, data/nile/flora/<species>.json   rows per chunk (what the game reads)
##   assets/nile/generated/*                                        merged meshes, far city chunks, collision shapes
##   assets/nile/materials/*.tres                                   the merged-piece materials
## Run headless:  godot --headless --path <project> --script res://tools/build_nile.gd
## Coordinates: Godot world, Y up, origin = the main plaza; x east, z south.

const OUT_SCENE := "res://scenes/regions/nile_main.tscn"
const OUT_WORLD := "res://scenes/regions/sefarrun_world.scn"
const SHELL := "res://scenes/regions/region_shell.tscn"
const REGION := "res://world_data_nile/region_nile.tscn"
const ENV := "res://world_data_nile/nile_environment.tres"
const BACKDROP := "res://world_backdrop/backdrop_nile.tscn"
const MAIN_SCRIPT := "res://scripts/nile/nile_main.gd"
const DATA := "res://data/nile/"
const GEN := "res://assets/nile/generated/"
const MAT := "res://assets/nile/materials/"
const KIT_DATA := "res://data/nile/kit/"
const FLORA_DATA := "res://data/nile/flora/"
const CITY := "res://assets/nile/city/"
const LANDMARKS := "res://assets/nile/landmarks/"
const FLORA := "res://assets/nile/flora/"
const CREATURES := "res://assets/nile/creatures/"
const PEOPLE := "res://assets/nile/people/"
const OUTDOOR_BIT := 1 << 4

## City kit: one grid for every repeated city piece, so a chunk's near pieces and its merged far chunk swap at the
## same distance. Near pieces have their ink line within INK_END (the line has faded by 70 m), then the plain near
## mesh to FAR_FROM; beyond that the chunk's far mesh takes over (houses' _far versions, walls, lamps and planter
## trees merged into one surface per chunk). Distances are from the camera to the chunk's centre.
const CITY_CHUNK := 96.0
const INK_END := 100.0
const FAR_FROM := 200.0
const FAR_END := 4000.0
## City pieces drawn near only (no far version): end distance.
const NEAR_ONLY := {"garden_wall_4m": 170.0, "well_domed": 200.0, "bollard": 120.0, "stall_": 140.0}
## Pieces whose near mesh also goes into the far chunks (houses use their own _far files).
const FAR_FROM_NEAR := ["wall_", "lamp_crystal_", "planter_tree_"]
## Placed one by one (heroes, bazaar structures, piers, boats): end distance (0 = always).
const SINGLE := {"palace_citadel": 0.0, "temple_great_dome": 0.0, "plaza_crystal_fountain": 0.0, "lighthouse_mole": 0.0,
	"gate_pylon": 0.0, "bazaar_": 600.0, "pier_14m": 500.0, "boat_": 1200.0}

## Plants: chunk size and draw distances per draw class (metres to the chunk centre).
## The chunk grows (doubling, up to `cap`) until a typical chunk holds 8 plants or more: the desert is sparse, and a
## node per lone tuft would cost more than the tuft. Draw distance = the species' view distance + half a chunk.
const FLORA_CLASS := {
	"tree": {"chunk": 128.0, "cap": 128.0},
	"under": {"chunk": 64.0, "cap": 256.0},
	"small": {"chunk": 64.0, "cap": 256.0},
	"grass": {"chunk": 48.0, "cap": 384.0},
	"rock": {"chunk": 96.0, "cap": 384.0},
	"bigrock": {"chunk": 256.0, "cap": 512.0},
	"crop": {"chunk": 128.0, "cap": 128.0},
}
const PALM_INK_END := 150.0
const PALM_NEAR_END := 300.0
const PALM_FAR_END := 1600.0
const LANTERN_PALM_END := 700.0
const CROP_NEAR_END := 140.0
const CROP_FAR_END := 2000.0

var scene_root: Node3D
var world: Node3D
var terrain_probe: Node3D
var phys: Node3D
var stats: Dictionary = {}
var mat_ink: ShaderMaterial
var mat_ink_centre: ShaderMaterial
var mat_plain: ShaderMaterial
var t_start: int = 0
var _merged: Dictionary = {}         # path -> {"ink": ArrayMesh, "plain": ArrayMesh, "arrays": Dictionary, "shape": Shape3D}
var _saved_mats: Dictionary = {}
var _creature_cache: Dictionary = {}
var _probe_bodies: Array[RID] = []
var palms: Array = []                # [Vector3, scale, kind] for the bats


func _initialize() -> void:
	_main.call_deferred()


func _main() -> void:
	t_start = Time.get_ticks_msec()
	for d: String in [GEN, GEN + "kit/", GEN + "far/", GEN + "flora/", GEN + "collision/", GEN + "creatures/", GEN + "people/",
			MAT, KIT_DATA, FLORA_DATA, "res://scenes/regions/"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	print("BUILD nile start")
	_materials()
	_make_probe()
	for _i in 4:
		await physics_frame
	# the region's world goes into its own scene (scenes/regions/sefarrun_world.scn); nile_main.tscn inherits the
	# region shell and instances it next to the terrain (written as text by _write_main)
	scene_root = Node3D.new()
	scene_root.name = "Sefarrun"
	scene_root.set_meta(&"about", "Region 2's world (nile assembly, Oct 11, 2026; made by tools/build_nile.gd): city, Nine Prism Tombs, plants, creatures, townsfolk, night lights and the far horizon. Instanced by scenes/regions/nile_main.tscn under World, next to the terrain.")
	world = scene_root
	_instance(world, BACKDROP, Vector3.ZERO, 0.0, 1.0, "Backdrop")
	var city_rows: Array = _city()
	await physics_frame
	_landmarks()
	_flora()
	await physics_frame
	_life(city_rows)
	_night_lights()
	_save()
	_write_main()
	phys.queue_free()
	print("BUILD stats ", JSON.stringify(stats))
	print("BUILD done in %.1f s" % (float(Time.get_ticks_msec() - t_start) / 1000.0))
	quit(0)


# --------------------------------------------------------------------------------------------- helpers

func _json(path: String) -> Variant:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if v == null:
		push_error("BUILD cannot read " + path)
	return v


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


func _instance(parent: Node, path: String, pos: Vector3, rot_y: float, scl: float = 1.0, name_hint: String = "") -> Node3D:
	var ps: PackedScene = load(path)
	var inst := ps.instantiate() as Node3D
	inst.position = pos
	inst.rotation_degrees = Vector3(0.0, rot_y, 0.0)
	if absf(scl - 1.0) > 0.0001:
		inst.scale = Vector3.ONE * scl
	_add(parent, inst, name_hint if name_hint != "" else path.get_file().get_basename())
	return inst


func _lod(parent: Node, begin: float, end: float, shadows: bool) -> void:
	var l := Node.new()
	l.set_script(load("res://scripts/nile/lod_range.gd"))
	l.set("begin", begin)
	l.set("end", end)
	l.set("cast_shadows", shadows)
	_add(parent, l, "LodRange")


func _save_res(res: Resource, path: String) -> Resource:
	var flags := ResourceSaver.FLAG_COMPRESS if path.ends_with(".res") else 0
	var err := ResourceSaver.save(res, path, flags)
	if err != OK:
		push_error("BUILD cannot save %s (%d)" % [path, err])
	res.take_over_path(path)
	return res


func _height(x: float, z: float) -> float:
	var data: Object = terrain_probe.call("get_data")
	return float(data.call("get_height", Vector3(x, 0.0, z)))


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


func _xf(pos: Vector3, rot_y_deg: float, scl: float) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, deg_to_rad(rot_y_deg)).scaled(Vector3.ONE * scl), pos)


# --------------------------------------------------------------------------------------------- materials

func _materials() -> void:
	var sh: Shader = load(MAT + "nile_vcol.gdshader")
	mat_plain = ShaderMaterial.new()
	mat_plain.shader = sh
	_save_res(mat_plain, MAT + "nile_plain.tres")
	var outline: ShaderMaterial = (load("res://look/anima_toon/toon_outline_default.tres") as ShaderMaterial).duplicate()
	outline.set_shader_parameter("outline_px", 3.0)
	_save_res(outline, MAT + "nile_outline.tres")
	mat_ink = mat_plain.duplicate()
	mat_ink.next_pass = outline
	_save_res(mat_ink, MAT + "nile_ink.tres")
	var outline_c: ShaderMaterial = outline.duplicate()
	outline_c.set_shader_parameter("normal_source", 2)
	_save_res(outline_c, MAT + "nile_outline_centre.tres")
	mat_ink_centre = mat_plain.duplicate()
	mat_ink_centre.next_pass = outline_c
	_save_res(mat_ink_centre, MAT + "nile_ink_centre.tres")


# --------------------------------------------------------------------------------------------- probe world
## Terrain3D data for heights, plus (later) the city walls' collision for snapping cats onto them.
func _make_probe() -> void:
	phys = Node3D.new()
	phys.name = "ProbeWorld"
	get_root().add_child(phys)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 60, 0)
	phys.add_child(cam)
	cam.make_current()
	terrain_probe = ClassDB.instantiate("Terrain3D") as Node3D
	terrain_probe.set("collision_mode", 0)
	phys.add_child(terrain_probe)
	terrain_probe.call("set_camera", cam)
	terrain_probe.set("data_directory", "res://world_data_nile/region_data")
	print("BUILD terrain probe: regions=", (terrain_probe.call("get_data") as Object).call("get_region_count"),
		" h(plaza)=", _height(0, 0), " h(pad)=", _height(-575, -48), " h(plateau)=", _height(-1150, -170))


func _probe_shape(shape: Shape3D, xf: Transform3D) -> void:
	var b := PhysicsServer3D.body_create()
	PhysicsServer3D.body_set_mode(b, PhysicsServer3D.BODY_MODE_STATIC)
	PhysicsServer3D.body_set_space(b, phys.get_world_3d().space)
	PhysicsServer3D.body_set_state(b, PhysicsServer3D.BODY_STATE_TRANSFORM, xf)
	PhysicsServer3D.body_set_collision_layer(b, 1)
	PhysicsServer3D.body_add_shape(b, shape.get_rid())
	_probe_bodies.append(b)


func _ray_down(x: float, z: float, from_y: float, to_y: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, to_y, z), 1)
	var hit := phys.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return NAN
	var p: Vector3 = hit["position"]
	return p.y


# --------------------------------------------------------------------------------------------- sky

## scenes/regions/nile_main.tscn: the region shell (inherited) + the region's terrain and water + this world, with
## the region's own haze, sun direction and sun settings (shadows to 180 m: the city's near pieces cast them).
func _write_main() -> void:
	var t := """[gd_scene load_steps=6 format=3]

[ext_resource type="PackedScene" path="%s" id="1_shell"]
[ext_resource type="Script" path="%s" id="2_main"]
[ext_resource type="Environment" path="%s" id="3_env"]
[ext_resource type="PackedScene" path="%s" id="4_region"]
[ext_resource type="PackedScene" path="%s" id="5_world"]

[node name="NileMain" instance=ExtResource("1_shell")]
script = ExtResource("2_main")
region_id = "nile"
sun_yaw_offset_deg = -125.0
metadata/region_id = "nile"
metadata/about = "Region 2, Sefarrun on the Lumen River (nile assembly, Oct 11, 2026): the region shell + terrain and water (world_data_nile/region_nile.tscn) + the assembled world (scenes/regions/sefarrun_world.scn, made by tools/build_nile.gd). Written by tools/build_nile.gd."

[node name="WorldEnvironment" parent="Sky"]
environment = ExtResource("3_env")

[node name="Sun" parent="Sky/SunPivot"]
light_color = Color(1, 0.96, 0.9, 1)
directional_shadow_split_1 = 0.07
directional_shadow_split_2 = 0.2
directional_shadow_split_3 = 0.45
directional_shadow_max_distance = 180.0

[node name="DayNight" parent="Sky"]
day_sun_color = Color(1, 0.96, 0.9, 1)
day_sun_pitch = -38.0

[node name="NileRegion" parent="World" instance=ExtResource("4_region")]

[node name="Sefarrun" parent="World" instance=ExtResource("5_world")]
""" % [SHELL, MAIN_SCRIPT, ENV, REGION, OUT_WORLD]
	var f := FileAccess.open(OUT_SCENE, FileAccess.WRITE)
	f.store_string(t)
	f.close()
	print("BUILD wrote %s (inherits the region shell)" % OUT_SCENE)


# --------------------------------------------------------------------------------------------- merged meshes
## A model's flat-coloured parts merged into one inked surface (and one plain surface for parts without ink):
## colour in the vertices (linear), glows folded in (vertex alpha below 1 = glow strength). Cut-out leaf cards keep
## their own material. Plus all its collision shapes merged into one (world-space faces of the model).
func _merged_model(path: String, centre_outline: bool = false, lods: bool = false) -> Dictionary:
	if _merged.has(path):
		return _merged[path]
	if not ResourceLoader.exists(path):
		push_error("BUILD missing model " + path)
		_merged[path] = {}
		return {}
	var inst := (load(path) as PackedScene).instantiate()
	var meshes: Array[MeshInstance3D] = []
	_meshes_under(inst, meshes)
	var groups: Dictionary = {}
	var order: Array[String] = []
	var glow_parts: Array = []      # [arrays, xf, vcol] folded in later
	for mi: MeshInstance3D in meshes:
		if mi.mesh == null:
			continue
		var xf := _rel(mi, inst)
		for s: int in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			var arr := mi.mesh.surface_get_arrays(s)
			var info := _mat_info(mat)
			var key: String = info["key"]
			if key == "glow":
				glow_parts.append([arr, xf, info["vcol"], false])
				continue
			if not groups.has(key):
				groups[key] = _new_group(info.get("mat"))
				order.append(key)
			_append(groups[key], arr, xf, info["vcol"], bool(info["use_vc"]))
	# glows go into the inked surface (or the plain one when the model has no ink)
	var gkey := "ink" if groups.has("ink") else "plain"
	if not glow_parts.is_empty():
		if not groups.has(gkey):
			groups[gkey] = _new_group(null)
			order.append(gkey)
		for gp: Array in glow_parts:
			_append(groups[gkey], gp[0], gp[1], gp[2], false)
	var out := {"groups": groups, "order": order}
	out["ink"] = _build_mesh(path, groups, order, false, centre_outline, lods)
	out["plain"] = _build_mesh(path, groups, order, true, false, lods)
	# collision: every shape of the model, merged (faces in model space)
	var faces := PackedVector3Array()
	var convex: Shape3D = null
	var convex_xf := Transform3D.IDENTITY
	for c: Node in inst.find_children("*", "CollisionShape3D", true, false):
		var cs := c as CollisionShape3D
		if cs.shape == null:
			continue
		var cxf := _rel(cs, inst)
		if cs.shape is ConcavePolygonShape3D:
			for v: Vector3 in (cs.shape as ConcavePolygonShape3D).get_faces():
				faces.append(cxf * v)
		elif convex == null:
			convex = cs.shape
			convex_xf = cxf
	var stem := path.get_file().get_basename()
	if not faces.is_empty():
		var sh := ConcavePolygonShape3D.new()
		sh.set_faces(faces)
		out["shape"] = _save_res(sh, GEN + "collision/%s.res" % stem)
		out["shape_xform"] = Transform3D.IDENTITY
	elif convex:
		out["shape"] = _save_res(convex.duplicate(), GEN + "collision/%s.res" % stem)
		out["shape_xform"] = convex_xf
	inst.free()
	_merged[path] = out
	return out


func _mat_info(mat: Material) -> Dictionary:
	if mat is ShaderMaterial and (mat as ShaderMaterial).shader != null and (mat as ShaderMaterial).shader.resource_path.get_file() == "toon.gdshader":
		var sm := mat as ShaderMaterial
		if sm.get_shader_parameter("albedo_texture") is Texture2D:
			return {"key": "mat:%d" % sm.get_instance_id(), "mat": sm, "vcol": Color(1, 1, 1, 1), "use_vc": true}
		var em: Variant = sm.get_shader_parameter("emission")
		var al: Variant = sm.get_shader_parameter("albedo")
		var albedo := (al as Color) if al is Color else Color(0.8, 0.8, 0.8)
		var uvc: Variant = sm.get_shader_parameter("use_vertex_color")
		if em is Color and ((em as Color).r + (em as Color).g + (em as Color).b) > 0.01:
			var en: Variant = sm.get_shader_parameter("emission_energy")
			var energy := float(en) if en != null else 1.0
			var ec := (em as Color).srgb_to_linear()
			return {"key": "glow", "vcol": Color(ec.r, ec.g, ec.b, clampf(1.0 - energy / 8.0, 0.0, 0.995)), "use_vc": false}
		var lin := albedo.srgb_to_linear()
		lin.a = 1.0
		return {"key": "ink" if sm.next_pass != null else "plain", "vcol": lin, "use_vc": uvc == true}
	return {"key": "mat:%d" % (mat.get_instance_id() if mat else 0), "mat": mat, "vcol": Color(1, 1, 1, 1), "use_vc": true}


func _new_group(m: Variant) -> Dictionary:
	return {"mat": m, "v": PackedVector3Array(), "n": PackedVector3Array(), "uv": PackedVector2Array(), "c": PackedColorArray(),
		"i": PackedInt32Array()}


func _append(grp: Dictionary, arr: Array, xf: Transform3D, vcol: Color, use_vc: bool) -> void:
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
	var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
	var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
	var nxf := xf.basis.inverse().transposed()
	var gv: PackedVector3Array = grp["v"]
	var gn: PackedVector3Array = grp["n"]
	var guv: PackedVector2Array = grp["uv"]
	var gc: PackedColorArray = grp["c"]
	var gi: PackedInt32Array = grp["i"]
	var base := gv.size()
	var keep_tex := grp["mat"] != null
	for k: int in verts.size():
		gv.append(xf * verts[k])
		gn.append((nxf * (norms[k] if k < norms.size() else Vector3.UP)).normalized())
		guv.append(uvs[k] if k < uvs.size() else Vector2.ZERO)
		if keep_tex:
			gc.append(cols[k] if k < cols.size() else Color(1, 1, 1, 1))
		elif use_vc and k < cols.size():
			var c := cols[k]
			gc.append(Color(vcol.r * c.r, vcol.g * c.g, vcol.b * c.b, vcol.a))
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


## plain_only: inked and plain parts become one plain surface (far and mid versions). No automatic LODs: they strip
## small coloured parts (the city helper's warning); plants get theirs in _flora_mesh.
func _build_mesh(path: String, groups: Dictionary, order: Array[String], plain_only: bool, centre_outline: bool, lods: bool = false) -> ArrayMesh:
	var im := ImporterMesh.new()
	var keys: Array[String] = []
	for k: String in order:
		keys.append(k)
	var gs := groups
	if plain_only and gs.has("ink"):
		gs = groups.duplicate()
		var merged := _concat(gs["ink"], gs.get("plain", {}))
		gs["plain"] = merged
		keys.erase("ink")
		if not keys.has("plain"):
			keys.insert(0, "plain")
	var stem := path.get_file().get_basename()
	var n := 0
	for key: String in keys:
		var grp: Dictionary = gs[key]
		if (grp["i"] as PackedInt32Array).is_empty():
			continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = grp["v"]
		arrays[Mesh.ARRAY_NORMAL] = grp["n"]
		arrays[Mesh.ARRAY_TEX_UV] = grp["uv"]
		arrays[Mesh.ARRAY_COLOR] = grp["c"]
		arrays[Mesh.ARRAY_INDEX] = grp["i"]
		var m: Material
		if key == "ink":
			m = mat_ink_centre if centre_outline else mat_ink
		elif key == "plain":
			m = mat_plain
		else:
			var mkey := "%s_%d" % [stem, n]
			if not _saved_mats.has(mkey):
				var src: Material = grp["mat"]
				var dup: Material = src.duplicate() if src else mat_plain
				if plain_only and dup is ShaderMaterial and (dup as ShaderMaterial).next_pass:
					(dup as ShaderMaterial).next_pass = null
				_saved_mats[mkey] = _save_res(dup, MAT + "leaf_%s.tres" % mkey) if src else mat_plain
			m = _saved_mats[mkey]
			n += 1
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, m, key)
	if lods:
		im.generate_lods(25.0, 60.0, [])
	var mesh := im.get_mesh()
	_save_res(mesh, GEN + "kit/%s%s.res" % [stem, "_plain" if plain_only else ""])
	return mesh


func _concat(a: Dictionary, b: Dictionary) -> Dictionary:
	# (packed arrays are values in GDScript: take them out, grow them, put them back)
	var ov := PackedVector3Array()
	var on := PackedVector3Array()
	var ouv := PackedVector2Array()
	var oc := PackedColorArray()
	var oi := PackedInt32Array()
	for g: Dictionary in [a, b]:
		if g.is_empty():
			continue
		var base := ov.size()
		ov.append_array(g["v"])
		on.append_array(g["n"])
		ouv.append_array(g["uv"])
		oc.append_array(g["c"])
		for i: int in (g["i"] as PackedInt32Array):
			oi.append(base + i)
	return {"mat": null, "v": ov, "n": on, "uv": ouv, "c": oc, "i": oi}


# --------------------------------------------------------------------------------------------- kit chunks
## Groups placements of one piece into the chunk grid; writes data/nile/kit/<piece>.json; returns the chunk keys.
func _kit_rows(stem: String, items: Array, size: float) -> Dictionary:
	var chunks: Dictionary = {}
	for it: Array in items:
		var p: Vector3 = it[0]
		var ci := int(floor(p.x / size + 0.5))
		var cj := int(floor(p.z / size + 0.5))
		var key := "%d,%d" % [ci, cj]
		if not chunks.has(key):
			chunks[key] = []
		(chunks[key] as Array).append([snappedf(p.x - float(ci) * size, 0.01), snappedf(p.y, 0.01), snappedf(p.z - float(cj) * size, 0.01),
			snappedf(float(it[1]), 0.01), snappedf(float(it[2]), 0.001)])
	var f := FileAccess.open(KIT_DATA + stem + ".json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"piece": stem, "chunk": size, "note": "chunk key = i,j; centre = (i, j) * chunk; rows = [x, y, z, turn_deg, scale] relative to (centre.x, 0, centre.z)", "chunks": chunks}))
	f.close()
	return chunks


func _chunk_aabb(size: float, y0: float, y1: float) -> AABB:
	return AABB(Vector3(-size * 0.5, y0, -size * 0.5), Vector3(size, maxf(y1 - y0, 1.0), size))


func _kit_chunk(parent: Node3D, nm: String, mesh: Mesh, data_path: String, key: String, size: float, aabb: AABB,
		begin: float, end: float, shadows: bool, model: Dictionary) -> KitChunk:
	var parts := key.split(",")
	var kc := KitChunk.new()
	kc.position = Vector3(float(parts[0]) * size, 0.0, float(parts[1]) * size)
	kc.data_file = data_path
	kc.chunk_key = key
	kc.plant_mesh = mesh
	kc.custom_aabb = aabb
	kc.visibility_range_begin = begin
	kc.visibility_range_begin_margin = 4.0 if begin > 0.0 else 0.0
	kc.visibility_range_end = end
	kc.visibility_range_end_margin = 4.0 if end > 0.0 else 0.0
	kc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	kc.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	kc.layers = OUTDOOR_BIT
	if model.has("shape"):
		kc.collision_shape = model["shape"]
		kc.collision_offset = model["shape_xform"]
	_add(parent, kc, nm)
	return kc


# --------------------------------------------------------------------------------------------- city

func _city() -> Array:
	var d: Dictionary = _json(DATA + "city_placements.json")
	var g := _group(world, "City")
	var by: Dictionary = {}
	for p: Dictionary in d["placements"]:
		var stem := String(p["file"]).get_file().get_basename()
		if not by.has(stem):
			by[stem] = []
		(by[stem] as Array).append([_v3(p["at"]), float(p["rot_y"]), float(p.get("scale", 1.0))])
	var near_g := _group(g, "Near")
	var heroes := _group(g, "Heroes")
	var far_acc: Dictionary = {}       # chunk key -> group dict (plain arrays)
	var chunk_y: Dictionary = {}       # chunk key -> [y0, y1]
	for stem: String in by:
		for it: Array in by[stem]:
			var p: Vector3 = it[0]
			var key := "%d,%d" % [int(floor(p.x / CITY_CHUNK + 0.5)), int(floor(p.z / CITY_CHUNK + 0.5))]
			var yy: Array = chunk_y.get(key, [p.y - 12.0, p.y + 45.0])
			chunk_y[key] = [minf(float(yy[0]), p.y - 12.0), maxf(float(yy[1]), p.y + 45.0)]
	var n_single := 0
	var n_multi := 0
	for stem: String in by:
		var items: Array = by[stem]
		var single_end := -1.0
		for k: String in SINGLE:
			if stem == k or (k.ends_with("_") and stem.begins_with(k)):
				single_end = float(SINGLE[k])
		if single_end >= 0.0:
			var c := 0
			for it: Array in items:
				c += 1
				var inst := _instance(heroes, CITY + stem + ".glb", it[0], float(it[1]), float(it[2]), stem if items.size() == 1 else "%s_%d" % [stem, c])
				if single_end > 0.0:
					_lod(inst, 0.0, single_end, true)
				n_single += 1
			continue
		var path := CITY + stem + ".glb"
		var house := stem.begins_with("house_")
		var model := _merged_model(path, house or stem.begins_with("wall_"))
		if model.is_empty():
			continue
		var data_path := KIT_DATA + stem + ".json"
		var chunks := _kit_rows(stem, items, CITY_CHUNK)
		var near_end := FAR_FROM
		for k: String in NEAR_ONLY:
			if stem == k or (k.ends_with("_") and stem.begins_with(k)):
				near_end = float(NEAR_ONLY[k])
		var sg := _group(near_g, stem)
		for key: String in chunks:
			var yy: Array = chunk_y[key]
			var aabb := _chunk_aabb(CITY_CHUNK, float(yy[0]), float(yy[1]))
			# ink set (carries the collision for the whole chunk) and plain set
			_kit_chunk(sg, "c%s" % key.replace(",", "_"), model["ink"], data_path, key, CITY_CHUNK, aabb, 0.0, minf(INK_END, near_end), true, model)
			if near_end > INK_END:
				_kit_chunk(sg, "c%s_plain" % key.replace(",", "_"), model["plain"], data_path, key, CITY_CHUNK, aabb, INK_END, near_end, true, {})
		n_multi += items.size()
		stats["city_" + stem] = items.size()
		# far chunks
		var far_src := ""
		if house:
			far_src = CITY + stem + "_far.glb"
		else:
			for pre: String in FAR_FROM_NEAR:
				if stem.begins_with(pre):
					far_src = path
		if far_src != "":
			var fm := _merged_model(far_src) if far_src != path else model
			var fgroup: Dictionary = _concat(fm["groups"].get("ink", {}), fm["groups"].get("plain", {}))
			for it: Array in items:
				var p: Vector3 = it[0]
				var key := "%d,%d" % [int(floor(p.x / CITY_CHUNK + 0.5)), int(floor(p.z / CITY_CHUNK + 0.5))]
				if not far_acc.has(key):
					far_acc[key] = _new_group(null)
				var parts := key.split(",")
				var local := Vector3(p.x - float(parts[0]) * CITY_CHUNK, p.y, p.z - float(parts[1]) * CITY_CHUNK)
				_append_group(far_acc[key], fgroup, _xf(local, float(it[1]), float(it[2])))
		# walls and houses also stand in the probe world (cats are snapped onto them)
		if model.has("shape") and (house or stem.begins_with("wall_")):
			for it: Array in items:
				_probe_shape(model["shape"], _xf(it[0], float(it[1]), float(it[2])) * (model["shape_xform"] as Transform3D))
	# far chunks: one plain surface each
	var far_g := _group(g, "Far")
	var far_tris := 0
	for key: String in far_acc:
		var grp: Dictionary = far_acc[key]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = grp["v"]
		arrays[Mesh.ARRAY_NORMAL] = grp["n"]
		arrays[Mesh.ARRAY_COLOR] = grp["c"]
		arrays[Mesh.ARRAY_INDEX] = grp["i"]
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		am.surface_set_material(0, mat_plain)
		_save_res(am, GEN + "far/city_%s.res" % key.replace(",", "_"))
		far_tris += int((grp["i"] as PackedInt32Array).size() / 3.0)
		var parts := key.split(",")
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.position = Vector3(float(parts[0]) * CITY_CHUNK, 0.0, float(parts[1]) * CITY_CHUNK)
		var yy: Array = chunk_y[key]
		mi.custom_aabb = _chunk_aabb(CITY_CHUNK, float(yy[0]), float(yy[1]))
		mi.visibility_range_begin = FAR_FROM
		mi.visibility_range_begin_margin = 4.0
		mi.visibility_range_end = FAR_END
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.layers = OUTDOOR_BIT
		_add(far_g, mi, "far_%s" % key.replace(",", "_"))
	stats["city_single"] = n_single
	stats["city_multimesh_pieces"] = n_multi
	stats["city_far_chunks"] = far_acc.size()
	stats["city_far_tris"] = far_tris
	var motion := Node.new()
	motion.set_script(load("res://scripts/nile/landmark_motion.gd"))
	_add(g, motion, "Motion")
	print("BUILD city: %d pieces (%d placed one by one), %d far chunks (%d tris)" % [n_single + n_multi, n_single, far_acc.size(), far_tris])
	return d["placements"]


func _append_group(dst: Dictionary, src: Dictionary, xf: Transform3D) -> void:
	if src.is_empty():
		return
	var nxf := xf.basis.inverse().transposed()
	var dv: PackedVector3Array = dst["v"]
	var dn: PackedVector3Array = dst["n"]
	var dc: PackedColorArray = dst["c"]
	var di: PackedInt32Array = dst["i"]
	var base := dv.size()
	var sv: PackedVector3Array = src["v"]
	var sn: PackedVector3Array = src["n"]
	for k: int in sv.size():
		dv.append(xf * sv[k])
		dn.append((nxf * sn[k]).normalized())
	dc.append_array(src["c"])
	for i: int in (src["i"] as PackedInt32Array):
		di.append(base + i)
	dst["v"] = dv
	dst["n"] = dn
	dst["c"] = dc
	dst["i"] = di


# --------------------------------------------------------------------------------------------- landmarks

func _landmarks() -> void:
	var d: Dictionary = _json(DATA + "landmarks.json")
	var g := _group(world, "Landmarks")
	var mons := _group(g, "Monuments")
	var rep: Dictionary = {}
	var far_end := {"tomb_": 1100.0, "mortuary_temple": 700.0, "guardian_statue": 800.0, "causeway_gate": 700.0}
	var n := 0
	for p: Dictionary in d["placements"]:
		var f := String(p["file"])
		var stem := f.get_basename()
		var pos := _v3(p["at"])
		var rot := float(p["rot_y"])
		var scl := float(p.get("scale", 1.0))
		if stem.begins_with("mastaba") or stem == "causeway_pillar" or stem == "causeway_lamp":
			if not rep.has(stem):
				rep[stem] = []
			(rep[stem] as Array).append([pos, rot, scl])
			continue
		var nm := str(p.get("id", stem))
		var far_file := str(p.get("far", ""))
		if far_file != "":
			var holder := Node3D.new()
			holder.position = pos
			holder.rotation_degrees = Vector3(0.0, rot, 0.0)
			holder.scale = Vector3.ONE * scl
			_add(mons, holder, nm)
			var r := 900.0
			for k: String in far_end:
				if stem.begins_with(k):
					r = float(far_end[k])
			var near := _instance(holder, LANDMARKS + f, Vector3.ZERO, 0.0, 1.0, "near")
			_lod(near, 0.0, r, true)
			var far := _instance(holder, LANDMARKS + far_file, Vector3.ZERO, 0.0, 1.0, "far")
			_lod(far, r, 0.0, false)
		else:
			var inst := _instance(mons, LANDMARKS + f, pos, rot, scl, nm)
			if stem == "causeway_parapets":
				_parapet_collision(inst)
		n += 1
	# repeated small pieces: chunked MultiMeshes with collision
	var rg := _group(g, "Repeated")
	for stem: String in rep:
		var model := _merged_model(LANDMARKS + stem + ".glb")
		_post_shape(LANDMARKS + stem + ".glb", model)
		var size := 192.0
		var chunks := _kit_rows(stem, rep[stem], size)
		var sg := _group(rg, stem)
		for key: String in chunks:
			var aabb := _chunk_aabb(size, -10.0, 60.0)
			_kit_chunk(sg, "c%s" % key.replace(",", "_"), model["ink"], KIT_DATA + stem + ".json", key, size, aabb, 0.0, 130.0, true, model)
			_kit_chunk(sg, "c%s_plain" % key.replace(",", "_"), model["plain"], KIT_DATA + stem + ".json", key, size, aabb, 130.0, 900.0, false, {})
		stats["landmark_" + stem] = (rep[stem] as Array).size()
	# the forecourt between the end of the avenue and the great temple (v3 plan)
	var fc: Array = d.get("forecourt_xz", [])
	if fc.size() == 4:
		_forecourt(g, fc)
	var motion := Node.new()
	motion.set_script(load("res://scripts/nile/landmark_motion.gd"))
	_add(g, motion, "Motion")
	stats["landmarks_placed"] = n
	print("BUILD landmarks: %d placed one by one, repeated: %s" % [n, str(rep.keys())])


## The causeway's parapet walls come without collision: a trimesh from their own faces keeps walkers on the deck.
func _parapet_collision(inst: Node3D) -> void:
	var faces := PackedVector3Array()
	var meshes: Array[MeshInstance3D] = []
	_meshes_under(inst, meshes)
	for mi: MeshInstance3D in meshes:
		if not String(mi.name).begins_with("causeway_wall"):
			continue
		var xf := _rel(mi, inst)
		for v: Vector3 in mi.mesh.get_faces():
			faces.append(xf * v)
	if faces.is_empty():
		return
	var sh := ConcavePolygonShape3D.new()
	sh.set_faces(faces)
	_save_res(sh, GEN + "collision/causeway_parapets.res")
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	_add(inst, body, "collision")
	var cs := CollisionShape3D.new()
	cs.shape = sh
	_add(body, cs, "shape")
	stats["parapet_collision_tris"] = int(faces.size() / 3.0)


## A post's collider when the model has none: the convex hull of its lower part (base and shaft up to 2.6 m).
func _post_shape(path: String, model: Dictionary) -> void:
	if model.has("shape") or not model.has("groups"):
		return
	var pts := PackedVector3Array()
	for key: String in model["groups"]:
		for v: Vector3 in (model["groups"][key]["v"] as PackedVector3Array):
			if v.y < 2.6:
				pts.append(v)
	if pts.size() < 4:
		return
	var am := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = pts
	am.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays)
	var sh := am.create_convex_shape(true, false)
	model["shape"] = _save_res(sh, GEN + "collision/%s.res" % path.get_file().get_basename())
	model["shape_xform"] = Transform3D.IDENTITY


## A paved slab (16 m wide) in the avenue's colours, 12 cm proud of the plateau, with a teal centre line.
func _forecourt(parent: Node3D, pts: Array) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c := Vector3.ZERO
	var q: Array[Vector3] = []
	for p: Array in pts:
		var v := Vector3(float(p[0]), 38.12, float(p[1]))
		q.append(v)
		c += v
	c /= 4.0
	var paving := Color(0.93, 0.85, 0.7).srgb_to_linear()
	var kerb := Color(0.85, 0.66, 0.6).srgb_to_linear()
	var line := Color(0.25, 0.94, 0.85)
	line.a = 1.0 - 2.5 / 8.0
	st.set_normal(Vector3.UP)
	for tri: Array in [[0, 2, 1], [0, 3, 2]]:
		for i: int in tri:
			st.set_color(paving)
			st.add_vertex(q[i] - c)
	# a teal glow line along the axis (u direction = q0 -> q1)
	var along := (q[1] - q[0])
	var across := (q[3] - q[0]).normalized() * 0.45
	var m0 := (q[0] + q[3]) * 0.5 - c + Vector3.UP * 0.01
	var line_q: Array[Vector3] = [m0 - across, m0 - across + along, m0 + across + along, m0 + across]
	for tri: Array in [[0, 2, 1], [0, 3, 2]]:
		for i: int in tri:
			st.set_color(line)
			st.add_vertex(line_q[i])
	# kerbs: thin raised strips along both long sides
	for side: Array in [[0, 1], [3, 2]]:
		var a: Vector3 = q[side[0]] - c
		var b: Vector3 = q[side[1]] - c
		var inward := ((c - c) - (a + b) * 0.5).normalized() * 0.6
		var h := Vector3.UP * 0.25
		var quad: Array[Vector3] = [a + h, b + h, b + inward + h, a + inward + h]
		for tri: Array in [[0, 2, 1], [0, 3, 2]]:
			for i: int in tri:
				st.set_color(kerb)
				st.add_vertex(quad[i])
	st.generate_normals()
	var mesh := st.commit()
	mesh.surface_set_material(0, mat_plain)
	_save_res(mesh, GEN + "forecourt.res")
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = c
	mi.layers = OUTDOOR_BIT
	_add(parent, mi, "Forecourt")


# --------------------------------------------------------------------------------------------- flora

func _flora() -> void:
	FloraChunk.clear_cache()
	var g := _group(world, "Flora")
	var dir := DirAccess.open(DATA + "flora_src")
	var files: Array[String] = []
	for f: String in dir.get_files():
		if f.ends_with(".json") and f != "summary.json" and f != "check.json":
			files.append(f)
	files.sort()
	var total := 0
	var nodes := 0
	var far_ridges: Dictionary = {}     # chunk key -> group (crop far ridges merged)
	for f: String in files:
		var d: Dictionary = _json(DATA + "flora_src/" + f)
		var sp := str(d.get("species", f.get_basename()))
		if sp.ends_with("_far"):
			continue   # far versions are handled with their near species
		var file := str(d.get("file", ""))
		var path := (FLORA + file.get_file()) if file.get_file().begins_with("nile_") else ("res://assets/biomes/desert/" + file.get_file())
		var cls := str(d.get("assembly_class", "small"))
		var vd := float(d.get("view_distance_m", 100.0))
		var pts: Array = d.get("points", [])
		if pts.is_empty():
			continue
		total += pts.size()
		stats["flora_" + sp] = pts.size()
		if cls == "landmark":
			for r: Array in pts:
				var inst := _instance(g, path, Vector3(float(r[0]), float(r[1]), float(r[2])), float(r[3]), float(r[4]), sp)
				_lod(inst, 0.0, 2500.0, true)
			continue
		if sp.contains("palm"):
			for r: Array in pts:
				palms.append([Vector3(float(r[0]), float(r[1]), float(r[2])), float(r[4]), sp])
		var kind := cls
		if cls == "rock" and vd > 400.0:
			kind = "bigrock"
		var size := _chunk_size_for(pts, float((FLORA_CLASS.get(kind, FLORA_CLASS["small"]) as Dictionary)["chunk"]),
			float((FLORA_CLASS.get(kind, FLORA_CLASS["small"]) as Dictionary)["cap"]))
		var model := _merged_model(path, false, true)
		if model.is_empty():
			continue
		var plant_h := 20.0 if cls == "tree" else 8.0
		# rows into chunks (+ y bounds per chunk for the shared draw box)
		var chunks: Dictionary = {}
		var ybounds: Dictionary = {}
		for r: Array in pts:
			var x := float(r[0])
			var z := float(r[2])
			var ci := int(floor(x / size + 0.5))
			var cj := int(floor(z / size + 0.5))
			var key := "%d,%d" % [ci, cj]
			if not chunks.has(key):
				chunks[key] = []
				ybounds[key] = [float(r[1]) - 4.0, float(r[1]) + plant_h]
			(chunks[key] as Array).append([snappedf(x - float(ci) * size, 0.01), snappedf(float(r[1]), 0.01), snappedf(z - float(cj) * size, 0.01),
				snappedf(float(r[3]), 0.1), snappedf(float(r[4]), 0.001)])
			var yb: Array = ybounds[key]
			ybounds[key] = [minf(float(yb[0]), float(r[1]) - 4.0), maxf(float(yb[1]), float(r[1]) + plant_h * float(r[4]))]
		var data_path := FLORA_DATA + sp + ".json"
		var fh := FileAccess.open(data_path, FileAccess.WRITE)
		fh.store_string(JSON.stringify({"species": sp, "class": cls, "chunk": size,
			"note": "chunk key = i,j; centre = (i, j) * chunk; rows = [x, y, z, turn_deg, scale] relative to (centre.x, 0, centre.z)", "chunks": chunks}))
		fh.close()
		var far_model: Dictionary = {}
		var far_path := path.get_basename() + "_far.glb"
		if ResourceLoader.exists(far_path):
			far_model = _merged_model(far_path, false, true)
		var sg := _group(g, sp)
		var big_collider := model.has("shape")
		for key: String in chunks:
			var yb: Array = ybounds[key]
			var aabb := _chunk_aabb(size, float(yb[0]), float(yb[1]))
			var nm := "c%s" % key.replace(",", "_")
			if cls == "tree":
				_flora_chunk(sg, nm, model["ink"], data_path, key, size, aabb, 0.0, PALM_INK_END, true, model if big_collider else {})
				if not far_model.is_empty():
					_flora_chunk(sg, nm + "_mid", model["plain"], data_path, key, size, aabb, PALM_INK_END, PALM_NEAR_END, true, {})
					_flora_chunk(sg, nm + "_far", far_model["plain"], data_path, key, size, aabb, PALM_NEAR_END, PALM_FAR_END, false, {})
					nodes += 3
				else:
					var lm := _lod_mesh(path, model)
					_flora_chunk(sg, nm + "_mid", lm, data_path, key, size, aabb, PALM_INK_END, LANTERN_PALM_END, false, {})
					nodes += 2
			elif cls == "crop":
				# rows of a field are never thinned (the plant density knob would leave gaps in them): a KitChunk
				_kit_chunk(sg, nm, model["ink"], data_path, key, size, aabb, 0.0, CROP_NEAR_END, false, {})
				nodes += 1
			else:
				var end := vd + size * 0.5
				if end > 160.0:
					_flora_chunk(sg, nm, model["ink"], data_path, key, size, aabb, 0.0, 100.0, kind != "grass", model if big_collider else {})
					_flora_chunk(sg, nm + "_plain", model["plain"], data_path, key, size, aabb, 100.0, end, kind == "bigrock", {})
					nodes += 2
				else:
					_flora_chunk(sg, nm, model["ink"], data_path, key, size, aabb, 0.0, end, kind != "grass" and kind != "small", model if big_collider else {})
					nodes += 1
		# crop far ridges: merged per chunk (all crops together), drawn beyond the near rows
		if cls == "crop" and not far_model.is_empty():
			var ridge: Dictionary = _concat(far_model["groups"].get("ink", {}), far_model["groups"].get("plain", {}))
			for key: String in chunks:
				if not far_ridges.has(key):
					far_ridges[key] = [_new_group(null), ybounds[key]]
				var acc: Array = far_ridges[key]
				var yb: Array = acc[1]
				acc[1] = [minf(float(yb[0]), float(ybounds[key][0])), maxf(float(yb[1]), float(ybounds[key][1]))]
				for r: Array in chunks[key]:
					_append_group(acc[0], ridge, _xf(Vector3(float(r[0]), float(r[1]), float(r[2])), float(r[3]), float(r[4])))
	# the crop ridges
	var rg := _group(g, "crop_far_ridges")
	for key: String in far_ridges:
		var acc: Array = far_ridges[key]
		var grp: Dictionary = acc[0]
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = grp["v"]
		arrays[Mesh.ARRAY_NORMAL] = grp["n"]
		arrays[Mesh.ARRAY_COLOR] = grp["c"]
		arrays[Mesh.ARRAY_INDEX] = grp["i"]
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		am.surface_set_material(0, mat_plain)
		_save_res(am, GEN + "far/crops_%s.res" % key.replace(",", "_"))
		var parts := key.split(",")
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.position = Vector3(float(parts[0]) * 128.0, 0.0, float(parts[1]) * 128.0)
		var yb: Array = acc[1]
		mi.custom_aabb = _chunk_aabb(128.0, float(yb[0]), float(yb[1]))
		mi.visibility_range_begin = CROP_NEAR_END
		mi.visibility_range_begin_margin = 4.0
		mi.visibility_range_end = CROP_FAR_END
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = OUTDOOR_BIT
		_add(rg, mi, "ridges_%s" % key.replace(",", "_"))
		nodes += 1
	stats["flora_instances"] = total
	stats["flora_nodes"] = nodes
	print("BUILD flora: %d plants in %d chunk nodes" % [total, nodes])


func _chunk_size_for(pts: Array, base: float, cap: float) -> float:
	var size := base
	while size < cap:
		var counts: Dictionary = {}
		for r: Array in pts:
			var key := Vector2i(int(floor(float(r[0]) / size + 0.5)), int(floor(float(r[2]) / size + 0.5)))
			counts[key] = int(counts.get(key, 0)) + 1
		var vals: Array = counts.values()
		vals.sort()
		if int(vals[int(vals.size() / 2.0)]) >= 8:
			break
		size *= 2.0
	return minf(size, cap)


func _flora_chunk(parent: Node3D, nm: String, mesh: Mesh, data_path: String, key: String, size: float, aabb: AABB,
		begin: float, end: float, shadows: bool, model: Dictionary) -> FloraChunk:
	var parts := key.split(",")
	var fc := FloraChunk.new()
	fc.position = Vector3(float(parts[0]) * size, 0.0, float(parts[1]) * size)
	fc.data_file = data_path
	fc.chunk_key = key
	fc.plant_mesh = mesh
	fc.custom_aabb = aabb
	fc.visibility_range_begin = begin
	fc.visibility_range_begin_margin = 4.0 if begin > 0.0 else 0.0
	fc.visibility_range_end = end
	fc.visibility_range_end_margin = 4.0
	fc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fc.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	fc.layers = OUTDOOR_BIT
	if model.has("shape"):
		fc.collision_shape = model["shape"]
		fc.collision_offset = model["shape_xform"]
	_add(parent, fc, nm)
	return fc


## The plain version of a plant with automatic LODs (for the lantern palm, which has no far model).
func _lod_mesh(path: String, model: Dictionary) -> ArrayMesh:
	var key := path + "#lod"
	if _merged.has(key):
		return _merged[key]
	var m := _build_mesh(path.get_basename() + "_lod.glb", model["groups"], model["order"], true, false, true)
	_merged[key] = m
	return m


# --------------------------------------------------------------------------------------------- life

## A creature's (or townsperson's) skinned meshes with their flat colours merged into one inked surface (glows
## folded in, colour in the vertices, bones kept). With a palette, the copy is tinted first (NileTint).
func _merged_skinned(file: String, palette: Dictionary = {}) -> Dictionary:
	var ck := file + JSON.stringify(palette)
	if _creature_cache.has(ck):
		return _creature_cache[ck]
	var out: Dictionary = {}
	var inst := (load(file) as PackedScene).instantiate()
	if not palette.is_empty():
		NileTint.tint_palette(inst, palette)
	var meshes: Array[MeshInstance3D] = []
	_meshes_under(inst, meshes)
	var tag := "" if palette.is_empty() else "_p%d" % (absi(ck.hash()) % 100000)
	for mi: MeshInstance3D in meshes:
		if mi.mesh == null or not (mi.mesh is ArrayMesh) or (mi.mesh as ArrayMesh).get_blend_shape_count() > 0:
			continue
		var groups: Dictionary = {}
		var order: Array[String] = []
		var flags := 0
		var ok := true
		for s: int in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(s)
			if mat == null:
				mat = mi.mesh.surface_get_material(s)
			var info := _mat_info(mat)
			var key: String = info["key"]
			if key.begins_with("mat:"):
				ok = false
				break
			flags |= (mi.mesh.surface_get_format(s) & Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
			if key == "glow":
				key = "ink"
			if not groups.has(key):
				groups[key] = []
				order.append(key)
			(groups[key] as Array).append([s, info["vcol"], bool(info["use_vc"])])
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
				var sc: PackedColorArray = src[Mesh.ARRAY_COLOR] if src[Mesh.ARRAY_COLOR] != null else PackedColorArray()
				var base := v.size()
				v.append_array(sv)
				nrm.append_array(sn)
				var c: Color = entry[1]
				var use_vc: bool = entry[2]
				for k: int in sv.size():
					if use_vc and k < sc.size():
						col.append(Color(c.r * sc[k].r, c.g * sc[k].g, c.b * sc[k].b, c.a))
					else:
						col.append(c)
				if src[Mesh.ARRAY_BONES] != null:
					has_bones = true
					var b: Variant = src[Mesh.ARRAY_BONES]
					if b is PackedInt32Array:
						bones.append_array(b)
					else:
						for fb: float in (b as PackedFloat32Array):
							bones.append(int(fb))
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
			am.surface_set_material(am.get_surface_count() - 1, mat_ink if key == "ink" else mat_plain)
		var folder := GEN + ("people/" if palette.size() > 0 else "creatures/")
		_save_res(am, folder + "%s_%s%s.res" % [file.get_file().get_basename(), String(mi.name), tag])
		out[String(mi.name)] = am
		stats["merge_" + file.get_file().get_basename()] = "%d -> %d surfaces" % [mi.mesh.get_surface_count(), am.get_surface_count()]
	inst.free()
	_creature_cache[ck] = out
	return out


func _view_range(parent: Node, range_end: float, shadows: bool, swaps: Dictionary) -> void:
	var v := Node.new()
	v.set_script(load("res://scripts/view_range.gd"))
	v.set("range_end", range_end)
	v.set("cast_shadows", shadows)
	v.set("mesh_swaps", swaps)
	_add(parent, v, "ViewRange")


func _far_sleep(parent: Node, radius: float) -> void:
	var s := Node.new()
	s.set_script(load("res://scripts/nile/far_sleep.gd"))
	s.set("radius", radius)
	_add(parent, s, "FarSleep")


func _anim(parent: Node, moving: PackedStringArray, still: PackedStringArray, alternate: bool = false) -> void:
	var ca := Node.new()
	ca.set_script(load("res://scripts/creature_anim.gd"))
	ca.set("moving_clips", moving)
	ca.set("still_clips", still)
	ca.set("alternate", alternate)
	_add(parent, ca, "CreatureAnim")


func _wrapped(file: String, moving: PackedStringArray, still: PackedStringArray, range_end: float) -> PackedScene:
	var nm := file.get_file().get_basename()
	var path := GEN + "creatures/" + nm + "_wrapped.tscn"
	var w := Node3D.new()
	w.name = nm
	var inst := (load(file) as PackedScene).instantiate()
	w.add_child(inst)
	inst.owner = w
	for pair: Array in [["res://scripts/creature_anim.gd", "CreatureAnim"], ["res://scripts/view_range.gd", "ViewRange"]]:
		var n := Node.new()
		n.set_script(load(pair[0]))
		w.add_child(n)
		n.owner = w
		n.name = pair[1]
	(w.get_node("CreatureAnim") as Node).set("moving_clips", moving)
	(w.get_node("CreatureAnim") as Node).set("still_clips", still)
	(w.get_node("ViewRange") as Node).set("range_end", range_end)
	(w.get_node("ViewRange") as Node).set("cast_shadows", false)
	(w.get_node("ViewRange") as Node).set("mesh_swaps", _merged_skinned(file))
	var ps := PackedScene.new()
	ps.pack(w)
	ResourceSaver.save(ps, path)
	w.free()
	return load(path) as PackedScene


func _wanderer(kind: String, pos: Vector3, radius: float, walk: float, run: float) -> Node3D:
	var w := Node3D.new()
	w.set_script(load("res://life/wanderer.gd"))
	w.position = pos
	w.set("kind", kind)
	w.set("home_radius", radius)
	w.set("walk_speed", walk)
	w.set("run_speed", run)
	w.set("use_navigation", false)
	w.set("sleeps_at_night", false)
	w.set("auto_trigger", false)
	return w


func _life(_placements: Array) -> void:
	var life := _group(world, "Life")
	var cg := _group(life, "Creatures")
	var sp: Dictionary = _json(DATA + "spawns.json")
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261011
	var counts: Dictionary = {}
	for c: Dictionary in sp["creatures"]:
		var file := CREATURES + str(c["file"])
		var stem := str(c["file"]).get_basename()
		var g := _group(cg, stem.trim_prefix("nile_"))
		var n := 0
		var gs: Array = c.get("group_size", [1, 2])
		for s: Dictionary in c["spots"]:
			var at := _v3(s["at"])
			var rot := float(s.get("rot_y", 0.0))
			var clip := str(s.get("clip", c.get("default_clip", "idle-loop"))).trim_suffix("-loop")
			match stem:
				"nile_orbroller", "nile_dunehopper":
					var hop := stem == "nile_dunehopper"
					var hm := Node3D.new()
					hm.set_script(load("res://scripts/nile/nile_herd.gd"))
					hm.position = Vector3(at.x, _height(at.x, at.z), at.z)
					var cnt := clampi(int(s.get("group", 2)), int(gs[0]), 4 if hop else 2)
					hm.set("count", cnt)
					hm.set("critter_scene", _wrapped(file, PackedStringArray(["walk", "run"]) if hop else PackedStringArray(["walk"]),
						PackedStringArray(["idle"]) if hop else PackedStringArray(["walk"]), 90.0 if hop else 80.0))
					hm.set("area_radius", float(c.get("spread_m", 6.0)))
					hm.set("speed", Vector2(0.35, 0.6) if hop else Vector2(0.15, 0.22))
					hm.set("rest_at_night", hop)
					hm.set("ground_ray_up", 3.0)
					hm.set("scatter_radius", 4.0 if hop else 0.0)
					hm.set("rng_seed", 300 + n)
					_add(g, hm, "herd")
					_far_sleep(hm, 140.0)
					n += cnt
				"nile_glassfin", "nile_reeddarter", "nile_skyhunter":
					var cnt := 4 if stem == "nile_glassfin" else (3 if stem == "nile_reeddarter" else 1)
					var centre := at
					var size := Vector3(10.0, 0.8, 10.0)
					var spd := 0.9
					if stem == "nile_reeddarter":
						size = Vector3(10.0, 2.0, 10.0)
						spd = 2.0
					elif stem == "nile_skyhunter":
						centre = at + Vector3(0.0, 70.0, 0.0)
						size = Vector3(160.0, 50.0, 160.0)
						spd = 9.0
					for i: int in cnt:
						var fly := Node3D.new()
						fly.set_script(load("res://life/flyer.gd"))
						fly.set("style", 1)
						fly.set("volume_center", centre)
						fly.set("volume_size", size)
						fly.set("speed", spd)
						fly.set("sway_amount", 0.08)
						fly.set("bank_amount", 0.5 if stem == "nile_skyhunter" else 0.2)
						fly.set("rng_seed", 500 + n)
						fly.position = centre + Vector3(rng.randf_range(-0.4, 0.4) * size.x, rng.randf_range(-0.3, 0.3) * size.y, rng.randf_range(-0.4, 0.4) * size.z)
						_add(g, fly, stem.trim_prefix("nile_"))
						_instance(fly, file, Vector3.ZERO, 0.0, 1.0, "model")
						if stem == "nile_skyhunter":
							_anim(fly, PackedStringArray(["swim"]), PackedStringArray(["idle"]), true)
						else:
							_anim(fly, PackedStringArray(["swim"]), PackedStringArray(["idle", "swim"]))
						var far := 500.0 if stem == "nile_skyhunter" else 60.0
						_view_range(fly, far, stem == "nile_skyhunter", _merged_skinned(file))
						_far_sleep(fly, far + 40.0)
						n += 1
				"nile_stiltwader", "nile_templecat":
					var cat := stem == "nile_templecat"
					var cnt := 1 if cat else clampi(int(s.get("group", 2)), 2, 3)
					for i: int in cnt:
						var p := at
						if i > 0:
							var a := rng.randf() * TAU
							p += Vector3(cos(a), 0.0, sin(a)) * rng.randf_range(2.0, float(c.get("spread_m", 6.0)))
							p.y = _height(p.x, p.z)
						if cat:
							p = _snap_cat(p)
						var w := _wanderer("creature", p, 0.6 if cat else 6.0, float(c.get("walk_speed", 0.5)), float(c.get("run_speed", 1.5)) if c.get("run_speed") != null else 1.5)
						w.rotation_degrees.y = rot + rng.randf_range(-30.0, 30.0)
						w.set("home_is_spawn", true)
						w.set("anim_idle", PackedStringArray([clip, "idle"]))
						if cat:
							w.set("wander_distance", Vector2(0.2, 0.5))
							w.set("idle_time", Vector2(20.0, 60.0))
							w.set("look_radius", 4.0)
						else:
							w.set("idle_time", Vector2(3.0, 9.0))
							w.set("flee_radius", 4.0)
							w.set("step_height", 0.8)
						_add(g, w, stem.trim_prefix("nile_"))
						_instance(w, file, Vector3.ZERO, 0.0, 1.0, "model")
						_view_range(w, 160.0 if not cat else 120.0, true, _merged_skinned(file))
						_far_sleep(w, 180.0)
						n += 1
				"nile_lanternback":
					var cnt := 3
					for i: int in cnt:
						var a := TAU * float(i) / float(cnt) + rng.randf() * 0.6
						var p := at + Vector3(cos(a), 0.0, sin(a)) * (0.0 if i == 0 else rng.randf_range(4.0, 6.5))
						p.y = _height(p.x, p.z)
						var walking := clip == "walk"
						var w := _wanderer("creature", p, 7.0 if walking else 0.05, float(c.get("walk_speed", 0.56)), float(c.get("run_speed", 1.9)))
						w.rotation_degrees.y = rot + rng.randf_range(-40.0, 40.0)
						w.set("anim_idle", PackedStringArray(["idle"] if walking else [clip, "idle"]))
						w.set("idle_time", Vector2(4.0, 12.0) if walking else Vector2(30.0, 90.0))
						w.set("wander_distance", Vector2(2.0, 5.0) if walking else Vector2(0.0, 0.0))
						w.set("look_radius", 0.0)
						w.set("step_height", 1.0)
						w.set("probe_height", 1.2)
						_add(g, w, "lanternback")
						_instance(w, file, Vector3.ZERO, 0.0, 1.0, "model")
						_view_range(w, 350.0, true, _merged_skinned(file))
						_far_sleep(w, 360.0)
						n += 1
				"nile_wallowgiant", "nile_shoallurker":
					var giant := stem == "nile_wallowgiant"
					if giant and str(s.get("anchor", "water_surface")) == "ground":
						# a giant grazing on the floodplain
						var gp := Vector3(at.x, _height(at.x, at.z), at.z)
						var w := _wanderer("creature", gp, 10.0, float(c.get("walk_speed", 0.5)), float(c.get("walk_speed", 0.5)))
						w.rotation_degrees.y = rot
						w.set("anim_idle", PackedStringArray(["idle"]))
						w.set("idle_time", Vector2(6.0, 16.0))
						w.set("wander_distance", Vector2(2.0, 5.0))
						w.set("look_radius", 0.0)
						w.set("step_height", 1.2)
						w.set("probe_height", 1.6)
						w.set("look_ahead", 3.5)
						_add(g, w, "wallowgiant_grazing")
						_instance(w, file, Vector3.ZERO, 0.0, 1.0, "model")
						_view_range(w, 450.0, true, _merged_skinned(file))
						_far_sleep(w, 460.0)
						n += 1
						continue
					var cnt := (1 + (n % 2)) if giant else 1
					for i: int in cnt:
						var p := at + (Vector3(7.0, 0.0, 4.0) if i > 0 else Vector3.ZERO)
						var rc := Node3D.new()
						rc.set_script(load("res://scripts/nile/river_creature.gd"))
						rc.set("mode", 0 if giant else 1)
						rc.set("in_water", not giant and (str(s.get("anchor", "")) == "water_surface" or clip == "swim"))
						rc.position = p
						rc.rotation_degrees.y = rot + (35.0 if i > 0 else 0.0)
						_add(g, rc, stem.trim_prefix("nile_"))
						_instance(rc, file, Vector3.ZERO, 0.0, 1.0, "model")
						_view_range(rc, 450.0 if giant else 300.0, true, _merged_skinned(file))
						_far_sleep(rc, 460.0 if giant else 310.0)
						n += 1
				"nile_palmbat":
					var roosts := _roosts(at, 3)
					var cnt := 4
					for i: int in cnt:
						var r: Vector3 = roosts[i % roosts.size()]
						var a := TAU * float(i) / float(cnt)
						var p := r + Vector3(cos(a) * 0.9, -0.15 * float(i % 2), sin(a) * 0.9)
						var bat := Node3D.new()
						bat.set_script(load("res://scripts/nile/roost_bat.gd"))
						bat.set("roost", p)
						bat.set("circle_radius", rng.randf_range(8.0, 16.0))
						bat.set("circle_height", rng.randf_range(4.0, 12.0))
						bat.position = p
						bat.rotation_degrees.y = rng.randf() * 360.0
						_add(g, bat, "palmbat")
						_instance(bat, file, Vector3.ZERO, 0.0, 1.0, "model")
						_view_range(bat, 70.0, false, _merged_skinned(file))
						_far_sleep(bat, 110.0)
						n += 1
				"nile_skyleviathan":
					pass
		if stem == "nile_skyleviathan" or stem == "nile_lanternback":
			for route: Dictionary in c.get("routes", []):
				var rp := PackedVector3Array()
				for q: Variant in route["points"]:
					rp.append(_v3(q))
				var lev := stem == "nile_skyleviathan"
				var how_many := 3 if lev else 3
				if not lev and str(route.get("name", "")) == "causeway":
					rp = _causeway_caravan_route(rp)
				for i: int in how_many:
					var rm := Node3D.new()
					rm.set_script(load("res://scripts/nile/route_mover.gd"))
					rm.set("points", rp)
					rm.set("closed", lev)
					rm.set("speed", 5.0 if lev else 0.56)
					rm.set("ground_follow", not lev)
					rm.set("start_offset", (float(i) * 1400.0) if lev else (8.0 + float(i) * 7.5))
					rm.set("move_clip", PackedStringArray(["swim"]) if lev else PackedStringArray(["walk"]))
					rm.set("rest_clip", PackedStringArray(["idle"]) if lev else PackedStringArray(["sit", "idle"]))
					rm.set("rest_time", 0.0 if lev else 40.0)
					rm.set("bob_amount", 3.0 if lev else 0.0)
					rm.set("sleep_radius", 3000.0 if lev else 400.0)
					rm.position = rp[0]
					_add(g, rm, "leviathan" if lev else "caravan_%s" % str(route.get("name", "")))
					_instance(rm, file, Vector3.ZERO, 0.0, 1.0, "model")
					_view_range(rm, 6000.0 if lev else 350.0, lev, _merged_skinned(file))
					n += 1
		counts[stem] = n
	stats["creatures"] = counts
	_townsfolk(life)


## A cat spot is on a terrace outline at the upper terrace's level: put it on the nearest wall top there (the walls
## stand in the probe world), else on the ground.
func _snap_cat(p: Vector3) -> Vector3:
	var g := _height(p.x, p.z)
	var best := Vector3(p.x, g if not is_nan(g) else p.y, p.z)
	var best_d := 1e9
	for r: float in [0.0, 1.5, 3.0, 4.5, 6.0]:
		var steps := 1 if r == 0.0 else 12
		for i: int in steps:
			var a := TAU * float(i) / float(steps)
			var q := p + Vector3(cos(a), 0.0, sin(a)) * r
			var top := _ray_down(q.x, q.z, maxf(p.y, _height(q.x, q.z)) + 14.0, p.y - 10.0)
			if is_nan(top):
				continue
			var tg := _height(q.x, q.z)
			if top < tg + 0.8 or absf(top - p.y) > 2.5:
				continue   # the ground itself, or a roof far above the terrace level
			if r < best_d:
				best_d = r
				best = Vector3(q.x, top, q.z)
		if best_d < 1e8:
			break
	return best


## The causeway caravan walks from just past the arrival pad (it keeps clear of the pad and its beacon) to the plateau.
func _causeway_caravan_route(rp: PackedVector3Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	for p: Vector3 in rp:
		if p.x < -600.0:
			out.append(p)
	if out.size() < 2:
		return rp
	var first := out[0]
	var dir := Vector3(first.x - (-575.0), 0.0, first.z - (-48.0)).normalized()
	out.insert(0, Vector3(-575.0, 14.0, -48.0) + dir * 24.0)
	return out


## Roost points for bats: the undersides of the crowns of the palms nearest a spot.
func _roosts(at: Vector3, how_many: int) -> Array:
	var best: Array = []
	for p: Array in palms:
		var pos: Vector3 = p[0]
		var d := Vector2(pos.x - at.x, pos.z - at.z).length()
		if d > 40.0 or str(p[2]) == "desert_lantern_palm":
			continue
		best.append([d, p])
	best.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var out: Array = []
	for i: int in mini(how_many, best.size()):
		var p: Array = best[i][1]
		var pos: Vector3 = p[0]
		var crown := (12.2 if str(p[2]).contains("spindle") else 8.6) * float(p[1])
		out.append(pos + Vector3(0.9, crown, 0.4))
	if out.is_empty():
		out.append(at)
	return out


func _townsfolk(life: Node3D) -> void:
	var r: Dictionary = _json(DATA + "routines.json")
	var mf: Array = _json(DATA + "people_manifest.json")
	var man: Dictionary = {}
	for m: Dictionary in mf:
		man[str(m["file"]).get_basename()] = m
	var dir := Node3D.new()
	dir.set_script(load("res://scripts/nile/townsfolk_director.gd"))
	_add(life, dir, "Townsfolk")
	var total := 0
	var areas: Dictionary = r["areas"]
	for kind: String in r["kinds"]:
		var k: Dictionary = r["kinds"][kind]
		var outp: Dictionary = k.get("out_per_phase", {})
		var n := 0
		for ph: String in outp:
			n = maxi(n, int(outp[ph]))
		var m: Dictionary = man.get(kind, {})
		var pals: Array = m.get("palettes", [{}])
		var file := PEOPLE + kind + ".glb"
		var home := _v3((areas.get(str(k.get("home", "plaza")), areas["plaza"]) as Dictionary).get("centre", [0.0, 0.0, 0.0]))
		for i: int in n:
			var a := TAU * float(i) / maxf(float(n), 1.0)
			var p := home + Vector3(cos(a), 0.0, sin(a)) * (4.0 + float(i % 3) * 3.0)
			p.y = _height(p.x, p.z)
			var walk := float(k.get("walk_speed", 1.0))
			var w := _wanderer(kind, p, maxf(float(k.get("wander_radius", 4.0)), 0.5), walk, walk * 1.7)
			w.set("auto_trigger", true)
			w.set("talk_cooldown", 18.0)
			w.set("look_radius", 3.0)
			w.set("home_is_spawn", false)
			w.set("home_position", p)
			w.set("step_height", 0.5)
			w.set("rng_seed", 900 + total)
			w.set_meta(&"kind", kind)
			w.add_to_group(&"nile_townsfolk", true)
			_add(dir, w, "%s_%d" % [kind.trim_prefix("nile_"), i + 1])
			_instance(w, file, Vector3.ZERO, 0.0, 1.0, "model")
			var pal: Dictionary = pals[i % pals.size()] if not pals.is_empty() else {}
			_view_range(w, 70.0, true, _merged_skinned(file, pal))
			total += 1
	stats["townsfolk"] = total
	print("BUILD townsfolk: %d people" % total)


# --------------------------------------------------------------------------------------------- night lights

func _night_lights() -> void:
	var g := _group(world, "NightLights")
	var warm := Color(1.0, 0.78, 0.45)
	var teal := Color(0.3, 0.95, 0.85)
	var spots := [
		["plaza_fountain", Vector3(0.0, 0.0, 0.0), 4.0, teal, 2.4, 24.0],
		["plaza_east", Vector3(30.0, 0.0, 6.0), 3.5, warm, 1.6, 16.0],
		["plaza_west", Vector3(-30.0, 0.0, -4.0), 3.5, warm, 1.6, 16.0],
		["temple_steps", Vector3(-8.3, 0.0, -50.0), 4.0, warm, 2.0, 20.0],
		["bazaar_lane_n", Vector3(-0.2, 0.0, 108.0), 3.5, warm, 1.8, 16.0],
		["bazaar_lane_s", Vector3(-0.2, 0.0, 147.0), 3.5, warm, 1.8, 16.0],
		["bazaar_cross", Vector3(18.0, 0.0, 128.0), 3.5, Color(1.0, 0.6, 0.85), 1.5, 14.0],
		["harbour_lighthouse", Vector3(217.7, -5.0, 50.0), 7.0, teal, 2.6, 30.0],
		["harbour_quay", Vector3(150.3, -5.0, 60.0), 3.5, warm, 1.6, 18.0],
		["quay_front", Vector3(205.0, -5.0, -26.7), 3.5, warm, 1.8, 18.0],
		["citadel_gate", Vector3(-290.4, 10.0, 26.0), 4.0, warm, 2.0, 22.0],
		["citadel_back", Vector3(-352.0, 10.0, 44.0), 3.5, teal, 1.6, 16.0],
		["landing_pad", Vector3(-575.0, 14.0, -48.0), 5.0, teal, 2.2, 22.0],
		["plateau_gate", Vector3(-930.0, 38.0, -141.0), 6.0, warm, 1.8, 26.0],
	]
	for s: Array in spots:
		var p: Vector3 = s[1]
		var h := _height(p.x, p.z)
		if not is_nan(h):
			p.y = maxf(p.y, h)
		var o := OmniLight3D.new()
		o.position = p + Vector3.UP * float(s[2])
		o.light_color = s[3]
		o.light_energy = float(s[4])
		o.omni_range = float(s[5])
		o.omni_attenuation = 1.2
		o.shadow_enabled = false
		o.distance_fade_enabled = true
		o.distance_fade_begin = 160.0
		o.distance_fade_length = 40.0
		o.add_to_group(&"night_lights", true)
		_add(g, o, str(s[0]))
	stats["night_lights"] = spots.size()


# --------------------------------------------------------------------------------------------- save

func _save() -> void:
	for b: RID in _probe_bodies:
		PhysicsServer3D.free_rid(b)
	var ps := PackedScene.new()
	var err := ps.pack(scene_root)
	if err != OK:
		push_error("BUILD pack failed %d" % err)
		return
	err = ResourceSaver.save(ps, OUT_WORLD, ResourceSaver.FLAG_COMPRESS)
	if err != OK:
		push_error("BUILD save failed %d" % err)
		return
	stats["scene_nodes"] = _count(scene_root)
	print("BUILD saved %s (%d nodes)" % [OUT_WORLD, int(stats["scene_nodes"])])
	scene_root.free()


func _count(n: Node) -> int:
	var c := 1
	for k: Node in n.get_children():
		c += _count(k)
	return c
