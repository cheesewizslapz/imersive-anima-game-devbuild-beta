extends SceneTree
## Immersive Anima hub builder (assembly agent, Oct 11, 2026). Re-runnable.
## Rebuilds the main scene res://scenes/hub/hub_main.tscn from the placement data in res://data/
## (hub_layout.json, life_layout.json, flora_near.json, flora_jungle.json, water.json; made by
## tools/make_placements.py). Everything it writes is overwritten on the next run:
##   data/flora/<set>_<species>.json      plants snapped to the ground, grouped in square chunks
##   assets/flora/meshes/<species>.res     each plant merged into a few surfaces (with LODs), + _far version
##   assets/flora/materials/*.tres          shared merged-plant materials and the leaf-card materials
##   assets/generated/*                     pit bench, collision shapes, water meshes and materials
##   assets/creatures/wrapped/*.tscn        critters with a clip player (for herds and night life)
##   world_data/hub_terrain_material.tres   Terrain3D toon material (jungle colours)
## Run headless:  godot --headless --path <project> --script res://tools/build_hub.gd
## Coordinates: Godot world, Y up. The hub origin is world (0, 0, 0); Blender (x, y, z) -> Godot (x, z, -y).

const OUT_SCENE := "res://scenes/hub/hub_main.tscn"
const GEN := "res://assets/generated/"
const FLORA_DATA := "res://data/flora/"
const FLORA_MESH := "res://assets/flora/meshes/"
const FLORA_MAT := "res://assets/flora/materials/"
const WRAPPED := "res://assets/creatures/wrapped/"
const TOON := "res://look/anima_toon/toon_default.tres"
const Polish := preload("res://tools/polish_build.gd")   # polish (Oct 11): the hub polish steps (see that file)
const CLEARING := Vector3(0.0, 0.0, 26.0)
## Render layer 5 ("outdoor ground"): terrain, water, plants and grass. The garage's lamps skip this layer,
## so their light does not leak through the walls onto the clearing.
const OUTDOOR_BIT := 1 << 4

## Per plant class: chunk size and how far it is drawn (metres from the camera to the chunk centre).
## Tree chunks come in pairs: an inked version close up and a plain version further out (the ink line
## has faded by 70 m anyway). Change these and re-run the builder.
## Beyond `outer_from` metres from the clearing the chunks are `outer_chunk` big (fewer nodes far out),
## and tree chunks out there only get the plain (no ink) version.
const CLASS := {
	"tree": {"chunk": 128.0, "outer_chunk": 256.0, "outer_from": 420.0, "near_end": 190.0, "far_end": 560.0},
	"under": {"chunk": 64.0, "outer_chunk": 96.0, "outer_from": 420.0, "end": 135.0},
	"rock": {"chunk": 96.0, "outer_chunk": 128.0, "outer_from": 420.0, "end": 150.0},
	"small": {"chunk": 64.0, "outer_chunk": 96.0, "outer_from": 420.0, "end": 90.0},
	"grass": {"chunk": 32.0, "outer_chunk": 64.0, "outer_from": 420.0, "end": 62.0},
}

var scene_root: Node3D
var phys: Node3D
var terrain_probe: Node3D
var stats: Dictionary = {}
var flora_meshes: Dictionary = {}
var mat_ink: ShaderMaterial
var mat_plain: ShaderMaterial
var mat_glow: ShaderMaterial
var t_start: int = 0


func _initialize() -> void:
	_main.call_deferred()


func _main() -> void:
	t_start = Time.get_ticks_msec()
	for d: String in [GEN, GEN + "collision/", GEN + "water/", FLORA_DATA, FLORA_MESH, FLORA_MAT, WRAPPED, "res://scenes/hub/"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))
	var hub: Dictionary = _json("res://data/hub_layout.json")
	var life: Dictionary = _json("res://data/life_layout.json")
	print("BUILD start")
	_make_probe_world(hub)
	for _i in 4:
		await physics_frame
	scene_root = Node3D.new()
	scene_root.name = "HubMain"
	_sky()
	var terr := _terrain()
	_water(terr)
	_garage(hub)
	_navigation()
	_outdoor(hub)
	_flora()
	_life(life, hub)
	_player(hub)
	var hud := CanvasLayer.new()
	hud.name = "Hud"
	hud.set_script(load("res://scripts/hud.gd"))
	_add(scene_root, hud)
	scene_root.set_script(load("res://scripts/hub_main.gd"))
	_save()
	phys.queue_free()
	print("BUILD stats ", JSON.stringify(stats))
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
	var g := Node3D.new()
	return _add(parent, g, name_hint) as Node3D


func _instance(parent: Node, path: String, pos: Vector3, rot_y: float, name_hint: String = "") -> Node3D:
	var ps: PackedScene = load(path)
	var inst := ps.instantiate() as Node3D
	inst.position = pos
	inst.rotation_degrees = Vector3(0.0, rot_y, 0.0)
	var nm := name_hint if name_hint != "" else path.get_file().get_basename()
	_add(parent, inst, nm)
	return inst


func _toon(color: Color, ink: bool = true, glow: Color = Color(0, 0, 0), energy: float = 1.0) -> ShaderMaterial:
	var m: ShaderMaterial = (load(TOON) as ShaderMaterial).duplicate()
	m.set_shader_parameter("albedo", color)
	if glow.r + glow.g + glow.b > 0.0:
		m.set_shader_parameter("emission", glow)
		m.set_shader_parameter("emission_energy", energy)
	if not ink:
		m.next_pass = null
	return m


func _save_res(res: Resource, path: String) -> Resource:
	var flags := ResourceSaver.FLAG_COMPRESS if path.ends_with(".res") else 0
	var err := ResourceSaver.save(res, path, flags)
	if err != OK:
		push_error("BUILD cannot save %s (%d)" % [path, err])
	res.take_over_path(path)
	return res


func _meshes_under(n: Node, out: Array[MeshInstance3D]) -> void:
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for c: Node in n.get_children():
		if c is CollisionObject3D:
			continue
		_meshes_under(c, out)


## Transform of `n` relative to `top` (without the tree).
func _rel(n: Node3D, top: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var cur: Node = n
	while cur != null and cur != top:
		if cur is Node3D:
			t = (cur as Node3D).transform * t
		cur = cur.get_parent()
	return t


func _height(x: float, z: float) -> float:
	var data: Object = terrain_probe.call("get_data")
	return float(data.call("get_height", Vector3(x, 0.0, z)))


## Top hub surface (mound, floor, deck...) straight below (x, z), or NAN.
func _ray_down(x: float, z: float, from_y: float = 40.0) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, from_y, z), Vector3(x, -5.0, z), 1)
	var hit := phys.get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return NAN
	var p: Vector3 = hit["position"]
	return p.y


# --------------------------------------------------------------------------------------------- probe world
## A throw-away copy of the building (for its collision) and the terrain data, used to snap plants.
func _make_probe_world(hub: Dictionary) -> void:
	phys = Node3D.new()
	phys.name = "ProbeWorld"
	get_root().add_child(phys)
	for b: Dictionary in hub["building"]:
		var ps: PackedScene = load(b["file"])
		phys.add_child(ps.instantiate())
	var cam := Camera3D.new()
	cam.position = Vector3(0, 30, 60)
	phys.add_child(cam)
	cam.make_current()
	terrain_probe = ClassDB.instantiate("Terrain3D") as Node3D
	terrain_probe.set("collision_mode", 0)
	phys.add_child(terrain_probe)
	terrain_probe.call("set_camera", cam)
	terrain_probe.set("data_directory", "res://world_data/region_data")
	print("BUILD terrain probe: regions=", (terrain_probe.call("get_data") as Object).call("get_region_count"),
		" h(clearing)=", _height(0, 26), " h(river)=", _height(-646, 775))
	_cut_garage_hole()


## The terrain is flat at the garage pad (y = 0): it would cover the pit and fight with the floor. Cut a hole
## (no ground, no collision) under the whole interior and save the touched regions. Safe to run again.
func _cut_garage_hole() -> void:
	var data: Object = terrain_probe.call("get_data")
	var locs: Dictionary = {}
	var holes := 0
	for x in range(-13, 14):
		for z in range(-12, 13):
			var p := Vector3(float(x), 0.0, float(z))
			if not bool(data.call("get_control_hole", p)):
				data.call("set_control_hole", p, true)
				holes += 1
			locs[data.call("get_region_location", p)] = true
	if holes > 0:
		for loc: Variant in locs:
			data.call("set_region_modified", loc, true)
			data.call("save_region", loc, "res://world_data/region_data", false)
	stats["terrain_holes_cut"] = holes
	print("BUILD garage hole: %d new hole vertices in %d regions" % [holes, locs.size()])


