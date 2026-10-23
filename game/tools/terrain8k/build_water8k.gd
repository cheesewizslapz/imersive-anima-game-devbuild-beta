extends Node
## Builds the new map's water (lakes + swamp, rivers, creeks) from _terrain_work/v7/water8k.bin into
## res://assets/generated/water8k/*.res and one scene water8k.tscn (instanced by hub_main under Terrain).
const SRC := "C:/LocalStudio/GameEngine/_terrain_work/v7/water8k.bin"
const OUT := "res://assets/generated/water8k/"
func _ready() -> void:
	var mats := {
		"lake": load("res://assets/generated/water/water_oxbow.tres"),
		"river": load("res://assets/generated/water/water_river.tres"),
		"creek": load("res://assets/generated/water/water_stream.tres")}
	var f := FileAccess.open(SRC, FileAccess.READ)
	var root := Node3D.new(); root.name = "Water8k"
	var n := 0; var tris := 0
	while f.get_position() < f.get_length():
		var kind := f.get_buffer(8).get_string_from_ascii().strip_edges()
		var rx := f.get_32(); var rz := f.get_32()
		if rx > 0x7fffffff: rx -= 0x100000000
		if rz > 0x7fffffff: rz -= 0x100000000
		var nv := f.get_32(); var ni := f.get_32()
		var vb := f.get_buffer(nv * 12).to_float32_array()
		var ib := f.get_buffer(ni * 4).to_int32_array()
		var verts := PackedVector3Array(); verts.resize(nv)
		var uvs := PackedVector2Array(); uvs.resize(nv)
		var nrm := PackedVector3Array(); nrm.resize(nv)
		for i in nv:
			var p := Vector3(vb[i * 3], vb[i * 3 + 1], vb[i * 3 + 2])
			verts[i] = p; uvs[i] = Vector2(p.x, p.z) / 16.0; nrm[i] = Vector3.UP
		var arr := []; arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = verts; arr[Mesh.ARRAY_NORMAL] = nrm; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_INDEX] = ib
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		am.surface_set_material(0, mats[kind])
		var nm := "%s_%d_%d" % [kind, rx, rz]
		ResourceSaver.save(am, OUT + nm + ".res")
		var mi := MeshInstance3D.new(); mi.name = nm
		mi.mesh = load(OUT + nm + ".res")
		mi.layers = 16; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		root.add_child(mi); mi.owner = root
		n += 1; tris += int(ni / 3.0)
	var ps := PackedScene.new(); ps.pack(root)
	var err := ResourceSaver.save(ps, OUT + "water8k.tscn")
	var rep := FileAccess.open("C:/LocalStudio/GameEngine/_terrain_work/v7/water_build_report.txt", FileAccess.WRITE)
	rep.store_line("WATER8K meshes %d triangles %d scene_save_err %d" % [n, tris, err]); rep.close()
	get_tree().quit()
