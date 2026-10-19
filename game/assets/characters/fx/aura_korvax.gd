extends Node3D
## aura_korvax.gd: Korvax Sunfang's aura (card 20): a golden rune ring on the ground, a crown of golden
## flame spikes and crackling cyan lightning. Made by the armoury helper (Claude), Oct 11, 2026.
## Put it at the character's feet (origin = ground under the character). API: play(), stop(), set_strength(0..1).

const U := preload("res://assets/characters/fx/fx_util.gd")
const GOLD := Color(1.0, 0.66, 0.12)
const GOLD_HOT := Color(1.0, 0.9, 0.5)
const HOT := Color(1.3, 1.3, 1.3)  # material energy: vertex colours clamp at 1, so glow strength lives here
const CYAN := Color(0.2, 0.9, 1.0)
const CYAN_HOT := Color(0.8, 1.0, 1.0)
## Oct 15 (build lead): the lightning's colours, so a fire character's aura can crackle red-orange instead of cyan
## (set_bolt_colours(); the avatar passes the record's aura.bolt). Default unchanged.
var bolt_body := Color(0.05, 0.75, 1.0)
var bolt_core := CYAN_HOT

@export var autoplay := true
@export var radius := 1.25
@export_range(0.0, 1.0) var strength := 1.0
@export var time_scale := 1.0

var _on := false
var _fade := 0.0
var _t := 0.0
var _next_bolt := 0.0
var _rng := RandomNumberGenerator.new()
var _spin: Node3D
var _counter: Node3D
var _motes: GPUParticles3D
var _mats: Array[StandardMaterial3D] = []
var _alpha: Array[float] = []
var _spike_im := ImmediateMesh.new()
var _bolt_im := ImmediateMesh.new()
var _bolts: Array = []  # each: [PackedVector3Array, width]


func _ready() -> void:
	_build()
	visible = false
	set_strength(strength)
	if autoplay:
		play()


func play() -> void:
	_on = true
	visible = true
	_motes.emitting = true


func stop() -> void:
	_on = false
	_motes.emitting = false


func set_strength(s: float) -> void:
	strength = clampf(s, 0.0, 1.0)
	if _motes:
		_motes.amount_ratio = 0.3 + 0.7 * strength


func set_bolt_colours(body: Color, core: Color) -> void:
	bolt_body = body
	bolt_core = core


func is_playing() -> bool:
	return _on


func _mat(c: Color, additive: bool, alpha: float, tex: Texture2D = null,
		bb: BaseMaterial3D.BillboardMode = BaseMaterial3D.BILLBOARD_DISABLED) -> StandardMaterial3D:
	var m := U.glow_mat(c, additive, tex, bb)
	_mats.append(m)
	_alpha.append(alpha)
	return m


func _build() -> void:
	var r := radius
	_spin = Node3D.new()
	add_child(_spin)
	_counter = Node3D.new()
	add_child(_counter)
	# warm halo on the ground, then the crisp ring, a thin outer ring, dashed inner rune ring and rune ticks
	U.mesh_node(U.ring_mesh(r * 0.92, r * 0.9, 64, Color(1.0, 0.6, 0.1)), _mat(Color.WHITE, true, 0.45), self).position.y = 0.01
	U.mesh_node(U.ring_mesh(r, 0.11, 96, GOLD), _mat(Color.WHITE, false, 1.0), _spin).position.y = 0.02
	U.mesh_node(U.ring_mesh(r, 0.035, 96, GOLD_HOT, false, false), _mat(HOT, false, 1.0), _spin).position.y = 0.025
	U.mesh_node(U.ring_mesh(r * 1.1, 0.03, 96, GOLD, false, false, 24, 0.7), _mat(Color.WHITE, false, 0.9), _spin).position.y = 0.02
	U.mesh_node(U.ring_mesh(r * 0.7, 0.045, 80, GOLD, false, false, 12, 0.62), _mat(Color.WHITE, false, 0.95), _counter).position.y = 0.02
	U.mesh_node(U.tick_mesh(r * 0.76, r * 0.93, 12, 0.05, GOLD_HOT), _mat(HOT, false, 1.0), _counter).position.y = 0.022
	U.mesh_node(U.tick_mesh(r * 0.3, r * 0.6, 4, 0.08, Color(GOLD, 0.8)), _mat(Color.WHITE, false, 0.8), _counter).position.y = 0.022
	# flame spikes and lightning are rebuilt every frame
	U.mesh_node(_spike_im, _mat(HOT, false, 0.95), self)
	U.mesh_node(_bolt_im, _mat(HOT, false, 1.0), self)
	# rising gold motes
	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_RING
	pm.emission_ring_axis = Vector3.UP
	pm.emission_ring_radius = r
	pm.emission_ring_inner_radius = r * 0.75
	pm.emission_ring_height = 0.05
	pm.direction = Vector3.UP
	pm.spread = 15.0
	pm.initial_velocity_min = 0.5
	pm.initial_velocity_max = 1.4
	pm.gravity = Vector3(0, 0.4, 0)
	pm.scale_min = 0.6
	pm.scale_max = 1.3
	pm.scale_curve = U.curve_tex([[0.0, 0.0], [0.15, 1.0], [1.0, 0.0]])
	pm.color = GOLD_HOT
	var q := QuadMesh.new()
	q.size = Vector2(0.08, 0.08)
	q.material = _mat(HOT, true, 1.0, U.soft_tex(0.3), BaseMaterial3D.BILLBOARD_PARTICLES)
	_motes = U.particles(self, 48, 1.6, pm, q, AABB(Vector3(-r * 1.5, -0.2, -r * 1.5), Vector3(r * 3, 3.5, r * 3)))


