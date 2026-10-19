extends RefCounted
## Small, fading motes at measured anima receivers; no rigid floating pool cards.
static func make(parent: Node3D, position: Vector3) -> GPUParticles3D:
	var particles := GPUParticles3D.new()
	particles.name = "AnimaContact"
	particles.amount = 24
	particles.lifetime = 5.5
	particles.preprocess = 3.0
	particles.visibility_aabb = AABB(Vector3(-12, -4, -12), Vector3(24, 24, 24))
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	process.emission_sphere_radius = 6.0
	process.direction = Vector3.UP
	process.spread = 65.0
	process.gravity = Vector3(0, 0.35, 0)
	process.initial_velocity_min = 0.4
	process.initial_velocity_max = 1.5
	process.scale_min = 0.15
	process.scale_max = 0.8
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0, 0.15, 0.7, 1])
	gradient.colors = PackedColorArray([Color(0.2, 0.8, 0.65, 0), Color(0.35, 1, 0.8, 0.7), Color(0.5, 0.35, 0.9, 0.4), Color(0.25, 0.4, 0.7, 0)])
	var ramp := GradientTexture1D.new()
	ramp.gradient = gradient
	process.color_ramp = ramp
	particles.process_material = process
	var mesh := SphereMesh.new()
	mesh.radius = 0.45
	mesh.height = 0.9
	mesh.radial_segments = 6
	mesh.rings = 3
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = Color(0.2, 0.75, 0.6)
	material.emission_energy_multiplier = 0.8
	mesh.material = material
	particles.draw_pass_1 = mesh
	parent.add_child(particles)
	particles.global_position = position
	return particles