# --------------------------------------------------------------------------------------------- sky
func _sky() -> void:
	var sky := _group(scene_root, "Sky")
	var we := WorldEnvironment.new()
	we.environment = load("res://look/anima_world/anime_world_environment.tres")
	_add(sky, we, "WorldEnvironment")
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 150.0
	sun.directional_shadow_split_1 = 0.06
	sun.directional_shadow_split_2 = 0.16
	sun.directional_shadow_split_3 = 0.4
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_fade_start = 0.85
	sun.shadow_bias = 0.04
	sun.shadow_normal_bias = 1.4
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.95, 0.86)
	sun.light_angular_distance = 0.4
	sun.rotation_degrees = Vector3(-60.0, -35.0, 0.0)
	_add(sky, sun, "Sun")
	var dn := Node.new()
	dn.set_script(load("res://life/day_night_controller.gd"))
	dn.set("sun_path", NodePath("../Sun"))
	dn.set("environment_path", NodePath("../WorldEnvironment"))
	dn.set("day_sun_energy", 1.25)
	dn.set("day_sun_pitch", -60.0)
	dn.set("day_sun_color", Color(1.0, 0.95, 0.86))
	dn.set("night_ambient", Color(0.30, 0.27, 0.56))
	dn.set("night_ambient_energy", 0.5)
	_add(sky, dn, "DayNight")
	var drv := Node.new()
	drv.set_script(load("res://look/anima_toon/shader_globals_driver.gd"))
	_add(sky, drv, "ShaderGlobals")
	var wm := Node.new()
	wm.set_script(load("res://look/anima_world/world_mood.gd"))
	wm.set("night_source", dn)
	wm.set("drive_sun", false)
	_add(sky, wm, "WorldMood")


# --------------------------------------------------------------------------------------------- terrain
func _terrain() -> Node3D:
	var g := _group(scene_root, "Terrain")
	var t := ClassDB.instantiate("Terrain3D") as Node3D
	var mat: Resource = ClassDB.instantiate("Terrain3DMaterial")
	mat.set("world_background", 0)
	mat.set("shader_override_enabled", true)
	mat.set("shader_override", load("res://look/anima_world/terrain3d_toon.gdshader"))
	mat.set("show_checkered", false)
	var params := {
		"toon_band_offset": -0.08, "toon_shadow_floor": 0.55, "toon_band_edge": 0.02,
		"water_level": -38.0, "sand_height": 1.2, "wet_sand_height": 0.3, "rock_slope": 0.42,
		"high_height": 90.0, "snow_height": 999.0, "edge_wobble": 1.0,
		"grass_color": Color(0.3, 0.66, 0.24), "grass_dark_color": Color(0.17, 0.5, 0.24),
		"grass_light_color": Color(0.6, 0.85, 0.26), "high_color": Color(0.22, 0.52, 0.32),
		"rock_color": Color(0.5, 0.52, 0.62), "rock_dark_color": Color(0.36, 0.37, 0.5),
		"rock_light_color": Color(0.66, 0.68, 0.74), "sand_color": Color(0.98, 0.88, 0.62),
		"patch_scale": 0.05, "patch_dark": 0.36, "patch_light": 0.66,
		"moss_a_color": Color(0.08, 0.5, 0.46), "moss_a_amount": 0.1,
		"moss_b_color": Color(0.74, 0.24, 0.62), "moss_b_amount": 0.03, "moss_scale": 0.22,
		"biome_map_mode": 1, "biome_map": load("res://world_data/biome_colour.png"),
		"biome_map_origin": Vector2(-2048.0, -2022.0), "biome_map_size": Vector2(4096.0, 4096.0),
		"biome_map_strength": 1.0, "color_map_strength": 0.0,
	}
	for k: String in params:
		mat.call("set_shader_param", k, params[k])
	Polish.terrain(self, g, mat)   # polish (Oct 11): cracked cream stone in the clearing
	_save_res(mat, "res://world_data/hub_terrain_material.tres")
	# one placeholder texture (Terrain3D draws a checkerboard without any); the toon shader never reads it
	var ta: Resource = ClassDB.instantiate("Terrain3DTextureAsset")
	ta.set("name", "toon_placeholder")
	ta.set("albedo_texture", load("res://world_data/terrain_placeholder.png"))
	var assets: Resource = ClassDB.instantiate("Terrain3DAssets")
	assets.call("set_texture", 0, ta)
	_save_res(assets, "res://world_data/hub_terrain_assets.tres")
	t.set("material", mat)
	t.set("assets", assets)
	t.set("collision_mode", 1)           # dynamic collision around the camera (the player's)
	t.set("collision_radius", 128)
	t.set("collision_shape_size", 16)
	t.set("mesh_lods", 7)
	t.set("mesh_size", 48)
	t.set("cast_shadows", 1)
	t.set("free_editor_textures", false)
	t.set("render_layers", OUTDOOR_BIT | (1 << 31))
	t.set("data_directory", "res://world_data/region_data")
	_add(g, t, "Terrain3D")
	# the world_data markers (lip, pool, trail ends) for scripts and the tour
	var mk := _group(g, "Markers")
	var pts := {"GarageOrigin": Vector3.ZERO, "ClearingCentre": CLEARING, "RiverNearestPoint": Vector3(-646.3, -38.0, 774.9),
		"WaterfallLip": Vector3(707.5, 73.29, -916.8), "WaterfallPool": Vector3(705.0, 23.5, -858.0),
		"TrailWestEnd": Vector3(-1518.3, -22.85, 545.0), "TrailEastEnd": Vector3(687.7, 23.67, -819.0)}
	for k: String in pts:
		var m := Marker3D.new()
		m.position = pts[k]
		_add(mk, m, k)
	return g


# --------------------------------------------------------------------------------------------- water
func _water(terr: Node3D) -> void:
	var w: Dictionary = _json("res://data/water.json")
	var g := _group(terr, "Water")
	var lake: ShaderMaterial = (load("res://look/anima_world/water_lake.tres") as ShaderMaterial).duplicate()
	var river: ShaderMaterial = (load("res://look/anima_world/water_lake.tres") as ShaderMaterial).duplicate()
	river.set_shader_parameter("flow_direction", Vector2(1.0, 0.12))
	river.set_shader_parameter("flow_speed", 0.9)
	river.set_shader_parameter("streak_stretch", 2.6)
	river.set_shader_parameter("foam_line_width", 0.0)
	river.set_shader_parameter("deep_depth", 6.0)
	river.set_shader_parameter("shallow_depth", 0.9)
	river.set_shader_parameter("wave_height", 0.05)
	var stream: ShaderMaterial = (load("res://look/anima_world/water_river.tres") as ShaderMaterial).duplicate()
	stream.set_shader_parameter("flow_along_uv", false)
	stream.set_shader_parameter("flow_direction", Vector2(0.1, 1.0))
	var fall: ShaderMaterial = (load("res://look/anima_world/water_river.tres") as ShaderMaterial).duplicate()
	fall.set_shader_parameter("flow_speed", 6.0)
	fall.set_shader_parameter("streak_stretch", 6.0)
	fall.set_shader_parameter("wave_height", 0.0)
	fall.set_shader_parameter("shallow_alpha", 0.92)
	fall.set_shader_parameter("clear_depth", 0.2)
	fall.set_shader_parameter("foam_width", 0.0)       # no shore foam on a ribbon that runs 0.25 m over the rock
	fall.set_shader_parameter("foam_max_depth", 0.0)
	var mats := {"river": river, "oxbow": lake, "stream": stream, "pool": lake}
	for k: String in mats:
		_save_res(mats[k], GEN + "water/water_%s.tres" % k)
	_save_res(fall, GEN + "water/water_fall.tres")
	for body: String in ["river", "oxbow", "stream", "pool"]:
		if not w.has(body):
			continue
		var d: Dictionary = w[body]
		var verts := PackedVector3Array()
		var uvs := PackedVector2Array()
		var norms := PackedVector3Array()
		for v: Array in d["vertices"]:
			var p := Vector3(float(v[0]), float(v[1]), float(v[2]))
			verts.append(p)
			uvs.append(Vector2(p.x, p.z))
			norms.append(Vector3.UP)
		var idx := PackedInt32Array()
		for i: Variant in d["indices"]:
			idx.append(int(i))
		if body == "stream" and w.has("waterfall"):
			idx = _cut_fall_chute(verts, idx, w["waterfall"])
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = verts
		arrays[Mesh.ARRAY_NORMAL] = norms
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = idx
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		am.surface_set_material(0, mats[body])
		_save_res(am, GEN + "water/%s.res" % body)
		var mi := MeshInstance3D.new()
		mi.mesh = am
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.layers = OUTDOOR_BIT
		_add(g, mi, body.capitalize())
		stats["water_" + body + "_tris"] = int(idx.size() / 3.0)
	# waterfall: rapids down the chute, then a free fall into the pool
	if w.has("waterfall"):
		var fm := _waterfall_mesh(w["waterfall"])
		fm.surface_set_material(0, fall)
		_save_res(fm, GEN + "water/waterfall.res")
		var fmi := MeshInstance3D.new()
		fmi.mesh = fm
		fmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		fmi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		fmi.layers = OUTDOOR_BIT
		_add(g, fmi, "Waterfall")
		Polish.waterfall_fx(self, g, w["waterfall"])   # polish (Oct 11): mist and a foam ring where it lands


