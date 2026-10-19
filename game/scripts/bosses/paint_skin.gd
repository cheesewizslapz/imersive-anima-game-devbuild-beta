extends RefCounted
## Vertex-painted creature skins (world-build, Oct 13 2026): any surface whose glTF material name starts with
## "M_Beast_Paint" gets the boss paint shader (colour from vertex paint, toon light) plus an ink outline.
## Called from ambient_monster.setup for every monster model; does nothing for models without that material.

const SH_PAINT := preload("res://look/boss/boss_paint.gdshader")
const SH_OUTLINE := preload("res://look/anima_toon/toon_outline.gdshader")
static var _paint: ShaderMaterial
static var _paint_cyan: ShaderMaterial
static var _outline: ShaderMaterial


static func apply(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh:
			for i in mi.mesh.get_surface_count():
				var src := mi.mesh.surface_get_material(i)
				if src and src.resource_name.begins_with("M_Beast_"):
					var m: Material
					if src.resource_name.begins_with("M_Beast_PaintCyan"):
						m = _paint_cyan_mat()   # glow cracks in cyan instead of orange
					elif src.resource_name.begins_with("M_Beast_Paint"):
						m = _paint_mat()
					else:
						m = src.duplicate()
						if src.resource_name.begins_with("M_Beast_Glow") and m is StandardMaterial3D:
							var sm := m as StandardMaterial3D
							sm.emission_enabled = true
							sm.emission = sm.albedo_color
							sm.emission_energy_multiplier = 2.0
					if m.next_pass == null:
						m.next_pass = _outline_mat()
					mi.set_surface_override_material(i, m)
	for c in n.get_children():
		apply(c)


static func _paint_mat() -> ShaderMaterial:
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = SH_PAINT
		_paint.set_shader_parameter("albedo_gamma", 1.6)
		_paint.set_shader_parameter("crack_energy", 2.5)
		_paint.set_shader_parameter("rim_energy", 0.0)
		_paint.next_pass = _outline_mat()
	return _paint


static func _paint_cyan_mat() -> ShaderMaterial:
	if _paint_cyan == null:
		_paint_cyan = _paint_mat().duplicate() as ShaderMaterial
		_paint_cyan.set_shader_parameter("crack_a", Color(0.1, 0.6, 1.0))
		_paint_cyan.set_shader_parameter("crack_b", Color(0.55, 0.95, 1.0))
		_paint_cyan.next_pass = _outline_mat()
	return _paint_cyan


static func _outline_mat() -> ShaderMaterial:
	if _outline == null:
		_outline = ShaderMaterial.new()
		_outline.shader = SH_OUTLINE
		_outline.set_shader_parameter("outline_px", 2.2)
		_outline.set_shader_parameter("fade_start", 30.0)
		_outline.set_shader_parameter("fade_end", 90.0)
	return _outline