func _process(delta: float) -> void:
	var dt := minf(delta, 0.1) * time_scale
	_motes.speed_scale = time_scale
	_t += dt
	_fade = move_toward(_fade, 1.0 if _on else 0.0, dt * (4.0 if _on else 2.5))
	if not _on and _fade <= 0.0:
		visible = false
		_spike_im.clear_surfaces()
		_bolt_im.clear_surfaces()
		return
	var a := _fade * (0.45 + 0.55 * strength)
	for i in _mats.size():
		var c := _mats[i].albedo_color
		c.a = _alpha[i] * a
		_mats[i].albedo_color = c
	_spin.rotation.y += dt * 0.5
	_counter.rotation.y -= dt * 0.8
	var pulse := 1.0 + 0.025 * sin(_t * 7.0)
	_spin.scale = Vector3(pulse, 1, pulse)
	_draw_spikes()
	if _t >= _next_bolt:
		_new_bolts()
		_next_bolt = _t + _rng.randf_range(0.06, 0.12)
	_draw_bolts()


func _draw_spikes() -> void:
	_spike_im.clear_surfaces()
	_spike_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 14
	var hs := (0.55 + 0.45 * strength)
	for i in n:
		var ang := TAU * i / n + 0.15 * sin(i * 1.7)
		var out := Vector3(cos(ang), 0, sin(ang))
		var side := Vector3(-out.z, 0, out.x)
		var big := 1.0 if i % 2 == 0 else 0.5
		var h := radius * (0.4 + 0.75 * big) * hs * (0.82 + 0.18 * sin(_t * 6.0 + i * 2.3))
		var base := out * radius * 0.97
		var tip := base + Vector3(0, h, 0) + out * h * 0.22
		var mid := base.lerp(tip, 0.28)
		var w := 0.05 + 0.05 * big
		var cb := GOLD_HOT
		var cm := Color(1.0, 0.62, 0.1, 0.95)
		var ct := Color(1.0, 0.5, 0.05, 0.0)
		for s: Vector3 in [side * w, out * w * 0.6]:
			U.itri(_spike_im, base, mid + s, tip, cb, cm, ct)
			U.itri(_spike_im, base, tip, mid - s, cb, ct, cm)
	_spike_im.surface_end()


func _new_bolts() -> void:
	_bolts.clear()
	var count := 1 + int(round(4.0 * strength))
	for i in count:
		var ang := _rng.randf() * TAU
		var out := Vector3(cos(ang), 0, sin(ang))
		var start := out * radius * _rng.randf_range(0.85, 1.15) + Vector3(0, 0.03, 0)
		var pts: PackedVector3Array
		if _rng.randf() < 0.35:
			# arc that skips along the ring
			var ang2 := ang + _rng.randf_range(0.5, 1.2) * (1.0 if _rng.randf() < 0.5 else -1.0)
			var end := Vector3(cos(ang2), 0, sin(ang2)) * radius + Vector3(0, 0.05, 0)
			pts = U.jag(start, end, _rng, 0.18, 7)
			for k in pts.size():
				pts[k].y += sin(PI * k / (pts.size() - 1)) * radius * 0.35
		else:
			# bolt that climbs up and out
			var h := radius * _rng.randf_range(0.6, 1.7) * (0.6 + 0.4 * strength)
			var end := start + Vector3(0, h, 0) + out * _rng.randf_range(0.1, 0.45)
			pts = U.jag(start, end, _rng, 0.14, 8)
			if _rng.randf() < 0.6:
				var j := _rng.randi_range(2, 5)
				var b_end := pts[j] + out * _rng.randf_range(0.15, 0.35) + Vector3(0, _rng.randf_range(0.1, 0.4), 0)
				_bolts.append([U.jag(pts[j], b_end, _rng, 0.25, 4), 0.03])
		_bolts.append([pts, 0.05])


func _draw_bolts() -> void:
	_bolt_im.clear_surfaces()
	if _bolts.is_empty():
		return
	_bolt_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	for b: Array in _bolts:
		var pts: PackedVector3Array = b[0]
		var w: float = b[1]
		U.ribbon(_bolt_im, pts, w, Color(bolt_body, 0.95), Color(bolt_body, 0.35))
		U.ribbon(_bolt_im, pts, w * 0.35, bolt_core, Color(bolt_core, 0.5))
	_bolt_im.surface_end()
