extends RefCounted
## Recolours a playing aura to one colour (charscreen, Oct 12, 2026): the character's saved aura colour from the
## Character screen's Look tab. Works on the armoury's aura scenes and the fallback rings alike, in place (the aura
## scripts keep animating the alpha of the same materials): every material's colour becomes the chosen colour at
## the material's own brightness (vertex colours off, alpha kept), emission and lights follow, particles too.


static func apply(root: Node, c: Color) -> void:
	var done: Dictionary = {}
	for n: Node in [root] + root.find_children("*", "", true, false):
		if n is GeometryInstance3D:
			var g := n as GeometryInstance3D
			_mat(g.material_override, c, done)
			if g is MeshInstance3D and (g as MeshInstance3D).mesh:
				var mi := g as MeshInstance3D
				for i: int in mi.mesh.get_surface_count():
					_mat(mi.get_surface_override_material(i), c, done)
					_mat(mi.mesh.surface_get_material(i), c, done)
			if g is GPUParticles3D:
				var gp := g as GPUParticles3D
				if gp.process_material is ParticleProcessMaterial:
					_particles(gp.process_material as ParticleProcessMaterial, c, done)
				for k: int in gp.draw_passes:
					var dm := gp.get_draw_pass_mesh(k)
					if dm:
						for i: int in dm.get_surface_count():
							_mat(dm.surface_get_material(i), c, done)
		elif n is Light3D:
			(n as Light3D).light_color = c


static func _mat(m: Material, c: Color, done: Dictionary) -> void:
	if not (m is BaseMaterial3D) or done.has(m):
		return
	done[m] = true
	var b := m as BaseMaterial3D
	var energy := maxf(maxf(b.albedo_color.r, b.albedo_color.g), b.albedo_color.b)
	b.vertex_color_use_as_albedo = false
	b.albedo_color = Color(c.r * energy, c.g * energy, c.b * energy, b.albedo_color.a)
	if b.emission_enabled:
		b.emission = c


static func _particles(pm: ParticleProcessMaterial, c: Color, done: Dictionary) -> void:
	if done.has(pm):
		return
	done[pm] = true
	pm.color = c
	if pm.color_ramp is GradientTexture1D and (pm.color_ramp as GradientTexture1D).gradient:
		var src := (pm.color_ramp as GradientTexture1D).gradient
		var g := Gradient.new()
		g.offsets = src.offsets
		var cols := PackedColorArray()
		for col: Color in src.colors:
			cols.append(Color(1, 1, 1, col.a))
		g.colors = cols
		var t := GradientTexture1D.new()
		t.gradient = g
		pm.color_ramp = t
