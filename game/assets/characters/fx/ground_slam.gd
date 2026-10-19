extends Node3D
## ground_slam.gd: the giant's impact on the ground: a shockwave ring, a ground flash, radial cracks, rolling
## dust and flying stone chips. set_strength scales it from a footstep thud (about 0.2: 2.5 m, dust only) to a
## full maul slam (1.0: 9 m ring, chips flying). Made by the armoury helper (Claude), Oct 11, 2026.
## Put it on the ground at the impact point. API: play(), stop(), set_strength(0..1),
## slam(point, strength) to place and play in one call. shake_amount() gives a 0..1 camera-shake hint.

const U := preload("res://assets/characters/fx/fx_util.gd")
const DUST := Color(0.8, 0.72, 0.6)
const DURATION := 1.6

@export var autoplay := false
@export_range(0.0, 1.0) var strength := 1.0
@export var auto_free := false
@export var time_scale := 1.0
@export var freeze_at := -1.0  ## for previews: hold the effect at this time (s)
@export var tint := Color(0.75, 0.55, 1.0)  ## colour of the shockwave's inner glow (violet for Gorran)

var _t := 99.0
var _playing := false
var _radius := 9.0
var _rng := RandomNumberGenerator.new()
var _wave: MeshInstance3D
var _wave_glow: MeshInstance3D
var _flash: MeshInstance3D
var _cracks: MeshInstance3D
var _m_wave: StandardMaterial3D
var _m_glow: StandardMaterial3D
var _m_flash: StandardMaterial3D
var _m_crack: StandardMaterial3D
var _m_dust: StandardMaterial3D
var _dust: GPUParticles3D
var _chips: GPUParticles3D
var _pm_dust: ParticleProcessMaterial
var _pm_chip: ParticleProcessMaterial


func _ready() -> void:
	_rng.randomize()
	_build()
	visible = false
	if autoplay:
		play()


func set_strength(s: float) -> void:
	strength = clampf(s, 0.0, 1.0)


func shake_amount() -> float:
	return strength * strength


func slam(point: Vector3, s: float = 1.0) -> void:
	set_strength(s)
	global_position = point
	play()


func play() -> void:
	_dust.speed_scale = time_scale
	_chips.speed_scale = time_scale
	var s := strength
	_radius = lerpf(1.2, 9.0, s)
	_cracks.mesh = _crack_mesh(_radius * 0.55, 7 + int(6 * s))
	_cracks.visible = s > 0.35
	_pm_dust.emission_ring_radius = _radius * 0.18
	_pm_dust.emission_ring_inner_radius = _radius * 0.05
	_pm_dust.radial_velocity_min = _radius * 0.6
	_pm_dust.radial_velocity_max = _radius * 1.3
	_pm_dust.scale_min = 0.6 + 2.0 * s
	_pm_dust.scale_max = 1.2 + 3.5 * s
	_dust.amount_ratio = 0.3 + 0.7 * s
	U.start_burst(_dust)
	_chips.visible = s > 0.3
	if s > 0.3:
		_pm_chip.initial_velocity_min = 3.0 + 5.0 * s
		_pm_chip.initial_velocity_max = 6.0 + 9.0 * s
		_pm_chip.scale_min = 0.5 + 1.0 * s
		_pm_chip.scale_max = 1.0 + 2.0 * s
		_chips.amount_ratio = s
		U.start_burst(_chips)
	_t = 0.0
	_playing = true
	visible = true


func stop() -> void:
	_playing = false
	visible = false
	_dust.emitting = false
	_chips.emitting = false


func is_playing() -> bool:
	return _playing