## The waterfall as one double-sided ribbon from the lip to the pool **(Claude)**. world_data gives only the lip
## and the pool point; the real ground between them is a sloping chute (~17 m down over ~26 m) and then a ~25 m
## cliff. So the ribbon hugs the chute floor (0.25 m above it: rapids), leaves the ground where it drops away
## and falls in an arc to the pool's surface. It starts 2 m before the lip, at the stream's level, so it meets
## the stream (whose triangles past the lip are cut by _cut_fall_chute).
func _waterfall_mesh(wf: Dictionary) -> ArrayMesh:
	var lip := _v3(wf["lip"])
	var base := _v3(wf["base"])
	var width := float(wf["width"]) * 0.8
	var flat := Vector2(base.x - lip.x, base.z - lip.z)
	var total := flat.length()
	var dir := flat / total
	var step := 0.5
	# 1) the ground profile along the centre line
	var ss: Array[float] = []
	var hs: Array[float] = []
	var s := -2.0
	while s <= total + 0.01:
		var hgt := _height(lip.x + dir.x * s, lip.z + dir.y * s)
		if is_nan(hgt):
			hgt = lerpf(lip.y, base.y, clampf(s / total, 0.0, 1.0))
		ss.append(s)
		hs.append(hgt)
		s += step
	# 2) the edge: the first place the ground drops more than 1 m per half metre
	var edge := ss.size() - 1
	for i in range(4, ss.size() - 1):
		if hs[i + 1] - hs[i] < -1.0:
			edge = i
			break
	# 3) where the falling water meets the pool: the first point past the edge below the pool surface
	var land := ss.size() - 1
	for i in range(edge + 1, ss.size()):
		if hs[i] < base.y - 0.3:
			land = i
			break
	var ys: Array[float] = []
	for i in ss.size():
		var y := 0.0
		if i <= edge:
			# rapids: from the stream's level at the lip down onto the chute floor over the first 8 m
			y = lerpf(lip.y, hs[i] + 0.25, smoothstep(0.0, 8.0, ss[i]))
		elif i <= land:
			var y_edge := hs[edge] + 0.25
			var u := (ss[i] - ss[edge]) / maxf(ss[land] - ss[edge], 0.01)
			y = maxf(y_edge - (y_edge - (base.y - 0.2)) * u * u, hs[i] + 0.2)
		else:
			break
		ys.append(y)
	stats["waterfall"] = "rapids to %.1f m, then a drop from %.1f to %.1f m over %.1f m" % [ss[edge], hs[edge], base.y, ss[land] - ss[edge]]
	# 4) the ribbon
	var side := Vector3(-dir.y, 0.0, dir.x) * width * 0.5
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0xFFFFFFFF)
	var run := 0.0
	for i in ys.size() - 1:
		var pa := Vector3(lip.x + dir.x * ss[i], ys[i], lip.z + dir.y * ss[i])
		var pb := Vector3(lip.x + dir.x * ss[i + 1], ys[i + 1], lip.z + dir.y * ss[i + 1])
		var seg := pa.distance_to(pb)
		var quad: Array[Vector3] = [pa - side, pa + side, pb + side, pb - side]
		var uv: Array[Vector2] = [Vector2(0, run), Vector2(width, run), Vector2(width, run + seg), Vector2(0, run + seg)]
		run += seg
		for k: int in [0, 1, 2, 0, 2, 3, 0, 2, 1, 0, 3, 2]:     # both sides
			st.set_uv(uv[k])
			st.add_vertex(quad[k])
	st.generate_normals()
	return st.commit()


## The stream's water map runs on down the waterfall chute, so its mesh hung over the cliff (a white block
## above the falls, and water floating above the pool). Drop the stream triangles past the lip, in the chute
## and over the pool (not the stream below the pool): the waterfall ribbon is the water there.
func _cut_fall_chute(verts: PackedVector3Array, idx: PackedInt32Array, wf: Dictionary) -> PackedInt32Array:
	var lip := _v3(wf["lip"])
	var base := _v3(wf["base"])
	var a := Vector2(lip.x, lip.z)
	var b := Vector2(base.x, base.z)
	var reach := float(wf["width"]) + 6.0
	var span := a.distance_to(b)
	var dir := (b - a) / span
	var out := PackedInt32Array()
	var cut := 0
	for t in range(0, idx.size(), 3):
		var inside := false
		for k in 3:
			var v := verts[idx[t + k]]
			var p := Vector2(v.x, v.z)
			var u := (p - a).dot(dir) / span        # 0 at the lip, 1 at the pool
			var off := absf((p - a).dot(Vector2(-dir.y, dir.x)))
			if off < reach and u > 0.0 and u < 1.0 + 12.0 / span and v.y > base.y + 0.5:
				inside = true
				break
		if inside:
			cut += 1
			continue
		out.append(idx[t])
		out.append(idx[t + 1])
		out.append(idx[t + 2])
	stats["water_stream_cut_at_falls"] = cut
	return out


# --------------------------------------------------------------------------------------------- garage
func _garage(hub: Dictionary) -> void:
	var g := _group(scene_root, "Garage")
	var bld := _group(g, "Building")
	for b: Dictionary in hub["building"]:
		_instance(bld, b["file"], _v3(b["pos"]), float(b["rot_y"]))
	_bench(g, hub["bench"])
	var stn := _group(g, "Stations")
	for s: Dictionary in hub["stations"]:
		if String(s["file"]).ends_with("gazebo_holotable.glb"):
			continue   # the gazebo stands outside (see _outdoor)
		var inst := _instance(stn, s["file"], _v3(s["pos"]), float(s["rot_y"]))
		if s.has("scale"):
			inst.scale = _v3(s["scale"])
		if s.get("collision", "none") == "trimesh":
			_station_collision(inst, s["file"])
	var props := _group(g, "Props")
	var counts := {}
	for p: Dictionary in hub["props"]:
		var base := String(p["file"]).get_file().get_basename()
		counts[base] = int(counts.get(base, 0)) + 1
		var nm := base if counts[base] == 1 else "%s_%d" % [base, counts[base]]
		var inst := _instance(props, p["file"], _v3(p["pos"]), float(p["rot_y"]), nm)
		if p.get("collision", "none") == "convex":
			_prop_collision(inst, p["file"])
	# a few cushions tossed on the pit bench (like the reference)
	for c: Array in [[-2.9, -0.15, -1.8, 30.0], [3.7, -0.15, 0.6, -20.0], [-3.95, -0.15, 1.6, 60.0], [1.4, -0.15, -2.95, 10.0]]:
		_instance(props, "res://assets/props/prop_cushion_square.glb", Vector3(c[0], c[1], c[2]), c[3], "bench_cushion")
	stats["stations"] = stn.get_child_count()
	stats["props"] = props.get_child_count()
	var lights := _group(g, "Lights")
	var shadowed := 0
	for l: Dictionary in hub["lights"]:
		if l["group"] == "night_lights":
			continue
		var o := _omni(l)
		_add(lights, o, String(l["what"]).replace(" ", "_").replace(",", ""))
		if o.shadow_enabled:
			shadowed += 1
	stats["interior_lights"] = lights.get_child_count()
	stats["shadowed_interior_lights"] = shadowed
	_occluders(g)
	var batcher := Node3D.new()
	batcher.set_script(load("res://scripts/static_batcher.gd"))
	var srcs: Array[NodePath] = [NodePath("../Building"), NodePath("../Stations"), NodePath("../Props"), NodePath("../PitBench")]
	batcher.set("sources", srcs)
	_add(g, batcher, "Batched")
	# warm fill: inside the hangar the shadow side takes a warm lamp-lit tone instead of the sky's cool blue
	var probe := ReflectionProbe.new()
	probe.position = Vector3(0.0, 5.6, 0.0)
	probe.size = Vector3(28.6, 12.2, 26.6)
	probe.interior = true
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.ambient_mode = ReflectionProbe.AMBIENT_COLOR
	probe.ambient_color = Color(0.86, 0.68, 0.5)
	probe.ambient_color_energy = 0.5
	probe.intensity = 0.4
	probe.max_distance = 40.0
	probe.blend_distance = 1.5
	_add(g, probe, "WarmFill")
	var mk: Dictionary = hub["markers"]["voxelgi"]
	var vgi := VoxelGI.new()
	vgi.position = _v3(mk["pos"])
	vgi.size = _v3(mk["size"])
	vgi.subdiv = VoxelGI.SUBDIV_128
	_add(g, vgi, "VoxelGI")
	Polish.garage(self, g)   # polish (Oct 11): solid bot dock, interior culling


