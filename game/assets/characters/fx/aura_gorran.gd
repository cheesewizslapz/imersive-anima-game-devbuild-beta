extends Node3D
## aura_gorran.gd: Gorran Skycrusher's aura (card 25), sized for the 8 m giant: purple concentric ground rings,
## violet light pillars, glowing violet-cyan crystal shards rising and slow dark rocks floating up around him.
## Made by the armoury helper (Claude), Oct 11, 2026.
## Put it at the giant's feet (origin = ground). API: play(), stop(), set_strength(0..1).

const U := preload("res://assets/characters/fx/fx_util.gd")
const VIOLET := Color(0.62, 0.3, 1.0)
const VIOLET_HOT := Color(0.8, 0.55, 1.0)
const CRYSTAL_TOP := Color(0.45, 0.88, 1.0)
const CRYSTAL_LOW := Color(0.28, 0.3, 0.95)
const HOT := Color(1.3, 1.3, 1.3)

@export var autoplay := true
@export var radius := 4.5
@export_range(0.0, 1.0) var strength := 1.0
@export var time_scale := 1.0
@export var preprocess := 0.0  ## seconds of particles to pre-run on play (previews use it)

var _on := false
var _fade := 0.0
var _t := 0.0
var _rings: Array[Node3D] = []
var _pillar_im := ImmediateMesh.new()
var _pillars: Array = []  # each: [pos: Vector3, width, height, phase]
var _shards: GPUParticles3D
var _rocks: Array[GPUParticles3D] = []
var _motes: GPUParticles3D
var _mats: Array[StandardMaterial3D] = []
var _alpha: Array[float] = []


func _ready() -> void:
	_build()
	visible = false
	set_strength(strength)
	if autoplay:
		play()


func play() -> void:
	_on = true
	visible = true
	for p: GPUParticles3D in _all_particles():
		p.preprocess = preprocess
		p.emitting = true


func stop() -> void:
	_on = false
	for p: GPUParticles3D in _all_particles():
		p.emitting = false


func set_strength(s: float) -> void:
	strength = clampf(s, 0.0, 1.0)
	for p: GPUParticles3D in _all_particles():
		p.amount_ratio = 0.3 + 0.7 * strength


func is_playing() -> bool:
	return _on


func _all_particles() -> Array[GPUParticles3D]:
	var out: Array[GPUParticles3D] = []
	if _shards:
		out.append(_shards)
		out.append(_motes)
		out.append_array(_rocks)
	return out


func _mat(c: Color, additive: bool, alpha: float, tex: Texture2D = null,
		bb: BaseMaterial3D.BillboardMode = BaseMaterial3D.BILLBOARD_DISABLED) -> StandardMaterial3D:
	var m := U.glow_mat(c, additive, tex, bb)
	_mats.append(m)
	_alpha.append(alpha)
	return m


