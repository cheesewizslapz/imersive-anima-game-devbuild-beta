class_name AnimaToonBake
extends RefCounted
## Toon-aware VoxelGI bake (Claude, Oct 11, 2026).
## VoxelGI (bounce light) only understands Godot's standard material when it bakes: our custom toon
## materials would count as plain white with no glow, so glowing cracks would not light the room and
## colours would not bleed onto nearby surfaces. This swaps every toon material for a plain twin with the
## same colour and glow while baking, then puts the toon materials back. (Godot 4.7: scene/3d/voxelizer.cpp)

const TOON_SHADERS := ["toon.gdshader", "toon_foliage.gdshader"]
## Used only if the shader's own default can't be read (they match the defaults in the .gdshader files).
const FALLBACK_ALBEDO := {"toon.gdshader": Color(0.8, 0.8, 0.8), "toon_foliage.gdshader": Color(0.42, 0.70, 0.34)}


static func bake_voxelgi(vgi: VoxelGI, from: Node) -> void:
	var restore: Array = []
	for mi: MeshInstance3D in _meshes(from):
		var o := mi.material_override
		if _is_toon(o):
			restore.append(["override", mi, o])
			mi.material_override = _twin(o)
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var s := mi.get_surface_override_material(i)
			if _is_toon(s):
				restore.append(["surface", mi, s, i])
				mi.set_surface_override_material(i, _twin(s))
			var base := mi.mesh.surface_get_material(i)
			if _is_toon(base):
				restore.append(["mesh", mi.mesh, base, i])
				mi.mesh.surface_set_material(i, _twin(base))
	vgi.bake(from)
	for r: Array in restore:
		match r[0]:
			"override":
				r[1].material_override = r[2]
			"surface":
				r[1].set_surface_override_material(r[3], r[2])
			"mesh":
				r[1].surface_set_material(r[3], r[2])


static func _is_toon(m: Material) -> bool:
	if not (m is ShaderMaterial) or (m as ShaderMaterial).shader == null:
		return false
	return (m as ShaderMaterial).shader.resource_path.get_file() in TOON_SHADERS


static func _twin(m: ShaderMaterial) -> StandardMaterial3D:
	var t := StandardMaterial3D.new()
	t.albedo_color = _albedo(m)
	var tex: Variant = m.get_shader_parameter("albedo_texture")
	if tex is Texture2D:
		t.albedo_texture = tex
	var glow: Variant = m.get_shader_parameter("emission")
	if glow is Color and (glow.r + glow.g + glow.b) > 0.0:
		t.emission_enabled = true
		t.emission = glow
		var energy: Variant = m.get_shader_parameter("emission_energy")
		t.emission_energy_multiplier = float(energy) if energy != null else 1.0
	return t


static func _albedo(m: ShaderMaterial) -> Color:
	# The material's own colour; if it never set one, the shader's default (foliage green, toon grey),
	# not a fixed grey, so unset foliage doesn't bounce grey light.
	var v: Variant = m.get_shader_parameter("albedo")
	if v == null:
		v = RenderingServer.shader_get_parameter_default(m.shader.get_rid(), "albedo")
	if v is Color:
		return v
	if v is Vector4:
		var q: Vector4 = v
		return Color(q.x, q.y, q.z, q.w)
	if v is Plane:
		var p: Plane = v
		return Color(p.normal.x, p.normal.y, p.normal.z, p.d)
	return FALLBACK_ALBEDO.get(m.shader.resource_path.get_file(), Color(0.8, 0.8, 0.8))


static func _meshes(n: Node) -> Array:
	var out: Array = []
	if n is MeshInstance3D:
		out.append(n)
	for c: Node in n.get_children():
		out.append_array(_meshes(c))
	return out