func _omni(l: Dictionary) -> OmniLight3D:
	var o := OmniLight3D.new()
	o.position = _v3(l["pos"])
	var c: Array = l["color"]
	o.light_color = Color(float(c[0]), float(c[1]), float(c[2]))
	o.light_energy = float(l["energy"])
	o.omni_range = float(l["range"])
	o.omni_attenuation = float(l["attenuation"])
	o.shadow_enabled = bool(l["shadow"])
	o.omni_shadow_mode = OmniLight3D.SHADOW_DUAL_PARABOLOID
	o.shadow_bias = 0.08
	o.distance_fade_enabled = true
	o.distance_fade_begin = 70.0
	o.distance_fade_length = 15.0
	o.distance_fade_shadow = 24.0
	o.add_to_group(StringName(l["group"]), true)
	if l["group"] == "lamps":
		o.light_cull_mask = 0xFFFFF & ~OUTDOOR_BIT
		o.shadow_caster_mask = 0xFFFFF & ~OUTDOOR_BIT   # polish (Oct 11): outdoor things (mound, its plants) cast no lamp shadows
	return o


## A navigation mesh over the garage floor, pit, spiral stair and loft, so pets and cleaner bots find their
## way around furniture and up to the loft (the life scripts use it by themselves when it exists).
func _navigation() -> void:
	var nm := NavigationMesh.new()
	nm.geometry_parsed_geometry_type = NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	nm.geometry_collision_mask = 1
	nm.cell_size = 0.1
	nm.cell_height = 0.1
	nm.agent_radius = 0.2
	nm.agent_height = 1.2
	nm.agent_max_climb = 0.35
	nm.agent_max_slope = 45.0
	nm.filter_baking_aabb = AABB(Vector3(-14.2, -1.2, -13.2), Vector3(28.4, 6.4, 26.6))
	var src := NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(nm, src, phys)
	for ob: Array in nav_obstacles:
		var sh: Shape3D = ob[0]
		var xf: Transform3D = ob[1]
		if sh is ConcavePolygonShape3D:
			src.add_faces((sh as ConcavePolygonShape3D).get_faces(), xf)
		else:
			var dm := sh.get_debug_mesh()
			if dm:
				src.add_mesh(dm, xf)
	NavigationServer3D.bake_from_source_geometry_data(nm, src)
	stats["navmesh_polygons"] = nm.get_polygon_count()
	_save_res(nm, GEN + "hub_navmesh.res")
	var reg := NavigationRegion3D.new()
	reg.navigation_mesh = nm
	_add(scene_root.get_node("Garage") as Node3D, reg, "Navigation")
	# the baked mesh breaks in two places on the narrow spiral ramp: a chain of links along the helix keeps
	# the ground floor and the loft connected (r 1.0 around the stair's centre, height = angle / 112.5)
	var prev := Vector3.ZERO
	var a := -10.0
	var n := 0
	while a <= 450.0:
		var r := deg_to_rad(a)
		var p := Vector3(-11.0 + 1.0 * cos(r), maxf(a, 0.0) / 112.5, -4.5 - 1.0 * sin(r))
		if a >= 440.0:
			p = Vector3(-10.95, 4.0, -5.9)
		if a > -10.0:
			var link := NavigationLink3D.new()
			link.start_position = prev
			link.end_position = p
			link.bidirectional = true
			_add(reg, link, "stair_link")
			n += 1
		prev = p
		a += 30.0
	stats["stair_links"] = n


## Occlusion culling: the hangar's shell and the earth mound hide whatever is behind them (the jungle when
## you are inside; the trees behind the hill when you are in the clearing). Built from their collision faces.
func _occluders(parent: Node3D) -> void:
	var verts := PackedVector3Array()
	for f: String in ["res://assets/hub/hub_shell.glb", "res://assets/hub/hub_mound.glb"]:
		var inst := (load(f) as PackedScene).instantiate()
		for c: Node in inst.find_children("*", "CollisionShape3D", true, false):
			var cs := c as CollisionShape3D
			if cs.shape is ConcavePolygonShape3D:
				var xf := _rel(cs, inst)
				for v: Vector3 in (cs.shape as ConcavePolygonShape3D).get_faces():
					verts.append(xf * v)
		inst.free()
	if verts.is_empty():
		return
	var idx := PackedInt32Array()
	for i in verts.size():
		idx.append(i)
	var occ := ArrayOccluder3D.new()
	occ.set_arrays(verts, idx)
	_save_res(occ, GEN + "hub_occluder.res")
	var oi := OccluderInstance3D.new()
	oi.occluder = occ
	_add(parent, oi, "Occluder")
	stats["occluder_tris"] = int(idx.size() / 3.0)


## Trimesh collision from the station's main body mesh (stations come without collision).
func _station_collision(inst: Node3D, file: String) -> void:
	var bodies := ["_body", "terminal_console", "card_pedestal", "skill_tree_panel"]
	var target: MeshInstance3D = null
	var meshes: Array[MeshInstance3D] = []
	_meshes_under(inst, meshes)
	for mi: MeshInstance3D in meshes:
		for b: String in bodies:
			if String(mi.name).ends_with(b) or String(mi.name) == b:
				target = mi
	if target == null:
		return
	var shape_path := GEN + "collision/%s.res" % file.get_file().get_basename()
	var shape: Shape3D
	if ResourceLoader.exists(shape_path) and used_shape(shape_path):
		shape = load(shape_path)
	else:
		shape = target.mesh.create_trimesh_shape()
		_save_res(shape, shape_path)
		_shape_done[shape_path] = true
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	_add(inst, body, "collision")
	var cs := CollisionShape3D.new()
	cs.shape = shape
	cs.transform = _rel(target, inst)
	_add(body, cs, "shape")
	nav_obstacles.append([shape, inst.transform * cs.transform])


var _shape_done: Dictionary = {}
var nav_obstacles: Array = []     # [Shape3D, Transform3D] in hub space, for the navigation bake


func used_shape(p: String) -> bool:
	return _shape_done.has(p)


## Convex collision around the whole prop (all its meshes).
func _prop_collision(inst: Node3D, file: String) -> void:
	var shape_path := GEN + "collision/%s.res" % file.get_file().get_basename()
	var shape: Shape3D
	if used_shape(shape_path):
		shape = load(shape_path)
	else:
		var meshes: Array[MeshInstance3D] = []
		_meshes_under(inst, meshes)
		var pts := PackedVector3Array()
		for mi: MeshInstance3D in meshes:
			var xf := _rel(mi, inst)
			for s in mi.mesh.get_surface_count():
				var arr := mi.mesh.surface_get_arrays(s)
				for v: Vector3 in (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array):
					pts.append(xf * v)
		if pts.size() < 4:
			return
		var am := ArrayMesh.new()
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = pts
		am.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, arrays)
		shape = am.create_convex_shape(true, false)
		_save_res(shape, shape_path)
		_shape_done[shape_path] = true
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	_add(inst, body, "collision")
	var cs := CollisionShape3D.new()
	cs.shape = shape
	_add(body, cs, "shape")
	nav_obstacles.append([shape, inst.transform])