func _build() -> void:
	var r := radius
	var rng := RandomNumberGenerator.new()
	rng.seed = 25
	# ground: soft violet glow disc, then three concentric rings (one dashed), each turning its own way
	U.mesh_node(U.disc_mesh(r * 1.15, 64, Color(0.55, 0.2, 1.0, 0.55), Color(0.4, 0.1, 0.9, 0.0)),
			_mat(Color.WHITE, true, 0.6), self).position.y = 0.02
	var specs := [[1.0, 0.22, 0, 0.35], [0.74, 0.16, 18, -0.55], [0.48, 0.14, 0, 0.8], [0.22, 0.12, 6, -1.1]]
	for sp: Array in specs:
		var n := Node3D.new()
		add_child(n)
		n.position.y = 0.04
		n.set_meta("spin", sp[3])
		U.mesh_node(U.ring_mesh(r * sp[0], sp[1] * 3.0, 128, Color(0.55, 0.2, 1.0, 0.45)), _mat(Color.WHITE, false, 0.8), n)
		U.mesh_node(U.ring_mesh(r * sp[0], sp[1], 128, VIOLET, true, true, sp[2], 0.6), _mat(HOT, false, 1.0), n)
		U.mesh_node(U.ring_mesh(r * sp[0], sp[1] * 0.3, 128, VIOLET_HOT, false, false, sp[2], 0.6),
				_mat(HOT, false, 1.0), n).position.y = 0.005
		_rings.append(n)
	U.mesh_node(U.tick_mesh(r * 0.8, r * 0.95, 16, 0.18, Color(VIOLET_HOT, 0.9)), _mat(HOT, false, 0.9), _rings[0])
	# light pillars (rebuilt each frame so they breathe)
	for i in 9:
		var a := TAU * i / 9 + rng.randf_range(-0.2, 0.2)
		var rr := r * rng.randf_range(0.3, 0.95)
		_pillars.append([Vector3(cos(a) * rr, 0, sin(a) * rr), rng.randf_range(0.3, 0.7), rng.randf_range(4.0, 10.0),
				rng.randf() * TAU])
	U.mesh_node(_pillar_im, _mat(Color.WHITE, true, 0.9), self)
	# crystal shards rising and turning
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_radius = r * 0.95
	pm.emission_ring_inner_radius = r * 0.25
	pm.emission_ring_height = 0.5
	pm.direction = Vector3.UP
	pm.spread = 10.0
	pm.initial_velocity_min = 1.2
	pm.initial_velocity_max = 2.6
	pm.gravity = Vector3(0, 0.15, 0)
	pm.damping_min = 0.1
	pm.damping_max = 0.3
	pm.angle_min = -30.0
	pm.angle_max = 30.0
	pm.particle_flag_rotate_y = true
	pm.angular_velocity_min = -60.0
	pm.angular_velocity_max = 60.0
	pm.scale_min = 0.6
	pm.scale_max = 1.6
	pm.scale_curve = U.curve_tex([[0.0, 0.0], [0.15, 1.0], [0.8, 0.9], [1.0, 0.0]])
	var cm := U.crystal_mesh(1.0, 0.26, CRYSTAL_TOP, CRYSTAL_LOW)
	cm.surface_set_material(0, _mat(Color(1.15, 1.15, 1.15), false, 1.0))
	var box := AABB(Vector3(-r * 1.4, -0.5, -r * 1.4), Vector3(r * 2.8, 14.0, r * 2.8))
	_shards = U.particles(self, 36, 4.0, pm, cm, box)
	# dark floating rocks: three shapes, toon shaded, slow
	for k in 3:
		var pr := ParticleProcessMaterial.new()
		pr.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
		pr.emission_ring_axis = Vector3.UP
		pr.emission_ring_radius = r * 1.05
		pr.emission_ring_inner_radius = r * 0.55
		pr.emission_ring_height = 0.3
		pr.direction = Vector3.UP
		pr.spread = 20.0
		pr.initial_velocity_min = 0.4
		pr.initial_velocity_max = 1.0
		pr.gravity = Vector3.ZERO
		pr.angular_velocity_min = -25.0
		pr.angular_velocity_max = 25.0
		pr.angle_min = 0.0
		pr.angle_max = 360.0
		pr.scale_min = 0.5
		pr.scale_max = 1.2
		pr.scale_curve = U.curve_tex([[0.0, 0.0], [0.2, 1.0], [0.85, 1.0], [1.0, 0.0]])
		pr.color = Color(0.3, 0.3, 0.42)
		var rm := U.rock_mesh(1.4, 11 + k * 17)
		var tm := U.toon_mat(Color.WHITE)
		tm.rim_enabled = true
		rm.surface_set_material(0, tm)
		_rocks.append(U.particles(self, 6, 6.0, pr, rm, box))
	# small violet sparkles
	var pg := ParticleProcessMaterial.new()
	pg.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pg.emission_ring_axis = Vector3.UP
	pg.emission_ring_radius = r
	pg.emission_ring_inner_radius = 0.0
	pg.emission_ring_height = 0.2
	pg.direction = Vector3.UP
	pg.spread = 20.0
	pg.initial_velocity_min = 1.0
	pg.initial_velocity_max = 3.0
	pg.scale_curve = U.curve_tex([[0.0, 0.0], [0.2, 1.0], [1.0, 0.0]])
	pg.color = VIOLET_HOT
	var q := QuadMesh.new()
	q.size = Vector2(0.18, 0.18)
	q.material = _mat(HOT, true, 1.0, U.soft_tex(0.3), BaseMaterial3D.BILLBOARD_PARTICLES)
	_motes = U.particles(self, 80, 2.5, pg, q, box)


func _process(delta: float) -> void:
	var dt := minf(delta, 0.1) * time_scale
	for p: GPUParticles3D in _all_particles():
		p.speed_scale = time_scale
	_t += dt
	_fade = move_toward(_fade, 1.0 if _on else 0.0, dt * (2.5 if _on else 1.5))
	if not _on and _fade <= 0.0:
		visible = false
		_pillar_im.clear_surfaces()
		return
	var a := _fade * (0.45 + 0.55 * strength)
	for i in _mats.size():
		var c := _mats[i].albedo_color
		c.a = _alpha[i] * a
		_mats[i].albedo_color = c
	for n: Node3D in _rings:
		n.rotation.y += dt * float(n.get_meta("spin"))
	_draw_pillars()


func _draw_pillars() -> void:
	_pillar_im.clear_surfaces()
	_pillar_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var hs := 0.5 + 0.5 * strength
	for p: Array in _pillars:
		var pos: Vector3 = p[0]
		var w: float = p[1] * (0.8 + 0.2 * sin(_t * 2.0 + p[3]))
		var h: float = p[2] * hs * (0.85 + 0.15 * sin(_t * 1.3 + p[3]))
		var top := pos + Vector3(0, h, 0)
		var cb := Color(0.7, 0.4, 1.0, 0.8)
		var ct := Color(0.5, 0.25, 1.0, 0.0)
		for s: Vector3 in [Vector3(w, 0, 0), Vector3(0, 0, w)]:
			U.quad(_pillar_im, pos - s, pos + s, top + s * 0.4, top - s * 0.4, cb, cb, ct, ct)
	_pillar_im.surface_end()
