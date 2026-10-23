class_name StaticBatcher
extends Node3D
## Static batching for the garage (assembly, Oct 11, 2026). The garage pieces arrive as ~150 models with
## ~1,200 separate surfaces (one per flat colour, each drawn twice with its ink outline). When the game starts
## this merges every still surface that shares the same look (same shader, colour, glow, outline, layer and
## shadow setting) into one mesh, and hides the originals. Moving or pulsing parts (hologram, card, globe,
## orbs, fan, terminal glow), see-through glass and swaying leaves are left alone. Collision, ReactZones and
## the life scripts are untouched (they live on other nodes). Typically cuts the garage to ~250 surfaces.

@export var sources: Array[NodePath] = []
## Nodes whose name starts with one of these (and everything under them) are never merged.
@export var keep_names: PackedStringArray = PackedStringArray(["terminal_holo", "terminal_beam", "terminal_glow",
	"card_frame", "card_art", "holotable_map", "holotable_globe", "progress_orb", "progress_fill", "fan_blades",
	"ReactZone", "Talk", "collision"])

var merged_meshes: int = 0
var source_surfaces: int = 0
var hidden: int = 0
var millis: int = 0


func merge_now() -> void:
	var t0 := Time.get_ticks_msec()
	var groups: Dictionary = {}
	var order: Array[String] = []
	var inv := global_transform.affine_inverse()
	for p: NodePath in sources:
		var src := get_node_or_null(p)
		if src == null:
			continue
		var list: Array[MeshInstance3D] = []
		_collect(src, list)
		for mi: MeshInstance3D in list:
			if not _mergeable_mesh(mi):
				continue
			var xf := inv * mi.global_transform
			if _centre_outline(mi) and not xf.is_equal_approx(Transform3D.IDENTITY):
				continue   # its ink line is pushed out from the piece's own centre: merging would move that centre
			for s in mi.mesh.get_surface_count():
				var mat := mi.get_surface_override_material(s)
				if mat == null:
					mat = mi.mesh.surface_get_material(s)
				var key := _signature(mat, mi)
				if not groups.has(key):
					var st := SurfaceTool.new()
					st.begin(Mesh.PRIMITIVE_TRIANGLES)
					groups[key] = {"st": st, "mat": mat, "src": mi, "n": 0}
					order.append(key)
				var g: Dictionary = groups[key]
				(g["st"] as SurfaceTool).append_from(mi.mesh, s, xf)
				g["n"] = int(g["n"]) + 1
				source_surfaces += 1
			mi.visible = false
			hidden += 1
	var i := 0
	for key: String in order:
		var g: Dictionary = groups[key]
		var st: SurfaceTool = g["st"]
		var mesh := st.commit()
		if mesh == null or mesh.get_surface_count() == 0:
			continue
		mesh.surface_set_material(0, g["mat"])
		var src: MeshInstance3D = g["src"]
		var out := MeshInstance3D.new()
		out.name = "batch_%d" % i
		out.mesh = mesh
		out.layers = src.layers
		out.cast_shadow = src.cast_shadow
		out.gi_mode = src.gi_mode
		out.visibility_range_end = src.visibility_range_end
		out.visibility_range_end_margin = src.visibility_range_end_margin
		add_child(out)
		merged_meshes += 1
		i += 1
	millis = Time.get_ticks_msec() - t0


func _collect(n: Node, out: Array[MeshInstance3D]) -> void:
	for k: String in keep_names:
		if String(n.name).begins_with(k):
			return
	if n is MeshInstance3D:
		out.append(n as MeshInstance3D)
	for c: Node in n.get_children():
		_collect(c, out)


func _mergeable_mesh(mi: MeshInstance3D) -> bool:
	if mi.mesh == null or not mi.is_visible_in_tree() or mi.skin != null:
		return false
	if not (mi.mesh is ArrayMesh):
		return false
	for s in mi.mesh.get_surface_count():
		var mat := mi.get_surface_override_material(s)
		if mat == null:
			mat = mi.mesh.surface_get_material(s)
		if mat == null:
			return false
		if mat is BaseMaterial3D:
			if (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
				return false
		elif mat is ShaderMaterial:
			var sh := (mat as ShaderMaterial).shader
			if sh == null or sh.resource_path.get_file() == "toon_foliage.gdshader":
				return false
		else:
			return false
		if mi.mesh.surface_get_primitive_type(s) != Mesh.PRIMITIVE_TRIANGLES:
			return false
	return true


func _centre_outline(mi: MeshInstance3D) -> bool:
	for s in mi.mesh.get_surface_count():
		var mat := mi.get_surface_override_material(s)
		if mat == null:
			mat = mi.mesh.surface_get_material(s)
		var sm := mat as ShaderMaterial
		if sm and sm.next_pass is ShaderMaterial:
			var v: Variant = (sm.next_pass as ShaderMaterial).get_shader_parameter("normal_source")
			if v != null and int(v) == 2:
				return true
	return false


## Surfaces that would look the same get the same key, even when they come from different model files.
func _signature(mat: Material, mi: MeshInstance3D) -> String:
	var parts := PackedStringArray()
	parts.append("L%d S%d G%d V%.1f" % [mi.layers, mi.cast_shadow, mi.gi_mode, mi.visibility_range_end])
	if mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		parts.append(sm.shader.resource_path)
		for p: String in ["albedo", "emission", "emission_energy", "use_vertex_color", "albedo_texture", "emission_texture",
				"toon_band_offset", "toon_shadow_floor", "toon_rim_amount", "toon_spec_amount"]:
			var v: Variant = sm.get_shader_parameter(p)
			if v is Resource:
				parts.append((v as Resource).resource_path if (v as Resource).resource_path != "" else str((v as Resource).get_instance_id()))
			else:
				parts.append(str(v))
		var np := sm.next_pass as ShaderMaterial
		if np:
			parts.append("ink:%s:%s:%s" % [str(np.get_shader_parameter("outline_px")), str(np.get_shader_parameter("normal_source")), str(np.get_shader_parameter("outline_color"))])
		else:
			parts.append("noink")
	else:
		parts.append("mat:%d" % mat.get_instance_id())
	return "|".join(parts)
