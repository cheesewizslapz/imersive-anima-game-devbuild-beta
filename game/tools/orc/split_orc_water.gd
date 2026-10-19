extends Node
## Orc land water (world-build, Oct 14 2026): the lakes and creeks inside the orc land turn dark and toxic.
## Reads assets/generated/water8k_v10/water8k_v10.tscn (left untouched), splits every chunk's triangles by the orc land
## mask (data/world8k/maps/orc_land_mask_4m.png, 4 m cells, white = orc land), and writes a NEW scene
## water8k_v10_orc.tscn where the orc-land part of each chunk uses the toxic material. Prints ORCWATER lines.
const SRC := "res://assets/generated/water8k_v10/water8k_v10.tscn"
const OUT_DIR := "res://assets/generated/water8k_v10/orc/"
const MASK := "res://data/world8k/maps/orc_land_mask_4m.png"
var mask: Image

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	mask = Image.load_from_file(ProjectSettings.globalize_path(MASK))
	var lake_toxic := (load("res://assets/generated/water/water_oxbow.tres") as ShaderMaterial).duplicate() as ShaderMaterial
	lake_toxic.set_shader_parameter("shallow_color", Color(0.30, 0.27, 0.19))
	lake_toxic.set_shader_parameter("mid_color", Color(0.15, 0.12, 0.10))
	lake_toxic.set_shader_parameter("deep_color", Color(0.06, 0.045, 0.045))
	lake_toxic.set_shader_parameter("shallow_alpha", 0.92)
	lake_toxic.set_shader_parameter("reflect_amount", 0.12)
	lake_toxic.set_shader_parameter("foam_color", Color(0.74, 0.69, 0.42))
	lake_toxic.set_shader_parameter("highlight_color", Color(0.95, 0.45, 0.18))
	lake_toxic.set_shader_parameter("highlight_mid_color", Color(0.55, 0.22, 0.1))
	lake_toxic.set_shader_parameter("highlight_amount", 0.25)
	lake_toxic.set_shader_parameter("wave_speed", 0.25)
	lake_toxic.set_shader_parameter("toon_shadow_tint", Color(0.55, 0.5, 0.5))
	ResourceSaver.save(lake_toxic, OUT_DIR + "water_toxic_lake.tres")
	var rib_src: ShaderMaterial = load("res://assets/generated/water8k_v10/water_ribbon_mat.tres")
	var rib_toxic := rib_src.duplicate() as ShaderMaterial
	rib_toxic.set_shader_parameter("shallow", Color(0.32, 0.27, 0.18, 0.8))
	rib_toxic.set_shader_parameter("deep", Color(0.08, 0.06, 0.05, 0.95))
	rib_toxic.set_shader_parameter("foam", Color(0.72, 0.66, 0.40, 1.0))
	rib_toxic.set_shader_parameter("flow_speed", 0.6)
	ResourceSaver.save(rib_toxic, OUT_DIR + "water_toxic_ribbon.tres")
	lake_toxic = load(OUT_DIR + "water_toxic_lake.tres")
	rib_toxic = load(OUT_DIR + "water_toxic_ribbon.tres")
	var src: Node3D = (load(SRC) as PackedScene).instantiate()
	var root := Node3D.new()
	root.name = "Water8kV10Orc"
	var split := 0
	for c: Node in src.get_children():
		var mi := c as MeshInstance3D
		if mi == null:
			continue
		var m := mi.mesh as ArrayMesh
		var arr := m.surface_get_arrays(0)
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var ix: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		var keep := PackedInt32Array(); var orc := PackedInt32Array()
		for t in range(0, ix.size(), 3):
			var cen := (v[ix[t]] + v[ix[t + 1]] + v[ix[t + 2]]) / 3.0
			if _in_orc(cen.x, cen.z):
				orc.append_array([ix[t], ix[t + 1], ix[t + 2]])
			else:
				keep.append_array([ix[t], ix[t + 1], ix[t + 2]])
		var is_rib := String(mi.name).begins_with("rib_")
		if orc.is_empty():
			var dup := mi.duplicate() as MeshInstance3D
			root.add_child(dup)
			continue
		split += 1
		if not keep.is_empty():
			root.add_child(_make(arr, keep, m.surface_get_material(0), String(mi.name), mi))
		root.add_child(_make(arr, orc, rib_toxic if is_rib else lake_toxic, String(mi.name) + "_orc", mi))
	for n: Node in root.get_children():
		n.owner = root
	var ps := PackedScene.new()
	ps.pack(root)
	var err := ResourceSaver.save(ps, "res://assets/generated/water8k_v10/water8k_v10_orc.tscn")
	print("ORCWATER split chunks ", split, " save ", error_string(err))
	src.free()
	get_tree().quit()

func _in_orc(x: float, z: float) -> bool:
	var i := clampi(int((x + 4096.0) / 4.0), 0, 2047)
	var j := clampi(int((z + 4096.0) / 4.0), 0, 2047)
	return mask.get_pixel(i, j).r > 0.5

func _make(arr: Array, idx: PackedInt32Array, mat: Material, nm: String, like: MeshInstance3D) -> MeshInstance3D:
	var a := arr.duplicate()
	a[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	m.surface_set_material(0, mat)
	var p := OUT_DIR + nm + ".res"
	ResourceSaver.save(m, p)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = load(p)
	mi.cast_shadow = like.cast_shadow
	mi.layers = like.layers
	mi.gi_mode = like.gi_mode
	return mi
