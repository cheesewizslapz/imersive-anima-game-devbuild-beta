extends Node
## Builds the v10 water (world-build, Oct 14 2026) from two files made in the cloud:
##   water8k.bin           lakes, ponds and the swamp: flat surfaces whose edges end under the ground
##   water8k_ribbons.bin   creeks and rivers: curved strips draped on the ground, banks fading out
## Writes one mesh per 1 km region and kind into OUT_DIR, plus water8k_v10.tscn holding them all.
## Run it as a scene (run_project with scenes/build_water_v10.tscn); it quits when done and prints WATERV10 lines.

const IN_DIR := "C:/LocalStudio/GameEngine/_terrain_work/v10b/"
const OUT_DIR := "res://assets/generated/water8k_v10/"
const LAKE_MAT := "res://assets/generated/water/water_oxbow.tres"     # the same lake look as v8
const RIBBON_SHADER := "res://shaders/water_ribbon.gdshader"


func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var root := Node3D.new()
	root.name = "Water8kV10"
	var lake_mat: Material = load(LAKE_MAT) if ResourceLoader.exists(LAKE_MAT) else _fallback_lake()
	var rib_mat := ShaderMaterial.new()
	rib_mat.shader = load(RIBBON_SHADER)
	ResourceSaver.save(rib_mat, OUT_DIR + "water_ribbon_mat.tres")
	rib_mat = load(OUT_DIR + "water_ribbon_mat.tres")
	var n_lake := _build_flat(IN_DIR + "water8k.bin", root, lake_mat)
	var n_rib := _build_ribbons(IN_DIR + "water8k_ribbons.bin", root, rib_mat)
	for c: Node in root.get_children():
		c.owner = root
	var ps := PackedScene.new()
	ps.pack(root)
	var err := ResourceSaver.save(ps, OUT_DIR + "water8k_v10.tscn")
	print("WATERV10 flat chunks %d, ribbon chunks %d, scene save %s" % [n_lake, n_rib, error_string(err)])
	get_tree().quit()


func _fallback_lake() -> Material:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.45, 0.75, 0.82)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.1
	return m


func _header(f: FileAccess) -> Dictionary:
	var kind := f.get_buffer(8).get_string_from_ascii().strip_edges()
	return {"kind": kind, "rx": f.get_32() as int, "rz": f.get_32() as int, "nv": f.get_32(), "ni": f.get_32()}


func _s32(v: int) -> int:
	return v - 4294967296 if v > 2147483647 else v


func _build_flat(path: String, root: Node3D, mat: Material) -> int:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("missing " + path)
		return 0
	var count := 0
	while f.get_position() < f.get_length():
		var h := _header(f)
		var verts := PackedVector3Array(); verts.resize(h["nv"])
		var vb := f.get_buffer(int(h["nv"]) * 12).to_float32_array()
		for i in int(h["nv"]):
			verts[i] = Vector3(vb[i * 3], vb[i * 3 + 1], vb[i * 3 + 2])
		var ib := f.get_buffer(int(h["ni"]) * 4).to_int32_array()
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		var norms := PackedVector3Array(); norms.resize(verts.size()); norms.fill(Vector3.UP)
		arr[Mesh.ARRAY_NORMAL] = norms
		var luv := PackedVector2Array(); luv.resize(verts.size())
		for i in verts.size():
			luv[i] = Vector2(verts[i].x, verts[i].z) / 16.0
		arr[Mesh.ARRAY_TEX_UV] = luv
		arr[Mesh.ARRAY_INDEX] = ib
		count += _save_chunk(arr, "%s_%d_%d" % [h["kind"], _s32(h["rx"]), _s32(h["rz"])], root, mat)
	return count


func _build_ribbons(path: String, root: Node3D, mat: Material) -> int:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("missing " + path)
		return 0
	var count := 0
	while f.get_position() < f.get_length():
		var h := _header(f)
		var nv := int(h["nv"])
		var vb := f.get_buffer(nv * 24).to_float32_array()        # x y z u fade size
		var verts := PackedVector3Array(); verts.resize(nv)
		var uvs := PackedVector2Array(); uvs.resize(nv)
		var cols := PackedColorArray(); cols.resize(nv)
		for i in nv:
			var k := i * 6
			verts[i] = Vector3(vb[k], vb[k + 1], vb[k + 2])
			uvs[i] = Vector2(vb[k + 3], float(i % 5) / 4.0)
			cols[i] = Color(vb[k + 5], 0.0, 0.0, vb[k + 4])
		var ib := f.get_buffer(int(h["ni"]) * 4).to_int32_array()
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts
		arr[Mesh.ARRAY_TEX_UV] = uvs
		arr[Mesh.ARRAY_COLOR] = cols
		var norms := PackedVector3Array(); norms.resize(nv); norms.fill(Vector3.UP)
		arr[Mesh.ARRAY_NORMAL] = norms
		arr[Mesh.ARRAY_INDEX] = ib
		count += _save_chunk(arr, "rib_%s_%d_%d" % [h["kind"], _s32(h["rx"]), _s32(h["rz"])], root, mat)
	return count


func _save_chunk(arr: Array, nm: String, root: Node3D, mat: Material) -> int:
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	m.surface_set_material(0, mat)
	var p := OUT_DIR + nm + ".res"
	if ResourceSaver.save(m, p) != OK:
		push_error("save failed " + p)
		return 0
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = load(p)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = 16
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	root.add_child(mi)
	return 1
