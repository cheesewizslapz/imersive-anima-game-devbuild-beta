extends Node
## Orc land plants (world-build, Oct 14 2026): turns night-kit props (burned trees, stumps, ash, obsidian, bones)
## into single plant meshes for the wild flora layer: res://assets/flora/meshes/orc_<name>.res (+ _far copy for trees).
## Run as a scene; prints ORCFLORA lines with each mesh's size, then quits.

const SRC := "res://assets/props_night/fire_seal_ice/"
const OUT := "res://assets/flora/meshes/"
const NAMES := ["burned_tree_tall", "burned_tree_snapped", "burned_stump", "ash_mound", "obsidian_boulder_a",
		"obsidian_boulder_b", "scorched_bones", "lava_crack_rock", "basalt_columns_cluster", "fumarole_vent"]
const TREES := ["burned_tree_tall", "burned_tree_snapped"]


func _ready() -> void:
	for n: String in NAMES:
		var ps: PackedScene = load(SRC + n + ".glb")
		if ps == null:
			print("ORCFLORA missing ", n)
			continue
		var root := ps.instantiate()
		var st_mesh := ArrayMesh.new()
		for mi_n: Node in root.find_children("*", "MeshInstance3D", true, false):
			var mi := mi_n as MeshInstance3D
			var xf := Transform3D.IDENTITY
			var p: Node = mi
			while p and p != root:
				if p is Node3D:
					xf = (p as Node3D).transform * xf
				p = p.get_parent()
			for s in mi.mesh.get_surface_count():
				var st := SurfaceTool.new()
				st.create_from(mi.mesh, s)
				var arr := st.commit_to_arrays()
				var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
				for k in v.size():
					v[k] = xf * v[k]
				arr[Mesh.ARRAY_VERTEX] = v
				if arr[Mesh.ARRAY_NORMAL] != null:
					var nn: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
					for k in nn.size():
						nn[k] = (xf.basis * nn[k]).normalized()
					arr[Mesh.ARRAY_NORMAL] = nn
				arr[Mesh.ARRAY_TANGENT] = null
				st_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
				var mat: Material = mi.get_surface_override_material(s)
				if mat == null:
					mat = mi.mesh.surface_get_material(s)
				st_mesh.surface_set_material(st_mesh.get_surface_count() - 1, mat)
		root.free()
		var err := ResourceSaver.save(st_mesh, OUT + "orc_" + n + ".res")
		if n in TREES:
			ResourceSaver.save(st_mesh, OUT + "orc_" + n + "_far.res")
		var a := st_mesh.get_aabb()
		print("ORCFLORA %s surfaces %d size %.1f x %.1f x %.1f save %s" % [n, st_mesh.get_surface_count(), a.size.x, a.size.y, a.size.z, error_string(err)])
	get_tree().quit()