## The curved cushioned bench on the pit's second step (VISION: ~300 degrees, gap toward the door).
func _bench(parent: Node3D, b: Dictionary) -> void:
	var c := _v3(b["centre"])
	var r_in := float(b["r_in"])
	var r_out := float(b["r_out"])
	var seat_top := float(b["seat_top"])
	var back_top := float(b["back_top"])
	var gap_c := float(b["gap_centre_deg"])
	var gap := float(b["gap_deg"])
	var floor_y := c.y
	var a0 := gap_c + gap * 0.5
	var a1 := gap_c + 360.0 - gap * 0.5
	var frame := SurfaceTool.new()
	frame.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cush := SurfaceTool.new()
	cush.begin(Mesh.PRIMITIVE_TRIANGLES)
	var back := SurfaceTool.new()
	back.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pad_deg := 22.0
	var pads := int(ceil((a1 - a0) / pad_deg))
	var step := (a1 - a0) / float(pads)
	for i in pads:
		var s0 := a0 + step * i
		var s1 := s0 + step
		_arc_box(frame, c, r_in, r_out, floor_y, floor_y + 0.2, s0, s1, 4)
		_arc_box(cush, c, r_in + 0.03, r_out - 0.18, floor_y + 0.2, seat_top, s0 + 0.6, s1 - 0.6, 4)
		_arc_box(back, c, r_out - 0.2, r_out - 0.02, floor_y + 0.2, back_top, s0 + 0.6, s1 - 0.6, 4)
	var mesh := ArrayMesh.new()
	for pair: Array in [[frame, _toon(Color(0.24, 0.26, 0.3))], [cush, _toon(Color(0.74, 0.31, 0.2))], [back, _toon(Color(0.6, 0.24, 0.17))]]:
		var st: SurfaceTool = pair[0]
		st.generate_normals()
		st.commit(mesh)
		mesh.surface_set_material(mesh.get_surface_count() - 1, pair[1])
	_save_res(mesh, GEN + "pit_bench.res")
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	_add(parent, mi, "PitBench")
	var body := StaticBody3D.new()
	body.collision_mask = 0
	_add(mi, body, "collision")
	var cs := CollisionShape3D.new()
	var sh := mesh.create_trimesh_shape()
	_save_res(sh, GEN + "collision/pit_bench.res")
	cs.shape = sh
	_add(body, cs, "shape")
	nav_obstacles.append([sh, Transform3D.IDENTITY])


## A box bent along an arc (Blender angles: 0 = +X, -90 = toward the door). Flat-shaded facets.
func _arc_box(st: SurfaceTool, c: Vector3, r0: float, r1: float, y0: float, y1: float, a0: float, a1: float, seg_deg: float) -> void:
	st.set_smooth_group(0xFFFFFFFF)
	var n := maxi(1, int(ceil((a1 - a0) / seg_deg)))
	var pts: Array[Array] = []
	for i in n + 1:
		var a := deg_to_rad(lerpf(a0, a1, float(i) / float(n)))
		var dx := cos(a)
		var dz := -sin(a)
		pts.append([Vector3(c.x + r0 * dx, 0.0, c.z + r0 * dz), Vector3(c.x + r1 * dx, 0.0, c.z + r1 * dz)])
	for i in n:
		var am := deg_to_rad(lerpf(a0, a1, (float(i) + 0.5) / float(n)))
		var radial := Vector3(cos(am), 0.0, -sin(am))
		var i0: Vector3 = pts[i][0]
		var o0: Vector3 = pts[i][1]
		var i1: Vector3 = pts[i + 1][0]
		var o1: Vector3 = pts[i + 1][1]
		_quad(st, _y(i0, y1), _y(i1, y1), _y(o1, y1), _y(o0, y1), Vector3.UP)      # top
		_quad(st, _y(i0, y0), _y(i1, y0), _y(i1, y1), _y(i0, y1), -radial)        # inner face (toward the pit centre)
		_quad(st, _y(o1, y0), _y(o0, y0), _y(o0, y1), _y(o1, y1), radial)         # outer face
	var ra0 := deg_to_rad(a0)
	var ra1 := deg_to_rad(a1)
	var t0 := Vector3(-sin(ra0), 0.0, -cos(ra0))       # direction of growing angle
	var t1 := Vector3(-sin(ra1), 0.0, -cos(ra1))
	var e0i: Vector3 = pts[0][0]
	var e0o: Vector3 = pts[0][1]
	var e1i: Vector3 = pts[n][0]
	var e1o: Vector3 = pts[n][1]
	_quad(st, _y(e0o, y0), _y(e0i, y0), _y(e0i, y1), _y(e0o, y1), -t0)
	_quad(st, _y(e1i, y0), _y(e1o, y0), _y(e1o, y1), _y(e1i, y1), t1)


func _y(p: Vector3, y: float) -> Vector3:
	return Vector3(p.x, y, p.z)


## Adds a quad facing `out`. Godot's front faces wind clockwise seen from the front, so the triangle normal
## cross(b - a, c - a) must point away from `out`.
func _quad(st: SurfaceTool, a: Vector3, b: Vector3, cc: Vector3, d: Vector3, out: Vector3) -> void:
	var nrm := (b - a).cross(cc - a)
	var v: Array[Vector3] = [a, b, cc, a, cc, d]
	if nrm.dot(out) > 0.0:
		v = [a, cc, b, a, d, cc]
	for p: Vector3 in v:
		st.add_vertex(p)


# --------------------------------------------------------------------------------------------- outdoor
func _outdoor(hub: Dictionary) -> void:
	var g := _group(scene_root, "Outdoor")
	for s: Dictionary in hub["stations"]:
		if String(s["file"]).ends_with("gazebo_holotable.glb"):
			var pos := _v3(s["pos"])
			pos.y = _height(pos.x, pos.z)
			var inst := _instance(g, s["file"], pos, float(s["rot_y"]), "gazebo_holotable")
			_station_collision(inst, s["file"])
	var lights := _group(g, "NightLights")
	for l: Dictionary in hub["lights"]:
		if l["group"] != "night_lights":
			continue
		var o := _omni(l)
		o.distance_fade_begin = 120.0
		_add(lights, o, String(l["what"]).replace(" ", "_"))
	var gl := lights.get_child_count()
	stats["night_lights"] = gl
	var gp := MultiMeshInstance3D.new()
	gp.set_script(load("res://scripts/grass_patch.gd"))
	gp.material_override = _grass_material()
	gp.set("centre", Vector2(CLEARING.x, CLEARING.z))
	gp.set("radius", 38.0)
	gp.set("full_radius", 25.0)
	gp.set("keep_circles", PackedVector3Array([Vector3(-16.0, 38.0, 9.6)]))   # gazebo v2 (Oct 12): footprint + 3 m
	gp.set("keep_boxes", PackedVector4Array([Vector4(-17.0, -40.0, 17.0, 15.5), Vector4(-9.5, 13.0, 9.5, 16.5)]))
	gp.set("keep_paths", PackedVector2Array([Vector2(0, 13.6), Vector2(0, 26), Vector2(0, 26), Vector2(-9.96, 33.47),
		Vector2(-18, 26), Vector2(-48.7, 32.2), Vector2(18, 26), Vector2(48.6, 18.9)]))
	gp.set("keep_paths_width", PackedFloat32Array([1.1, 1.1, 2.6, 2.6]))
	gp.set("density_inner", 0.02)   # polish (Oct 11): the cream stone stays clean...
	gp.set("ramp_start", 19.5)      # polish (Oct 11): ...grass thickens at its mossy edge
	gp.visibility_range_end = 70.0
	gp.layers = OUTDOOR_BIT
	_add(g, gp, "ClearingGrass")
	# terrain must be assigned after both are in the scene: a NodePath-free Node reference
	gp.set("terrain", scene_root.get_node("Terrain/Terrain3D"))


func _grass_material() -> ShaderMaterial:
	var m: ShaderMaterial = (load("res://look/anima_world/grass_jungle.tres") as ShaderMaterial).duplicate()
	m.set_shader_parameter("match_ground", false)
	m.set_shader_parameter("root_color", Color(0.2, 0.52, 0.24))
	m.set_shader_parameter("tip_color", Color(0.62, 0.9, 0.32))
	m.set_shader_parameter("fade_start", 40.0)
	m.set_shader_parameter("fade_end", 62.0)
	return _save_res(m, GEN + "grass_clearing.tres") as ShaderMaterial


# --------------------------------------------------------------------------------------------- flora
func _flora() -> void:
	FloraChunk.clear_cache()
	mat_ink = (load(TOON) as ShaderMaterial).duplicate()
	mat_ink.set_shader_parameter("albedo", Color(1, 1, 1))
	mat_ink.set_shader_parameter("use_vertex_color", true)
	mat_ink.next_pass = (mat_ink.next_pass as ShaderMaterial).duplicate()
	mat_ink.next_pass.set_shader_parameter("outline_px", 3.0)
	_save_res(mat_ink.next_pass, FLORA_MAT + "flora_ink_outline.tres")
	_save_res(mat_ink, FLORA_MAT + "flora_ink.tres")
	mat_plain = mat_ink.duplicate()
	mat_plain.next_pass = null
	_save_res(mat_plain, FLORA_MAT + "flora_plain.tres")
	mat_glow = ShaderMaterial.new()
	mat_glow.shader = load("res://assets/flora/materials/flora_glow_vcol.gdshader")
	_save_res(mat_glow, FLORA_MAT + "flora_glow.tres")
	var fl := _group(scene_root, "Flora")
	var near: Dictionary = _json("res://data/flora_near.json")
	var jungle: Dictionary = _json("res://data/flora_jungle.json")
	var near_rows := _snap(near["plants"], true)
	var jungle_rows := _snap(jungle["plants"], false)
	stats["flora_near"] = near_rows.size()
	stats["flora_jungle"] = jungle_rows.size()
	_chunks(fl, "near", near_rows)
	_chunks(fl, "jungle", jungle_rows)
	Polish.flora(self, fl)   # polish (Oct 11): pebbles, rim tufts, river-bank reeds, rocks, sandbars, lily pads


