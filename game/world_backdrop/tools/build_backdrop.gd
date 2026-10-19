# Builds a region's backdrop resources from the generator's raw arrays (Claude, Oct 11, 2026).
#
#   godot --headless --path <project> --script res://world_backdrop/tools/build_backdrop.gd -- \
#         --bin /abs/backdrop_<name>.bin --stats /abs/backdrop_<name>.json --config /abs/regions/<name>.json
#
# Writes (inside res://world_backdrop/):
#   meshes/backdrop_<name>.res     ArrayMesh, one surface, positions stored at full precision (no vertex
#                                  compression: the ring is 100 km wide and the seam must match to centimetres)
#   materials/backdrop_<name>.tres ShaderMaterial (backdrop_far.gdshader) with the region's toon settings
#   backdrop_<name>.tscn           WorldBackdrop (world_backdrop.gd) > Far (MeshInstance3D): drop it in at the
#                                  world origin
extends SceneTree

const DIR := "res://world_backdrop/"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var opt := {}
	for i in range(0, args.size() - 1):
		if args[i].begins_with("--"):
			opt[args[i].substr(2)] = args[i + 1]
	var ok := _build(opt)
	quit(0 if ok else 1)


func _build(opt: Dictionary) -> bool:
	var stats: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(opt["stats"]))
	var cfg: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(opt["config"]))
	var name: String = stats["name"]
	var nv: int = int(stats["vertices"])
	var nt: int = int(stats["triangles"])
	var f := FileAccess.open(opt["bin"], FileAccess.READ)
	if f == null:
		print("BUILD FAILED: cannot open ", opt["bin"])
		return false
	var pos := f.get_buffer(nv * 12).to_float32_array()
	var nrm := f.get_buffer(nv * 12).to_float32_array()
	var col := f.get_buffer(nv * 16).to_float32_array()
	var uv := f.get_buffer(nv * 8).to_float32_array()
	var uv2 := f.get_buffer(nv * 8).to_float32_array()
	var idx := f.get_buffer(nt * 12).to_int32_array()
	f.close()
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var U := PackedVector2Array()
	var U2 := PackedVector2Array()
	V.resize(nv)
	N.resize(nv)
	C.resize(nv)
	U.resize(nv)
	U2.resize(nv)
	for i in nv:
		V[i] = Vector3(pos[3 * i], pos[3 * i + 1], pos[3 * i + 2])
		N[i] = Vector3(nrm[3 * i], nrm[3 * i + 1], nrm[3 * i + 2])
		C[i] = Color(col[4 * i], col[4 * i + 1], col[4 * i + 2], col[4 * i + 3])
		U[i] = Vector2(uv[2 * i], uv[2 * i + 1])
		U2[i] = Vector2(uv2[2 * i], uv2[2 * i + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = V
	arrays[Mesh.ARRAY_NORMAL] = N
	arrays[Mesh.ARRAY_COLOR] = C
	arrays[Mesh.ARRAY_TEX_UV] = U
	arrays[Mesh.ARRAY_TEX_UV2] = U2
	arrays[Mesh.ARRAY_INDEX] = idx
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, 0)
	mesh.resource_name = "backdrop_" + name
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "meshes"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "materials"))
	var mesh_path := DIR + "meshes/backdrop_" + name + ".res"
	if ResourceSaver.save(mesh, mesh_path) != OK:
		print("BUILD FAILED: save mesh")
		return false

	var mat := ShaderMaterial.new()
	mat.shader = load(DIR + "backdrop_far.gdshader")
	var gp: Dictionary = cfg.get("godot", {}).get("material", {})
	for k: String in gp:
		var v: Variant = gp[k]
		if v is Array and (v as Array).size() == 3:
			v = Color(v[0], v[1], v[2])
		mat.set_shader_parameter(k, v)
	var mat_path := DIR + "materials/backdrop_" + name + ".tres"
	if ResourceSaver.save(mat, mat_path) != OK:
		print("BUILD FAILED: save material")
		return false

	var root := Node3D.new()
	root.name = "WorldBackdrop_" + name
	root.set_script(load(DIR + "world_backdrop.gd"))
	var rect: Array = stats["region_rect"]       # x0, x1, z0, z1
	root.set("terrain_rect", Rect2(rect[0], rect[2], float(rect[1]) - float(rect[0]), float(rect[3]) - float(rect[2])))
	var gs: Dictionary = cfg.get("godot", {}).get("scene", {})
	for k: String in gs:
		root.set(k, gs[k])
	root.set_meta("region", name)
	root.set_meta("about", "Distant world ring around the region (world_backdrop helper, Oct 11 2026): "
			+ str(nt) + " triangles, one draw call, outer radius " + str(stats["outer_radius_m"]) + " m")
	var mi := MeshInstance3D.new()
	mi.name = "Far"
	mi.mesh = load(mesh_path)
	mi.material_override = load(mat_path)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.ignore_occlusion_culling = true
	root.add_child(mi)
	mi.owner = root
	var ps := PackedScene.new()
	if ps.pack(root) != OK:
		print("BUILD FAILED: pack")
		return false
	var scene_path := DIR + "backdrop_" + name + ".tscn"
	if ResourceSaver.save(ps, scene_path) != OK:
		print("BUILD FAILED: save scene")
		return false
	print("BUILD OK ", name, ": ", nv, " vertices, ", nt, " triangles -> ", scene_path)
	root.free()
	return true