func _build() -> void:
	_m_wave = U.glow_mat(Color(1.2, 1.15, 1.1), false)
	_wave = U.mesh_node(U.ring_mesh(1.0, 0.07, 96, Color(1.0, 0.96, 0.88), true, false), _m_wave, self)
	_wave.position.y = 0.06
	_m_glow = U.glow_mat(Color.WHITE, true)
	_wave_glow = U.mesh_node(U.ring_mesh(0.93, 0.16, 96, Color(1, 1, 1, 0.8)), _m_glow, self)
	_wave_glow.position.y = 0.05
	_m_flash = U.glow_mat(Color.WHITE, true)
	_flash = U.mesh_node(U.disc_mesh(1.0, 48, Color(1, 0.95, 0.85, 0.9), Color(1, 0.9, 0.8, 0.0)), _m_flash, self)
	_flash.position.y = 0.04
	_m_crack = U.glow_mat(Color.WHITE, false)
	_m_crack.render_priority = -1
	_cracks = U.mesh_node(null, _m_crack, self)
	_cracks.position.y = 0.03
	# dust: soft puffs rolling outward along the ground
	_pm_dust = ParticleProcessMaterial.new()
	_pm_dust.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	_pm_dust.emission_ring_axis = Vector3.UP
	_pm_dust.emission_ring_height = 0.2
	_pm_dust.direction = Vector3.UP
	_pm_dust.spread = 30.0
	_pm_dust.initial_velocity_min = 0.3
	_pm_dust.initial_velocity_max = 1.5
	_pm_dust.gravity = Vector3(0, 0.4, 0)
	_pm_dust.damping_min = 3.0
	_pm_dust.damping_max = 6.0
	_pm_dust.angle_min = 0.0
	_pm_dust.angle_max = 360.0
	_pm_dust.scale_curve = U.curve_tex([[0.0, 0.3], [0.3, 0.9], [1.0, 1.0]])
	_pm_dust.color_ramp = U.grad_tex([0.0, 0.15, 0.6, 1.0], [Color(DUST, 0.0), Color(DUST, 0.85),
			Color(DUST, 0.5), Color(DUST, 0.0)])
	_m_dust = U.glow_mat(Color.WHITE, false, U.soft_tex(0.45), BaseMaterial3D.BILLBOARD_PARTICLES)
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	q.material = _m_dust
	var box := AABB(Vector3(-14, -1, -14), Vector3(28, 12, 28))
	_dust = U.particles(self, 72, 1.5, _pm_dust, q, box, true)
	_dust.explosiveness = 0.9
	# stone chips flung up
	_pm_chip = ParticleProcessMaterial.new()
	_pm_chip.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	_pm_chip.emission_sphere_radius = 0.8
	_pm_chip.direction = Vector3.UP
	_pm_chip.spread = 40.0
	_pm_chip.gravity = Vector3(0, -20, 0)
	_pm_chip.angular_velocity_min = -360.0
	_pm_chip.angular_velocity_max = 360.0
	_pm_chip.angle_min = 0.0
	_pm_chip.angle_max = 360.0
	_pm_chip.scale_curve = U.curve_tex([[0.0, 1.0], [0.8, 1.0], [1.0, 0.0]])
	_pm_chip.color = Color(0.42, 0.4, 0.48)
	var rock := U.rock_mesh(0.32, 3)
	rock.surface_set_material(0, U.toon_mat(Color.WHITE))
	_chips = U.particles(self, 28, 1.3, _pm_chip, rock, box, true)


func _crack_mesh(reach: float, count: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var dark := Color(0.16, 0.12, 0.2, 0.85)
	var glow := Color(tint, 0.9)
	for i in count:
		var a := TAU * (i + _rng.randf_range(-0.3, 0.3)) / count
		var pts := U.jag(Vector3.ZERO, Vector3(cos(a), 0, sin(a)) * reach * _rng.randf_range(0.6, 1.0), _rng, 0.12, 6)
		for k in pts.size() - 1:
			var p0 := Vector3(pts[k].x, 0, pts[k].z)
			var p1 := Vector3(pts[k + 1].x, 0, pts[k + 1].z)
			var d := (p1 - p0).normalized()
			var s := Vector3(-d.z, 0, d.x)
			var t0 := float(k) / (pts.size() - 1)
			var t1 := float(k + 1) / (pts.size() - 1)
			var w0 := reach * 0.035 * (1.0 - t0)
			var w1 := reach * 0.035 * (1.0 - t1)
			var c0 := glow.lerp(dark, t0 * 2.0) if t0 < 0.5 else dark
			var c1 := glow.lerp(dark, t1 * 2.0) if t1 < 0.5 else dark
			for tri: Array in [[p0 - s * w0, p0 + s * w0, p1 + s * w1, c0, c0, c1],
					[p0 - s * w0, p1 + s * w1, p1 - s * w1, c0, c1, c1]]:
				for j in 3:
					st.set_color(tri[3 + j])
					st.add_vertex(tri[j])
	return st.commit()


func _process(delta: float) -> void:
	if not _playing:
		return
	var dt := minf(delta, 0.05) * time_scale
	if freeze_at >= 0.0 and _t + dt >= freeze_at:
		_t = freeze_at
		_dust.speed_scale = 0.0
		_chips.speed_scale = 0.0
	else:
		_t += dt
		_dust.speed_scale = dt / maxf(delta, 0.0001)  # particles follow the same (clamped) clock
		_chips.speed_scale = dt / maxf(delta, 0.0001)  # particles follow the same (clamped) clock
	# shockwave: fast ease-out expansion over 0.55 s
	var w := clampf(_t / 0.55, 0.0, 1.0)
	var e := 1.0 - pow(1.0 - w, 3.0)
	var rr := _radius * (0.08 + 0.92 * e)
	_wave.scale = Vector3(rr, 1, rr)
	_wave_glow.scale = Vector3(rr, 1, rr)
	_m_wave.albedo_color.a = 1.0 - w * w
	_m_glow.albedo_color = Color(tint, 0.8 * (1.0 - w))
	# ground flash
	var f := clampf(_t / 0.2, 0.0, 1.0)
	var fr := _radius * 0.35 * (0.4 + 0.6 * f)
	_flash.scale = Vector3(fr, 1, fr)
	_m_flash.albedo_color.a = (1.0 - f) * (0.5 + 0.5 * strength)
	# cracks: glow at first, then fade slowly
	var c := clampf((_t - 0.8) / 0.8, 0.0, 1.0)
	_m_crack.albedo_color.a = 1.0 - c
	if _t > 0.05:
		U.end_burst(_dust)
		U.end_burst(_chips)
	if _t >= DURATION and freeze_at < 0.0:
		_playing = false
		visible = false
		if auto_free:
			queue_free()