## Snaps plants to the ground: Terrain3D's height, or the building/mound collision when that is the top
## surface close above it. Returns [species, Vector3, rot, scale].
func _snap(list: Array, use_hub: bool) -> Array:
	var out: Array = []
	var dropped := 0
	for e: Dictionary in list:
		var sp: String = e["s"]
		var p: Array = e["p"]
		var x := float(p[0])
		var z := float(p[2])
		var h := _height(x, z)
		var hub_hit := _ray_down(x, z) if use_hub else NAN
		if is_nan(h):
			if is_nan(hub_hit):
				dropped += 1
				_why("no ground (hole)", x, z)
				continue
			h = 0.0      # inside the garage's terrain hole: the mound or building surface decides
		var y := h
		if use_hub:
			var hit := hub_hit
			var snap: String = e.get("snap", "terrain")
			var in_building := x > -16.5 and x < 16.5 and z > -15.5 and z < 15.5
			if not is_nan(hit):
				if snap == "mound" and hit > h + 0.05:
					y = hit
				elif hit > h + 0.05 and hit < h + 1.6:
					y = hit
				elif hit > h + 1.6 and in_building:
					dropped += 1
					_why("under a roof", x, z)
					continue
			elif snap == "mound" and in_building:
				dropped += 1
				_why("mound missing", x, z)
				continue
		var sink := 0.12 if sp.begins_with("tree_") else (0.0 if sp.begins_with("path_stone") else 0.03)
		if use_hub and Polish.pokes_inside(sp, Vector3(x, y - sink, z), float(e["r"]), float(e["k"])):   # polish (Oct 11): nothing through the vault
			dropped += 1
			_why("pokes into the hangar", x, z)
			continue
		out.append([sp, Vector3(x, y - sink, z), float(e["r"]), float(e["k"]) * Polish.tree_scale(sp, x, z, use_hub, e.get("snap", "terrain"))])   # polish (Oct 11): tree heights
	stats["dropped_%s" % ("near" if use_hub else "jungle")] = dropped
	return out


var why_dropped: Dictionary = {}
func _why(reason: String, x: float, z: float) -> void:
	if not why_dropped.has(reason):
		why_dropped[reason] = [0, []]
	why_dropped[reason][0] += 1
	if why_dropped[reason][1].size() < 6:
		why_dropped[reason][1].append([snappedf(x, 0.1), snappedf(z, 0.1)])
	stats["dropped_why"] = why_dropped


func _class_of(sp: String) -> String:
	if sp.begins_with("tree_"):
		return "tree"
	if sp == "grass_tuft":
		return "grass"
	if sp.begins_with("shrub_") or sp.begins_with("fern_") or sp.begins_with("plant_broadleaf") or sp.begins_with("root_surface"):
		return "under"
	if sp.begins_with("rock_medium") or sp in ["boulder_round", "boulder_flat", "boulder_tall", "boulder_split_glow"]:
		return "rock"
	return "small"


func _chunks(parent: Node3D, set_name: String, rows: Array) -> void:
	var group := _group(parent, set_name.capitalize())
	var by: Dictionary = {}
	for r: Array in rows:
		var sp: String = r[0]
		if not by.has(sp):
			by[sp] = []
		(by[sp] as Array).append(r)
	var nodes := 0
	for sp: String in by:
		var cls := _class_of(sp)
		var cfg: Dictionary = CLASS[cls]
		var chunks: Dictionary = {}
		for r: Array in by[sp]:
			var p: Vector3 = r[1]
			var d := Vector2(p.x - CLEARING.x, p.z - CLEARING.z).length()
			var size: float = cfg["chunk"] if d < float(cfg["outer_from"]) else cfg["outer_chunk"]
			var ci := int(floor((p.x - CLEARING.x) / size + 0.5))
			var cj := int(floor((p.z - CLEARING.z) / size + 0.5))
			var key := "%d:%d,%d" % [int(size), ci, cj]
			var cx := CLEARING.x + float(ci) * size
			var cz := CLEARING.z + float(cj) * size
			if not chunks.has(key):
				chunks[key] = []
			(chunks[key] as Array).append([snappedf(p.x - cx, 0.01), snappedf(p.y, 0.01), snappedf(p.z - cz, 0.01),
				snappedf(float(r[2]), 0.1), snappedf(float(r[3]), 0.001)])
		var path := FLORA_DATA + "%s_%s.json" % [set_name, sp]
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_string(JSON.stringify({"species": sp, "set": set_name, "class": cls,
			"note": "chunk key = size:i,j; chunk centre = origin + (i, j) * size; rows = [x, y, z, turn_deg, scale] relative to the centre",
			"origin": [CLEARING.x, CLEARING.z], "chunks": chunks}))
		f.close()
		var fm: Dictionary = _flora_mesh(sp)
		if fm.is_empty():
			continue
		var sg := _group(group, sp)
		for key: String in chunks:
			var head := key.split(":")
			var size := float(head[0])
			var parts := head[1].split(",")
			var centre := Vector3(CLEARING.x + float(parts[0]) * size, 0.0, CLEARING.z + float(parts[1]) * size)
			var nm := "c%d_%s_%s" % [int(size), parts[0], parts[1]]
			var outer := size > float(cfg["chunk"])
			# a chunk is drawn while its centre is within `end` + half its diagonal of the camera
			var half_diag := size * 0.7071
			if cls == "tree":
				var near_end: float = float(cfg["near_end"])
				var far_end: float = float(cfg["far_end"]) + (half_diag - 90.0)
				if outer:
					var nf := _chunk_node(sg, nm, fm["far"], path, key, centre, 0.0, far_end, false, fm)
					nf.lod_bias = 0.8
					nodes += 1
				else:
					var n1 := _chunk_node(sg, nm, fm["near"], path, key, centre, 0.0, near_end, true, fm)
					n1.visibility_range_end_margin = 4.0
					# beyond near_end a tree's shadow cannot reach the 150 m sun-shadow range: no shadow pass
					var n2 := _chunk_node(sg, nm + "_far", fm["far"], path, key, centre, near_end, far_end, false, {})
					n2.visibility_range_begin_margin = 4.0
					n2.lod_bias = 0.8
					nodes += 2
			else:
				var shadow := set_name == "near" and cls != "grass"
				var end: float = float(cfg["end"]) + (half_diag - 45.0)
				_chunk_node(sg, nm, fm["near"], path, key, centre, 0.0, end, shadow, fm)
				nodes += 1
		stats["%s_%s" % [set_name, sp]] = (by[sp] as Array).size()
	stats["flora_nodes_" + set_name] = nodes


func _chunk_node(parent: Node3D, nm: String, mesh: Mesh, data_path: String, key: String, centre: Vector3,
		begin: float, end: float, shadow: bool, fm: Dictionary) -> FloraChunk:
	var fc := FloraChunk.new()
	fc.position = centre
	fc.data_file = data_path
	fc.chunk_key = key
	fc.plant_mesh = mesh
	fc.visibility_range_begin = begin
	fc.visibility_range_end = end
	fc.visibility_range_end_margin = 2.0
	fc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	fc.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	fc.layers = OUTDOOR_BIT
	if fm.has("shape"):
		fc.collision_shape = fm["shape"]
		fc.collision_offset = fm["shape_xform"]
	_add(parent, fc, nm)
	return fc


## One plant model merged into a few surfaces: inked toon parts (one surface, colour in the vertices),
## plain toon parts, glows (one surface) and each leaf-card material. Plus its collider, if it has one.
func _flora_mesh(sp: String) -> Dictionary:
	if flora_meshes.has(sp):
		return flora_meshes[sp]
	var path := "res://assets/flora/%s.glb" % sp
	if not ResourceLoader.exists(path):
		flora_meshes[sp] = {}
		return {}
	var inst := (load(path) as PackedScene).instantiate()
	var meshes: Array[MeshInstance3D] = []
	_meshes_under(inst, meshes)
	var groups: Dictionary = {}       # key -> {"mat": Material, "v","n","uv","c","i"}
	var order: Array[String] = []
	for mi: MeshInstance3D in meshes:
		if mi.mesh == null:
			continue
		var xf := _rel(mi, inst)
		var nxf := xf.basis.inverse().transposed()
		for s in mi.mesh.get_surface_count():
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
				var albedo := al as Color if al is Color else Color(0.8, 0.8, 0.8)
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
					"uv": PackedVector2Array(), "c": PackedColorArray(), "i": PackedInt32Array(), "has_uv": false}
				order.append(key)
			var grp: Dictionary = groups[key]
			var arr := mi.mesh.surface_get_arrays(s)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var uvs: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if arr[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
			var cols: PackedColorArray = arr[Mesh.ARRAY_COLOR] if arr[Mesh.ARRAY_COLOR] != null else PackedColorArray()
			var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if arr[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var base := (grp["v"] as PackedVector3Array).size()
			var gv: PackedVector3Array = grp["v"]
			var gn: PackedVector3Array = grp["n"]
			var guv: PackedVector2Array = grp["uv"]
			var gc: PackedColorArray = grp["c"]
			var gi: PackedInt32Array = grp["i"]
			for k in verts.size():
				gv.append(xf * verts[k])
				gn.append((nxf * (norms[k] if k < norms.size() else Vector3.UP)).normalized())
				guv.append(uvs[k] if k < uvs.size() else Vector2.ZERO)
				if key.begins_with("mat:"):
					gc.append(cols[k] if k < cols.size() else Color(1, 1, 1, 1))
				else:
					gc.append(vcol)
			if uvs.size() > 0:
				grp["has_uv"] = true
			if idx.size() == 0:
				for k in verts.size():
					gi.append(base + k)
			else:
				for k in idx.size():
					gi.append(base + idx[k])
			grp["v"] = gv
			grp["n"] = gn
			grp["uv"] = guv
			grp["c"] = gc
			grp["i"] = gi
	var near := _build_mesh(sp, groups, order, false)
	var far := _build_mesh(sp, groups, order, true)
	var out := {"near": near, "far": far}
	# collider (first collision shape in the model)
	for c: Node in inst.find_children("*", "CollisionShape3D", true, false):
		var cs := c as CollisionShape3D
		if cs.shape:
			var sh: Shape3D = cs.shape.duplicate()
			_save_res(sh, FLORA_MESH + sp + "_collider.res")
			out["shape"] = sh
			out["shape_xform"] = _rel(cs, inst)
			break
	var tris := 0
	for s in near.get_surface_count():
		tris += int((near.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0)
	stats["mesh_" + sp] = "%d surfaces (%d far), %d tris" % [near.get_surface_count(), far.get_surface_count(), tris]
	inst.free()
	flora_meshes[sp] = out
	return out


var _saved_mats: Dictionary = {}


## Builds the merged mesh with LODs. far = true: the inked and plain parts become one plain surface.
func _build_mesh(sp: String, groups: Dictionary, order: Array[String], far: bool) -> ArrayMesh:
	var im := ImporterMesh.new()
	var mat_n := 0
	var keys: Array[String] = []
	for key: String in order:
		keys.append(key)
	if far and groups.has("ink") and groups.has("plain"):
		var a: Dictionary = groups["ink"]
		var b: Dictionary = groups["plain"]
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
		for k in bi.size():
			mi.append(base + bi[k])
		var merged := {"mat": null, "v": mv, "n": mn, "uv": muv, "c": mc, "i": mi}
		groups = groups.duplicate()
		groups["plain"] = merged
		keys.erase("ink")
	for key: String in keys:
		var grp: Dictionary = groups[key]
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
						var dup := km.duplicate()
						_save_res(dup, FLORA_MAT + mkey + ".tres")
						_saved_mats[mkey] = dup
					m = _saved_mats[mkey]
					mat_n += 1
		if far and m == mat_ink:
			m = mat_plain
		m = Polish.tree_material(self, sp, m)   # polish (Oct 11): a crown colour per tree
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, m, key)
	im.generate_lods(25.0, 60.0, [])
	var mesh := im.get_mesh()
	_save_res(mesh, FLORA_MESH + sp + ("_far.res" if far else ".res"))
	return mesh


# --------------------------------------------------------------------------------------------- life
func _wrapped(file: String, moving: PackedStringArray, still: PackedStringArray, range_end: float = 45.0) -> PackedScene:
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
	return load(path) as PackedScene


func _life(life: Dictionary, hub: Dictionary) -> void:
	var g := _group(scene_root, "Life")
	var ld := Node.new()
	ld.set_script(load("res://life/life_director.gd"))
	ld.set("radius_overrides", {"terminal": 4.5})
	_add(g, ld, "LifeDirector")
	# door: coming home
	var door := Node3D.new()
	door.position = _v3(hub["markers"]["door_trigger"]["pos"])
	_add(g, door, "DoorTrigger")
	var t := ProximityTrigger.new()
	t.kind = "door"
	t.radius = 3.0
	t.door_mode = true
	t.outside_direction = Vector3(0, 0, 1)
	t.cooldown = 20.0
	_add(door, t, "Talk")
	# pets
	var pets := _group(g, "Pets")
	var perch := _group(g, "PetPerches")
	for pp: Variant in hub["markers"]["pet_perch"]:
		var m := Marker3D.new()
		m.position = _v3(pp)
		m.add_to_group(&"pet_perch", true)
		_add(perch, m, "perch")
	for p: Dictionary in life["pets"]:
		var pet := Node3D.new()
		pet.set_script(load("res://life/pet.gd"))
		pet.position = _v3(p["pos"])
		pet.rotation_degrees.y = float(p["rot_y"])
		pet.set("kind", "pet")
		pet.set("follow_player", bool(p["follow"]))
		pet.set("greet_at_door", bool(p["follow"]))
		pet.set("home_is_spawn", false)
		pet.set("home_position", _v3(p["home"]))
		pet.set("home_radius", float(p["home_radius"]))
		if not bool(p["follow"]):
			pet.set("perch_chance", 0.0)
		var nm := String(p["file"]).get_file().get_basename()
		_add(pets, pet, nm)
		_instance(pet, p["file"], Vector3.ZERO, 0.0, "model")
		_view_range(pet, 70.0, false, p["file"])
	# cleaner bots and their dirty spots
	var bots := _group(g, "Bots")
	var spots := _group(g, "DirtySpots")
	for s: Variant in life["dirty_spots"]:
		var m := Marker3D.new()
		m.position = _v3(s)
		m.add_to_group(&"dirty_spots", true)
		_add(spots, m, "spot")
	for b: Dictionary in life["bots"]:
		var bot := Node3D.new()
		bot.set_script(load("res://life/cleaner_bot.gd"))
		bot.position = _v3(b["pos"])
		bot.rotation_degrees.y = float(b["rot_y"])
		bot.set("kind", b["kind"])
		bot.set("dock_pad", int(b["pad"]))
		bot.set("work_center_is_spawn", false)
		bot.set("work_center", Vector3.ZERO)
		bot.set("work_radius", 11.0)
		bot.set("avoid_center", Vector3(0, 0, 1))
		bot.set("avoid_radius", 5.6)
		_add(bots, bot, String(b["file"]).get_file().get_basename())
		_instance(bot, b["file"], Vector3.ZERO, 0.0, "body")
		var ca := Node.new()
		ca.set_script(load("res://scripts/creature_anim.gd"))
		ca.set("moving_clips", PackedStringArray(["move"]))
		ca.set("still_clips", PackedStringArray(["idle"]))
		_add(bot, ca, "CreatureAnim")
		_view_range(bot, 70.0, false, b["file"])
	# flyers
	var flyers := _group(g, "Flyers")
	var rng := RandomNumberGenerator.new()
	rng.seed = 1011
	for f: Dictionary in life["flyers"]:
		var centre := _v3(f["centre"])
		var size := _v3(f["size"])
		for i in int(f["count"]):
			var fly := Node3D.new()
			fly.set_script(load("res://life/flyer.gd"))
			fly.set("style", 0 if f["style"] == "jelly" else 1)
			fly.set("volume_center", centre)
			fly.set("volume_size", size)
			fly.set("speed", float(f["speed"]))
			fly.set("sway_amount", 0.12)
			fly.set("rng_seed", 100 + i + int(centre.x * 10.0))
			fly.position = centre + Vector3(rng.randf_range(-0.4, 0.4) * size.x, rng.randf_range(-0.4, 0.4) * size.y, rng.randf_range(-0.4, 0.4) * size.z)
			_add(flyers, fly, String(f["file"]).get_file().get_basename())
			_instance(fly, f["file"], Vector3.ZERO, 0.0, "model")
			var ca := Node.new()
			ca.set_script(load("res://scripts/creature_anim.gd"))
			if f["style"] == "jelly":
				ca.set("moving_clips", PackedStringArray(["swim"]))
				ca.set("still_clips", PackedStringArray(["swim"]))
			else:
				ca.set("moving_clips", PackedStringArray(["swim"]))
				ca.set("still_clips", PackedStringArray(["idle"]))
				ca.set("alternate", true)
			_add(fly, ca, "CreatureAnim")
			var big := String(f["file"]).contains("skyray")
			_view_range(fly, 260.0 if big else 170.0, big, f["file"])
	stats["flyers"] = flyers.get_child_count()
	# herds of small critters (one node moves them all)
	var herds := _group(g, "Herds")
	for h: Dictionary in life["herds"]:
		var hm := Node3D.new()
		hm.set_script(load("res://life/herd_manager.gd"))
		var c := _v3(h["centre"])
		c.y = _height(c.x, c.z)
		hm.position = c
		hm.set("count", int(h["count"]))
		hm.set("critter_scene", _wrapped(h["file"], PackedStringArray([h["anim"], "walk"]), PackedStringArray(["idle"])))
		hm.set("area_radius", float(h["radius"]))
		var sp: Array = h["speed"]
		hm.set("speed", Vector2(float(sp[0]), float(sp[1])))
		hm.set("rest_at_night", true)
		hm.set("ground_ray_up", 3.0)
		_add(herds, hm, String(h["file"]).get_file().get_basename())
	# beasts: each one a Wanderer around its herd's home
	var beasts := _group(g, "Beasts")
	var n_beasts := 0
	for b: Dictionary in life["beasts"]:
		var home := _v3(b["home"])
		for i in int(b["count"]):
			var a := rng.randf() * TAU
			var r := rng.randf_range(0.0, float(b["radius"]) * 0.6)
			var p := home + Vector3(cos(a) * r, 0.0, sin(a) * r)
			p.y = _height(p.x, p.z)
			var w := _wanderer("creature", p, float(b["radius"]), float(b["walk"]), float(b["run"]), float(b["flee"]))
			w.set("home_is_spawn", false)
			w.set("home_position", Vector3(home.x, p.y, home.z))
			w.rotation_degrees.y = rng.randf() * 360.0
			_add(beasts, w, String(b["file"]).get_file().get_basename())
			_instance(w, b["file"], Vector3.ZERO, 0.0, "model")
			_view_range(w, 160.0, true, b["file"])
			n_beasts += 1
	stats["beasts"] = n_beasts
	# the giant mossback
	var gd: Dictionary = life["giant"]
	var gh := _v3(gd["home"])
	gh.y = _height(gh.x, gh.z)
	var giant := _wanderer("creature", gh, float(gd["radius"]), float(gd["walk"]), float(gd["walk"]), 0.0)
	giant.rotation_degrees.y = float(gd["rot_y"])
	giant.set("auto_trigger", false)
	giant.set("step_height", 1.2)
	giant.set("probe_height", 1.6)
	giant.set("look_ahead", 4.5)
	giant.set("look_radius", 0.0)
	giant.set("idle_time", Vector2(4.0, 12.0))
	giant.set("wander_distance", Vector2(3.0, 7.0))
	giant.set("turn_speed", 0.8)
	_add(g, giant, "GiantMossback")
	_instance(giant, gd["file"], Vector3.ZERO, 0.0, "model")
	_view_range(giant, 500.0, true, gd["file"])
	# visitors near the gazebo
	var vis := _group(g, "Visitors")
	for v: Dictionary in life["visitors"]:
		var hp := _v3(v["home"])
		hp.y = _height(hp.x, hp.z)
		var w := _wanderer("npc", hp, float(v["radius"]), float(v["walk"]), float(v["walk"]) * 1.6, 0.0)
		w.set("sleeps_at_night", false)
		w.set("look_radius", 4.0)
		w.rotation_degrees.y = rng.randf() * 360.0
		_add(vis, w, String(v["file"]).get_file().get_basename())
		_instance(w, v["file"], Vector3.ZERO, 0.0, "model")
		_view_range(w, 120.0, true, v["file"])
	# night life: crawlers at the violet cracks, the door and the clearing edge
	var nl := Node3D.new()
	nl.set_script(load("res://life/night_life.gd"))
	var scenes: Array[PackedScene] = []
	for f: String in ["night_skitterling", "night_lanternmite", "night_veilcrawler"]:
		scenes.append(_wrapped("res://assets/creatures/%s.glb" % f, PackedStringArray(["walk"]), PackedStringArray(["walk", "idle"]), 40.0))
	nl.set("scenes", scenes)
	nl.set("count", 16)
	_add(g, nl, "NightLife")
	for s: Dictionary in life["night_spawns"]:
		var m := Marker3D.new()
		var p := _v3(s["pos"])
		if s.get("snap", false):
			p.y = _height(p.x, p.z) + 0.02
			if is_nan(p.y):
				m.free()
				continue    # no ground there (the garage's terrain hole)
		m.position = p
		var up := _v3(s["up"]).normalized()
		if up.distance_to(Vector3.UP) > 0.01:
			# rotate the marker so its up axis points along `up` (wall crawlers)
			var axis := Vector3.UP.cross(up).normalized()
			m.basis = Basis(axis, Vector3.UP.angle_to(up))
		m.add_to_group(&"night_spawn", true)
		_add(nl, m, "spawn")


func _view_range(parent: Node, range_end: float, shadows: bool, file: String = "") -> void:
	var v := Node.new()
	v.set_script(load("res://scripts/view_range.gd"))
	v.set("range_end", range_end)
	v.set("cast_shadows", shadows)
	if file != "":
		v.set("mesh_swaps", _merged_creature(file))
	_add(parent, v, "ViewRange")


var _creature_cache: Dictionary = {}


## A creature's skinned meshes with their flat colours merged: inked parts in one surface (colour in the
## vertices), plain parts in another, glows in a third. Bones and weights are kept, so clips play as before.
func _merged_creature(file: String) -> Dictionary:
	if _creature_cache.has(file):
		return _creature_cache[file]
	var out: Dictionary = {}
	var inst := (load(file) as PackedScene).instantiate()
	var meshes: Array[MeshInstance3D] = []
	_meshes_under(inst, meshes)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/creatures/merged/"))
	for mi: MeshInstance3D in meshes:
		if mi.mesh == null or mi.mesh.get_surface_count() < 3 or not (mi.mesh is ArrayMesh):
			continue
		if (mi.mesh as ArrayMesh).get_blend_shape_count() > 0:
			continue
		var groups: Dictionary = {}
		var order: Array[String] = []
		var flags := 0
		var ok := true
		for s in mi.mesh.get_surface_count():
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
			var albedo := al as Color if al is Color else Color(0.8, 0.8, 0.8)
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
				for _k in sv.size():
					col.append(c)
				if src[Mesh.ARRAY_BONES] != null:
					has_bones = true
					var b: Variant = src[Mesh.ARRAY_BONES]
					if b is PackedInt32Array:
						bones.append_array(b)
					else:
						for f: float in (b as PackedFloat32Array):
							bones.append(int(f))
					weights.append_array(src[Mesh.ARRAY_WEIGHTS])
				var si: PackedInt32Array = src[Mesh.ARRAY_INDEX] if src[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
				if si.is_empty():
					for k in sv.size():
						idx.append(base + k)
				else:
					for k in si.size():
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
		var path := "res://assets/creatures/merged/%s_%s.res" % [file.get_file().get_basename(), String(mi.name)]
		_save_res(am, path)
		out[String(mi.name)] = am
		stats["creature_merge_" + file.get_file().get_basename()] = "%d -> %d surfaces" % [mi.mesh.get_surface_count(), am.get_surface_count()]
	inst.free()
	_creature_cache[file] = out
	return out


func _wanderer(kind: String, pos: Vector3, radius: float, walk: float, run: float, flee: float) -> Node3D:
	var w := Node3D.new()
	w.set_script(load("res://life/wanderer.gd"))
	w.position = pos
	w.set("kind", kind)
	w.set("home_radius", radius)
	w.set("walk_speed", walk)
	w.set("run_speed", run)
	w.set("flee_radius", flee)
	w.set("use_navigation", false)
	return w


# --------------------------------------------------------------------------------------------- player
func _player(hub: Dictionary) -> void:
	var p := CharacterBody3D.new()
	p.set_script(load("res://scripts/player.gd"))
	var sp: Dictionary = hub["markers"]["player_spawn"]
	p.position = _v3(sp["pos"]) + Vector3(0, 0.05, 0)
	p.rotation_degrees.y = 0.0
	_add(scene_root, p, "Player")


# --------------------------------------------------------------------------------------------- save
func _save() -> void:
	var ps := PackedScene.new()
	var err := ps.pack(scene_root)
	if err != OK:
		push_error("BUILD pack failed %d" % err)
		return
	err = ResourceSaver.save(ps, OUT_SCENE)
	if err != OK:
		push_error("BUILD save failed %d" % err)
		return
	var count := _count(scene_root)
	stats["scene_nodes"] = count
	print("BUILD saved %s (%d nodes)" % [OUT_SCENE, count])
	scene_root.free()


func _count(n: Node) -> int:
	var c := 1
	for k: Node in n.get_children():
		c += _count(k)
	return c
